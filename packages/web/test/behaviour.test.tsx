import {
	act,
	cleanup,
	fireEvent,
	render,
	screen,
} from '@testing-library/react';
import { cloneElement, createRef, type ReactElement } from 'react';
import { renderToStaticMarkup, renderToString } from 'react-dom/server';
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest';
import {
	Alert,
	ArticleCard,
	Button,
	Card,
	CodeBlock,
	ContactPanel,
	EmptyState,
	Field,
	Flag,
	Formula,
	LanguageToggle,
	Modal,
	Progress,
	Prose,
	SectionHead,
	SiteFooter,
	SiteHeader,
	SkipLink,
	Steps,
	Switch,
	siteHeaderScript,
	Table,
	Tabs,
	ThemeToggle,
	themeInitScript,
	themeToggleScript,
} from '../src/index.js';

afterEach(cleanup);

const runScript = (script: string) => new Function(script)();

/** Both ways to run a component: hydrated by React, or server HTML plus its script. Same behaviour. */
const ways = (script: string) =>
	[
		['with React', (el: ReactElement) => render(el)],
		[
			'with the script',
			(el: ReactElement) => {
				const html = renderToStaticMarkup(
					cloneElement(el as ReactElement<{ hydrate?: boolean }>, {
						hydrate: false,
					}),
				);
				// biome-ignore lint/security/noDangerouslySetInnerHtml: our own server markup.
				render(<div dangerouslySetInnerHTML={{ __html: html }} />);
				runScript(script);
			},
		],
	] as const;

describe('Tabs (WAI-ARIA tabs pattern)', () => {
	const tabs = [
		{ label: 'One', content: 'Panel one' },
		{ label: 'Two', content: 'Panel two' },
		{ label: 'Three', content: 'Panel three' },
	];

	it('has one tab stop and shows only the selected panel', () => {
		render(<Tabs label="Example" tabs={tabs} />);
		const all = screen.getAllByRole('tab');
		expect(all.map((t) => t.tabIndex)).toEqual([0, -1, -1]);
		expect(screen.getByRole('tabpanel')).toHaveProperty(
			'textContent',
			'Panel one',
		);
	});

	it('moves with Right, Left, Home and End, and wraps around', () => {
		render(<Tabs label="Example" tabs={tabs} />);
		const list = screen.getByRole('tablist');
		const selected = () =>
			screen
				.getAllByRole('tab')
				.findIndex((t) => t.getAttribute('aria-selected') === 'true');
		fireEvent.keyDown(list, { key: 'ArrowRight' });
		expect(selected()).toBe(1);
		fireEvent.keyDown(list, { key: 'End' });
		expect(selected()).toBe(2);
		fireEvent.keyDown(list, { key: 'ArrowRight' });
		expect(selected()).toBe(0);
		fireEvent.keyDown(list, { key: 'ArrowLeft' });
		expect(selected()).toBe(2);
		fireEvent.keyDown(list, { key: 'Home' });
		expect(selected()).toBe(0);
		expect(document.activeElement).toBe(screen.getAllByRole('tab')[0]);
	});

	it('leaves other keys alone', () => {
		render(<Tabs label="Example" tabs={tabs} />);
		const list = screen.getByRole('tablist');
		const handled = fireEvent.keyDown(list, { key: 'a' });
		expect(handled).toBe(true);
		expect(screen.getAllByRole('tab')[0]?.getAttribute('aria-selected')).toBe(
			'true',
		);
	});

	it('makes the visible panel focusable', () => {
		render(<Tabs label="Example" tabs={tabs} />);
		expect(screen.getByRole('tabpanel').tabIndex).toBe(0);
	});

	it('links each tab and panel both ways', () => {
		render(<Tabs label="Example" tabs={tabs} />);
		const tab = screen.getAllByRole('tab')[0]!;
		const panel = document.getElementById(tab.getAttribute('aria-controls')!)!;
		expect(panel.getAttribute('aria-labelledby')).toBe(tab.id);
	});
});

describe('Field', () => {
	it('ties label, helper and error to the control', () => {
		render(
			<Field
				label="Email"
				type="email"
				helper="Work address"
				error="Enter a valid email."
			/>,
		);
		const input = screen.getByLabelText('Email');
		expect(input.getAttribute('aria-invalid')).toBe('true');
		const ids = input.getAttribute('aria-describedby')!.split(' ');
		expect(ids.map((id) => document.getElementById(id)?.textContent)).toEqual([
			'Work address',
			'Enter a valid email.',
		]);
	});

	it('has no aria-invalid or describedby when there is nothing to describe', () => {
		render(<Field label="Name" />);
		const input = screen.getByLabelText('Name');
		expect(input.hasAttribute('aria-invalid')).toBe(false);
		expect(input.hasAttribute('aria-describedby')).toBe(false);
	});
});

describe('Alert', () => {
	it('announces warning and danger at once, info and success politely', () => {
		const { rerender } = render(<Alert tone="danger" title="Failed" />);
		expect(screen.getByRole('alert')).toBeTruthy();
		rerender(<Alert tone="success" title="Saved" />);
		expect(screen.getByRole('status')).toBeTruthy();
	});
});

describe('Progress', () => {
	it('clamps the value and prints it', () => {
		render(<Progress label="Upload" value={140} />);
		expect(screen.getByRole('progressbar').getAttribute('aria-valuenow')).toBe(
			'100',
		);
		expect(screen.getByText('100%')).toBeTruthy();
	});
});

describe('Modal', () => {
	beforeAll(() => {
		// jsdom has <dialog> but not showModal()/close(); stand in for the browser.
		HTMLDialogElement.prototype.showModal = vi.fn(function (
			this: HTMLDialogElement,
		) {
			this.setAttribute('open', '');
		});
		HTMLDialogElement.prototype.close = vi.fn(function (
			this: HTMLDialogElement,
		) {
			this.removeAttribute('open');
			this.dispatchEvent(new Event('close'));
		});
	});

	it('opens with showModal() and calls onClose when closed', async () => {
		const onClose = vi.fn();
		const { rerender } = render(
			<Modal open={false} title="Delete this project?" onClose={onClose}>
				Body
			</Modal>,
		);
		const dialog = document.querySelector('dialog')!;
		expect(dialog.open).toBe(false);
		await act(async () => {
			rerender(
				<Modal open title="Delete this project?" onClose={onClose}>
					Body
				</Modal>,
			);
		});
		expect(dialog.open).toBe(true);
		expect(dialog.getAttribute('aria-labelledby')).toBe(
			screen.getByText('Delete this project?').id,
		);
		fireEvent.click(screen.getByLabelText('Close'));
		expect(dialog.open).toBe(false);
		expect(onClose).toHaveBeenCalledTimes(1);
	});
});

