// Tests for tools/build-page-css.mjs. Run with: pnpm test (node --test tools/*.test.mjs)
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import { buildPageCss, PAGE_FONT_BASES } from './build-page-css.mjs';
import { buildWebCss } from './build-web-css.mjs';

const T = JSON.parse(readFileSync('tokens/tokens.json', 'utf8'));
const M = JSON.parse(readFileSync('tokens/motion.tokens.json', 'utf8'));
const css = buildPageCss(T, M);
const declared = (text) =>
	new Set([...text.matchAll(/^\s+(--[a-z0-9-]+):/gm)].map((m) => m[1]));

describe('buildPageCss', () => {
	it('starts with the line that marks the file as generated from tokens.json', () => {
		assert.equal(
			css.split('\n')[0],
			'/* Polinom.io — generated from tokens.json */',
		);
	});

	it('has one block per theme id, the first also on :root', () => {
		assert.ok(css.includes(':root, [data-theme="px-light"] {'));
		for (const { id } of T.color.themes)
			assert.equal(css.split(`[data-theme="${id}"] {`).length, 2, id);
		assert.ok(!css.includes('data-mode'));
	});

	it('declares every variable the web package declares', () => {
		const page = declared(css);
		const missing = [...declared(buildWebCss(T, M).css)].filter(
			(name) => !page.has(name),
		);
		assert.deepEqual(missing, []);
	});

	it('offers every font file at each fallback path, in order', () => {
		assert.deepEqual(PAGE_FONT_BASES, ['fonts/', '../../fonts/', '../fonts/']);
		const sources = css.match(/^ {2}src: url.*$/gm);
		assert.equal(sources.length, T.type.fonts.length);
		T.type.fonts.forEach((f, i) => {
			const urls = [...sources[i].matchAll(/url\("([^"]+)"\)/g)].map(
				(m) => m[1],
			);
			const file = f.file.replace(/^fonts\//, '');
			assert.deepEqual(
				urls,
				PAGE_FONT_BASES.map((base) => base + file),
			);
		});
	});

	it('keeps a comment end in a usage note from closing the comment', () => {
		const copy = structuredClone(T);
		copy.color.tokens[0].usage = 'Before */ after';
		assert.ok(!buildPageCss(copy, M).includes('Before */ after'));
	});

	it('rejects broken tokens, as the web build does', () => {
		const copy = structuredClone(T);
		copy.color.tokens[0].value['px-light'] = '{missing}';
		assert.throws(() => buildPageCss(copy, M), /missing or cyclic/);
	});
});

describe('buildWebCss', () => {
	it('never ships the page-only font paths', () => {
		assert.ok(!buildWebCss(T, M).css.includes('../'));
	});
});
