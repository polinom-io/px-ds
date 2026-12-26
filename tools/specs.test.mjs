// Tests for tools/specs.mjs. Run with: pnpm test (node --test tools/*.test.mjs)
import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import {
	buildIndex,
	builtComponents,
	checkSpecs,
	parseFrontmatter,
	readRepo,
	stampHeader,
	stampSpec,
} from './specs.mjs';

const spec = (over = {}, title = '# Alert  (`FBK-01`)') => {
	const f = {
		id: 'FBK-01',
		name: 'Alert',
		status: 'current',
		flutter: '[PxDsAlert]',
		web: '[Alert]',
		'added-in-flutter': 'v0.2.2',
		'added-in-web': 'v0.1.0',
		'updated-in': 'v1.9.1',
		...over,
	};
	const lines = Object.entries(f)
		.filter(([, v]) => v !== undefined)
		.map(([k, v]) => `${k}: ${v}`);
	return `---\n${lines.join('\n')}\n---\n${title}\n\nText.\n`;
};
/** The frontmatter of a draft for a component that is not built yet. */
const unbuilt = {
	id: 'DSP-01',
	name: 'Article card',
	status: 'draft',
	flutter: 'null',
	web: 'null',
	'added-in-flutter': 'null',
	'added-in-web': 'null',
	'updated-in': 'unreleased',
};
const repo = (over = {}) => ({
	specs: { 'alert.md': spec() },
	built: [{ name: 'Alert', ids: ['FBK-01'] }],
	catalogIds: new Set(['FBK-01', 'DSP-01']),
	exceptions: {},
	flutterNames: new Set(['PxDsAlert']),
	webNames: new Set(['Alert']),
	version: '1.10.0',
	...over,
});
const withSpec = (over, title) =>
	checkSpecs(repo({ specs: { 'alert.md': spec(over, title) } }));

describe('parseFrontmatter', () => {
	it('reads scalars, one-line lists and null', () => {
		assert.deepEqual(
			parseFrontmatter(
				'---\nid: [A-1, B-2]\nname: Two words\nweb: null\n---\n# T',
			),
			{ id: ['A-1', 'B-2'], name: 'Two words', web: null },
		);
	});

	it('is null without a block, and refuses lines it cannot read or repeated keys', () => {
		assert.equal(parseFrontmatter('# T'), null);
		assert.throws(() => parseFrontmatter('---\nid: A\n  - b\n---\n'), /line 3/);
		assert.throws(() => parseFrontmatter('---\nid: A\nid: B\n---\n'), /twice/);
		assert.throws(() => parseFrontmatter('---\nid: A\n'), /not closed/);
	});
});

