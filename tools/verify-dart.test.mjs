// Tests for tools/verify-dart.mjs. Run with: pnpm test (node --test tools/*.test.mjs)
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { it } from 'node:test';
import { verifyDart } from './verify-dart.mjs';

const tokens = JSON.parse(readFileSync('tokens/tokens.json', 'utf8'));
const dart = readFileSync(
	'packages/flutter/lib/src/tokens/tokens.g.dart',
	'utf8',
);
const measure = 'static const double layoutMeasureText = 560.0;';

it('reads a shared length in rem as 16 logical pixels each', () => {
	assert.ok(dart.includes(measure));
	assert.deepEqual(verifyDart(tokens, dart).problems, []);
});

it('fails when a length in rem was not converted', () => {
	const wrong = dart.replace(measure, measure.replace('560.0', '35.0'));
	assert.deepEqual(verifyDart(tokens, wrong).problems, [
		'breakpoint layout-measure-text',
	]);
});
