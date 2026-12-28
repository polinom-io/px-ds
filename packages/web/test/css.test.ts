// @vitest-environment node
// Static checks on the stylesheets, so a component cannot lose its styling silently
// (Progress once rendered an empty track because nothing read --px-tone).
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';

const src = join(import.meta.dirname, '..', 'src');
const components = readdirSync(join(src, 'components'));
const read = (name: string, ext: string) =>
	readFileSync(join(src, 'components', name, `${name}.${ext}`), 'utf8');

describe('component stylesheets', () => {
	for (const name of components) {
		const tsx = read(name, 'tsx');
		const css = read(name, 'css');

		it(`${name}: every px- class used in the markup has a rule`, () => {
			const used = new Set(
				[...tsx.matchAll(/px-[a-z]+(?:__[a-z]+)?(?:--[a-z]+)?/g)]
					.map((m) => m[0])
					.filter((c) => !c.endsWith('-'))
					// Not a class: the localStorage key of the theme toggle.
					.filter((c) => c !== 'px-mode'),
			);
			const base = readFileSync(join(src, 'styles', 'base.css'), 'utf8');
			const missing = [...used].filter(
				(c) =>
					!c.includes('${') &&
					!new RegExp(`\\.${c}(?![\\w-])`).test(css + base),
			);
			expect(missing).toEqual([]);
		});

		if (tsx.includes('toneStyle(')) {
			it(`${name}: reads the tone it is given (--px-tone)`, () => {
				expect(css).toContain('var(--px-tone)');
			});
		}

		it(`${name}: uses tokens, not raw colours`, () => {
			expect(css.match(/#[0-9a-f]{3,8}\b|rgba?\(/gi) ?? []).toEqual([]);
		});
	}
});

describe('steps breakpoint', () => {
	it('is bp-md, where a divided row changes its lines from horizontal to vertical', () => {
		const tokens = readFileSync(join(src, 'tokens', 'tokens.css'), 'utf8');
		const bp = /--bp-md:\s*(\d+px)/.exec(tokens)?.[1];
		const [stacked, row] = read('Steps', 'css').split(
			`@media (min-width: ${bp})`,
		);
		expect(stacked).toMatch(
			/--divided \.px-steps__item \+ \.px-steps__item \{[^}]*border-top:[^;]*--color-border-subtle/,
		);
		expect(row).toMatch(/border-top: 0;/);
		expect(row).toMatch(/border-inline-start:[^;]*--color-border-subtle/);
		expect(row).toMatch(
			/\.px-steps--row\.px-steps--divided \{[^}]*border-top:[^;]*--color-border-strong/,
		);
	});
});

describe('site header breakpoint', () => {
	it('repeats bp-md in its media queries', () => {
		const tokens = readFileSync(join(src, 'tokens', 'tokens.css'), 'utf8');
		const bp = Number(/--bp-md:\s*(\d+)px/.exec(tokens)?.[1]);
		const css = read('SiteHeader', 'css');
		const tsx = read('SiteHeader', 'tsx');
		expect(bp).toBeGreaterThan(0);
		expect(css).toContain(`(max-width: ${bp - 0.02}px)`);
		expect(tsx).toContain(`(min-width: ${bp}px)`);
	});
});

describe('site footer options', () => {
	const css = read('SiteFooter', 'css');

	it('contained lines up with the content width token, never closer than the side padding', () => {
		expect(css.replace(/\s+/g, ' ')).toMatch(
			/--contained \{ padding-inline: max\( var\(--space-6\), calc\(\(100% - var\(--container-max\)\) \/ 2 \+ var\(--space-6\)\) \);/,
		);
	});

	it('surface="page" uses the page surface', () => {
		expect(css).toMatch(
			/\.px-sitefooter--page \{\s*background: var\(--color-surface-page\);/,
		);
	});
});

describe('theme toggle without React in the browser', () => {
	it('is hidden, and out of the tab order, until the script is ready', () => {
		expect(read('ThemeToggle', 'css')).toMatch(
			/\[data-script\]:not\(\[data-ready\]\) \{\s*visibility: hidden;/,
		);
	});
});

describe('prose', () => {
	const css = () => read('Prose', 'css').replace(/\s+/g, ' ');

	it('keeps the reading measure and wraps long words', () => {
		expect(css()).toMatch(
			/\.px-prose \{[^}]*max-width: var\(--layout-measure-text\);/,
		);
		expect(css()).toMatch(/\.px-prose \{[^}]*overflow-wrap: anywhere;/);
	});

	it('spaces each variant with the steps of the spec', () => {
		const steps = (selector: string) => {
			const rule = css().split(`${selector} {`)[1]?.split('}')[0] ?? '';
			return [
				'gap',
				'before-h2',
				'before-h3',
				'before-h4',
				'after-heading',
			].map(
				(name) =>
					new RegExp(`--px-prose-${name}: var\\(--space-(\\d+)\\)`).exec(
						rule,
					)?.[1],
			);
		};
		expect(steps('.px-prose')).toEqual(['5', '10', '8', '6', '3']);
		expect(steps('.px-prose--compact')).toEqual(['4', '8', '6', '5', '2']);
	});

	it('separates a nested list from the text of its item, which is no element', () => {
		expect(css()).toMatch(
			/li > :is\(ul, ol\)[^{]*\{ margin-top: var\(--space-2\);/,
		);
	});

	it('underlines links and shows the focus ring on links and scroll regions', () => {
		expect(css()).toMatch(/text-decoration: underline;/);
		expect(css()).toMatch(
			/:focus-visible \{ outline: var\(--border-width-focus\) solid var\(--color-focus-ring\);/,
		);
	});
});

describe('article card', () => {
	const css = () => read('ArticleCard', 'css').replace(/\s+/g, ' ');

	it('covers the card with the link and draws the focus ring there', () => {
		expect(css()).toMatch(/__link::after \{ content: ""; position: absolute;/);
		expect(css()).toMatch(
			/__link:focus-visible::after \{ outline: var\(--border-width-focus\) solid var\(--color-focus-ring\);/,
		);
		// overflow on the card would cut the ring.
		expect(css()).not.toMatch(/\.px-articlecard \{[^}]*overflow: hidden/);
	});

	it('stops the excerpt at three lines and strengthens the border on hover', () => {
		expect(css()).toMatch(/__excerpt \{[^}]*-webkit-line-clamp: 3;/);
		expect(css()).toMatch(
			/\.px-articlecard:hover \{ border-color: var\(--color-border-strong\);/,
		);
	});
});

describe('contact panel', () => {
	const css = () => read('ContactPanel', 'css').replace(/\s+/g, ' ');

	it('stacks below bp-md, in em so that larger browser text stacks sooner', () => {
		const tokens = readFileSync(join(src, 'tokens', 'tokens.css'), 'utf8');
		const bp = /--bp-md:\s*(\d+)px/.exec(tokens)?.[1];
		const [stacked, row] = css().split(
			`@media (min-width: ${Number(bp) / 16}em)`,
		);
		expect(stacked).not.toContain('grid-template-columns: minmax(40%');
		expect(row).toContain('grid-template-columns: minmax(40%');
	});

	it('keeps a share of the row for the title, however long the note is', () => {
		expect(css()).toContain(
			'grid-template-columns: minmax(40%, 1fr) minmax(0, auto) auto;',
		);
	});

	it('always underlines the address and gives it a full touch target', () => {
		expect(css()).toMatch(
			/__email \{[^}]*min-height: var\(--size-icon-lg\);[^}]*text-decoration: underline;/,
		);
		expect(css()).toMatch(
			/@media \(pointer: coarse\) \{ \.px-contactpanel__email \{ min-height: var\(--size-touch-min\);/,
		);
	});
});
