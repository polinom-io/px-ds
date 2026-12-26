#!/usr/bin/env node
// Component specs (docs/specs/*.md): reads the frontmatter, checks it against the catalog and the
// packages, and writes the released version after a release (docs/versioning.md, rule 3). No
// dependencies. The check also runs in tools/build.mjs.
//
//   node tools/specs.mjs            check
//   node tools/specs.mjs --release  after a release: replace every "unreleased" with it, and update the index
import { readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

const REQUIRED = [
	'id',
	'name',
	'status',
	'flutter',
	'web',
	'added-in-flutter',
	'added-in-web',
	'updated-in',
];
const OPTIONAL = ['variant'];
const STATUSES = ['draft', 'current', 'archived'];
const ID = /[A-Z]{3}-\d{2}/g;

const asList = (v) => (v === null || v === undefined ? [] : [v].flat());

/** Whether some platform has the component, so a release can contain it. */
const isBuilt = (f) => asList(f.flutter).length + asList(f.web).length > 0;

/** Where the frontmatter ends, or null when the text has none. */
function blockEnd(text) {
	if (!text.startsWith('---\n')) return null;
	const end = text.indexOf('\n---\n', 3);
	if (end < 0) throw new Error('the frontmatter is not closed');
	return end;
}

/**
 * The frontmatter as an object, or null. Flat on purpose: `key: value`, `key: [a, b]` or
 * `key: null`, one per line. Anything else is an error, so nothing is read halfway.
 */
export function parseFrontmatter(text) {
	const end = blockEnd(text);
	if (end === null) return null;
	const out = {};
	for (const [i, line] of text.slice(4, end).split('\n').entries()) {
		const m = /^([a-z][a-z-]*): (\S.*)$/.exec(line);
		if (!m) throw new Error(`cannot read frontmatter line ${i + 2}: "${line}"`);
		const [, key, raw] = m;
		if (key in out) throw new Error(`frontmatter key "${key}" appears twice`);
		const value = raw.trim();
		const list = /^\[(.*)\]$/.exec(value);
		if (value === 'null') out[key] = null;
		else if (list) out[key] = list[1].split(',').map((s) => s.trim());
		else out[key] = value;
	}
	return out;
}

/** The components of §5.11 that are built on at least one platform, with their catalog ids. */
export function builtComponents(specMd) {
	const start = specMd.indexOf('### 5.11 ');
	if (start < 0) throw new Error('docs/spec.md has no section 5.11');
	const next = specMd.indexOf('\n### ', start + 1);
	return specMd
		.slice(start, next < 0 ? undefined : next)
		.split('\n')
		.filter((l) => l.startsWith('| '))
		.map((l) => l.split('|').map((c) => c.trim()))
		.filter(([, , , web, flutter]) =>
			[web, flutter].some((c) => c?.startsWith('In build')),
		)
		.map(([, name, rows]) => ({
			name,
			// "none: …" rows name ids only to say they are something else.
			ids: rows.startsWith('none:') ? [] : (rows.match(ID) ?? []),
		}));
}

const parts = (v) => v.split('.').map(Number);
const isAfter = (a, b) => {
	const [x, y] = [parts(a), parts(b)];
	const i = x.findIndex((n, k) => n !== y[k]);
	return i >= 0 && x[i] > y[i];
};

/** "1.2.3" from "v1.2.3", or undefined for anything else. */
const releaseNumber = (value) => /^v(\d+\.\d+\.\d+)$/.exec(value ?? '')?.[1];

/** Every problem found, as text; empty when the specs are in order. */
export function checkSpecs(repo) {
	const errors = [];
	const covered = new Set();
	/** Ids with a spec for the whole component, not only for a variant of it. */
	const whole = new Set();
	for (const [file, text] of Object.entries(repo.specs)) {
		const fail = (m) => errors.push(`${file}: ${m}`);
		let f;
		try {
			f = parseFrontmatter(text);
		} catch (e) {
			fail(e.message);
			continue;
		}
		if (!f) {
			fail('no frontmatter');
			continue;
		}
		for (const k of REQUIRED) if (!(k in f)) fail(`${k} is missing`);
		for (const k of Object.keys(f))
			if (![...REQUIRED, ...OPTIONAL].includes(k)) fail(`unknown key "${k}"`);

		const ids = asList(f.id);
		for (const id of ids) {
			if (isBuilt(f)) covered.add(id);
			if (isBuilt(f) && !f.variant) whole.add(id);
			if (!repo.catalogIds.has(id)) fail(`${id} is not in the catalog`);
		}
		const title = /^# .*$/m.exec(text)?.[0] ?? '';
		if ((title.match(ID) ?? []).join() !== ids.join())
			fail(`the title and the frontmatter name different ids (${title})`);

		if (f.status && !STATUSES.includes(f.status))
			fail(`status is draft, current or archived, not "${f.status}"`);
		for (const [key, names, where] of [
			['flutter', repo.flutterNames, 'the Flutter package'],
			['web', repo.webNames, 'the web package'],
		])
			for (const n of asList(f[key]))
				if (!names.has(n)) fail(`${key}: ${n} is not exported by ${where}`);
		if (f.status === 'current' && !isBuilt(f))
			fail('a current spec has no public name on either platform');

		const updated = f['updated-in'];
		const last = releaseNumber(updated);
		if (last && !isBuilt(f))
			fail(
				`updated-in is ${updated}, but no platform has the component; write "unreleased"`,
			);
		for (const key of ['added-in-flutter', 'added-in-web', 'updated-in']) {
			const value = f[key];
			if (!value || value === 'unreleased') continue;
			const v = releaseNumber(value);
			if (!v)
				fail(`${key} is unreleased or a release like v1.2.3, not "${value}"`);
			else if (isAfter(v, repo.version))
				fail(
					`${key} ${value} is after the current release v${repo.version}; write "unreleased"`,
				);
		}
		for (const platform of ['flutter', 'web']) {
			const key = `added-in-${platform}`;
			const added = f[key];
			const named = asList(f[platform]).length > 0;
			if (named && added === null)
				fail(`${key} is null, but ${platform} names a component`);
			if (!named && added) fail(`${key} is ${added}, but ${platform} is null`);
			const first = releaseNumber(added);
			if (last && (added === 'unreleased' || (first && isAfter(first, last))))
				fail(`${key} ${added} is after updated-in ${updated}`);
		}
	}

	const hasSpec = ({ ids }) =>
		ids.length > 0 && ids.every((id) => covered.has(id));
	for (const c of repo.built)
		if (!hasSpec(c) && !(c.name in repo.exceptions))
			errors.push(
				`${c.name} is built but has no spec in docs/specs/; write it, or add the reason to docs/specs/exceptions.json`,
			);
	for (const name of Object.keys(repo.exceptions)) {
		const c = repo.built.find((b) => b.name === name);
		if (!c) errors.push(`exceptions.json: ${name} is not a built component`);
		else if (hasSpec(c) && c.ids.every((id) => whole.has(id)))
			errors.push(`exceptions.json: ${name} has a spec now; remove it`);
	}
	return errors;
}

/** docs/specs/README.md: one row per catalog id, read from the frontmatter. */
export function buildIndex(specs) {
	const names = (v) =>
		asList(v)
			.map((n) => `\`${n}\``)
			.join(', ') || '—';
	const rows = Object.entries(specs)
		.flatMap(([file, text]) => {
			const f = parseFrontmatter(text);
			if (!f) throw new Error(`${file}: no frontmatter`);
			const variant = f.variant ? ` (${f.variant})` : '';
			return asList(f.id).map((id) => ({
				key: `${id} ${file}`,
				row: `| ${id} | [${f.name}](${file})${variant} | ${f.status} | ${names(f.flutter)} | ${names(f.web)} | ${f['added-in-flutter'] ?? '—'} | ${f['added-in-web'] ?? '—'} | ${f['updated-in']} |`,
			}));
		})
		.sort((a, b) => (a.key < b.key ? -1 : 1))
		.map((r) => r.row);
	return `<!-- Generated by tools/build.mjs from the frontmatter of each spec. Do not edit. -->

# Component specs

The columns are explained in [docs/versioning.md](../versioning.md), rule 3. Built components with no file here are listed, with the reason, in [exceptions.json](exceptions.json).

| Id | Spec | Status | Flutter | Web | Added in Flutter | Added in web | Updated in |
|---|---|---|---|---|---|---|---|
${rows.join('\n')}
`;
}

/** Writes the release where the frontmatter says "unreleased", unless no platform has the component yet. */
export function stampSpec(text, version) {
	const end = blockEnd(text);
	if (end === null || !isBuilt(parseFrontmatter(text))) return text;
	return (
		text
			.slice(0, end)
			.replace(
				/^(added-in-flutter|added-in-web|updated-in): unreleased$/gm,
				`$1: v${version}`,
			) + text.slice(end)
	);
}

/** Writes the release and the current spec revision in the header of docs/spec.md. */
export function stampHeader(specMd, version) {
	const revision = /\*\*Status:\*\* Draft (v[\d.]+)/.exec(specMd)?.[1];
	const line = /(\*\*Released in:\*\* px-ds )v\d+\.\d+\.\d+ \(spec v[\d.]+\)/;
	if (!revision || !line.test(specMd))
		throw new Error(
			'docs/spec.md: no "Status" or "Released in" line to update',
		);
	return specMd.replace(line, `$1v${version} (spec ${revision})`);
}

/** Public Flutter names: what the files exported by lib/px_ds.dart declare. */
function flutterNames(root) {
	const lib = join(root, 'packages/flutter/lib');
	const names = new Set();
	const exports = readFileSync(join(lib, 'px_ds.dart'), 'utf8').matchAll(
		/^export '([^']+)'(?: show ([^;]+))?;/gm,
	);
	for (const [, file, show] of exports) {
		const shown = show?.split(',').map((s) => s.trim());
		const code = readFileSync(join(lib, file), 'utf8');
		for (const m of code.matchAll(
			/^(?:(?:abstract |final |sealed )*(?:class|enum) (PxDs\w+)|\S.*\b(showPxDs\w+)(?:<\w+>)?\()/gm,
		)) {
			const name = m[1] ?? m[2];
			if (!shown || shown.includes(name)) names.add(name);
		}
	}
	return names;
}

