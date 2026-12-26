import type { ReactNode } from 'react';

export interface ProseProps {
	/** HTML the consumer already rendered, for example from Markdown. Prose styles it and never changes it. */
	children: ReactNode;
	/** `compact` has smaller text and tighter spacing, for legal pages and long lists of clauses. */
	variant?: 'default' | 'compact' | undefined;
}

/** Prose (CNT-01): long text set from the text roles, at the reading measure. No client JavaScript needed. */
export function Prose({ children, variant = 'default' }: ProseProps) {
	return (
		<div
			className={
				variant === 'compact' ? 'px-prose px-prose--compact' : 'px-prose'
			}
		>
			{children}
		</div>
	);
}
