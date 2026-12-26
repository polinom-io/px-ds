import type { ReactElement } from 'react';
import {
	Alert,
	ArticleCard,
	Avatar,
	Badge,
	Button,
	Card,
	Checkbox,
	CodeBlock,
	ContactPanel,
	CurveDivider,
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
	Stat,
	Steps,
	Switch,
	Table,
	Tabs,
	ThemeToggle,
} from '../src/index.js';

/** One representative render of every component, with props an .astro page could pass (no functions). */
export const fixtures: Record<string, ReactElement> = {
	Alert: (
		<Alert tone="warning" title="Spanish copy needs review">
			First-pass translation, not yet reviewed.
		</Alert>
	),
	ArticleCard: (
		<ArticleCard
			title="Pricing by degree"
			href="/blog/pricing"
			date={{ iso: '2026-12-25', label: '25 Dec 2026' }}
			meta="4 min read"
			excerpt="Why the price follows the shape of the work."
			image={<img src="/cover.png" alt="" />}
			tone="secondary"
		/>
	),
	Avatar: (
		<Avatar initials="CT" name="Camila Torres" tone="secondary" size="lg" />
	),
	Badge: (
		<Badge tone="tertiary" variant="solid">
			Data
		</Badge>
	),
	Button: (
		<Button variant="primary" size="lg">
			Start a project
		</Button>
	),
	ButtonLink: (
		<Button href="#contact" variant="secondary">
			See our approach
		</Button>
	),
	Card: (
		<Card tone="quaternary" exponent="x³" title="Strategy">
			The highest-degree term.
		</Card>
	),
	CodeBlock: (
		<>
			<CodeBlock
				label="Install"
				code={'pnpm add @polinom-io/px-ds-react'}
				copy={{
					label: 'Copy',
					copiedLabel: 'Copied',
					failedLabel: 'Could not copy',
				}}
			/>
			<p>
				Use <CodeBlock inline code="px-card" /> for the class.
			</p>
		</>
	),
	Flag: (
		<span>
			<Flag country="CL" /> ES <Flag country="GB" label="United Kingdom" />
		</span>
	),
	Formula: (
		<Formula
			block
			expression="p(x) = [x^3]{quaternary} + [2x^2]{tertiary} - [x]{secondary} + [1]{primary}"
			label="p of x equals x cubed plus 2 x squared minus x plus 1"
		/>
	),
	SectionHead: (
		<SectionHead
			eyebrow="How we work"
			title="Four terms, one team"
			lead="Every engagement covers strategy, design, build and operation."
		/>
	),
	Steps: (
		<Steps
			label="How we work"
			items={[
				{ title: 'Listen', text: 'We learn the problem first.' },
				{ title: 'Build', text: 'Small steps, tested.' },
			]}
		/>
	),
	SiteHeader: (
		<SiteHeader
			brand={<a href="/">Polinom.io</a>}
			links={[
				{ label: 'Approach', href: '/approach', current: true },
				{ label: 'Contact', href: '/contact' },
			]}
			actions="Actions"
		/>
	),
	SiteHeaderWithoutReact: (
		<SiteHeader
			hydrate={false}
			brand={<a href="/">Polinom.io</a>}
			links={[{ label: 'Contact', href: '/contact' }]}
			actions={<ThemeToggle hydrate={false} />}
		/>
	),
	SkipLink: <SkipLink>Skip to content</SkipLink>,
	SiteFooter: (
		<SiteFooter
			brand={<a href="/">Polinom.io</a>}
			links={[
				{ label: 'Privacy', href: '/privacy' },
				{ label: 'Contact', href: '/contact' },
			]}
			legal="© 2026 Polinom.io"
		/>
	),
	ThemeToggle: <ThemeToggle />,
	LanguageToggle: (
		<LanguageToggle href="/en/" lang="en" name="English">
			EN
		</LanguageToggle>
	),
	Checkbox: <Checkbox label="I agree to the privacy policy" name="consent" />,
	ContactPanel: (
		<ContactPanel
			title="Let's talk"
			email="hello@example.com"
			note="We answer within one working day."
			actionLabel="Write to us"
			actionHref="mailto:hello@example.com"
		/>
	),
	CurveDivider: <CurveDivider ariaLabel="Growth curve, rising left to right" />,
	EmptyState: (
		<EmptyState
			variant="error"
			title="We couldn't load your appointments"
			text="Check your connection."
			action={<Button>Try again</Button>}
			secondaryAction={<a href="/">Go to the home page</a>}
		/>
	),
	Field: (
		<Field
			label="Work email"
			type="email"
			name="email"
			required
			helper="We reply within one business day."
			error="Enter a valid email address."
		/>
	),
	FieldSelect: (
		<Field
			label="Topic"
			type="select"
			name="topic"
			options={['Product', 'Partnership']}
		/>
	),
	Modal: (
		<Modal open={false} title="Delete this project?">
			This removes the project and its files.
		</Modal>
	),
	Progress: <Progress label="Design" value={60} tone="secondary" />,
	Prose: (
		<Prose>
			<h2>What we collect</h2>
			<p>
				Only what the service needs. Read the <a href="/terms">terms of use</a>.
			</p>
			<ul>
				<li>
					Account data
					<ul>
						<li>Name</li>
					</ul>
				</li>
			</ul>
			<h3>How long we keep it</h3>
			<blockquote>
				<p>As short as possible.</p>
				<footer>Data policy</footer>
			</blockquote>
			{/* biome-ignore lint/a11y/useSemanticElements: the markup a Markdown step writes. */}
			<div
				role="region"
				aria-label="Retention periods"
				// biome-ignore lint/a11y/noNoninteractiveTabindex: a scrollable region must be keyboard-focusable to scroll it.
				tabIndex={0}
			>
				<table>
					<thead>
						<tr>
							<th scope="col">Data</th>
							<th scope="col">Months</th>
						</tr>
					</thead>
					<tbody>
						<tr>
							<td>Invoices</td>
							<td>72</td>
						</tr>
					</tbody>
				</table>
			</div>
		</Prose>
	),
	Stat: <Stat value="4" label="terms in every engagement" />,
	Switch: <Switch label="Email updates" name="updates" defaultChecked />,
	Table: (
		<Table
			caption="How the terms are weighted"
			columns={['Term', 'Degree']}
			rows={[
				['Strategy', 'x³'],
				['Delivery', 'x⁰'],
			]}
		/>
	),
	Tabs: (
		<Tabs
			label="Engagement"
			tabs={[
				{ label: 'Overview', content: 'What we do' },
				{ label: 'Process', content: 'How we work' },
				{ label: 'Pricing', content: 'What it costs' },
			]}
		/>
	),
};