describe('Table', () => {
	it('wraps the table in a named, focusable region', () => {
		render(
			<Table caption="Prices" columns={['Item', 'CLP']} rows={[['A', 1000]]} />,
		);
		const region = screen.getByRole('region', { name: 'Prices' });
		expect(region.tabIndex).toBe(0);
		expect(region.querySelector('table')).not.toBeNull();
	});
});

describe('Switch', () => {
	it('exposes the switch role with the native checked state', () => {
		render(<Switch label="Alerts" defaultChecked />);
		const sw = screen.getByRole('switch', { name: 'Alerts' });
		expect(sw.getAttribute('aria-checked')).toBeNull();
		expect((sw as HTMLInputElement).checked).toBe(true);
		fireEvent.click(sw);
		expect((sw as HTMLInputElement).checked).toBe(false);
	});
});

describe('Button', () => {
	it('renders a button by default, with type="button"', () => {
		render(<Button>Save changes</Button>);
		const button = screen.getByRole('button', { name: 'Save changes' });
		expect(button.tagName).toBe('BUTTON');
		expect(button.getAttribute('type')).toBe('button');
	});

	it('renders a link with native link semantics when given href', () => {
		render(
			<Button href="#contact" variant="secondary" size="lg">
				Start a project
			</Button>,
		);
		const link = screen.getByRole('link', { name: 'Start a project' });
		expect(link.tagName).toBe('A');
		expect(link.getAttribute('href')).toBe('#contact');
		expect(link.hasAttribute('type')).toBe(false);
		expect(link.className).toBe('px-btn px-btn--secondary px-btn--lg');
		expect(screen.queryByRole('button')).toBeNull();
	});

	it('passes native attributes through to the button', () => {
		render(
			<Button
				aria-label="Close"
				aria-expanded={false}
				name="intent"
				value="close"
				data-testid="b"
			>
				×
			</Button>,
		);
		const button = screen.getByRole('button', { name: 'Close' });
		expect(button.getAttribute('aria-expanded')).toBe('false');
		expect(button.getAttribute('name')).toBe('intent');
		expect(button.getAttribute('value')).toBe('close');
		expect(button.dataset.testid).toBe('b');
	});

	it('passes native attributes through to the link', () => {
		render(
			<Button href="/docs.pdf" download target="_blank" rel="noopener">
				Download the guide
			</Button>,
		);
		const link = screen.getByRole('link', { name: 'Download the guide' });
		expect(link.hasAttribute('download')).toBe(true);
		expect(link.getAttribute('target')).toBe('_blank');
		expect(link.getAttribute('rel')).toBe('noopener');
	});

	it('merges a consumer className after the design system classes', () => {
		render(<Button className="hero-cta">Go</Button>);
		expect(screen.getByRole('button').className).toBe(
			'px-btn px-btn--primary px-btn--md hero-cta',
		);
	});

	it('forwards a ref to the rendered element', () => {
		const buttonRef = createRef<HTMLButtonElement>();
		const linkRef = createRef<HTMLAnchorElement>();
		render(
			<>
				<Button ref={buttonRef}>Save</Button>
				<Button ref={linkRef} href="/">
					Home
				</Button>
			</>,
		);
		expect(buttonRef.current?.tagName).toBe('BUTTON');
		expect(linkRef.current?.tagName).toBe('A');
		buttonRef.current?.focus();
		expect(document.activeElement).toBe(buttonRef.current);
	});

	it('still calls onClick on a button', () => {
		const onClick = vi.fn();
		render(<Button onClick={onClick}>Save</Button>);
		fireEvent.click(screen.getByRole('button'));
		expect(onClick).toHaveBeenCalledTimes(1);
	});
});

describe('tone', () => {
	it('maps quinary to its accent token', async () => {
		const { toneVar } = await import('../src/internal/shared.js');
		expect(toneVar('quinary')).toBe('var(--color-accent-quinary)');
	});
});

describe('Card body', () => {
	it('wraps mixed text and links in one body block', () => {
		const { container } = render(
			<Card title="Audit">
				Read the <a href="/report">report</a> before the review.
			</Card>,
		);
		const bodies = container.querySelectorAll('.px-card__body');
		expect(bodies).toHaveLength(1);
		expect(bodies[0]?.textContent).toBe('Read the report before the review.');
		expect(bodies[0]?.querySelector('a')).not.toBeNull();
	});

	it('keeps a plain string body as one paragraph', () => {
		const { container } = render(<Card title="Audit">Plain body.</Card>);
		const body = container.querySelector('.px-card__body');
		expect(body?.tagName).toBe('P');
		expect(body?.textContent).toBe('Plain body.');
	});

	it('wraps block children in a div, not a paragraph', () => {
		const { container } = render(
			<Card title="Audit">
				<ul>
					<li>Scope</li>
				</ul>
			</Card>,
		);
		const body = container.querySelector('.px-card__body');
		expect(body?.tagName).toBe('DIV');
		expect(body?.querySelector('ul')).not.toBeNull();
	});
});

describe('SectionHead', () => {
	it('renders an h2 by default, with eyebrow and lead around it', () => {
		const { container } = render(
			<SectionHead eyebrow="How we work" title="Four terms" lead="One team." />,
		);
		const heading = screen.getByRole('heading', {
			level: 2,
			name: 'Four terms',
		});
		expect(heading).toBeDefined();
		const texts = [...container.querySelectorAll('.px-sectionhead > *')].map(
			(el) => el.textContent,
		);
		expect(texts).toEqual(['How we work', 'Four terms', 'One team.']);
	});

	it('leaves out the eyebrow and lead when not given', () => {
		const { container } = render(<SectionHead title="Contact" />);
		expect(container.querySelector('.px-sectionhead__eyebrow')).toBeNull();
		expect(container.querySelector('.px-sectionhead__lead')).toBeNull();
	});

	it('sets the heading level and id from props', () => {
		render(<SectionHead as="h1" id="about" title="About us" />);
		const heading = screen.getByRole('heading', { level: 1, name: 'About us' });
		expect(heading.id).toBe('about');
	});

	it('is not a landmark, so it can sit at page level', () => {
		const { container } = render(<SectionHead title="Contact" />);
		expect(container.querySelector('header')).toBeNull();
	});

	it('centres its text on request', () => {
		const { container } = render(
			<SectionHead title="Contact" align="center" />,
		);
		expect(container.querySelector('.px-sectionhead--center')).not.toBeNull();
	});
});

