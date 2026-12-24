// Tests for tools/flags.mjs. Run with: pnpm test (node --test tools/*.test.mjs)
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import {
	buildDartFlags,
	buildWebFlags,
	parseFlag,
	parseFlags,
} from './flags.mjs';

const svg = (body, viewBox = '0 0 513 342') =>
	`<svg xmlns="http://www.w3.org/2000/svg" viewBox="${viewBox}">${body}</svg>`;

describe('parseFlag', () => {
	it('keeps the shapes in paint order, each with its colour', () => {
		const { shapes } = parseFlag(
			'CL',
			svg(
				'<path fill="#D80027" d="M0 0h2v2z"/><path fill="#FFF" d="M1 1h1z"/>',
			),
		);
		assert.deepEqual(
			shapes.map((s) => s.fill),
			['#d80027', '#ffffff'],
		);
		assert.deepEqual(shapes[0].cmds[1], ['L', 2, 0]);
	});

	it('gives every path in a group the colour of the group', () => {
		const { shapes } = parseFlag(
			'GB',
			svg('<g fill="#012169"><path d="M0 0h1z"/><path d="M0 0h2z"/></g>'),
		);
		assert.deepEqual(
			shapes.map((s) => s.fill),
			['#012169', '#012169'],
		);
	});

	it('refuses artwork it would draw wrong', () => {
		const path = '<path fill="#fff" d="M0 0h1z"/>';
		for (const [why, name, source] of [
			['another grid', 'CL', svg(path, '0 0 20 20')],
			['another shape', 'CL', svg(`${path}<circle r="1"/>`)],
			[
				'a transform',
				'CL',
				svg('<path fill="#fff" transform="scale(2)" d="M0 0h1z"/>'),
			],
			['no colour', 'CL', svg('<path d="M0 0h1z"/>')],
			['a named colour', 'CL', svg('<path fill="red" d="M0 0h1z"/>')],
			['nothing to draw', 'CL', svg('')],
			['a bad country code', 'chile', svg(path)],
		])
			assert.throws(() => parseFlag(name, source), undefined, why);
	});
});

describe('the flags in assets/flags', () => {
	const flags = parseFlags('assets/flags');

	it('are Chile and the United Kingdom', () => {
		assert.deepEqual(
			flags.map((f) => f.code),
			['CL', 'GB'],
		);
	});

	it('keep every path of the source file', () => {
		for (const f of flags) {
			const source = readFileSync(`assets/flags/${f.code}.svg`, 'utf8');
			assert.equal(f.shapes.length, source.split('<path').length - 1);
		}
	});

	it('reach the web and Dart code with the same shapes and colours', () => {
		const web = buildWebFlags(flags);
		const dart = buildDartFlags(flags);
		for (const f of flags) {
			assert.ok(web.includes(`\t${f.code}: [`));
			assert.ok(dart.includes(`static const ${f.code.toLowerCase()} =`));
			for (const s of f.shapes) {
				assert.ok(web.includes(s.d));
				assert.ok(dart.includes(`0xFF${s.fill.slice(1).toUpperCase()}`));
			}
		}
	});
});