describe('checkSpecs', () => {
	it('passes a complete spec', () => {
		assert.deepEqual(checkSpecs(repo()), []);
	});

	for (const [what, over, message] of [
		['a missing key', { status: undefined }, /status is missing/],
		['an unknown key', { version: '1' }, /unknown key "version"/],
		[
			'a status outside the list',
			{ status: 'done' },
			/draft, current or archived/,
		],
		[
			'a version that is not released',
			{ 'updated-in': 'v1.11.0' },
			/after the current release/,
		],
		[
			'a version it cannot read',
			{ 'updated-in': '1.9' },
			/unreleased or a release/,
		],
		[
			'a first release it cannot read',
			{ 'added-in-web': '0.1' },
			/added-in-web is unreleased or a release/,
		],
		[
			'a first release that is not out yet',
			{ 'added-in-web': 'v1.11.0', 'updated-in': 'unreleased' },
			/added-in-web v1\.11\.0 is after the current release/,
		],
		[
			'a first release after the last change',
			{ 'added-in-flutter': 'v1.10.0' },
			/added-in-flutter v1\.10\.0 is after updated-in v1\.9\.1/,
		],
		[
			'a new component whose last change is already released',
			{ 'added-in-flutter': 'unreleased' },
			/added-in-flutter unreleased is after updated-in v1\.9\.1/,
		],
		[
			'a platform with a name and no first release',
			{ 'added-in-flutter': 'null' },
			/added-in-flutter is null, but flutter names a component/,
		],
		[
			'a first release on a platform without the component',
			{ web: 'null' },
			/added-in-web is v0\.1\.0, but web is null/,
		],
		[
			'an id the catalog does not have',
			{ id: 'FBK-99' },
			/FBK-99 is not in the catalog/,
		],
		[
			'a Flutter name that is not public',
			{ flutter: '[PxDsAlerts]' },
			/PxDsAlerts/,
		],
		['a web name that is not public', { web: '[Alerts]' }, /Alerts/],
		[
			'no name on either platform once current',
			{ flutter: 'null', web: 'null' },
			/no public name/,
		],
		[
			'a release on a spec that no platform has built',
			{
				status: 'draft',
				flutter: 'null',
				web: 'null',
				'added-in-flutter': 'null',
				'added-in-web': 'null',
			},
			/updated-in is v1\.9\.1, but no platform has the component; write "unreleased"/,
		],
	]) {
		it(`fails on ${what}`, () => {
			assert.match(withSpec(over).join('\n'), message);
		});
	}

	it('compares versions as numbers, and accepts unreleased', () => {
		assert.deepEqual(withSpec({ 'updated-in': 'v1.10.0' }), []);
		assert.deepEqual(withSpec({ 'updated-in': 'unreleased' }), []);
		assert.deepEqual(
			withSpec({
				'added-in-flutter': 'unreleased',
				'updated-in': 'unreleased',
			}),
			[],
		);
		assert.deepEqual(
			withSpec({ 'added-in-web': 'v1.9.1', 'updated-in': 'v1.10.0' }),
			[],
		);
	});

	it('fails when the title names other ids', () => {
		assert.match(withSpec({}, '# Alert  (`DSP-01`)').join(), /title/);
	});

	it('fails without a block', () => {
		const e = checkSpecs(
			repo({ specs: { 'alert.md': '# Alert  (`FBK-01`)\n' } }),
		);
		assert.match(e.join(), /no frontmatter/);
	});

	it('fails when a built component has no spec, unless it is an exception', () => {
		const built = [...repo().built, { name: 'Card', ids: ['DSP-01'] }];
		assert.match(checkSpecs(repo({ built })).join(), /Card .*has no spec/);
		assert.deepEqual(
			checkSpecs(repo({ built, exceptions: { Card: 'README' } })),
			[],
		);
	});

	it('does not count a spec that no platform has built as the spec of a built component', () => {
		const built = [...repo().built, { name: 'Card', ids: ['DSP-01'] }];
		const specs = {
			...repo().specs,
			'article-card.md': spec(unbuilt, '# Article card  (`DSP-01`)'),
		};
		assert.match(
			checkSpecs(repo({ built, specs })).join(),
			/Card .*has no spec/,
		);
		assert.deepEqual(
			checkSpecs(repo({ built, specs, exceptions: { Card: 'README' } })),
			[],
		);
	});

	it('keeps an exception for a component whose spec covers only a variant', () => {
		const built = [...repo().built, { name: 'Card', ids: ['DSP-01'] }];
		const article = spec(
			{
				...unbuilt,
				status: 'current',
				web: '[Alert]',
				'added-in-web': 'unreleased',
				variant: 'Article',
			},
			'# Article card  (`DSP-01`)',
		);
		const specs = { ...repo().specs, 'article-card.md': article };
		assert.deepEqual(
			checkSpecs(repo({ built, specs, exceptions: { Card: 'README' } })),
			[],
		);
	});

	it('fails on an exception that is no longer needed', () => {
		assert.match(
			checkSpecs(repo({ exceptions: { Alert: 'x' } })).join(),
			/has a spec now/,
		);
		assert.match(
			checkSpecs(repo({ exceptions: { Gone: 'x' } })).join(),
			/not a built component/,
		);
	});
});

