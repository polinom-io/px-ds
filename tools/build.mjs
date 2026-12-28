#!/usr/bin/env node
// One command for the whole token build (spec §2.2, §6.1). Node 22+, no dependencies.
//
//   node tools/build.mjs            write the generated files, run every check
//   node tools/build.mjs --check    write nothing; fail if a generated file differs from what is committed
//
// Paths follow the repo layout (polinom-io/px-ds). Override any of them with --tokens, --motion,
// --pairs, --css, --dart, --design-md, --fonts, --flutter-fonts, --logos, --flutter-logos, --icons, --dart-icons, --flags, --web-flags, --dart-flags, --notices, --body, --body-spec, --dart-body or --dart-body-data,
// e.g. --tokens path/to/tokens.json.
import {
	existsSync,
	mkdirSync,
	readdirSync,
	readFileSync,
	writeFileSync,
} from 'node:fs';
import { dirname, join } from 'node:path';
import {
	buildDartBody,
	buildDartBodyData,
	parseBody,
} from './body-outline.mjs';
import { buildDart } from './build-dart.mjs';
import { buildDesignMd } from './build-design-md.mjs';
import { buildWebCss } from './build-web-css.mjs';
import { contrastCheck } from './contrast-check.mjs';
import { band, cvdCheck, statusGate } from './cvd-check.mjs';
import { buildDartFlags, buildWebFlags, parseFlags } from './flags.mjs';
import {
	assertMatchesRecorded,
	CAPSIZE_METRICS,
	readTtfMetrics,
} from './font-fallback.mjs';
import { buildDartIcons, parseIcons } from './icons.mjs';
import { copyLogos } from './logos.mjs';
import { buildIndex, checkSpecs, readRepo } from './specs.mjs';
import { verifyDart } from './verify-dart.mjs';
import { verifyWebCss } from './verify-web-css.mjs';

const args = process.argv.slice(2);
const opt = (name, fallback) => {
	const i = args.indexOf(`--${name}`);
	return i >= 0 ? args[i + 1] : fallback;
};
const check = args.includes('--check');
const paths = {
	tokens: opt('tokens', 'tokens/tokens.json'),
	motion: opt('motion', 'tokens/motion.tokens.json'),
	pairs: opt('pairs', 'tokens/contrast-pairs.json'),
	css: opt('css', 'packages/web/src/tokens/tokens.css'),
	dart: opt('dart', 'packages/flutter/lib/src/tokens/tokens.g.dart'),
	fonts: opt('fonts', 'assets/fonts'),
	flutterFonts: opt('flutter-fonts', 'packages/flutter/assets/fonts'),
	logos: opt('logos', 'assets/logos'),
	flutterLogos: opt('flutter-logos', 'packages/flutter/assets/logos'),
	icons: opt('icons', 'assets/icons'),
	dartIcons: opt('dart-icons', 'packages/flutter/lib/src/icons/icons.g.dart'),
	flags: opt('flags', 'assets/flags'),
	webFlags: opt(
		'web-flags',
		'packages/web/src/components/Flag/flags.generated.ts',
	),
	dartFlags: opt('dart-flags', 'packages/flutter/lib/src/flags/flags.g.dart'),
	notices: opt('notices', 'THIRD_PARTY_NOTICES.md'),
	designMd: opt('design-md', 'DESIGN.md'),
	body: opt('body', 'assets/body'),
	bodySpec: opt('body-spec', 'docs/specs/body-outline.md'),
	dartBodyData: opt(
		'dart-body-data',
		'packages/flutter/lib/src/body/body_data.g.dart',
	),
	dartBody: opt(
		'dart-body',
		'packages/flutter/lib/src/body/body_regions.g.dart',
	),
};

const failures = [];
const step = (label, fn) => {
	try {
		const msg = fn();
		console.log(`ok   ${label}${msg ? `: ${msg}` : ''}`);
	} catch (e) {
		failures.push(label);
		console.log(`FAIL ${label}\n${e.message}`);
	}
};
const emit = (path, content) => {
	if (check) {
		const current = existsSync(path) ? readFileSync(path, 'utf8') : null;
		if (current !== content)
			throw new Error(
				`${path} is out of date: run node tools/build.mjs and commit the result`,
			);
		return 'up to date';
	}
	mkdirSync(dirname(path), { recursive: true });
	writeFileSync(path, content);
	return `wrote ${path}`;
};
// Same as emit, for binary files (fonts): compares bytes.
const emitCopy = (from, to) => {
	const bytes = readFileSync(from);
	if (check) {
		if (!existsSync(to) || !readFileSync(to).equals(bytes))
			throw new Error(
				`${to} is out of date: run node tools/build.mjs and commit the result`,
			);
		return;
	}
	mkdirSync(dirname(to), { recursive: true });
	writeFileSync(to, bytes);
};

const T = JSON.parse(readFileSync(paths.tokens, 'utf8'));
const M = JSON.parse(readFileSync(paths.motion, 'utf8'));
let css, dart;