describe('Steps', () => {
	const items = [
		{ title: 'Listen', text: 'We learn the problem.' },
		{ title: 'Build' },
	];

	it('is an ordered list with one item per step', () => {
		render(<Steps items={items} />);
		expect(screen.getByRole('list')).toBeDefined();
		expect(screen.getAllByRole('listitem')).toHaveLength(2);
		expect(document.querySelector('ol')).not.toBeNull();
	});

	it('numbers the steps with a two-digit label hidden from assistive tech', () => {
		const { container } = render(<Steps items={items} />);
		const labels = [...container.querySelectorAll('.px-steps__label')];
		expect(labels.map((l) => l.textContent)).toEqual(['01', '02']);
		expect(labels.every((l) => l.getAttribute('aria-hidden') === 'true')).toBe(
			true,
		);
	});

	it('shows the text only when given', () => {
		const { container } = render(<Steps items={items} />);
		expect(container.querySelectorAll('.px-steps__text')).toHaveLength(1);
	});

	it('lays out in a column by default and in a row on request', () => {
		const { container, rerender } = render(<Steps items={items} />);
		expect(container.querySelector('.px-steps--row')).toBeNull();
		rerender(<Steps items={items} layout="row" />);
		expect(container.querySelector('.px-steps--row')).not.toBeNull();
	});

	it('draws dividers only on request, in both layouts', () => {
		const { container, rerender } = render(<Steps items={items} />);
		expect(container.querySelector('.px-steps--divided')).toBeNull();
		for (const layout of ['column', 'row'] as const) {
			rerender(<Steps items={items} layout={layout} divided />);
			const list = container.querySelector('.px-steps--divided');
			expect(list?.classList.contains('px-steps--row')).toBe(layout === 'row');
		}
		// Lines are CSS borders: nothing is added for a screen reader to meet.
		expect(screen.getAllByRole('listitem')).toHaveLength(2);
		expect(screen.queryByRole('separator')).toBeNull();
	});

	it('takes an accessible name from label', () => {
		render(<Steps items={items} label="How we work" />);
		expect(screen.getByRole('list', { name: 'How we work' })).toBeDefined();
	});
});

describe('Formula', () => {
	it('turns ^n into superscripts and keeps the rest as text', () => {
		const { container } = render(
			<Formula
				expression="x^3 + 2x^2 - 1"
				label="x cubed plus 2 x squared minus 1"
			/>,
		);
		const sups = [...container.querySelectorAll('sup')].map(
			(s) => s.textContent,
		);
		expect(sups).toEqual(['3', '2']);
		expect(container.textContent).toBe('x3 + 2x2 - 1');
	});

	it('reads as one image with the text alternative, hiding the visual copy', () => {
		render(<Formula expression="x^2" label="x squared" />);
		const img = screen.getByRole('img', { name: 'x squared' });
		expect(img.querySelector('[aria-hidden="true"]')).not.toBeNull();
	});

	it('accepts braces for longer or negative exponents', () => {
		const { container } = render(
			<Formula
				expression="x^{-1} + x^{10}"
				label="x to the minus 1 plus x to the 10"
			/>,
		);
		const sups = [...container.querySelectorAll('sup')].map(
			(s) => s.textContent,
		);
		expect(sups).toEqual(['-1', '10']);
	});

	it('leaves a caret that is not followed by an exponent as text', () => {
		const { container } = render(
			<Formula expression="a ^ b" label="a caret b" />,
		);
		expect(container.querySelector('sup')).toBeNull();
		expect(container.textContent).toBe('a ^ b');
	});

	it('colours a term with [text]{tone}, keeping its superscript', () => {
		const { container } = render(
			<Formula
				expression="p(x) = [x^3]{quaternary} + [2x^2]{tertiary} - 1"
				label="p of x equals x cubed plus 2 x squared minus 1"
			/>,
		);
		const terms = [...container.querySelectorAll('.px-formula__term')];
		expect(terms.map((t) => t.textContent)).toEqual(['x3', '2x2']);
		expect(
			terms.map((t) => (t as HTMLElement).style.getPropertyValue('--px-tone')),
		).toEqual([
			'var(--color-accent-quaternary)',
			'var(--color-accent-tertiary)',
		]);
		expect(terms[0]?.querySelector('sup')?.textContent).toBe('3');
		// An equation: the grid's gap spaces the sides, and each operator is glued to its term.
		expect(container.textContent).toBe('p(x)=x3 +\u00a02x2 -\u00a01');
	});

	it('leaves markup with an unknown tone as plain text', () => {
		const { container } = render(
			<Formula expression="[x]{pink} + 1" label="x plus 1" />,
		);
		expect(container.querySelector('.px-formula__term')).toBeNull();
		expect(container.textContent).toBe('[x]{pink} + 1');
	});

	it.each([
		['unclosed exponent braces', '^{'.repeat(50000)],
		['unclosed term brackets', '['.repeat(50000)],
		['brackets closed but no tone', '[x]'.repeat(20000)],
		['bracket then brace repeated', '[\\'.repeat(50000)],
	])('stays linear on hostile input: %s', (_name, expression) => {
		const start = performance.now();
		const { container } = render(<Formula expression={expression} label="x" />);
		expect(performance.now() - start).toBeLessThan(1000);
		expect(container.textContent).toBe(expression);
	});

	it('reads the same text however the markup is split', () => {
		const { container } = render(
			<Formula expression="a^{12}[b]{primary}^2c" label="x" />,
		);
		expect(container.textContent).toBe('a12b2c');
		expect(container.querySelectorAll('sup')).toHaveLength(2);
	});

	it('is inline by default and a block panel on request', () => {
		const { container, rerender } = render(
			<Formula expression="x" label="x" />,
		);
		expect(container.querySelector('.px-formula--block')).toBeNull();
		rerender(<Formula expression="x" label="x" block />);
		expect(container.querySelector('.px-formula--block')).not.toBeNull();
	});

	describe('equation', () => {
		const parts = (container: HTMLElement) =>
			[...container.querySelectorAll('.px-formula__part')].map(
				(p) => p.textContent,
			);

		it('puts the left side, "=" and the right side in their own columns', () => {
			const { container } = render(
				<Formula
					block
					expression="Escapes = Vulnerabilities found − Vulnerabilities fixed before release"
					label="Escapes equals vulnerabilities found minus vulnerabilities fixed before release"
				/>,
			);
			const equation = container.querySelector('.px-formula__equation');
			expect(equation).not.toBeNull();
			expect(
				[...(equation?.children ?? [])].map((c) => [
					c.className,
					c.textContent,
				]),
			).toEqual([
				['px-formula__lhs', 'Escapes'],
				['px-formula__equals', '='],
				[
					'px-formula__rhs',
					'Vulnerabilities found −\u00a0Vulnerabilities fixed before release',
				],
			]);
		});

		it('breaks the right side only between terms, at its operators', () => {
			const { container } = render(
				<Formula
					expression="R = Threat · Vulnerability · Impact · (1 − Control)"
					label="R equals threat times vulnerability times impact times one minus control"
				/>,
			);
			expect(parts(container)).toEqual([
				'Threat',
				'·\u00a0Vulnerability',
				'·\u00a0Impact',
				'·\u00a0(1 − Control)',
			]);
			const group = container.querySelectorAll('.px-formula__part')[3];
			expect(group?.classList.contains('px-formula__part--group')).toBe(true);
		});

		it('keeps a term in brackets on one line wherever it is', () => {
			const { container } = render(
				<Formula
					expression="E = Permissions · Autonomy · Sensitivity · (1 − Review)"
					label="E"
				/>,
			);
			const groups = [
				...container.querySelectorAll('.px-formula__part--group'),
			].map((g) => g.textContent);
			expect(groups).toEqual(['·\u00a0(1 − Review)']);
		});

		it('splits at the first "=" outside brackets only', () => {
			const { container } = render(
				<Formula expression="P(x) = f(a = b) = c" label="P of x" />,
			);
			expect(container.querySelector('.px-formula__lhs')?.textContent).toBe(
				'P(x)',
			);
			expect(container.querySelector('.px-formula__rhs')?.textContent).toBe(
				'f(a = b) = c',
			);
		});

		it('keeps tones and superscripts on both sides', () => {
			const { container } = render(
				<Formula
					expression="[p]{primary}(x) = [x^3]{quaternary} + x^2 + [1]{primary}"
					label="p of x equals x cubed plus x squared plus 1"
				/>,
			);
			expect(container.querySelectorAll('.px-formula__term')).toHaveLength(3);
			expect(
				[...container.querySelectorAll('sup')].map((s) => s.textContent),
			).toEqual(['3', '2']);
			expect(parts(container)).toEqual(['x3', '+\u00a0x2', '+\u00a01']);
		});

		it('still reads as one image with the label', () => {
			render(<Formula expression="Gap = In scope − Verified" label="Gap" />);
			const img = screen.getByRole('img', { name: 'Gap' });
			expect(
				img.querySelector('[aria-hidden="true"] .px-formula__equation'),
			).not.toBeNull();
		});

		it.each([
			['no "="', 'x^3 + 2x^2 - 1'],
			['"=" without spaces', 'a=b'],
			['an empty right side', 'x = '],
			['an empty left side', ' = x'],
			['"=" only inside brackets', 'f(a = b)'],
		])('renders as before with %s', (_name, expression) => {
			const { container } = render(
				<Formula expression={expression} label="x" />,
			);
			expect(container.querySelector('.px-formula__equation')).toBeNull();
		});
	});
});

