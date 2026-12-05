import type { ReactNode } from 'react';

export interface FormulaProps {
	/** The formula as text. `^n` or `^{n}` becomes a superscript: "x^3 + 2x^2 - 1", "x^{-1}". */
	expression: string;
	/** Text alternative, read by assistive technology instead of the visual formula: "x cubed plus 2 x squared minus 1". */
	label: string;
	/** Show it as a panel of its own instead of inline. Default false. */
	block?: boolean;
}

// An exponent is a signed integer, or anything in braces. A caret with neither stays text.
const EXPONENT = /\^(-?\d+|\{[^}]+\})/g;

function parse(expression: string): ReactNode[] {
	const nodes: ReactNode[] = [];
	let last = 0;
	for (const match of expression.matchAll(EXPONENT)) {
		const start = match.index ?? 0;
		if (start > last) nodes.push(expression.slice(last, start));
		const raw = match[1] ?? '';
		nodes.push(<sup key={start}>{raw.replace(/^\{|\}$/g, '')}</sup>);
		last = start + match[0].length;
	}
	if (last < expression.length) nodes.push(expression.slice(last));
	return nodes;
}

/** Formula display: a monospace polynomial with superscripts and a required text alternative. No client JavaScript needed. */
export function Formula({ expression, label, block = false }: FormulaProps) {
	return (
		<span
			className={block ? 'px-formula px-formula--block' : 'px-formula'}
			role="img"
			aria-label={label}
		>
			<span aria-hidden="true">{parse(expression)}</span>
		</span>
	);
}
