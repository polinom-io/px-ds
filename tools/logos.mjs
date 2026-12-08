// Ships assets/logos/ inside the packages. The files are trademarks and carry a C2PA
// manifest in <metadata>, so they are copied byte for byte: no minifier, no rewriting.
import {
	existsSync,
	mkdirSync,
	readdirSync,
	readFileSync,
	writeFileSync,
} from 'node:fs';
import { dirname, join } from 'node:path';

// The README is for the repository; everything else under assets/logos/ is shipped,
// except hidden files such as .DS_Store, which would end up in the published packages.
const NOT_SHIPPED = new Set(['README.md']);

/** Relative paths (with /) of every shipped file under `dir`, sorted. */
export const logoFiles = (dir, prefix = '') =>
	readdirSync(join(dir, prefix), { withFileTypes: true })
		.flatMap((e) => {
			const rel = prefix ? `${prefix}/${e.name}` : e.name;
			if (e.isDirectory()) return logoFiles(dir, rel);
			return NOT_SHIPPED.has(rel) || e.name.startsWith('.') ? [] : [rel];
		})
		.sort();

/**
 * Copies the shipped logo files from `from` to `to`. With `check`, writes nothing and
 * throws when `to` has a file that differs, is missing or is not in `from`.
 */
export const copyLogos = (from, to, { check = false } = {}) => {
	const files = logoFiles(from);
	for (const f of files) {
		const bytes = readFileSync(join(from, f));
		const target = join(to, f);
		if (check) {
			if (!existsSync(target) || !readFileSync(target).equals(bytes))
				throw new Error(
					`${target} is out of date: run node tools/build.mjs and commit the result`,
				);
		} else {
			mkdirSync(dirname(target), { recursive: true });
			writeFileSync(target, bytes);
		}
	}
	if (check || existsSync(to)) {
		const stale = logoFiles(to).filter((f) => !files.includes(f));
		if (stale.length)
			throw new Error(`${to} has files not in ${from}: ${stale.join(', ')}`);
	}
	return files.length;
};
