import type { ReactNode } from 'react';

export interface StepItem {
	title: string;
	text?: ReactNode;
}

export interface StepsProps {
	items: StepItem[];
	/** Accessible name of the list, such as "How we work". */
	label?: string;
	/** "column" stacks the steps; "row" puts them side by side from 768px. Default "column". */
	layout?: 'column' | 'row';
	/** Draws a line between the steps, and one above them when they are side by side. Default false. */
	divided?: boolean;
}

const pad = (n: number) => String(n).padStart(2, '0');

/** Numbered process steps: a static content list, not the NAV-06 Stepper (no progress state). No client JavaScript needed. */
export function Steps({
	items,
	label,
	layout = 'column',
	divided = false,
}: StepsProps) {
	const className = [
		'px-steps',
		layout === 'row' && 'px-steps--row',
		divided && 'px-steps--divided',
	]
		.filter(Boolean)
		.join(' ');
	return (
		// biome-ignore lint/a11y/noRedundantRoles: list-style: none removes list semantics in Safari, so the role restores them
		<ol className={className} aria-label={label} role="list">
			{items.map((item, i) => (
				<li className="px-steps__item" key={item.title}>
					<span className="px-steps__label" aria-hidden="true">
						{pad(i + 1)}
					</span>
					<p className="px-steps__title">{item.title}</p>
					{item.text ? <p className="px-steps__text">{item.text}</p> : null}
				</li>
			))}
		</ol>
	);
}