export function readRepo(root) {
	const read = (p) => readFileSync(join(root, p), 'utf8');
	const specMd = read('docs/spec.md');
	const web = read('packages/web/src/index.ts').replace(/^\s*\/\/.*$/gm, '');
	return {
		specs: Object.fromEntries(
			readdirSync(join(root, 'docs/specs'))
				.filter((f) => f.endsWith('.md') && f !== 'README.md')
				.sort()
				.map((f) => [f, read(`docs/specs/${f}`)]),
		),
		built: builtComponents(specMd),
		catalogIds: new Set(
			[...specMd.matchAll(/^\| ([A-Z]{3}-\d{2}) \|/gm)].map((m) => m[1]),
		),
		exceptions: JSON.parse(read('docs/specs/exceptions.json')),
		flutterNames: flutterNames(root),
		webNames: new Set(
			[...web.matchAll(/\{([^}]*)\}/g)]
				.flatMap((m) => m[1].split(','))
				.map((s) => s.trim())
				.filter((s) => s && !s.startsWith('type ')),
		),
		version: JSON.parse(read('.release-please-manifest.json'))['.'],
	};
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
	const repo = readRepo('.');
	const errors = checkSpecs(repo);
	if (errors.length) {
		console.error(errors.join('\n'));
		process.exit(1);
	}
	if (process.argv.includes('--release')) {
		const changed = [];
		const write = (path, before, after) => {
			if (before === after) return;
			writeFileSync(path, after);
			changed.push(path);
		};
		const stamped = {};
		for (const [file, text] of Object.entries(repo.specs)) {
			stamped[file] = stampSpec(text, repo.version);
			write(join('docs/specs', file), text, stamped[file]);
		}
		const index = 'docs/specs/README.md';
		write(index, readFileSync(index, 'utf8'), buildIndex(stamped));
		const header = readFileSync('docs/spec.md', 'utf8');
		write('docs/spec.md', header, stampHeader(header, repo.version));
		console.log(
			changed.length
				? `v${repo.version} written to ${changed.join(', ')}`
				: `nothing to write: v${repo.version} is already there`,
		);
	} else {
		console.log(
			`${Object.keys(repo.specs).length} specs in order, ${Object.keys(repo.exceptions).length} exceptions`,
		);
	}
}
