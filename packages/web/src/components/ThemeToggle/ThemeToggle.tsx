import { useEffect, useState } from 'react';
import { Icon } from '../../internal/Icon.js';

export interface ThemeToggleProps {
	/** Accessible name of the button. It does not change with the state; aria-pressed carries that. Default "Dark mode". */
	label?: string;
	/** localStorage key of the stored choice. Must equal the key in themeInitScript. Default "px-mode". */
	storageKey?: string;
}

/**
 * Inline this in <head>, before the page paints, so a stored choice never flashes the other mode.
 * It reads "px-mode" ("light" or "dark") and sets data-mode on <html>; storage that is blocked is ignored.
 */
export const themeInitScript =
	"try{var m=localStorage.getItem('px-mode');if(m==='light'||m==='dark')document.documentElement.setAttribute('data-mode',m)}catch(e){}";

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
 */
export function ThemeToggle({
	label = 'Dark mode',
	storageKey = 'px-mode',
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
