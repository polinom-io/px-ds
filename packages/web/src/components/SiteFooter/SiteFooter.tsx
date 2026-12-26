import type { ReactNode } from 'react';

export interface SiteFooterLink {
	label: string;
	href: string;
	/** Marks the current page with aria-current="page". */
	current?: boolean;
}

export interface SiteFooterProps {
	/**
	 * The wordmark or logo, already wrapped in a link to the home page. Optional so Astro
	 * can pass it as a named slot (`slot="brand"`); without it, the brand area is not rendered.
	 */
	brand?: ReactNode;
	links?: SiteFooterLink[];
	/** Accessible name of the nav landmark. Default "Footer". */
	navLabel?: string;
	/** The copyright or legal line, such as "© 2026 Polinom.io". */
	legal?: ReactNode;
	/** Keeps the content inside the page's content width (container-max) and centred; the background stays full width. Default false. */
	contained?: boolean;
	/** The background: "sunken" sets the footer apart from the page, "page" leaves only its top edge. Default "sunken". */
	surface?: 'sunken' | 'page';
}

/** Site footer (NAV-10, minimal variant): brand, a row of links and a legal line. No client JavaScript needed. */
export function SiteFooter({
	brand,
	links = [],
	navLabel = 'Footer',
	legal,
	contained = false,
	surface = 'sunken',
}: SiteFooterProps) {
	const className = [
		'px-sitefooter',
		contained && 'px-sitefooter--contained',
		surface === 'page' && 'px-sitefooter--page',
	]
		.filter(Boolean)
		.join(' ');
	return (
		<footer className={className}>
			{brand != null ? (
				<div className="px-sitefooter__brand">{brand}</div>
			) : null}
			{links.length > 0 ? (
				<nav className="px-sitefooter__nav" aria-label={navLabel}>
					<ul className="px-sitefooter__list">
						{links.map((link) => (
							<li key={link.href}>
								<a
									className="px-sitefooter__link"
									href={link.href}
									aria-current={link.current ? 'page' : undefined}
								>
									{link.label}
								</a>
							</li>
						))}
					</ul>
				</nav>
			) : null}
			{legal ? <p className="px-sitefooter__legal">{legal}</p> : null}
		</footer>
	);
}
