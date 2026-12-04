import type { ReactNode } from 'react';

export interface SiteFooterLink {
	label: string;
	href: string;
	/** Marks the current page with aria-current="page". */
	current?: boolean;
}

export interface SiteFooterProps {
	/** The wordmark or logo, already wrapped in a link to the home page. */
	brand: ReactNode;
	links?: SiteFooterLink[];
	/** Accessible name of the nav landmark. Default "Footer". */
	navLabel?: string;
	/** The copyright or legal line, such as "© 2026 Polinom.io". */
	legal?: ReactNode;
}

/** Site footer (NAV-10, minimal variant): brand, a row of links and a legal line. No client JavaScript needed. */
export function SiteFooter({
	brand,
	links = [],
	navLabel = 'Footer',
	legal,
}: SiteFooterProps) {
	return (
		<footer className="px-sitefooter">
			<div className="px-sitefooter__brand">{brand}</div>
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
