// Tests for scripts/lint.sh. Run with: pnpm test (node --test tools/*.test.mjs)
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { describe, it } from 'node:test';
import { fileURLToPath } from 'node:url';

const script = fileURLToPath(new URL('../scripts/lint.sh', import.meta.url));

/** The targets the script picks for these changed files. */
const targets = (...files) =>
	execFileSync('sh', [script, '--targets'], {
		input: files.map((file) => `${file}\n`).join(''),
		encoding: 'utf8',
	})
		.split('\n')
		.filter(Boolean);

describe('lint.sh target selection', () => {
	it('runs nothing when nothing changed', () => {
		assert.deepEqual(targets(), []);
	});
	it('checks the generated files after any change', () => {
		assert.deepEqual(targets('README.md'), ['tokens']);
	});
	it('lints with Biome what Biome reads', () => {
		for (const file of [
			'packages/web/src/a.tsx',
			'tools/build.mjs',
			'biome.json',
			'packages/web/src/a.css',
		]) {
			assert.deepEqual(targets(file), ['tokens', 'web'], file);
		}
	});
	it('analyzes Flutter after a change in its package, without Biome', () => {
		assert.deepEqual(targets('packages/flutter/lib/a.dart'), [
			'tokens',
			'flutter',
		]);
		assert.deepEqual(targets('packages/flutter/example/l10n.json'), [
			'tokens',
			'flutter',
		]);
	});
});
