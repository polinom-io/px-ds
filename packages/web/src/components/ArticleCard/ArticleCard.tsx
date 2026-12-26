import type { ReactNode } from 'react';
import { cx, type Tone, toneStyle } from '../../internal/shared.js';

export interface ArticleCardProps {
	/** The article's own title. It is the name of the link. */
	title: string;
	/** Where the whole card goes. */
	href: string;
	/** `iso` is YYYY-MM-DD, for machines; `label` is the date as the reader writes it. */
	date?: { iso: string; label: string } | undefined;
	/** One or two sentences. Stops at three lines. */
	excerpt?: string | undefined;
	/** Category or reading time, after the date. */
	meta?: string | undefined;
	/** An `img`, shown at 16:9. Decorative, so `alt=""`, unless it says something the text does not. */
	image?: ReactNode;
	/** Accent on the top edge. None by default. */
	tone?: Tone | undefined;
	/** Heading element for the title. Default "h2". */
	as?: 'h2' | 'h3';
}

/** Article card (DSP-01, Article): a preview that opens an article. No client JavaScript needed. */
export function ArticleCard({
	title,
	href,
	date,
	excerpt,
	meta,
	image,
	tone,
	as: Heading = 'h2',
}: ArticleCardProps) {
	return (
		<article
			className={cx('px-articlecard', tone && 'px-articlecard--tone')}
			style={tone ? toneStyle(tone) : undefined}
		>
			{image ? <div className="px-articlecard__media">{image}</div> : null}
			<div className="px-articlecard__text">
				{date || meta ? (
					<p className="px-articlecard__meta">
						{date ? (
							<span>
								<time dateTime={date.iso}>{date.label}</time>
								{meta ? (
									<>
										{' '}
										<span aria-hidden="true">·</span>
									</>
								) : null}
							</span>
						) : null}
						{date && meta ? ' ' : null}
						{meta ? <span>{meta}</span> : null}
					</p>
				) : null}
				<Heading className="px-articlecard__title">
					<a className="px-articlecard__link" href={href}>
						{title}
					</a>
				</Heading>
				{excerpt ? <p className="px-articlecard__excerpt">{excerpt}</p> : null}
			</div>
		</article>
	);
}
