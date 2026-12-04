import type { ReactNode } from 'react';

export interface LanguageToggleProps {
	/** Address of the same page in the other language. */
	href: string;
	/** BCP 47 code of the target language, such as "en". Sets lang and hreflang. */
	lang: string;
	/** The target language's name, in that language, such as "English". */
	name: string;
	/** Visible short code of the target language, such as "EN". */
	children: string;
	/** Optional decorative graphic. A flag stands for a country, not a language, so the default is none. */
	flag?: ReactNode;
}

/** Language toggle (ACT-02 style link): goes to the other language's page. Its name starts with its visible code (WCAG 2.5.3). No client JavaScript needed. */
export function LanguageToggle({
	href,
	lang,
	name,
	children,
	flag,
}: LanguageToggleProps) {
	return (
		<a className="px-langtoggle" href={href} lang={lang} hrefLang={lang}>
			{flag ? (
				<span className="px-langtoggle__flag" aria-hidden="true">
					{flag}
				</span>
			) : null}
			<span>{children}</span>
			<span className="px-langtoggle__name">, {name}</span>
		</a>
	);
}
