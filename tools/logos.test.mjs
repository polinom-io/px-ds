// Tests for tools/logos.mjs. Run with: pnpm test (node --test tools/*.test.mjs)
import assert from 'node:assert/strict';
import {
	mkdirSync,
	mkdtempSync,
	readFileSync,
	rmSync,
	writeFileSync,
} from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, describe, it } from 'node:test';
import { copyLogos, logoFiles } from './logos.mjs';

const SOURCE = 'assets/logos';
const scratch = mkdtempSync(join(tmpdir(), 'px-logos-'));
after(() => rmSync(scratch, { recursive: true, force: true }));
let n = 0;
const fresh = () => join(scratch, `out-${n++}`);

describe('logoFiles', () => {
	const files = logoFiles(SOURCE);

	it('lists the SVG and PNG files and the trademark notice, sorted, with / separators', () => {
		assert.ok(files.includes('px/px-logo-horizontal-light.svg'));
		assert.ok(files.includes('px/png/px-profile-512.png'));
		assert.ok(files.includes('NOTICE.txt'));
		assert.deepEqual(files, [...files].sort());
	});

	it('names every logo with the short form px, never polinom (spec brand-name rule)', () => {
		const logos = files.filter((f) => f !== 'NOTICE.txt');
		assert.ok(logos.length > 0);
		for (const f of logos) {
			assert.match(f, /^px\/(png\/)?px-[a-z0-9-]+\.(svg|png)$/, f);
		}
	});

	it('leaves out hidden files such as .DS_Store', () => {
		assert.ok(files.every((f) => !f.split('/').some((p) => p.startsWith('.'))));
	});

	it('leaves out the README, which is for the repository and not for a package', () => {
		assert.ok(!files.includes('README.md'));
	});
});

describe('logos keep their C2PA metadata', () => {
	for (const f of logoFiles(SOURCE).filter((f) => f.endsWith('.svg'))) {
		it(`${f} has a <metadata> block with a C2PA manifest`, () => {
			const svg = readFileSync(join(SOURCE, f), 'utf8');
			assert.match(svg, /<metadata/);
			assert.match(svg, /c2pa/i);
		});
	}
});

describe('copyLogos', () => {
	it('copies every file byte for byte, so nothing is minified or stripped', () => {
		const to = fresh();
		copyLogos(SOURCE, to);
		for (const f of logoFiles(SOURCE))
			assert.ok(
				readFileSync(join(SOURCE, f)).equals(readFileSync(join(to, f))),
				f,
			);
		assert.deepEqual(logoFiles(to), logoFiles(SOURCE));
	});

	it('in check mode passes when the copy is current', () => {
		const to = fresh();
		copyLogos(SOURCE, to);
		assert.doesNotThrow(() => copyLogos(SOURCE, to, { check: true }));
	});

	it('in check mode fails when a file changed, is missing or is extra', () => {
		const to = fresh();
		copyLogos(SOURCE, to);
		writeFileSync(join(to, 'NOTICE.txt'), 'edited');
		assert.throws(
			() => copyLogos(SOURCE, to, { check: true }),
			/NOTICE\.txt is out of date/,
		);
		const missing = fresh();
		mkdirSync(missing);
		assert.throws(
			() => copyLogos(SOURCE, missing, { check: true }),
			/is out of date/,
		);
		const extra = fresh();
		copyLogos(SOURCE, extra);
		writeFileSync(join(extra, 'stray.svg'), '<svg/>');
		assert.throws(
			() => copyLogos(SOURCE, extra, { check: true }),
			/not in assets\/logos: stray\.svg/,
		);
	});
});

describe('the packages ship the logos', () => {
	const web = JSON.parse(readFileSync('packages/web/package.json', 'utf8'));

	it('the web package exports ./logos/* from dist and publishes dist', () => {
		assert.equal(web.exports['./logos/*'], './dist/logos/*');
		assert.ok(web.files.includes('dist'));
	});

	it('./logos/* is listed before the catch-all ./*, which would shadow it', () => {
		const keys = Object.keys(web.exports);
		assert.ok(keys.indexOf('./logos/*') < keys.indexOf('./*'));
	});

	it('the Flutter package declares the logo folders as assets', () => {
		const pubspec = readFileSync('packages/flutter/pubspec.yaml', 'utf8');
		for (const dir of [
			'assets/logos/',
			'assets/logos/px/',
			'assets/logos/px/png/',
		])
			assert.ok(pubspec.includes(`- ${dir}\n`), dir);
	});
});
