import type { ReactNode } from 'react';
import { type Tone, toneStyle } from '../../internal/shared.js';

export interface FormulaProps {
	/**
	 * The formula as text. `^n` or `^{n}` becomes a superscript: "x^3 + 2x^2 - 1", "x^{-1}".
	 * `[term]{tone}` colours a term with an accent: "p(x) = [x^3]{quaternary} + [1]{primary}".
	 */
	expression: string;
	/** Text alternative, read by assistive technology instead of the visual formula: "x cubed plus 2 x squared minus 1". */
	label: string;
	/** Show it as a panel of its own instead of inline. Default false. */
	block?: boolean;
}

const TONES: readonly Tone[] = [
	'primary',
	'secondary',
	'tertiary',
	'quaternary',
	'quinary',
];

/**
 * Finds `char` at or after `from`, remembering the last answer so a run of
 * unclosed markers costs one scan in total, not one scan each.
 */
function finder(text: string, char: string) {
	let found = -2; // -2: not searched yet, -1: none left, else the index
	return (from: number): number => {
		if (found === -1) return -1;
		if (found >= from) return found;
		found = text.indexOf(char, from);
		return found;
	};
}

/** Exponent starting at a caret: a signed integer, or anything in braces. Returns its text and the index after it. */
function exponentAt(
	text: string,
	caret: number,
	closeBrace: (from: number) => number,
): { value: string; end: number } | null {
	let i = caret + 1;
	if (text[i] === '{') {
		const close = closeBrace(i + 1);
		if (close <= i + 1) return null; // unclosed, or empty braces
		return { value: text.slice(i + 1, close), end: close + 1 };
	}
	const start = i;
	if (text[i] === '-') i++;
	const digits = i;
	while (
		i < text.length &&
		text.charCodeAt(i) >= 48 &&
		text.charCodeAt(i) <= 57
	)
		i++;
	return i > digits ? { value: text.slice(start, i), end: i } : null;
}

/** Splits text at its exponents. One pass, no regular expressions: the input is the consumer's. */
function superscripts(text: string, keyBase: number): ReactNode[] {
	const closeBrace = finder(text, '}');
	const nodes: ReactNode[] = [];
	let plain = 0;
	let i = text.indexOf('^');
	while (i !== -1) {
		const exponent = exponentAt(text, i, closeBrace);
		if (exponent) {
			if (i > plain) nodes.push(text.slice(plain, i));
			nodes.push(<sup key={keyBase + i}>{exponent.value}</sup>);
			plain = exponent.end;
			i = text.indexOf('^', plain);
		} else {
			i = text.indexOf('^', i + 1);
		}
	}
	if (plain < text.length) nodes.push(text.slice(plain));
	return nodes;
}

/** Term at a bracket: `[text]{tone}`. Returns its parts and the index after it, or null when it is not a term. */
function termAt(
	text: string,
	open: number,
	closeBracket: (from: number) => number,
): { inner: string; tone: Tone; end: number } | null {
	const close = closeBracket(open + 1);
	if (close <= open + 1 || text[close + 1] !== '{') return null;
	const tone = TONES.find((t) => text.startsWith(`${t}}`, close + 2));
	if (!tone) return null;
	return {
		inner: text.slice(open + 1, close),
		tone,
		end: close + 2 + tone.length + 1,
	};
}

function parse(expression: string): ReactNode[] {
	const closeBracket = finder(expression, ']');
	const nodes: ReactNode[] = [];
	let plain = 0;
	let i = expression.indexOf('[');
	while (i !== -1) {
		const term = termAt(expression, i, closeBracket);
		if (term) {
			if (i > plain)
				nodes.push(...superscripts(expression.slice(plain, i), plain));
			nodes.push(
				<span
					className="px-formula__term"
					key={`t${i}`}
					style={toneStyle(term.tone)}
				>
					{superscripts(term.inner, 0)}
				</span>,
			);
			plain = term.end;
			i = expression.indexOf('[', plain);
		} else {
			i = expression.indexOf('[', i + 1);
		}
	}
	if (plain < expression.length)
		nodes.push(...superscripts(expression.slice(plain), plain));
	return nodes;
}

/** Operators the right side of an equation may break before, with the spaces around them. */
const OPERATORS: readonly string[] = [' · ', ' − ', ' + ', ' - ', ' × '];

/**
 * Where each top-level match of `pieces` starts in `text`: outside (), [] and {}.
 * One pass, no regular expressions: the input is the consumer's.
 */
function topLevel(
	text: string,
	pieces: readonly string[],
): { at: number; piece: string }[] {
	const found: { at: number; piece: string }[] = [];
	let depth = 0;
	for (let i = 0; i < text.length; i++) {
		const c = text[i];
		if (c === '(' || c === '[' || c === '{') depth++;
		else if ((c === ')' || c === ']' || c === '}') && depth > 0) depth--;
		else if (depth === 0) {
			const piece = pieces.find((p) => text.startsWith(p, i));
			if (piece) {
				found.push({ at: i, piece });
				i += piece.length - 1;
			}
		}
	}
	return found;
}

/** Splits at the first top-level " = ". Null when there is none or a side is empty. */
function equation(expression: string): { lhs: string; rhs: string } | null {
	const first = topLevel(expression, [' = '])[0];
	if (!first) return null;
	const lhs = expression.slice(0, first.at).trim();
	const rhs = expression.slice(first.at + 3).trim();
	return lhs && rhs ? { lhs, rhs } : null;
}

/**
 * The right side as parts that break only between terms: each operator stays
 * on the line of the term after it, and a term with brackets never breaks.
 */
function rightSide(rhs: string): ReactNode[] {
	const nodes: ReactNode[] = [];
	let start = 0;
	let operator = '';
	const push = (end: number) => {
		const term = rhs.slice(start, end);
		const group = term.includes('(');
		if (nodes.length) nodes.push(' ');
		nodes.push(
			<span
				className={
					group
						? 'px-formula__part px-formula__part--group'
						: 'px-formula__part'
				}
				key={start}
			>
				{operator ? `${operator}\u00a0` : null}
				{parse(term)}
			</span>,
		);
	};
	for (const { at, piece } of topLevel(rhs, OPERATORS)) {
		push(at);
		operator = piece.trim();
		start = at + piece.length;
	}
	push(rhs.length);
	return nodes;
}

/**
 * Formula display: a monospace polynomial with superscripts and a required text alternative.
 * An equation keeps its sides in columns: the left side and "=" stay put and the right side
 * wraps in its own column. No client JavaScript needed.
 */
export function Formula({ expression, label, block = false }: FormulaProps) {
	const sides = equation(expression);
	return (
		<span
			className={block ? 'px-formula px-formula--block' : 'px-formula'}
			role="img"
			aria-label={label}
		>
			<span aria-hidden="true">
				{sides ? (
					<span className="px-formula__equation">
						<span className="px-formula__lhs">{parse(sides.lhs)}</span>
						<span className="px-formula__equals">=</span>
						<span className="px-formula__rhs">{rightSide(sides.rhs)}</span>
					</span>
				) : (
					parse(expression)
				)}
			</span>
		</span>
	);
}
