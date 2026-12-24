import { useEffect, useState } from 'react';
import { Icon } from '../../internal/Icon.js';

export interface ThemeToggleProps {
	/** Accessible name of the button. It does not change with the state; aria-pressed carries that. Default "Dark mode". */
	label?: string;
	/** localStorage key of the stored choice. Must equal the key in themeInitScript. Default "px-mode". */
	storageKey?: string;
	/** false: React does not run in the browser, and themeToggleScript works the button. Default true. */
	hydrate?: boolean;
}

/**
 * Inline this in <head>, before the page paints, so a stored choice never flashes the other mode.
 * It reads "px-mode" ("light" or "dark") and sets data-mode on <html>; storage that is blocked is ignored.
 */
export const themeInitScript =
	"try{var m=localStorage.getItem('px-mode');if(m==='light'||m==='dark')document.documentElement.setAttribute('data-mode',m)}catch(e){}";

/**
 * Works every ThemeToggle rendered with hydrate={false}. Inline it in <body>, after the button or at the end.
 * It behaves like the React component; the same tests run against both. Running it twice is safe.
 */
export const themeToggleScript = `(function(){
var d=document,r=d.documentElement;
function ok(v){return v==='light'||v==='dark'?v:null}
function stored(k){try{return ok(localStorage.getItem(k))}catch(e){return null}}
function system(){return typeof matchMedia==='function'&&matchMedia('(prefers-color-scheme: dark)').matches}
function each(f){d.querySelectorAll('button.px-themetoggle[data-script]').forEach(f)}
function show(k,dark){each(function(b){if(b.getAttribute('data-script')===k)b.setAttribute('aria-pressed',String(dark))})}
function start(){each(function(b){
if(b.hasAttribute('data-ready'))return;
var k=b.getAttribute('data-script'),m=stored(k);
b.setAttribute('aria-pressed',String(m?m==='dark':system()));
b.setAttribute('data-ready','');
b.addEventListener('click',function(){
var n=b.getAttribute('aria-pressed')==='true'?'light':'dark';
r.setAttribute('data-mode',n);
try{localStorage.setItem(k,n)}catch(e){}
show(k,n==='dark')});
window.addEventListener('storage',function(e){
if(e.key!==k)return;
var n=ok(e.newValue);
if(n)r.setAttribute('data-mode',n);else r.removeAttribute('data-mode');
show(k,n?n==='dark':system())})})}
start();
if(d.readyState==='loading')d.addEventListener('DOMContentLoaded',start)
})()`;

type Mode = 'light' | 'dark';

function readStored(key: string): Mode | null {
	try {
		const value = localStorage.getItem(key);
		return value === 'light' || value === 'dark' ? value : null;
	} catch {
		return null;
	}
}

function systemIsDark(): boolean {
	return (
		typeof window.matchMedia === 'function' &&
		window.matchMedia('(prefers-color-scheme: dark)').matches
	);
}

/**
 * Theme toggle (ACT-02 + ACT-07): flips light and dark, stores the choice on the device and sets data-mode on <html>.
 * Interactive: hydrate with client:load. The server renders an empty box of the button's size; the button appears
 * once hydrated, so there is never a control that does nothing.
 * On a site without React in the browser, set hydrate={false} and inline themeToggleScript instead.
 */
export function ThemeToggle({
	label = 'Dark mode',
	storageKey = 'px-mode',
	hydrate = true,
}: ThemeToggleProps) {
	// null until mounted: server and first client render both draw the placeholder.
	const [dark, setDark] = useState<boolean | null>(null);

	useEffect(() => {
		const stored = readStored(storageKey);
		setDark(stored ? stored === 'dark' : systemIsDark());
		const onStorage = (e: StorageEvent) => {
			if (e.key !== storageKey) return;
			const next =
				e.newValue === 'light' || e.newValue === 'dark' ? e.newValue : null;
			if (next) document.documentElement.setAttribute('data-mode', next);
			else document.documentElement.removeAttribute('data-mode');
			setDark(next ? next === 'dark' : systemIsDark());
		};
		window.addEventListener('storage', onStorage);
		return () => window.removeEventListener('storage', onStorage);
	}, [storageKey]);

	// Hidden by the stylesheet until the script adds data-ready; both icons, and aria-pressed picks one.
	if (!hydrate)
		return (
			<button
				type="button"
				className="px-iconbtn px-themetoggle"
				aria-label={label}
				aria-pressed={false}
				data-script={storageKey}
			>
				<Icon name="moon" className="px-themetoggle__moon" />
				<Icon name="sun" className="px-themetoggle__sun" />
			</button>
		);

	if (dark === null)
		return <span className="px-themetoggle" aria-hidden="true" />;

	const toggle = () => {
		const next: Mode = dark ? 'light' : 'dark';
		document.documentElement.setAttribute('data-mode', next);
		try {
			localStorage.setItem(storageKey, next);
		} catch {
			// Blocked storage: the choice still applies to this page.
		}
		setDark(next === 'dark');
	};

	return (
		<button
			type="button"
			className="px-iconbtn px-themetoggle"
			aria-label={label}
			aria-pressed={dark}
			onClick={toggle}
		>
			<Icon name={dark ? 'sun' : 'moon'} />
		</button>
	);
}
