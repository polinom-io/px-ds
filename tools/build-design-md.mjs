#!/usr/bin/env node
// DESIGN.md export (issue #143). Node 22+, no dependencies.
//
// Writes one DESIGN.md for one theme, in the format described at
// https://github.com/google-labs-code/design.md (version "alpha"): YAML design tokens in a front
// matter, then prose sections in the format's fixed order. The file is derived from tokens/*.json,
// never edited by hand, and is not a source of truth: the format has no themes, no AAA contrast and
// no contrast exceptions, so the tokens and docs/spec.md stay authoritative.
//
//   node tools/build-design-md.mjs tokens.json motion.tokens.json out/DESIGN.md [theme-id]
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { flattenMotion } from './build-web-css.mjs';

export const DESIGN_MD_SECTIONS = [
	'Overview',
	'Colors',
	'Typography',
	'Layout',
	'Elevation & Depth',
	'Shapes',
	'Motion',
	"Do's and Don'ts",
];

const ALIAS = /^\{([^}]+)\}$/;
const q = (s) => JSON.stringify(String(s));
// The format wants a unit on every dimension; tokens.json writes a zero as a bare 0.
const dim = (v) => (/^-?0(\.0+)?$/.test(String(v)) ? '0em' : v);
const strip = (name, prefix) => name.slice(prefix.length);

function resolver(T, themeId) {
	const byName = new Map(T.color.tokens.map((t) => [t.name, t]));
	const resolveColor = (name, chain = []) => {
		const t = byName.get(name);
		if (!t || chain.includes(name))
			throw new Error(`colour alias {${name}} is missing or cyclic`);
		const v = typeof t.value === 'string' ? t.value : t.value[themeId];
		const m = ALIAS.exec(v);
		return m ? resolveColor(m[1], [...chain, name]) : v;
	};
	return resolveColor;
}

function firstFamily(stack) {
	return stack.split(',')[0].trim().replace(/^"|"$/g, '');
}

function typographyYaml(T) {
	const lines = ['typography:'];
	for (const g of T.type.groups)
		for (const s of g.styles) {
			const stack = s.family
				? T.type.families[s.family]
				: T.type.families[g.family];
			lines.push(
				`  ${s.name}:`,
				`    fontFamily: ${q(firstFamily(stack))}`,
				`    fontSize: ${q(dim(s.fontSize))}`,
				`    fontWeight: ${Number(s.fontWeight)}`,
				`    lineHeight: ${q(dim(s.lineHeight))}`,
				`    letterSpacing: ${q(dim(s.letterSpacing))}`,
			);
		}
	return lines;
}

const list = (tokens, prefix, fmt) =>
	tokens.map((t) => `- **${strip(t.name, prefix)}**${fmt(t)}: ${t.usage}`);

export function buildDesignMd(T, M, themeId) {
	const theme = T.color.themes.find((t) => t.id === themeId);
	if (!theme) throw new Error(`unknown theme '${themeId}'`);
	const brand = theme.name.split(' · ')[0];
	const resolveColor = resolver(T, themeId);
	const semantic = T.color.tokens.filter((t) => t.name.startsWith('color-'));
	const colors = semantic.map((t) => [
		strip(t.name, 'color-'),
		resolveColor(t.name),
	]);
	const primary = colors.find(([k]) => k === 'action-primary-bg');
	const motion = Object.entries(flattenMotion(M.motion));

	const front = [
		'---',
		`name: ${q(theme.name)}`,
		'colors:',
		`  primary: ${q(primary[1])}`,
		...colors.map(([k, v]) => `  ${k}: ${q(v)}`),
		...typographyYaml(T),
		'rounded:',
		...T.radius.tokens.map(
			(t) => `  ${strip(t.name, 'radius-')}: ${q(t.value)}`,
		),
		'spacing:',
		...T.spacing.tokens.map(
			(t) => `  ${strip(t.name, 'space-')}: ${q(t.value)}`,
		),
		'motion:',
		...motion.flatMap(([k, v]) => [
			`  ${strip(k, 'motion-')}:`,
			`    ${k.startsWith('motion-duration-') ? 'duration' : 'timingFunction'}: ${q(v)}`,
		]),
		'---',
	];

	const body = {
		Overview: [
			`${brand} design system, theme ${theme.name}. Light and dark, Polinom.io and TreatMint, share one token set; this file describes one theme only.`,
			'',
			'This file is generated from the px-ds tokens and is not edited by hand. The tokens in the repository are the source of truth.',
		],
		Colors: [
			'Use semantic colour tokens only, never raw values. Text meets WCAG 2.2 AAA (7:1) on the page surfaces; accents meet 4.5:1 on sunken and overlay surfaces. The brand colours decorate and never carry text.',
			'',
			...list(semantic, 'color-', (t) => ` (${resolveColor(t.name)})`),
		],
		Typography: [
			'Atkinson Hyperlegible Next for interface text and Hack for code. Sizes and line heights are in rem.',
			'',
			...T.type.groups.flatMap((g) =>
				g.styles.map((s) => `- **${s.name}**: ${s.usage}`),
			),
		],
		Layout: [
			'Spacing is a 4px base scale.',
			'',
			...list(T.spacing.tokens, 'space-', (t) => ` (${t.value})`),
		],
		'Elevation & Depth': [
			'In dark mode a lighter surface is higher. Pair raised and overlay surfaces with their shadow.',
			'',
			...list(T.shadow.tokens, 'shadow-', () => ''),
		],
		Shapes: list(T.radius.tokens, 'radius-', (t) => ` (${t.value})`),
		Motion: [
			'Motion is shared by every theme and mode. Respect the reduced-motion setting.',
			'',
			...motion.map(([k, v]) => `- **${strip(k, 'motion-')}**: ${v}`),
		],
		"Do's and Don'ts": [
			'- Do use semantic tokens only: `color-*`, text roles, `space-*`, `radius-*`, `shadow-*`.',
			'- Do pair every colour with a contrast-checked partner.',
			'- Do give status and tone an icon, word or label.',
			"- Don't use primitive colours or raw values in a component.",
			"- Don't convey meaning with colour alone.",
		],
	};

	const sections = DESIGN_MD_SECTIONS.map((h) =>
		[`## ${h}`, '', ...body[h], ''].join('\n'),
	);
	return `${front.join('\n')}\n\n${sections.join('\n')}`.replace(/\n+$/, '\n');
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
	const [tokens, motion, out, theme = 'px-light'] = process.argv.slice(2);
	const T = JSON.parse(readFileSync(tokens, 'utf8'));
	const M = JSON.parse(readFileSync(motion, 'utf8'));
	writeFileSync(out, buildDesignMd(T, M, theme));
	console.log(`wrote ${out} (${theme})`);
}