describe('CodeBlock', () => {
	const code = 'pnpm add @polinom-io/px-ds-react\n  --save-exact';
	const copy = {
		label: 'Copy',
		copiedLabel: 'Copied',
		failedLabel: 'Could not copy',
	};

	afterEach(() => {
		vi.useRealTimers();
		vi.unstubAllGlobals();
	});

	it('keeps the code as written, in a named region you can focus to scroll', () => {
		const { container } = render(<CodeBlock label="Install" code={code} />);
		const region = screen.getByRole('region', { name: 'Install' });
		expect(region.getAttribute('tabindex')).toBe('0');
		expect(container.querySelector('pre > code')?.textContent).toBe(code);
	});

	it('is a bare code element inline, with no region', () => {
		const { container } = render(<CodeBlock inline code="px-card" />);
		expect(container.querySelector('code.px-code')?.textContent).toBe(
			'px-card',
		);
		expect(container.querySelector('pre')).toBeNull();
		expect(screen.queryByRole('region')).toBeNull();
	});

	it('has no copy button unless copy strings are given', () => {
		render(<CodeBlock label="Install" code={code} />);
		expect(screen.queryByRole('button')).toBeNull();
	});

	it('shows the copy button only after hydration, so no dead control is sent', () => {
		const html = renderToString(
			<CodeBlock label="Install" code={code} copy={copy} />,
		);
		expect(html).not.toContain('<button');
		render(<CodeBlock label="Install" code={code} copy={copy} />);
		expect(screen.getByRole('button', { name: 'Copy' })).toBeDefined();
	});

	it('copies the code and says so in a status line', async () => {
		const writeText = vi.fn().mockResolvedValue(undefined);
		vi.stubGlobal('navigator', { clipboard: { writeText } });
		render(<CodeBlock label="Install" code={code} copy={copy} />);
		const status = screen.getByRole('status');
		expect(status.textContent).toBe('');
		await act(async () => {
			fireEvent.click(screen.getByRole('button', { name: 'Copy' }));
		});
		expect(writeText).toHaveBeenCalledWith(code);
		expect(status.textContent).toBe('Copied');
	});

	it('clears the status after a few seconds', async () => {
		vi.useFakeTimers();
		vi.stubGlobal('navigator', {
			clipboard: { writeText: vi.fn().mockResolvedValue(undefined) },
		});
		render(<CodeBlock label="Install" code={code} copy={copy} />);
		await act(async () => {
			fireEvent.click(screen.getByRole('button', { name: 'Copy' }));
		});
		expect(screen.getByRole('status').textContent).toBe('Copied');
		await act(async () => {
			vi.advanceTimersByTime(3500);
		});
		expect(screen.getByRole('status').textContent).toBe('');
	});

	it('says so when the browser refuses to copy', async () => {
		vi.stubGlobal('navigator', {
			clipboard: { writeText: vi.fn().mockRejectedValue(new Error('denied')) },
		});
		render(<CodeBlock label="Install" code={code} copy={copy} />);
		await act(async () => {
			fireEvent.click(screen.getByRole('button', { name: 'Copy' }));
		});
		expect(screen.getByRole('status').textContent).toBe('Could not copy');
	});

	it('says so when there is no clipboard at all', async () => {
		vi.stubGlobal('navigator', {});
		render(<CodeBlock label="Install" code={code} copy={copy} />);
		await act(async () => {
			fireEvent.click(screen.getByRole('button', { name: 'Copy' }));
		});
		expect(screen.getByRole('status').textContent).toBe('Could not copy');
	});

	it('keeps the button name constant, so the status carries the result', async () => {
		vi.stubGlobal('navigator', {
			clipboard: { writeText: vi.fn().mockResolvedValue(undefined) },
		});
		render(<CodeBlock label="Install" code={code} copy={copy} />);
		await act(async () => {
			fireEvent.click(screen.getByRole('button', { name: 'Copy' }));
		});
		expect(screen.getByRole('button', { name: 'Copy' })).toBeDefined();
	});
});

