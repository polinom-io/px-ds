// Finds regular expressions in TypeScript source for source-rules.test.ts.
// TypeScript 7 has no JavaScript API, so this is a small lexer: it blanks strings, comments and
// template text, and sees a regex literal where a `/` starts an expression.

export interface RegexUse {
	line: number;
	text: string;
}

const ALLOW = /^\s*\/\/\s*px-allow-regex:\s*\S/;
const METHOD = /\.(?:match|matchAll|search|exec|test)\s*\(/g;
const CONSTRUCTOR = /\bRegExp\b/g;
const WORD = /[A-Za-z0-9_$]/;

interface Lexed {
	/** Source with strings, comments and regex literals replaced by spaces; newlines kept. */
	code: string;
	/** Offsets of regex literals. */
	literals: number[];
}

function lex(source: string): Lexed {
	const out = source.split('');
	const literals: number[] = [];
	const blank = (from: number, to: number) => {
		for (let k = from; k < to; k++) if (out[k] !== '\n') out[k] = ' ';
	};
	/** Last significant character before `i` in the cleaned output. */
	const previous = (i: number): string => {
		for (let k = i - 1; k >= 0; k--)
			if (!/\s/.test(out[k] ?? '')) return out[k] ?? '';
		return '';
	};
	const regexAllowed = (i: number): boolean => {
		const p = previous(i);
		if (p === '<') return false; // closing JSX tag: </p>
		return (
			p === '' ||
			!(WORD.test(p) || p === ')' || p === ']' || p === '}' || p === '"')
		);
	};

	function scan(start: number, untilBrace: boolean): number {
		let depth = 0;
		let i = start;
		while (i < source.length) {
			const c = source[i] ?? '';
			const next = source[i + 1] ?? '';
			if (c === '/' && next === '/') {
				const end = source.indexOf('\n', i);
				const stop = end === -1 ? source.length : end;
				blank(i, stop);
				i = stop;
			} else if (c === '/' && next === '*') {
				const end = source.indexOf('*/', i + 2);
				const stop = end === -1 ? source.length : end + 2;
				blank(i, stop);
				i = stop;
			} else if (c === "'" || c === '"') {
				let k = i + 1;
				while (k < source.length && source[k] !== c && source[k] !== '\n') {
					k += source[k] === '\\' ? 2 : 1;
				}
				blank(i + 1, k);
				out[i] = '"';
				if (source[k] === c) out[k] = '"';
				i = k + 1;
			} else if (c === '`') {
				let k = i + 1;
				while (k < source.length && source[k] !== '`') {
					if (source[k] === '\\') {
						blank(k, k + 2);
						k += 2;
					} else if (source[k] === '$' && source[k + 1] === '{') {
						blank(i, k);
						k = scan(k + 2, true);
						i = k;
					} else {
						blank(k, k + 1);
						k++;
					}
				}
				out[i] = '"';
				i = k + 1;
			} else if (c === '/' && regexAllowed(i)) {
				let k = i + 1;
				let inClass = false;
				while (k < source.length && source[k] !== '\n') {
					const d = source[k];
					if (d === '\\') k++;
					else if (d === '[') inClass = true;
					else if (d === ']') inClass = false;
					else if (d === '/' && !inClass) break;
					k++;
				}
				if (source[k] === '/') {
					literals.push(i);
					k++;
					while (WORD.test(source[k] ?? '')) k++;
					blank(i, k);
					out[i] = '"';
					i = k;
				} else {
					i++;
				}
			} else if (untilBrace && c === '{') {
				depth++;
				i++;
			} else if (untilBrace && c === '}') {
				if (depth === 0) return i + 1;
				depth--;
				i++;
			} else {
				i++;
			}
		}
		return i;
	}
	scan(0, false);
	return { code: out.join(''), literals };
}

const lineOf = (source: string, offset: number) =>
	source.slice(0, offset).split('\n').length;

/** Every regular expression in `source` that has no `// px-allow-regex: <reason>` on the line above. */
export function regexUses(source: string): RegexUse[] {
	const { code, literals } = lex(source);
	const offsets = new Set<number>(literals);
	for (const re of [METHOD, CONSTRUCTOR]) {
		for (const m of code.matchAll(re)) offsets.add(m.index ?? 0);
	}
	const lines = source.split('\n');
	const found = new Map<number, RegexUse>();
	for (const offset of [...offsets].sort((a, b) => a - b)) {
		const line = lineOf(source, offset);
		const above = lines[line - 2] ?? '';
		if (ALLOW.test(above) || found.has(line)) continue;
		found.set(line, { line, text: (lines[line - 1] ?? '').trim() });
	}
	return [...found.values()];
}
