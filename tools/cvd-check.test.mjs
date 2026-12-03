// Tests for the status CVD gate in tools/cvd-check.mjs. Run with: pnpm test (node --test tools/*.test.mjs)
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import { cvdCheck, STATUS_FLOOR, statusGate } from './cvd-check.mjs';

const row = (group, pair, protan, deutan, extra = {}) => ({
	brand: 'Brand',
	mode: 'light',
	group,
	pair,
	a: '#000000',
	b: '#ffffff',
	normal: 50,
	protan,
	deutan,
	tritan: 50,
	...extra,
});

describe('statusGate', () => {
	it('uses a floor of 8.2', () => {
		assert.equal(STATUS_FLOOR, 8.2);
	});

	it('passes when every status pair is at or above the floor', () => {
		const r = statusGate([
			row('status', 'success/warning', 8.2, 12),
			row('status', 'danger/info', 30, 9),
		]);
		assert.equal(r.ok, true);
		assert.deepEqual(r.failures, []);
	});

	it('ignores tone pairs, however close', () => {
		const r = statusGate([
			row('status', 'success/warning', 15, 15),
			row('tone', 'primary/secondary', 1, 1),
		]);
		assert.equal(r.ok, true);
	});

	it('fails on the lower of protan and deutan, compared unrounded', () => {
		const r = statusGate([row('status', 'warning/danger', 20, 8.19)]);
		assert.equal(r.ok, false);
		assert.equal(r.failures.length, 1);
		assert.match(r.lines[0], /Brand light status warning\/danger/);
		assert.match(r.lines[0], /8\.19/);
	});

	it('ignores tritan and normal vision', () => {
		const r = statusGate([
			row('status', 'success/info', 9, 9, { normal: 1, tritan: 1 }),
		]);
		assert.equal(r.ok, true);
	});

	it('reports the tightest status pair in the summary', () => {
		const r = statusGate([
			row('status', 'success/warning', 12, 11),
			row('status', 'danger/info', 10, 9.5),
		]);
		assert.match(r.summary, /danger\/info 9\.5/);
	});
});

describe('the committed tokens', () => {
	it('pass the status gate in every theme', () => {
		const T = JSON.parse(
			readFileSync(new URL('../tokens/tokens.json', import.meta.url), 'utf8'),
		);
		const r = statusGate(cvdCheck(T).rows);
		assert.equal(r.ok, true, r.lines.join('\n'));
	});
});