describe('SkipLink', () => {
	it('is a link to #main by default', () => {
		render(<SkipLink>Skip to content</SkipLink>);
		const link = screen.getByRole('link', { name: 'Skip to content' });
		expect(link.getAttribute('href')).toBe('#main');
	});

	it('takes another target', () => {
		render(<SkipLink href="#content">Skip</SkipLink>);
		expect(screen.getByRole('link').getAttribute('href')).toBe('#content');
	});
});

describe.each(ways(siteHeaderScript))('SiteHeader %s', (_, mount) => {
	const links = [
		{ label: 'Approach', href: '/approach', current: true },
		{ label: 'Contact', href: '/contact' },
	];
	const header = (
		<SiteHeader
			brand={<a href="/">Polinom.io</a>}
			links={links}
			actions={<span>Actions</span>}
		/>
	);

	it('has a banner landmark and a labelled nav with every link', () => {
		mount(header);
		expect(screen.getByRole('banner')).toBeDefined();
		const nav = screen.getByRole('navigation', { name: 'Main' });
		expect(nav.querySelectorAll('a')).toHaveLength(2);
	});

	it('marks the current page with aria-current', () => {
		mount(header);
		expect(
			screen
				.getByRole('link', { name: 'Approach' })
				.getAttribute('aria-current'),
		).toBe('page');
		expect(
			screen
				.getByRole('link', { name: 'Contact' })
				.getAttribute('aria-current'),
		).toBeNull();
	});

	it('renders without a brand, for a brand passed as an Astro slot', () => {
		mount(<SiteHeader links={links} />);
		expect(document.querySelector('.px-siteheader__brand')).toBeNull();
		expect(screen.getByRole('banner')).toBeDefined();
	});

	it('uses the given nav label', () => {
		mount(<SiteHeader brand="x" links={links} navLabel="Principal" />);
		expect(screen.getByRole('navigation', { name: 'Principal' })).toBeDefined();
	});

	it('renders the links and no menu button on the server', () => {
		const html = renderToString(header);
		expect(html).toContain('href="/approach"');
		expect(html).not.toContain('aria-expanded');
	});

	it('shows a closed Menu button once enhanced, tied to the nav', () => {
		mount(header);
		const button = screen.getByRole('button', { name: /^Menu/ });
		expect(button.getAttribute('aria-expanded')).toBe('false');
		const nav = screen.getByRole('navigation', { name: 'Main' });
		expect(button.getAttribute('aria-controls')).toBe(nav.id);
	});

	it('uses the given menu label', () => {
		mount(<SiteHeader brand="x" links={links} menuLabel="Menú" />);
		expect(screen.getByRole('button', { name: /^Menú/ })).toBeDefined();
	});

	it('opens and closes with the button', () => {
		mount(header);
		const button = screen.getByRole('button', { name: /^Menu/ });
		fireEvent.click(button);
		expect(button.getAttribute('aria-expanded')).toBe('true');
		fireEvent.click(button);
		expect(button.getAttribute('aria-expanded')).toBe('false');
	});

	it('closes on Escape and returns focus to the button', () => {
		mount(header);
		const button = screen.getByRole('button', { name: /^Menu/ });
		fireEvent.click(button);
		screen.getByRole('link', { name: 'Contact' }).focus();
		fireEvent.keyDown(screen.getByRole('link', { name: 'Contact' }), {
			key: 'Escape',
		});
		expect(button.getAttribute('aria-expanded')).toBe('false');
		expect(document.activeElement).toBe(button);
	});

	it('closes when a link is activated', () => {
		mount(header);
		const button = screen.getByRole('button', { name: /^Menu/ });
		fireEvent.click(button);
		fireEvent.click(screen.getByRole('link', { name: 'Contact' }));
		expect(button.getAttribute('aria-expanded')).toBe('false');
	});

	it('closes when focus leaves the header', () => {
		mount(header);
		const button = screen.getByRole('button', { name: /^Menu/ });
		fireEvent.click(button);
		fireEvent.blur(screen.getByRole('link', { name: 'Contact' }), {
			relatedTarget: document.body,
		});
		expect(button.getAttribute('aria-expanded')).toBe('false');
	});

	it('stays open while focus moves inside the header', () => {
		mount(header);
		const button = screen.getByRole('button', { name: /^Menu/ });
		fireEvent.click(button);
		fireEvent.blur(button, {
			relatedTarget: screen.getByRole('link', { name: 'Contact' }),
		});
		expect(button.getAttribute('aria-expanded')).toBe('true');
	});

	it('closes when the window grows to the wide layout', () => {
		let onChange: ((e: { matches: boolean }) => void) | undefined;
		vi.stubGlobal('matchMedia', () => ({
			matches: false,
			addEventListener: (_: string, fn: typeof onChange) => {
				onChange = fn;
			},
			removeEventListener: () => {},
		}));
		mount(header);
		const button = screen.getByRole('button', { name: /^Menu/ });
		fireEvent.click(button);
		act(() => onChange?.({ matches: true }));
		expect(button.getAttribute('aria-expanded')).toBe('false');
		vi.unstubAllGlobals();
	});
});

describe('SiteHeader layout options', () => {
	it('is full width on the default surface unless asked otherwise', () => {
		const { container, rerender } = render(<SiteHeader brand="Polinom.io" />);
		const header = () => container.querySelector('header');
		expect(header()?.className).toBe('px-siteheader');
		rerender(<SiteHeader brand="Polinom.io" contained surface="page" />);
		expect(header()?.classList.contains('px-siteheader--contained')).toBe(true);
		expect(header()?.classList.contains('px-siteheader--page')).toBe(true);
	});
});

