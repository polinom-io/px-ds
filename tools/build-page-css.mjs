#!/usr/bin/env node
// tokens.css for the design system page (docs/versioning.md §5). No dependencies.
//
//   node tools/build-page-css.mjs out/tokens.css [tokens.json] [motion.tokens.json]
//
// The page is not a consumer of the web package, so its file differs from tokens.css in packages/web:
//   1. one attribute per theme, data-theme="px-light", because the page switches whole themes;
//   2. a class per text style and the usage note beside each value, as the page writes them;
//   3. each font at three relative paths, because component previews load the CSS from other folders.
// The paths of item 3 don't exist in the npm package, and a bundler fails on a url() it can't
// resolve, so they stay out of the published tokens.css.
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { buildWebCss, flattenMotion } from './build-web-css.mjs';

export const PAGE_FONT_BASES = ['fonts/', '../../fonts/', '../fonts/'];
const THEMED = ['color', 'shadow'];
const PAGE_ORDER = ['spacing', 'radius'];
const NO_TRACKING = ['0', '0em', 'normal'];

const note = (usage) =>
	usage ? ` /* ${usage.replaceAll('*/', '* /').trim()} */` : '';
const declare = (name, value, usage) => `  --${name}: ${value};${note(usage)}`;
const block = (selector, lines) => `${selector} {\n${lines.join('\n')}\n}`;

export function buildPageCss(T, M, title = 'Polinom.io') {
	buildWebCss(T, M); // same validation: throws on broken aliases, missing themes and duplicate names

	const themed = THEMED.flatMap((family) => T[family]?.tokens ?? []);
	const themes = T.color.themes.map(({ id }, i) =>
		block(
			i === 0 ? `:root, [data-theme="${id}"]` : `[data-theme="${id}"]`,
			themed.map((t) => {
				const value = typeof t.value === 'string' ? t.value : t.value[id];
				return declare(
					t.name,
					value.replace(/^\{([^}]+)\}$/, 'var(--$1)'),
					i === 0 ? t.usage : undefined,
				);
			}),
		),
	);

	const plainFamilies = Object.keys(T).filter(
		(key) => !THEMED.includes(key) && Array.isArray(T[key]?.tokens),
	);
	const families = [
		...PAGE_ORDER.filter((key) => plainFamilies.includes(key)),
		...plainFamilies.filter((key) => !PAGE_ORDER.includes(key)),
	];
	const styles = T.type.groups.flatMap((group) =>
		group.styles.map((s) => ({ ...s, family: s.family || group.family })),
	);
	const italic = (s) => (s.fontStyle === 'italic' ? 'italic ' : '');
	const shared = block(':root', [
		...families.flatMap((key) =>
			T[key].tokens.map((t) => declare(t.name, t.value, t.usage)),
		),
		...Object.entries(flattenMotion(M.motion)).map(([name, value]) =>
			declare(name, value),
		),
		...Object.entries(T.type.families).map(([name, stack]) =>
			declare(`font-${name}`, stack),
		),
		...styles.flatMap((s) => [
			declare(
				`text-${s.name}`,
				`${italic(s)}${s.fontWeight} ${s.fontSize}/${s.lineHeight} var(--font-${s.family})`,
				s.usage,
			),
			...(s.letterSpacing && !NO_TRACKING.includes(s.letterSpacing)
				? [declare(`text-${s.name}-tracking`, s.letterSpacing)]
				: []),
		]),
	]);

	const classes = styles.map((s) =>
		block(`.${s.name}`, [
			`  font-family: var(--font-${s.family});`,
			`  font-size: ${s.fontSize};`,
			`  line-height: ${s.lineHeight};`,
			`  font-weight: ${s.fontWeight};`,
			...(s.fontStyle === 'italic' ? ['  font-style: italic;'] : []),
			...(s.letterSpacing ? [`  letter-spacing: ${s.letterSpacing};`] : []),
		]),
	);

	const faces = T.type.fonts.map((f) => {
		const file = f.file.replace(/^fonts\//, '');
		const format = file.slice(file.lastIndexOf('.') + 1);
		return block('@font-face', [
			`  font-family: "${f.family}";`,
			`  src: ${PAGE_FONT_BASES.map((base) => `url("${base}${file}") format("${format}")`).join(', ')};`,
			`  font-weight: ${f.weight};`,
			`  font-style: ${f.style ?? 'normal'};`,
			'  font-display: swap;',
		]);
	});

	return `${[`/* ${title} — generated from tokens.json */`, ...themes, shared, ...classes, ...faces].join('\n')}\n`;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
	const [
		out,
		tokens = 'tokens/tokens.json',
		motion = 'tokens/motion.tokens.json',
	] = process.argv.slice(2);
	if (!out) {
		console.error(
			'usage: node tools/build-page-css.mjs out/tokens.css [tokens.json] [motion.tokens.json]',
		);
		process.exit(1);
	}
	const read = (path) => JSON.parse(readFileSync(path, 'utf8'));
	try {
		writeFileSync(out, buildPageCss(read(tokens), read(motion)));
		console.log(`ok: wrote ${out}`);
	} catch (e) {
		console.error(e.message);
		process.exit(1);
	}
}
