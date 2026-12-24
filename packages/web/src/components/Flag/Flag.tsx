import { FLAG_VIEWBOX, FLAGS } from './flags.generated.js';

export type FlagCountry = keyof typeof FLAGS;

export interface FlagProps {
	/** ISO 3166-1 alpha-2 country code. */
	country: FlagCountry;
	/** Height in pixels; the width is 1.5 times this. */
	size?: number;
	/** Set only when no visible text names the flag. Without it the flag is decorative. */
	label?: string;
}

/** Flag (CNT-09): a small country flag beside a language code or name. No client JavaScript needed. */
export function Flag({ country, size = 16, label }: FlagProps) {
	return (
		<svg
			className="px-flag"
			viewBox={FLAG_VIEWBOX}
			width={size * 1.5}
			height={size}
			focusable="false"
			role={label ? 'img' : undefined}
			aria-label={label || undefined}
			aria-hidden={label ? undefined : true}
		>
			{FLAGS[country].map(({ fill, d }) => (
				<path key={fill + d} fill={fill} d={d} />
			))}
		</svg>
	);
}