describe('SiteFooter', () => {
	const links = [
		{ label: 'Privacy', href: '/privacy', current: true },
		{ label: 'Contact', href: '/contact' },
	];

	it('renders without a brand, for a brand passed as an Astro slot', () => {
		const { container } = render(
			<SiteFooter links={links} legal="© 2026 Polinom.io" />,
		);
		expect(container.querySelector('.px-sitefooter__brand')).toBeNull();
		expect(screen.getByRole('contentinfo').textContent).toContain(
			'© 2026 Polinom.io',
		);
	});

	it('has a contentinfo landmark with the brand and the legal line', () => {
		render(
			<SiteFooter
				brand={<a href="/">Polinom.io</a>}
				links={links}
				legal="© 2026 Polinom.io"
			/>,
		);
		const footer = screen.getByRole('contentinfo');
		expect(footer.textContent).toContain('Polinom.io');
		expect(footer.textContent).toContain('© 2026 Polinom.io');
	});

	it('has a labelled nav with every link and marks the current page', () => {
		render(<SiteFooter brand="x" links={links} />);
		const nav = screen.getByRole('navigation', { name: 'Footer' });
		expect(nav.querySelectorAll('a')).toHaveLength(2);
		expect(
			screen
				.getByRole('link', { name: 'Privacy' })
				.getAttribute('aria-current'),
		).toBe('page');
		expect(
			screen
				.getByRole('link', { name: 'Contact' })
				.getAttribute('aria-current'),
		).toBeNull();
	});

	it('uses the given nav label', () => {
		render(<SiteFooter brand="x" links={links} navLabel="Pie de página" />);
		expect(
			screen.getByRole('navigation', { name: 'Pie de página' }),
		).toBeDefined();
	});

	it('leaves out the nav and the legal line when not given', () => {
		const { container } = render(<SiteFooter brand="x" />);
		expect(container.querySelector('nav')).toBeNull();
		expect(container.querySelector('.px-sitefooter__legal')).toBeNull();
	});

	it('is full width on the sunken surface unless asked otherwise', () => {
		const { container, rerender } = render(<SiteFooter brand="Polinom.io" />);
		const footer = () => container.querySelector('footer');
		expect(footer()?.className).toBe('px-sitefooter');
		rerender(<SiteFooter brand="Polinom.io" contained surface="page" />);
		expect(footer()?.classList.contains('px-sitefooter--contained')).toBe(true);
		expect(footer()?.classList.contains('px-sitefooter--page')).toBe(true);
	});
});

describe.each(ways(themeToggleScript))('ThemeToggle %s', (_, mount) => {
	const stubSystem = (dark: boolean) =>
		vi.stubGlobal('matchMedia', (query: string) => ({
			matches: query.includes('dark') ? dark : false,
			addEventListener: () => {},
			removeEventListener: () => {},
		}));

	afterEach(() => {
		localStorage.clear();
		document.documentElement.removeAttribute('data-mode');
		vi.unstubAllGlobals();
	});

	it('renders no button on the server, only a box of the same size', () => {
		const html = renderToString(<ThemeToggle />);
		expect(html).not.toContain('<button');
		expect(html).toContain('px-themetoggle');
	});

	it('shows a button named "Dark mode", not pressed while the system is light', () => {
		stubSystem(false);
		mount(<ThemeToggle />);
		const button = screen.getByRole('button', { name: 'Dark mode' });
		expect(button.getAttribute('aria-pressed')).toBe('false');
	});

	it('is pressed while the system is dark and nothing is stored', () => {
		stubSystem(true);
		mount(<ThemeToggle />);
		expect(
			screen
				.getByRole('button', { name: 'Dark mode' })
				.getAttribute('aria-pressed'),
		).toBe('true');
	});

	it('sets the opposite mode, stores it and applies it to <html>', () => {
		stubSystem(false);
		mount(<ThemeToggle />);
		const button = screen.getByRole('button', { name: 'Dark mode' });
		fireEvent.click(button);
		expect(document.documentElement.getAttribute('data-mode')).toBe('dark');
		expect(localStorage.getItem('px-mode')).toBe('dark');
		expect(button.getAttribute('aria-pressed')).toBe('true');
		fireEvent.click(button);
		expect(document.documentElement.getAttribute('data-mode')).toBe('light');
		expect(localStorage.getItem('px-mode')).toBe('light');
		expect(button.getAttribute('aria-pressed')).toBe('false');
	});

	it('starts from the stored choice, even against the system', () => {
		stubSystem(false);
		localStorage.setItem('px-mode', 'dark');
		mount(<ThemeToggle />);
		expect(
			screen
				.getByRole('button', { name: 'Dark mode' })
				.getAttribute('aria-pressed'),
		).toBe('true');
	});

	it('ignores an unknown stored value', () => {
		stubSystem(false);
		localStorage.setItem('px-mode', 'sepia');
		mount(<ThemeToggle />);
		expect(
			screen
				.getByRole('button', { name: 'Dark mode' })
				.getAttribute('aria-pressed'),
		).toBe('false');
	});

	it('follows a choice made in another tab', () => {
		stubSystem(false);
		mount(<ThemeToggle />);
		act(() => {
			window.dispatchEvent(
				new StorageEvent('storage', { key: 'px-mode', newValue: 'dark' }),
			);
		});
		expect(document.documentElement.getAttribute('data-mode')).toBe('dark');
		expect(
			screen
				.getByRole('button', { name: 'Dark mode' })
				.getAttribute('aria-pressed'),
		).toBe('true');
	});

	it('takes a translated label and another storage key', () => {
		stubSystem(false);
		mount(<ThemeToggle label="Modo oscuro" storageKey="site-mode" />);
		fireEvent.click(screen.getByRole('button', { name: 'Modo oscuro' }));
		expect(localStorage.getItem('site-mode')).toBe('dark');
	});

	it('still works when storage is blocked', () => {
		stubSystem(false);
		vi.spyOn(Storage.prototype, 'setItem').mockImplementation(() => {
			throw new Error('blocked');
		});
		mount(<ThemeToggle />);
		const button = screen.getByRole('button', { name: 'Dark mode' });
		fireEvent.click(button);
		expect(document.documentElement.getAttribute('data-mode')).toBe('dark');
		vi.restoreAllMocks();
	});
});

