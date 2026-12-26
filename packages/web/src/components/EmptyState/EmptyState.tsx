import type { ReactNode } from 'react';
import { Icon, type IconName } from '../../internal/Icon.js';

export type EmptyStateVariant =
	| 'not-found'
	| 'no-results'
	| 'first-use'
	| 'no-permission'
	| 'error';

const ICONS: Record<EmptyStateVariant, IconName> = {
	'not-found': 'magnifying-glass',
	'no-results': 'magnifying-glass',
	'first-use': 'info',
	'no-permission': 'eye-slash',
	error: 'warning-circle',
};

export interface EmptyStateProps {
	/** Why there is nothing to show. It only sets the icon: the words are yours. */
	variant: EmptyStateVariant;
	/** `page` fills the main area, such as a 404 page. `inline` goes inside a list, card or panel. */
	size?: 'page' | 'inline' | undefined;
	/** What happened, in a few words. */
	title: string;
	/** Why, or what to try. */
	text?: string | undefined;
	/** Heading element for the title. Default "h1" at page size and "h2" inline. */
	as?: 'h1' | 'h2' | 'h3' | undefined;
	/** One Button. Always give one with `error`. */
	action?: ReactNode;
	/** A link, after the action. */
	secondaryAction?: ReactNode;
	/** Replaces the variant's icon. Decorative. */
	icon?: ReactNode;
	/** `false` hides the icon. */
	showIcon?: boolean;
}

/** Empty state (FBK-08): why there is nothing to show, and what to do next. No client JavaScript needed. */
export function EmptyState({
	variant,
	size = 'inline',
	title,
	text,
	as,
	action,
	secondaryAction,
	icon,
	showIcon = true,
}: EmptyStateProps) {
	const Heading = as ?? (size === 'page' ? 'h1' : 'h2');
	return (
		<div
			className={
				size === 'page' ? 'px-emptystate px-emptystate--page' : 'px-emptystate'
			}
		>
			{showIcon ? (
				<span className="px-emptystate__icon" aria-hidden="true">
					{icon ?? <Icon name={ICONS[variant]} size={24} />}
				</span>
			) : null}
			<Heading className="px-emptystate__title">{title}</Heading>
			{text ? <p className="px-emptystate__text">{text}</p> : null}
			{action || secondaryAction ? (
				<div className="px-emptystate__actions">
					{action}
					{secondaryAction}
				</div>
			) : null}
		</div>
	);
}
