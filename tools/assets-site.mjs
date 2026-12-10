// The assets.polinom.io site: one immutable folder per release tag (/vX.Y.Z/logos, /vX.Y.Z/fonts).
// A Cloudflare Pages direct upload replaces the whole site, so every release rebuilds ALL
// earlier folders from git (each tag's own files), never from the previous deploy, and
// assertImmutable() fails if a rebuilt folder differs from what is live.
import { createHash } from 'node:crypto';
import {
	cpSync,
	existsSync,
	mkdirSync,
	readdirSync,
	readFileSync,
	rmSync,
	writeFileSync,
} from 'node:fs';
import { join } from 'node:path';
import { copyLogos, logoFiles } from './logos.mjs';

const TAG = /^v(\d+)\.(\d+)\.(\d+)(?:-(.+))?$/;

/** Keeps the vX.Y.Z tags and sorts them by semver (a prerelease sorts before its release). */
export const sortVersions = (tags) =>
	tags
		.filter((t) => TAG.test(t))
		.sort((a, b) => {
			const [, ...x] = a.match(TAG);
			const [, ...y] = b.match(TAG);
			for (let i = 0; i < 3; i++) if (+x[i] !== +y[i]) return +x[i] - +y[i];
			if (x[3] === y[3]) return 0;
			if (x[3] === undefined) return 1;
			if (y[3] === undefined) return -1;
			return x[3] < y[3] ? -1 : 1;
		});

const sha256 = (path) =>
	createHash('sha256').update(readFileSync(path)).digest('hex');

const listFiles = (root, prefix = '') =>
	readdirSync(join(root, prefix), { withFileTypes: true })
		.flatMap((e) => {
			const rel = prefix ? `${prefix}/${e.name}` : e.name;
			return e.isDirectory() ? listFiles(root, rel) : [rel];
		})
		.sort();

// The web fonts are what @polinom-io/px-ds-react ships in dist/fonts: woff2 and licences.
const isWebFont = (f) => f.endsWith('.woff2') || f.endsWith('-LICENSE.txt');

/**
 * Builds `outDir` for the given tags. `extract(tag)` returns a folder holding that tag's
 * files (assets/logos, assets/fonts). A tag with neither is skipped.
 */
export const buildSite = ({ tags, extract, outDir, headersFile }) => {
	rmSync(outDir, { recursive: true, force: true });
	mkdirSync(outDir, { recursive: true });
	const versions = [];
	const skipped = [];
	for (const tag of sortVersions(tags)) {
		const src = extract(tag);
		const target = join(outDir, tag);
		const logos = join(src, 'assets', 'logos');
		const fonts = join(src, 'assets', 'fonts');
		if (existsSync(logos) && logoFiles(logos).length)
			copyLogos(logos, join(target, 'logos'));
		if (existsSync(fonts)) {
			for (const f of readdirSync(fonts).filter(isWebFont)) {
				mkdirSync(join(target, 'fonts'), { recursive: true });
				cpSync(join(fonts, f), join(target, 'fonts', f));
			}
		}
		if (!existsSync(target)) {
			skipped.push(tag);
			continue;
		}
		const files = Object.fromEntries(
			listFiles(target).map((f) => [f, sha256(join(target, f))]),
		);
		writeFileSync(
			join(target, 'manifest.json'),
			`${JSON.stringify({ version: tag, files }, null, 2)}\n`,
		);
		versions.push(tag);
	}
	cpSync(headersFile, join(outDir, '_headers'));
	return { versions, skipped };
};

/** Differences between a rebuilt manifest and the live one; empty when identical. */
export const compareManifests = (built, live) => {
	const names = [
		...new Set([...Object.keys(built.files), ...Object.keys(live.files)]),
	].sort();
	return names.flatMap((f) => {
		if (!(f in live.files)) return [`${f}: missing from the live site`];
		if (!(f in built.files)) return [`${f}: only on the live site`];
		return built.files[f] === live.files[f] ? [] : [`${f}: hash differs`];
	});
};

/**
 * For every version folder in `siteDir`, compares its manifest with the live one at
 * `baseUrl`. 404 means not published yet; any other failure stops the release, so an outage
 * is never read as "new".
 */
export const assertImmutable = async ({
	siteDir,
	baseUrl,
	fetchFn = fetch,
}) => {
	const result = { new: [], published: [] };
	const versions = sortVersions(readdirSync(siteDir));
	for (const v of versions) {
		const built = JSON.parse(
			readFileSync(join(siteDir, v, 'manifest.json'), 'utf8'),
		);
		const res = await fetchFn(`${baseUrl}/${v}/manifest.json`);
		if (res.status === 404) {
			result.new.push(v);
			continue;
		}
		if (!res.ok)
			throw new Error(
				`${baseUrl}/${v}/manifest.json answered status ${res.status}`,
			);
		const diff = compareManifests(built, await res.json());
		if (diff.length)
			throw new Error(`${v} is published and differs: ${diff.join('; ')}`);
		result.published.push(v);
	}
	return result;
};
