import { type ReactNode, useEffect, useId, useRef, useState } from 'react';
import { Icon } from '../../internal/Icon.js';
import { Button } from '../Button/Button.js';

export interface SkipLinkProps {
	/** Id of the main content, with a leading "#". Default "#main". */
	href?: string;
	/** Link text, translated by the consumer. */
	children: string;
}

/** Skip link (NAV-09): the first focusable element of the page, shown only while focused. Put it before SiteHeader. */
export function SkipLink({ href = '#main', children }: SkipLinkProps) {
	return (
		<a className="px-skiplink" href={href}>
			{children}
		</a>
	);
}

export interface SiteHeaderLink {
	label: string;
	href: string;
	/** Marks the current page with aria-current="page". */
	current?: boolean;
}

export interface SiteHeaderProps {
	/**
	 * The wordmark or logo, already wrapped in a link to the home page. Optional so Astro
	 * can pass it as a named slot (`slot="brand"`); without it, the brand area is not rendered.
	 */
	brand?: ReactNode;
	links?: SiteHeaderLink[];
	/** Accessible name of the nav landmark. Default "Main". */
	navLabel?: string;
	/** Visible text of the Menu button on narrow screens. Default "Menu". */
	menuLabel?: string;
	/** Page-level controls at the end of the bar, such as theme and language toggles. */
	actions?: ReactNode;
	/** false: React does not run in the browser, and siteHeaderScript works the Menu button. Default true. */
	hydrate?: boolean;
	/** Keeps the content inside the page's content width (container-max) and centred; the background stays full width. Default false. */
	contained?: boolean;
	/** The bar's background: "default" sets it apart from the page, "page" leaves only its bottom edge. Default "default". */
	surface?: 'default' | 'page';
}

// Equals bp-md (768px) minus 0.02px; a media query cannot read a CSS variable. A test keeps the two in step.
const WIDE_QUERY = '(min-width: 768px)';

/**
 * Works the Menu button of a SiteHeader rendered with hydrate={false}. Inline it right after the header.
 * It behaves like the React component; the same tests run against both. Running it twice is safe.
 */
export const siteHeaderScript = `(function(){
var d=document;
function start(){d.querySelectorAll('.px-siteheader[data-script]:not([data-enhanced])').forEach(function(h){
var b=h.querySelector('.px-siteheader__menubtn');
function isOpen(){return h.hasAttribute('data-open')}
function set(o){
b.setAttribute('aria-expanded',String(o));
if(o)h.setAttribute('data-open','true');else h.removeAttribute('data-open')}
b.addEventListener('click',function(){set(!isOpen())});
h.addEventListener('click',function(e){if(e.target.closest('.px-siteheader__link'))set(false)});
h.addEventListener('keydown',function(e){if(e.key==='Escape'&&isOpen()){set(false);b.focus()}});
h.addEventListener('focusout',function(e){if(isOpen()&&!h.contains(e.relatedTarget))set(false)});
if(typeof matchMedia==='function')matchMedia('${WIDE_QUERY}').addEventListener('change',function(e){if(e.matches)set(false)});
h.setAttribute('data-enhanced','true')})}
start();
if(d.readyState==='loading')d.addEventListener('DOMContentLoaded',start)
})()`;

/**
 * Site header (NAV-01, marketing variant), sticky. Without JavaScript the links stay visible and wrap
 * onto a second row; once hydrated, narrow screens get a Menu button that opens the links as a disclosure.
 * Hydrate with client:load so the Menu button is there at first paint. On a site without React in the
 * browser, set hydrate={false} and inline siteHeaderScript instead.
 */
export function SiteHeader({
	brand,
	links = [],
	navLabel = 'Main',
	menuLabel = 'Menu',
	actions,
	hydrate = true,
	contained = false,
	surface = 'default',
}: SiteHeaderProps) {
	const [enhanced, setEnhanced] = useState(false);
	const [open, setOpen] = useState(false);
	const navId = useId();
	const buttonRef = useRef<HTMLButtonElement>(null);
	const headerRef = useRef<HTMLElement>(null);

	useEffect(() => {
		setEnhanced(true);
		if (typeof window.matchMedia !== 'function') return;
		const wide = window.matchMedia(WIDE_QUERY);
		const onChange = (e: { matches: boolean }) => {
			if (e.matches) setOpen(false);
		};
		wide.addEventListener('change', onChange);
		return () => wide.removeEventListener('change', onChange);
	}, []);

	// Native listeners on the header: a landmark takes no event handlers in JSX (a11y lint).
	useEffect(() => {
		const header = headerRef.current;
		if (!open || !header) return;
		const onKeyDown = (e: globalThis.KeyboardEvent) => {
			if (e.key === 'Escape') {
				setOpen(false);
				buttonRef.current?.focus();
			}
		};
		const onFocusOut = (e: globalThis.FocusEvent) => {
			if (!header.contains(e.relatedTarget as Node | null)) setOpen(false);
		};
		header.addEventListener('keydown', onKeyDown);
		header.addEventListener('focusout', onFocusOut);
		return () => {
			header.removeEventListener('keydown', onKeyDown);
			header.removeEventListener('focusout', onFocusOut);
		};
	}, [open]);

	const className = [
		'px-siteheader',
		contained && 'px-siteheader--contained',
		surface === 'page' && 'px-siteheader--page',
	]
		.filter(Boolean)
		.join(' ');

	return (
		<header
			ref={headerRef}
			className={className}
			data-enhanced={enhanced || undefined}
			data-open={open || undefined}
			data-script={hydrate ? undefined : ''}
		>
			{brand != null ? (
				<div className="px-siteheader__brand">{brand}</div>
			) : null}
			{enhanced || !hydrate ? (
				<Button
					ref={buttonRef}
					type="button"
					variant="ghost"
					className="px-siteheader__menubtn"
					aria-expanded={open}
					aria-controls={navId}
					onClick={() => setOpen((o) => !o)}
				>
					{hydrate ? (
						<Icon name={open ? 'x' : 'list'} />
					) : (
						<>
							<Icon name="list" className="px-siteheader__iconopen" />
							<Icon name="x" className="px-siteheader__iconclose" />
						</>
					)}
					<span className="px-siteheader__menulabel">{menuLabel}</span>
				</Button>
			) : null}
			<nav id={navId} className="px-siteheader__nav" aria-label={navLabel}>
				<ul className="px-siteheader__list">
					{links.map((link) => (
						<li key={link.href}>
							<a
								className="px-siteheader__link"
								href={link.href}
								aria-current={link.current ? 'page' : undefined}
								onClick={() => setOpen(false)}
							>
								{link.label}
							</a>
						</li>
					))}
				</ul>
			</nav>
			{actions ? <div className="px-siteheader__actions">{actions}</div> : null}
		</header>
	);
}