it('builtComponents reads the rows built on any platform, with their ids', () => {
	const md = `### 5.11 Phase 1 build progress by platform

| Design-system component | Inventory rows | Web (React) | Flutter |
|---|---|---|---|
| Card | DSP-01 | In build | — |
| Steps | none: a list; not NAV-06 Stepper | In build | — |
| Later | DSP-05 | — | — |
| Two, Three | ACT-02 Icon button and ACT-07 Toggle | Won't do | In build (one) |

### 5.12 Next
| Other | DSP-09 | In build | — |
`;
	assert.deepEqual(builtComponents(md), [
		{ name: 'Card', ids: ['DSP-01'] },
		{ name: 'Steps', ids: [] },
		{ name: 'Two, Three', ids: ['ACT-02', 'ACT-07'] },
	]);
});

describe('stamping a release', () => {
	it('replaces only unreleased, only in the block', () => {
		const text = `${spec({ 'updated-in': 'unreleased' })}updated-in: unreleased\n`;
		const out = stampSpec(text, '1.11.0');
		assert.equal(parseFrontmatter(out)['updated-in'], 'v1.11.0');
		assert.match(out, /\nupdated-in: unreleased\n$/);
		assert.equal(stampSpec(spec(), '1.11.0'), spec());
	});

	it('stamps the platform that is new, and never changes an older or a missing one', () => {
		const f = parseFrontmatter(
			stampSpec(
				spec({ 'added-in-flutter': 'unreleased', 'updated-in': 'unreleased' }),
				'1.11.0',
			),
		);
		assert.equal(f['added-in-flutter'], 'v1.11.0');
		assert.equal(f['added-in-web'], 'v0.1.0');
		assert.equal(f['updated-in'], 'v1.11.0');
	});

	it('leaves a spec that no platform has built unreleased', () => {
		assert.equal(stampSpec(spec(unbuilt), '1.11.0'), spec(unbuilt));
	});

	it('writes the release and the spec revision in the header', () => {
		const head =
			'> **Status:** Draft v0.70 · x\n> **Released in:** px-ds v1.7.0 (spec v0.66); see\n';
		assert.match(
			stampHeader(head, '1.10.0'),
			/px-ds v1\.10\.0 \(spec v0\.70\); see/,
		);
		assert.throws(() => stampHeader('nothing', '1.10.0'), /Released in/);
	});
});

describe('buildIndex', () => {
	const rows = (specs) =>
		buildIndex(specs)
			.split('\n')
			.filter((l) => /^\| [A-Z]{3}-/.test(l));

	it('has one linked row per id, in id order', () => {
		assert.deepEqual(
			rows({
				'site-header.md': spec({
					id: '[NAV-09, NAV-01]',
					name: 'Site header',
					flutter: 'null',
					web: '[SiteHeader, SiteNav]',
					'added-in-flutter': 'null',
				}),
				'alert.md': spec({ status: 'draft', 'updated-in': 'unreleased' }),
			}),
			[
				'| FBK-01 | [Alert](alert.md) | draft | `PxDsAlert` | `Alert` | v0.2.2 | v0.1.0 | unreleased |',
				'| NAV-01 | [Site header](site-header.md) | current | — | `SiteHeader`, `SiteNav` | — | v0.1.0 | v1.9.1 |',
				'| NAV-09 | [Site header](site-header.md) | current | — | `SiteHeader`, `SiteNav` | — | v0.1.0 | v1.9.1 |',
			],
		);
	});

	it('names the variant when the spec covers only one', () => {
		assert.match(
			rows({ 'alert.md': spec({ variant: 'With time' }) })[0],
			/\[Alert\]\(alert\.md\) \(With time\)/,
		);
	});

	it('is not read as a spec itself', () => {
		assert.ok(!('README.md' in readRepo('.').specs));
	});
});

it('the specs of this repository pass', () => {
	assert.deepEqual(checkSpecs(readRepo('.')), []);
});
