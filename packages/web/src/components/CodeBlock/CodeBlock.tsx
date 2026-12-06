import { useEffect, useRef, useState } from 'react';
import { Button } from '../Button/Button.js';

export interface CodeBlockCopyStrings {
	/** The copy button's name and text, such as "Copy". It does not change after a press. */
	label: string;
	/** Shown and announced when the copy worked, such as "Copied". */
	copiedLabel: string;
	/** Shown and announced when the browser refused, such as "Could not copy". */
	failedLabel: string;
}

interface CodeBlockBase {
	/** The code, exactly as it should read and copy: spaces and line breaks are kept. */
	code: string;
}

export interface CodeBlockInlineProps extends CodeBlockBase {
	/** A short piece of code inside a sentence. */
	inline: true;
	label?: undefined;
	copy?: undefined;
}

export interface CodeBlockBlockProps extends CodeBlockBase {
	inline?: false;
	/** Names the block for screen readers and for its scroll region, such as "Install command". */
	label: string;
	/** Words for a copy button. Leave out for a block with no button. Needs the island directive in Astro. */
	copy?: CodeBlockCopyStrings;
}

export type CodeBlockProps = CodeBlockInlineProps | CodeBlockBlockProps;

const STATUS_MS = 3000;

/**
 * Code block (DSP-13): code in the monospace font, inline or as a block, with an optional copy
 * button. No syntax colours: colour never carries meaning here. The copy button needs client
 * JavaScript and appears only after hydration, so a page without it never shows a dead control.
 */
export function CodeBlock(props: CodeBlockProps) {
	if (props.inline) return <code className="px-code">{props.code}</code>;
	return <Block {...props} />;
}

function Block({ code, label, copy }: CodeBlockBlockProps) {
	const [enhanced, setEnhanced] = useState(false);
	const [status, setStatus] = useState('');
	const timer = useRef<ReturnType<typeof setTimeout> | undefined>(undefined);

	useEffect(() => {
		setEnhanced(true);
		return () => clearTimeout(timer.current);
	}, []);

	const say = (message: string) => {
		setStatus(message);
		clearTimeout(timer.current);
		timer.current = setTimeout(() => setStatus(''), STATUS_MS);
	};

	const onCopy = async () => {
		if (!copy) return;
		try {
			await navigator.clipboard.writeText(code);
			say(copy.copiedLabel);
		} catch {
			say(copy.failedLabel);
		}
	};

	return (
		<div className="px-codeblock">
			{copy && enhanced ? (
				<div className="px-codeblock__bar">
					<span className="px-codeblock__status" role="status">
						{status}
					</span>
					<Button variant="ghost" size="sm" onClick={onCopy}>
						{copy.label}
					</Button>
				</div>
			) : null}
			<section
				className="px-codeblock__scroll"
				// biome-ignore lint/a11y/noNoninteractiveTabindex: a scrollable region must be keyboard-focusable to scroll it; Safari does not make scroll containers focusable by default.
				tabIndex={0}
				aria-label={label}
			>
				<pre className="px-codeblock__pre">
					<code>{code}</code>
				</pre>
			</section>
		</div>
	);
}
