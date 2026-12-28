// Below bp-sm the Menu button shows only its icon, so a logo and two actions fit at 360px (#306).
// jsdom has no layout, so the stylesheet is checked as text.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it } from 'vitest';
import { SiteHeader } from '../src/index.js';

const src = join(import.meta.dirname, '..', 'src');
const css = readFileSync(
	join(src, 'components/SiteHeader/SiteHeader.css'),
	'utf8',
);
const tokens = readFileSync(join(src, 'tokens/tokens.css'), 'utf8');

describe('SiteHeader on phones', () => {
	const phone = () => {
		const bpSm = Number(/--bp-sm:\s*(\d+)px/.exec(tokens)?.[1]);
		const start = css.indexOf(`@media (max-width: ${bpSm - 0.02}px)`);
		expect(start).toBeGreaterThan(-1);
		return css.slice(start);
	};

	it('wraps the menu label so CSS can hide it, and keeps it as text', () => {
		const html = renderToStaticMarkup(
			<SiteHeader hydrate={false} menuLabel="Menú" />,
		);
		expect(html).toContain(
			'<span class="px-siteheader__menulabel">Menú</span>',
		);
	});

	it('hides the label from view only, not from screen readers', () => {
		const rule =
			/\.px-siteheader__menulabel\s*\{([^}]*)\}/.exec(phone())?.[1] ?? '';
		expect(rule).toContain('clip-path: inset(50%)');
		expect(rule).not.toMatch(/display:\s*none|visibility/);
	});

	it('keeps the button a 44px target and tightens the bar', () => {
		expect(phone()).toContain('min-width: var(--size-touch-min)');
		expect(phone()).toContain('padding-inline: var(--space-4)');
	});
});
