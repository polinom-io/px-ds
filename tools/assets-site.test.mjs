// Tests for tools/assets-site.mjs. Run with: pnpm test (node --test tools/*.test.mjs)
import assert from 'node:assert/strict';
import {
	existsSync,
	mkdirSync,
	mkdtempSync,
	readFileSync,
	rmSync,
	writeFileSync,
} from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { after, describe, it } from 'node:test';
import {
	assertImmutable,
	buildSite,
	compareManifests,
	sortVersions,
} from './assets-site.mjs';

const scratch = mkdtempSync(join(tmpdir(), 'px-site-'));
after(() => rmSync(scratch, { recursive: true, force: true }));
let n = 0;
const dir = () => join(scratch, `d-${n++}`);
const put = (root, path, text) => {
	mkdirSync(dirname(join(root, path)), { recursive: true });
	writeFileSync(join(root, path), text);
};

// A fake checkout of a tag: the files that exist at that tag.
const checkout = (files) => {
	const root = dir();
	for (const [p, t] of Object.entries(files)) put(root, p, t);
	return root;
};
const FONTS = {
	'assets/fonts/a.woff2': 'woff2',
	'assets/fonts/a.ttf': 'ttf',
	'assets/fonts/A-LICENSE.txt': 'licence',
};
const LOGOS = {
	'assets/logos/README.md': 'readme',
	'assets/logos/NOTICE.txt': 'notice',
	'assets/logos/polinom/x.svg': '<svg><metadata>c2pa</metadata></svg>',
};
const tree = {
	'v1.0.0': checkout(FONTS),
	'v1.2.0': checkout({ ...FONTS, ...LOGOS }),
	'v1.10.0': checkout({
		...FONTS,
		...LOGOS,
		'assets/logos/polinom/y.svg': '<svg/>',
	}),
};
const headersFile = join(scratch, '_headers');
writeFileSync(headersFile, '/v*\n  Cache-Control: immutable\n');
const extract = (tag) => tree[tag];

describe('sortVersions', () => {
	it('sorts v-tags by semver, not as text, and drops other tags', () => {
		assert.deepEqual(
			sortVersions(['v1.10.0', 'v1.2.0', 'latest', 'v1.2.0-rc.1', 'v0.9.1']),
			['v0.9.1', 'v1.2.0-rc.1', 'v1.2.0', 'v1.10.0'],
		);
	});
});

describe('buildSite', () => {
	const out = dir();
	const result = buildSite({
		tags: ['v1.10.0', 'v1.0.0', 'v1.2.0'],
		extract,
		outDir: out,
		headersFile,
	});

	it('writes one folder per tag with the logos and the web fonts as they were at that tag', () => {
		assert.ok(existsSync(join(out, 'v1.0.0/fonts/a.woff2')));
		assert.ok(existsSync(join(out, 'v1.0.0/fonts/A-LICENSE.txt')));
		assert.ok(
			!existsSync(join(out, 'v1.0.0/fonts/a.ttf')),
			'ttf is for Flutter',
		);
		assert.ok(!existsSync(join(out, 'v1.0.0/logos')), 'the tag had no logos');
		assert.equal(
			readFileSync(join(out, 'v1.2.0/logos/polinom/x.svg'), 'utf8'),
			LOGOS['assets/logos/polinom/x.svg'],
		);
		assert.ok(existsSync(join(out, 'v1.2.0/logos/NOTICE.txt')));
		assert.ok(!existsSync(join(out, 'v1.2.0/logos/README.md')));
		assert.ok(
			!existsSync(join(out, 'v1.2.0/logos/polinom/y.svg')),
			'y.svg arrived in v1.10.0',
		);
		assert.ok(existsSync(join(out, 'v1.10.0/logos/polinom/y.svg')));
	});

	it('copies the _headers file to the root of the site', () => {
		assert.equal(
			readFileSync(join(out, '_headers'), 'utf8'),
			readFileSync(headersFile, 'utf8'),
		);
	});

	it('writes a manifest of sha256 hashes per version', () => {
		const m = JSON.parse(
			readFileSync(join(out, 'v1.2.0/manifest.json'), 'utf8'),
		);
		assert.equal(m.version, 'v1.2.0');
		assert.deepEqual(Object.keys(m.files), [...Object.keys(m.files)].sort());
		assert.match(m.files['logos/polinom/x.svg'], /^[0-9a-f]{64}$/);
		assert.ok(!('manifest.json' in m.files));
		assert.deepEqual(result.versions, ['v1.0.0', 'v1.2.0', 'v1.10.0']);
	});

	it('is deterministic: a second build gives identical manifests', () => {
		const again = dir();
		buildSite({ tags: ['v1.2.0'], extract, outDir: again, headersFile });
		assert.equal(
			readFileSync(join(again, 'v1.2.0/manifest.json'), 'utf8'),
			readFileSync(join(out, 'v1.2.0/manifest.json'), 'utf8'),
		);
	});

	it('skips a tag with no shipped files and says so', () => {
		const o = dir();
		const r = buildSite({
			tags: ['v0.0.1'],
			extract: () => checkout({ 'README.md': 'x' }),
			outDir: o,
			headersFile,
		});
		assert.deepEqual(r.versions, []);
		assert.deepEqual(r.skipped, ['v0.0.1']);
		assert.ok(!existsSync(join(o, 'v0.0.1')));
	});
});

describe('compareManifests', () => {
	const a = { version: 'v1', files: { f: '1', g: '2' } };
	it('is empty when the manifests match', () => {
		assert.deepEqual(compareManifests(a, structuredClone(a)), []);
	});
	it('reports changed, missing and extra files', () => {
		const live = { version: 'v1', files: { f: 'X', h: '3' } };
		assert.deepEqual(compareManifests(a, live), [
			'f: hash differs',
			'g: missing from the live site',
			'h: only on the live site',
		]);
	});
});

describe('assertImmutable', () => {
	const built = (files) => {
		const root = dir();
		put(
			root,
			'v1.0.0/manifest.json',
			JSON.stringify({ version: 'v1.0.0', files }),
		);
		return root;
	};
	const live = (status, body) => async () => ({
		status,
		ok: status === 200,
		json: async () => body,
	});

	it('passes for a version that is not live yet (404)', async () => {
		const r = await assertImmutable({
			siteDir: built({ f: '1' }),
			baseUrl: 'https://x.test',
			fetchFn: live(404),
		});
		assert.deepEqual(r.published, []);
		assert.deepEqual(r.new, ['v1.0.0']);
	});
	it('passes when the live manifest is identical', async () => {
		const r = await assertImmutable({
			siteDir: built({ f: '1' }),
			baseUrl: 'https://x.test',
			fetchFn: live(200, { version: 'v1.0.0', files: { f: '1' } }),
		});
		assert.deepEqual(r.published, ['v1.0.0']);
	});
	it('fails when a published version would change', async () => {
		await assert.rejects(
			assertImmutable({
				siteDir: built({ f: '1' }),
				baseUrl: 'https://x.test',
				fetchFn: live(200, { version: 'v1.0.0', files: { f: '2' } }),
			}),
			/v1\.0\.0 is published and differs: f: hash differs/,
		);
	});
	it('fails on any other status, so an outage is not read as "new"', async () => {
		await assert.rejects(
			assertImmutable({
				siteDir: built({ f: '1' }),
				baseUrl: 'https://x.test',
				fetchFn: live(500),
			}),
			/status 500/,
		);
	});
});
