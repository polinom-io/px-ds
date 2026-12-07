// Tests for tools/build-design-md.mjs. Run with: pnpm test (node --test tools/*.test.mjs)
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import { buildDesignMd, DESIGN_MD_SECTIONS } from './build-design-md.mjs';

const T = JSON.parse(readFileSync('tokens/tokens.json', 'utf8'));
const M = JSON.parse(readFileSync('tokens/motion.tokens.json', 'utf8'));
const THEME = 'px-light';
const out = () => buildDesignMd(T, M, THEME);
const frontMatter = (md) => md.split('\n---\n')[0];

describe('buildDesignMd', () => {
	it('is deterministic', () => {
		assert.equal(out(), out());
	});

	it('starts with YAML front matter that names the theme', () => {
		const md = out();
		assert.ok(md.startsWith('---\nname: "Polinom.io · Light"\n'));
		assert.ok(md.includes('\n---\n\n## Overview'));
	});

	it('rejects an unknown theme', () => {
		assert.throws(() => buildDesignMd(T, M, 'nope-light'), /unknown theme/);
	});

	it('emits every semantic colour token, resolved to a literal value', () => {
		const fm = frontMatter(out());
		const semantic = T.color.tokens.filter((t) => t.name.startsWith('color-'));
		assert.ok(semantic.length > 30);
		for (const t of semantic) {
			const key = t.name.replace(/^color-/, '');
			assert.match(fm, new RegExp(`\\n  ${key}: "`), `missing colour ${key}`);
		}
		assert.ok(!fm.includes('{neutral'), 'an alias was left unresolved');
		assert.ok(!fm.includes('{brand'), 'an alias was left unresolved');
	});

	it('does not emit primitive colours', () => {
		assert.ok(!/\n {2}neutral-50:/.test(frontMatter(out())));
	});

	it('uses the interactive primary action colour as `primary`', () => {
		const fm = frontMatter(out());
		const primary = /\n {2}primary: "([^"]+)"/.exec(fm)?.[1];
		const action = /\n {2}action-primary-bg: "([^"]+)"/.exec(fm)?.[1];
		assert.ok(primary);
		assert.equal(primary, action);
	});

	it('maps a type style to typography fields', () => {
		const fm = frontMatter(out());
		const block = /\n {2}display-lg:\n((?: {4}.+\n)+)/.exec(`${fm}\n`)?.[1];
		assert.ok(block, 'display-lg missing');
		assert.match(block, /fontFamily: "Atkinson Hyperlegible Next"/);
		assert.match(block, /fontSize: "4rem"/);
		assert.match(block, /fontWeight: 700/);
		assert.match(block, /lineHeight: "4\.25rem"/);
		assert.match(block, /letterSpacing: "-0\.02em"/);
	});

	it('writes every dimension with a unit (a bare 0 is not a valid dimension)', () => {
		const bare = frontMatter(out())
			.split('\n')
			.filter((l) =>
				/(letterSpacing|fontSize|lineHeight): "-?[\d.]+"$/.test(l),
			);
		assert.deepEqual(bare, []);
	});

	it('emits spacing, rounded and motion without their prefixes', () => {
		const fm = frontMatter(out());
		assert.match(fm, /\nrounded:\n(?: {2}.+\n)*? {2}md: "8px"/);
		assert.match(fm, /\nspacing:\n(?: {2}.+\n)*? {2}2: "8px"/);
		assert.match(
			fm,
			/\nmotion:\n(?: {2}.+\n)*? {2}duration-fast:\n {4}duration: "120ms"/,
		);
	});

	it('writes the sections in the canonical order, once each', () => {
		const heads = [...out().matchAll(/^## (.+)$/gm)].map((m) => m[1]);
		assert.deepEqual(heads, DESIGN_MD_SECTIONS);
	});

	it('quotes every string value', () => {
		const fm = frontMatter(out());
		const bare = fm
			.split('\n')
			.filter((l) => /^ +[\w-]+: [^"\s{]/.test(l) && !/: \d+$/.test(l));
		assert.deepEqual(bare, []);
	});

	it('differs per theme', () => {
		assert.notEqual(out(), buildDesignMd(T, M, 'px-dark'));
		assert.ok(buildDesignMd(T, M, 'treatmint-light').includes('TreatMint'));
	});
});
