// @vitest-environment node
// Source rule: no regular expressions in the library. Component props are the consumer's input, and a
// regex over them can backtrack for a long time on hostile text (CodeQL js/polynomial-redos, #110).
// Scan with string methods instead. A regex that is really needed says why with `px-allow-regex: <reason>`
// on the line above it.
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { regexUses } from './source-rules.js';

describe('regexUses', () => {
	it('finds a regular expression literal', () => {
		expect(regexUses('const a = /x+/g;')).toHaveLength(1);
	});

	it('finds new RegExp and RegExp calls', () => {
		expect(regexUses('const a = new RegExp(s);')).toHaveLength(1);
		expect(regexUses('const a = RegExp(s);')).toHaveLength(1);
	});

	it('finds methods that turn their argument into a regex', () => {
		for (const call of [
			's.match(x)',
			's.matchAll(x)',
			's.search(x)',
			'r.exec(s)',
			'r.test(s)',
		]) {
			expect(regexUses(`const a = ${call};`), call).toHaveLength(1);
		}
	});

	it('finds replace and split only with a regex argument', () => {
		expect(regexUses("const a = s.replace(/x/g, '');")).toHaveLength(1);
		expect(regexUses('const a = s.split(/,/);')).toHaveLength(1);
		expect(regexUses("const a = s.replace('x', '');")).toHaveLength(0);
		expect(regexUses("const a = s.split(',');")).toHaveLength(0);
	});

	it('ignores a slash inside a string, a comment or a division', () => {
		expect(
			regexUses("const a = '/x+/'; // /y+/\nconst b = 4 / 2 / 1;"),
		).toHaveLength(0);
	});

	it('allows a use with a reason on the line above, and not without one', () => {
		expect(
			regexUses('// px-allow-regex: fixed pattern, no input\nconst a = /x/;'),
		).toHaveLength(0);
		expect(regexUses('// px-allow-regex:\nconst a = /x/;')).toHaveLength(1);
		expect(regexUses('// px-allow-regex: ok\n\nconst a = /x/;')).toHaveLength(
			1,
		);
	});

	it('reports the line of each use', () => {
		expect(regexUses('const a = 1;\nconst b = /x/;')[0]?.line).toBe(2);
	});
});

const files = (dir: string): string[] =>
	readdirSync(dir).flatMap((name) => {
		const path = join(dir, name);
		return statSync(path).isDirectory() ? files(path) : [path];
	});

describe('library source', () => {
	const src = join(import.meta.dirname, '..', 'src');
	for (const file of files(src).filter(
		(f) => f.endsWith('.ts') || f.endsWith('.tsx'),
	)) {
		it(`${file.slice(src.length + 1)} has no regular expressions`, () => {
			const uses = regexUses(readFileSync(file, 'utf8'));
			expect(uses.map((u) => `line ${u.line}: ${u.text}`)).toEqual([]);
		});
	}
});
