import type { ReactNode } from 'react';

export interface SectionHeadProps {
	/** Short label above the title, such as "How we work". Plain text, not a heading. */
	eyebrow?: string;
	title: string;
	/** One or two sentences under the title. */
	lead?: ReactNode;
	/** Heading element for the title. Default "h2". */
	as?: 'h1' | 'h2' | 'h3';
	/** Id on the heading, so a section can point aria-labelledby at it. */
	id?: string;
	/** Text alignment. Default "start". */
	align?: 'start' | 'center';
}

/** Section head (LAY-07, marketing variant): eyebrow, title and lead. Not a landmark. No client JavaScript needed. */
export function SectionHead({
	eyebrow,
	title,
	lead,
	as: Heading = 'h2',
	id,
	align = 'start',
}: SectionHeadProps) {
	const className =
		align === 'center'
			? 'px-sectionhead px-sectionhead--center'
			: 'px-sectionhead';
	return (
		<div className={className}>
			{eyebrow ? <p className="px-sectionhead__eyebrow">{eyebrow}</p> : null}
			<Heading className="px-sectionhead__title" id={id}>
				{title}
			</Heading>
			{lead ? <p className="px-sectionhead__lead">{lead}</p> : null}
		</div>
	);
}