describe('themeInitScript', () => {
	afterEach(() => {
		localStorage.clear();
		document.documentElement.removeAttribute('data-mode');
	});

	it('applies a stored mode before first paint', () => {
		localStorage.setItem('px-mode', 'dark');
		new Function(themeInitScript)();
		expect(document.documentElement.getAttribute('data-mode')).toBe('dark');
	});

	it('leaves data-mode off when nothing valid is stored', () => {
		localStorage.setItem('px-mode', 'sepia');
		new Function(themeInitScript)();
		expect(document.documentElement.hasAttribute('data-mode')).toBe(false);
	});

	it('does not throw when storage is blocked', () => {
		vi.spyOn(Storage.prototype, 'getItem').mockImplementation(() => {
			throw new Error('blocked');
		});
		expect(() => new Function(themeInitScript)()).not.toThrow();
		vi.restoreAllMocks();
	});
});

describe('LanguageToggle', () => {
	const toggle = (
		<LanguageToggle href="/en/" lang="en" name="English">
			EN
		</LanguageToggle>
	);

	it('is a link to the other language, named from its visible code', () => {
		render(toggle);
		const link = screen.getByRole('link', { name: 'EN, English' });
		expect(link.getAttribute('href')).toBe('/en/');
		expect(link.textContent?.startsWith('EN')).toBe(true);
	});

	it('sets lang and hreflang to the target language', () => {
		render(toggle);
		const link = screen.getByRole('link');
		expect(link.getAttribute('lang')).toBe('en');
		expect(link.getAttribute('hreflang')).toBe('en');
	});

	it('hides an optional flag from assistive technology', () => {
		const { container } = render(
			<LanguageToggle href="/es/" lang="es" name="Español" flag={<svg />}>
				ES
			</LanguageToggle>,
		);
		expect(container.querySelector('[aria-hidden="true"] svg')).not.toBeNull();
		expect(screen.getByRole('link', { name: 'ES, Español' })).toBeDefined();
	});
});

describe('Flag', () => {
	it('is decorative by default, 3:2 and 16 high', () => {
		const { container } = render(<Flag country="CL" />);
		const svg = container.querySelector('svg')!;
		expect(svg.getAttribute('aria-hidden')).toBe('true');
		expect(svg.getAttribute('role')).toBeNull();
		expect([svg.getAttribute('width'), svg.getAttribute('height')]).toEqual([
			'24',
			'16',
		]);
		expect(svg.querySelectorAll('path')).toHaveLength(4);
	});

	it('is a named image when it gets a label', () => {
		render(<Flag country="GB" size={24} label="United Kingdom" />);
		const img = screen.getByRole('img', { name: 'United Kingdom' });
		expect(img.getAttribute('aria-hidden')).toBeNull();
		expect(img.getAttribute('width')).toBe('36');
	});
});

describe('hydrate={false}: server HTML for the scripts', () => {
	const stubSystem = (dark: boolean) =>
		vi.stubGlobal('matchMedia', () => ({
			matches: dark,
			addEventListener: () => {},
			removeEventListener: () => {},
		}));
	const mountHtml = (el: ReactElement) =>
		render(
			// biome-ignore lint/security/noDangerouslySetInnerHtml: our own server markup.
			<div dangerouslySetInnerHTML={{ __html: renderToStaticMarkup(el) }} />,
		).container;

	afterEach(() => {
		localStorage.clear();
		document.documentElement.removeAttribute('data-mode');
		vi.unstubAllGlobals();
	});

	it('ThemeToggle: a real button that is not ready until the script runs', () => {
		stubSystem(true);
		const button = mountHtml(<ThemeToggle hydrate={false} />).querySelector(
			'button',
		);
		expect(button?.getAttribute('aria-label')).toBe('Dark mode');
		expect(button?.hasAttribute('data-ready')).toBe(false);
		runScript(themeToggleScript);
		expect(button?.hasAttribute('data-ready')).toBe(true);
		expect(button?.getAttribute('aria-pressed')).toBe('true');
	});

	it('ThemeToggle: running the script twice does not flip the mode twice', () => {
		stubSystem(false);
		mountHtml(<ThemeToggle hydrate={false} />);
		runScript(themeToggleScript);
		runScript(themeToggleScript);
		fireEvent.click(screen.getByRole('button'));
		expect(document.documentElement.getAttribute('data-mode')).toBe('dark');
	});

	it('ThemeToggle: two buttons on a page stay in step', () => {
		stubSystem(false);
		mountHtml(
			<>
				<ThemeToggle hydrate={false} label="Top" />
				<ThemeToggle hydrate={false} label="Bottom" />
			</>,
		);
		runScript(themeToggleScript);
		fireEvent.click(screen.getByRole('button', { name: 'Top' }));
		expect(
			screen
				.getByRole('button', { name: 'Bottom' })
				.getAttribute('aria-pressed'),
		).toBe('true');
	});

	it('SiteHeader: the links are there and the menu layout is off until the script runs', () => {
		const header = mountHtml(
			<SiteHeader
				hydrate={false}
				brand="x"
				links={[{ label: 'Contact', href: '/contact' }]}
			/>,
		).querySelector('header');
		expect(header?.querySelector('a')?.getAttribute('href')).toBe('/contact');
		expect(header?.hasAttribute('data-enhanced')).toBe(false);
		runScript(siteHeaderScript);
		runScript(siteHeaderScript);
		expect(header?.hasAttribute('data-enhanced')).toBe(true);
		const button = screen.getByRole('button', { name: 'Menu' });
		fireEvent.click(button);
		expect(button.getAttribute('aria-expanded')).toBe('true');
		expect(header?.hasAttribute('data-open')).toBe(true);
	});

	it('the scripts leave components that React hydrates alone', () => {
		stubSystem(false);
		render(
			<SiteHeader
				brand="x"
				links={[{ label: 'Contact', href: '/contact' }]}
				actions={<ThemeToggle />}
			/>,
		);
		runScript(themeToggleScript);
		runScript(siteHeaderScript);
		expect(
			screen
				.getByRole('button', { name: 'Dark mode' })
				.hasAttribute('data-ready'),
		).toBe(false);
		fireEvent.click(screen.getByRole('button', { name: 'Dark mode' }));
		expect(document.documentElement.getAttribute('data-mode')).toBe('dark');
		fireEvent.click(screen.getByRole('button', { name: 'Menu' }));
		expect(
			screen
				.getByRole('button', { name: 'Menu' })
				.getAttribute('aria-expanded'),
		).toBe('true');
	});

	it('the scripts are safe inside a <script> element and find markup parsed after them', () => {
		stubSystem(false);
		for (const script of [themeToggleScript, siteHeaderScript]) {
			expect(script).not.toContain('</');
			expect(script).not.toContain('<!--');
		}
		vi.spyOn(document, 'readyState', 'get').mockReturnValue('loading');
		runScript(themeToggleScript);
		const button = mountHtml(<ThemeToggle hydrate={false} />).querySelector(
			'button',
		);
		document.dispatchEvent(new Event('DOMContentLoaded'));
		expect(button?.hasAttribute('data-ready')).toBe(true);
		vi.restoreAllMocks();
	});
});