step('web CSS export', () => {
	const r = buildWebCss(T, M);
	css = r.css;
	return `${r.summary}; ${emit(paths.css, css)}`;
});
step('Dart export', () => {
	const r = buildDart(T, M);
	dart = r.dart;
	return `${r.summary}; ${emit(paths.dart, dart)}`;
});
const needs = (out, what) => {
	if (out === undefined) throw new Error(`skipped: the ${what} export failed`);
};
step('web CSS verification', () => {
	needs(css, 'web CSS');
	const r = verifyWebCss(T, css);
	if (!r.ok)
		throw new Error(r.lines.filter((l) => l.includes('MISMATCH')).join('\n'));
	return r.summary;
});
step('Dart verification', () => {
	needs(dart, 'Dart');
	const r = verifyDart(T, dart);
	if (!r.ok) throw new Error(r.problems.slice(0, 20).join('\n'));
	return r.summary;
});
step('contrast check (WCAG 2.2, §6)', () => {
	const r = contrastCheck(T, JSON.parse(readFileSync(paths.pairs, 'utf8')));
	if (!r.ok) throw new Error(`${r.lines.join('\n')}\n${r.summary}`);
	return r.summary;
});
step(
	'CVD check (status pairs ≥ 8.2 blocking, tones informational, §6.1)',
	() => {
		const { rows } = cvdCheck(T);
		const gate = statusGate(rows);
		if (!gate.ok) throw new Error(`${gate.lines.join('\n')}\n${gate.summary}`);
		const low = rows.filter(
			(r) => band(Math.min(r.protan, r.deutan)) === 'CONFUSABLE',
		);
		return `${gate.summary}; ${rows.length} pairs, ${low.length} under 10 (tones allowed: labels carry meaning)${low.length ? `\n     ${low.map((r) => `${r.brand} ${r.mode} ${r.group} ${r.pair}`).join('\n     ')}` : ''}`;
	},
);
step('font fallback metrics (capsize)', () => {
	// The fallback overrides use recorded capsize metrics; fail if our font files no longer match them.
	const fallbacks = T.type.fallbacks ?? [];
	for (const f of fallbacks)
		for (const file of f.checkFiles)
			assertMatchesRecorded(
				readTtfMetrics(readFileSync(join(paths.fonts, file))),
				CAPSIZE_METRICS[f.metrics],
				file,
			);
	return `${fallbacks.length} fallback ${fallbacks.length === 1 ? 'family' : 'families'}; font files match the recorded metrics`;
});
step('Flutter fonts (ttf + licences)', () => {
	// Flutter cannot load woff2, so packages/flutter bundles the ttf files from assets/fonts.
	const files = readdirSync(paths.fonts)
		.filter((f) => f.endsWith('.ttf') || f.endsWith('-LICENSE.txt'))
		.sort();
	if (!files.some((f) => f.endsWith('.ttf')))
		throw new Error(`no .ttf files in ${paths.fonts}`);
	for (const f of files)
		emitCopy(join(paths.fonts, f), join(paths.flutterFonts, f));
	const stale = existsSync(paths.flutterFonts)
		? readdirSync(paths.flutterFonts).filter((f) => !files.includes(f))
		: [];
	if (stale.length)
		throw new Error(
			`${paths.flutterFonts} has files not in ${paths.fonts}: ${stale.join(', ')}`,
		);
	return `${files.length} files ${check ? 'up to date' : `copied to ${paths.flutterFonts}`}`;
});
step('Flutter logos (svg, png, trademark notice)', () => {
	// Copied unchanged: the files are trademarks and carry a C2PA manifest.
	const count = copyLogos(paths.logos, paths.flutterLogos, { check });
	return `${count} files ${check ? 'up to date' : `copied to ${paths.flutterLogos}`}`;
});
step('icons → Dart (Phosphor 2.1.1)', () => {
	const icons = parseIcons(paths.icons);
	return `${icons.length} icons; ${emit(paths.dartIcons, buildDartIcons(icons))}`;
});
step('flags → web and Dart (CNT-09)', () => {
	const flags = parseFlags(paths.flags);
	return `${flags.length} flags; ${emit(paths.webFlags, buildWebFlags(flags))}; ${emit(paths.dartFlags, buildDartFlags(flags))}`;
});
step('third-party notices in both packages', () => {
	for (const pkg of ['packages/web', 'packages/flutter'])
		emitCopy(paths.notices, join(pkg, 'THIRD_PARTY_NOTICES.md'));
	return check ? 'up to date' : 'copied to both packages';
});
step('body outline → Dart (INP-19)', () => {
	const regions = parseBody(paths.body, paths.bodySpec);
	return `${regions.length} regions checked against the artwork and the spec; ${emit(paths.dartBody, buildDartBody(regions))}; ${emit(paths.dartBodyData, buildDartBodyData(regions))}`;
});
step('DESIGN.md (px-light, issue #143)', () =>
	emit(paths.designMd, buildDesignMd(T, M, 'px-light')),
);
step('component specs (docs/specs)', () => {
	const repo = readRepo('.');
	const errors = checkSpecs(repo);
	if (errors.length) throw new Error(errors.join('\n     '));
	return `${Object.keys(repo.specs).length} specs in order; index ${emit('docs/specs/README.md', buildIndex(repo.specs))}`;
});
// Still to add (spec §12): web icons from the same SVGs, Swift and Kotlin exports.

if (failures.length) {
	console.log(`\n${failures.length} step(s) failed: ${failures.join(', ')}`);
	process.exit(1);
}
