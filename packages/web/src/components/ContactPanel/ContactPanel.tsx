import { Fragment, useId } from 'react';
import { Button } from '../Button/index.js';

export interface ContactPanelProps {
	/** An invitation in a few words. It names the section. */
	title: string;
	/** Shown as typed, and the target of the `mailto:` link. */
	email: string;
	/** One short line, such as when people can expect an answer. */
	note?: string | undefined;
	/** The one main action: a verb. */
	actionLabel: string;
	actionHref: string;
	/** Heading element for the title. Default "h2". */
	as?: 'h2' | 'h3';
}

/** The address in parts, each starting at an @ or a dot: the places where it may wrap. */
function emailParts(email: string): string[] {
	const parts = [''];
	for (const char of email) {
		if (char === '@' || char === '.') parts.push('');
		parts[parts.length - 1] += char;
	}
	return parts;
}

/** Contact panel (MKT-03, Contact panel): how to reach a person, and one main action. No client JavaScript needed. */
export function ContactPanel({
	title,
	email,
	note,
	actionLabel,
	actionHref,
	as: Heading = 'h2',
}: ContactPanelProps) {
	const titleId = useId();
	return (
		<section className="px-contactpanel" aria-labelledby={titleId}>
			<Heading className="px-contactpanel__title" id={titleId}>
				{title}
			</Heading>
			<div className="px-contactpanel__details">
				<a className="px-contactpanel__email" href={`mailto:${email}`}>
					<span>
						{emailParts(email).map((part, i) => (
							// biome-ignore lint/suspicious/noArrayIndexKey: the parts are fixed positions of one string.
							<Fragment key={i}>
								{i > 0 ? <wbr /> : null}
								{part}
							</Fragment>
						))}
					</span>
				</a>
				{note ? <p className="px-contactpanel__note">{note}</p> : null}
			</div>
			<Button className="px-contactpanel__action" href={actionHref} size="lg">
				{actionLabel}
			</Button>
		</section>
	);
}