describe('Prose', () => {
	it('keeps the rendered HTML as it is, in the variant asked for', () => {
		const html = '<h5>Deep</h5><p>Text <a href="/a">link</a></p>';
		const prose = (variant?: 'default' | 'compact') =>
			renderToStaticMarkup(
				<Prose variant={variant}>
					{/* biome-ignore lint/security/noDangerouslySetInnerHtml: fixed test markup, as a Markdown step gives it. */}
					<div dangerouslySetInnerHTML={{ __html: html }} />
				</Prose>,
			);
		expect(prose()).toBe(`<div class="px-prose"><div>${html}</div></div>`);
		expect(prose('compact')).toBe(
			`<div class="px-prose px-prose--compact"><div>${html}</div></div>`,
		);
	});
});

describe('ArticleCard', () => {
	it('has one link, named by the title alone, inside the heading', () => {
		render(
			<ArticleCard
				title="Pricing"
				href="/p"
				date={{ iso: '2026-12-25', label: '25-12-2026' }}
				meta="4 min"
				excerpt="Short."
			/>,
		);
		const link = screen.getByRole('link', { name: 'Pricing' });
		expect(screen.getAllByRole('link')).toHaveLength(1);
		expect(link.getAttribute('href')).toBe('/p');
		expect(link.parentElement?.tagName).toBe('H2');
		const time = screen.getByText('25-12-2026');
		expect(time.tagName).toBe('TIME');
		expect(time.getAttribute('datetime')).toBe('2026-12-25');
	});

	it('leaves out what it is not given, the tone included', () => {
		const { container } = render(
			<ArticleCard title="Pricing" href="/p" as="h3" />,
		);
		expect(container.innerHTML).toBe(
			'<article class="px-articlecard"><div class="px-articlecard__text"><h3 class="px-articlecard__title"><a class="px-articlecard__link" href="/p">Pricing</a></h3></div></article>',
		);
	});

	it('puts the dot only between a date and a meta', () => {
		const date = { iso: '2026-12-25', label: '25-12-2026' };
		const html = (el: ReactElement) => renderToStaticMarkup(el);
		expect(
			html(<ArticleCard title="a" href="/" date={date} meta="News" />),
		).toContain('<span aria-hidden="true">·</span>');
		expect(html(<ArticleCard title="a" href="/" date={date} />)).not.toContain(
			'·',
		);
		expect(html(<ArticleCard title="a" href="/" meta="News" />)).not.toContain(
			'·',
		);
	});
});

describe('ContactPanel', () => {
	const panel = (props: { note?: string; as?: 'h2' | 'h3' } = {}) => (
		<ContactPanel
			title="Let's talk"
			email="first.last@example.com"
			actionLabel="Book a call"
			actionHref="/call"
			{...props}
		/>
	);

	it('is a region named by its heading', () => {
		render(panel());
		const region = screen.getByRole('region', { name: "Let's talk" });
		expect(region.tagName).toBe('SECTION');
		expect(screen.getByRole('heading', { level: 2 }).textContent).toBe(
			"Let's talk",
		);
	});

	it('links the address as typed, and has one action', () => {
		render(panel({ as: 'h3' }));
		const [email, action] = screen.getAllByRole('link');
		expect(email?.textContent).toBe('first.last@example.com');
		expect(email?.getAttribute('href')).toBe('mailto:first.last@example.com');
		expect(action?.textContent).toBe('Book a call');
		expect(action?.getAttribute('href')).toBe('/call');
		expect(screen.getByRole('heading', { level: 3 })).toBeTruthy();
	});

	it('lets the address wrap only before @ and dots', () => {
		const { container } = render(panel());
		expect(
			container.querySelector('.px-contactpanel__email span')?.innerHTML,
		).toBe('first<wbr>.last<wbr>@example<wbr>.com');
	});

	it('leaves out the note when there is none', () => {
		const { container, rerender } = render(panel());
		const note = () => container.querySelector('.px-contactpanel__note');
		expect(note()).toBeNull();
		rerender(panel({ note: 'Mon to Fri' }));
		expect(note()?.textContent).toBe('Mon to Fri');
	});
});

describe('EmptyState', () => {
	it('has an h1 at page size and an h2 inline, unless told otherwise', () => {
		const level = (el: ReactElement) =>
			/<(h\d)/.exec(renderToStaticMarkup(el))?.[1];
		expect(
			level(<EmptyState variant="not-found" title="a" size="page" />),
		).toBe('h1');
		expect(level(<EmptyState variant="not-found" title="a" />)).toBe('h2');
		expect(
			level(<EmptyState variant="not-found" title="a" size="page" as="h2" />),
		).toBe('h2');
	});

	it('takes its icon from the variant, and hides it from screen readers', () => {
		const path = (
			variant:
				| 'not-found'
				| 'no-results'
				| 'first-use'
				| 'no-permission'
				| 'error',
		) => {
			const { container, unmount } = render(
				<EmptyState variant={variant} title="a" />,
			);
			expect(container.querySelector('svg')?.closest('[aria-hidden]')).not.toBe(
				null,
			);
			const d = container.querySelector('path')?.getAttribute('d');
			unmount();
			return d;
		};
		expect(path('not-found')).toBe(path('no-results'));
		const others = [
			'first-use',
			'no-permission',
			'error',
			'not-found',
		] as const;
		expect(new Set(others.map(path)).size).toBe(4);
	});

	it('takes another icon, or none', () => {
		const { container, rerender } = render(
			<EmptyState variant="error" title="a" icon={<i data-testid="own" />} />,
		);
		expect(screen.getByTestId('own').closest('[aria-hidden]')).not.toBeNull();
		expect(container.querySelector('svg')).toBeNull();
		rerender(<EmptyState variant="error" title="a" showIcon={false} />);
		expect(container.querySelector('.px-emptystate__icon')).toBeNull();
	});

	it('leaves out the text and the actions it is not given', () => {
		expect(
			renderToStaticMarkup(
				<EmptyState variant="first-use" title="Nothing yet" showIcon={false} />,
			),
		).toBe(
			'<div class="px-emptystate"><h2 class="px-emptystate__title">Nothing yet</h2></div>',
		);
	});
});
