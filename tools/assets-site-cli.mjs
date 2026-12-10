#!/usr/bin/env node
// Builds and checks the assets.polinom.io site (see tools/assets-site.mjs). Needs the full
// git history with tags (actions/checkout with fetch-depth: 0).
//
//   node tools/assets-site-cli.mjs build <outDir>             rebuild every vX.Y.Z folder from git
//   node tools/assets-site-cli.mjs check <outDir> <baseUrl>   fail if a published version would change
import { execFileSync } from 'node:child_process';
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { assertImmutable, buildSite } from './assets-site.mjs';

const [command, outDir, baseUrl] = process.argv.slice(2);
const git = (args, opts = {}) =>
	execFileSync('git', args, { encoding: 'utf8', maxBuffer: 1 << 28, ...opts });

if (command === 'build' && outDir) {
	const scratch = mkdtempSync(join(tmpdir(), 'px-assets-'));
	try {
		const tags = git(['tag', '--list', 'v*']).split('\n').filter(Boolean);
		// `git archive` of one tag into its own folder; a tag without assets/ gives an empty folder.
		const extract = (tag) => {
			const dir = join(scratch, tag);
			execFileSync('mkdir', ['-p', dir]);
			try {
				const tar = git(['archive', '--format=tar', tag, '--', 'assets'], {
					encoding: 'buffer',
				});
				execFileSync('tar', ['-x', '-C', dir], { input: tar });
			} catch {
				// no assets/ at this tag
			}
			return dir;
		};
		const { versions, skipped } = buildSite({
			tags,
			extract,
			outDir,
			headersFile: 'assets-site/_headers',
		});
		console.log(
			`built ${versions.length} versions into ${outDir}: ${versions.join(', ')}`,
		);
		if (skipped.length)
			console.log(`skipped (no logos or fonts): ${skipped.join(', ')}`);
	} finally {
		rmSync(scratch, { recursive: true, force: true });
	}
} else if (command === 'check' && outDir && baseUrl) {
	const r = await assertImmutable({
		siteDir: outDir,
		baseUrl: baseUrl.replace(/\/$/, ''),
	});
	console.log(
		`unchanged: ${r.published.join(', ') || 'none'}; new: ${r.new.join(', ') || 'none'}`,
	);
} else {
	console.error(
		'usage: assets-site-cli.mjs build <outDir> | check <outDir> <baseUrl>',
	);
	process.exit(2);
}
