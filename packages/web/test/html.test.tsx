// Checks that every component renders valid HTML. axe (a11y.test.tsx) does not cover structure, such as a
// button inside a link. Rules for whole pages (doctype, title) do not apply to a component.
import { HtmlValidate } from 'html-validate/node';
import type { ReactElement } from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it } from 'vitest';
import { fixtures } from './fixtures.js';

const validator = new HtmlValidate({
	root: true,
	extends: ['html-validate:standard'],
	rules: {
		'hidden-focusable': 'error',
		'input-missing-label': 'error',
		'no-missing-references': 'error',
		'wcag/h37': 'error',
	},
});

async function problems(element: ReactElement): Promise<string[]> {
	const html = renderToStaticMarkup(<main>{element}</main>);
	const { results } = await validator.validateString(html);
	return results.flatMap(({ messages }) =>
		messages.map(
			({ ruleId, message, selector }) => `${ruleId}: ${message} (${selector})`,
		),
	);
}

describe('html-validate', () => {
	it('reports a button inside a link', async () => {
		const found = await problems(
			<a href="/">
				<button type="button">Open</button>
			</a>,
		);
		expect(found).toEqual([
			expect.stringContaining('element-permitted-content'),
		]);
	});

	for (const [name, element] of Object.entries(fixtures)) {
		it(`${name} renders valid HTML`, async () => {
			expect(await problems(element)).toEqual([]);
		});
	}
});
