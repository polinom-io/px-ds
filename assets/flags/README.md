# Flag artwork (CNT-09)

Flags for language controls. `tools/flags.mjs` turns these files into the web and Flutter code; the spec is [`docs/specs/flag.md`](../../docs/specs/flag.md).

## 1. Source

1.1 npm package [`country-flag-icons`](https://www.npmjs.com/package/country-flag-icons) version 1.6.20, MIT ([LICENSE.txt](LICENSE.txt)). The files are copied unchanged; the package is not a dependency.

| File | Path in the package | Country | SHA-256 |
|---|---|---|---|
| `CL.svg` | `3x2/CL.svg` | Chile | `21bf53165fb32e07ebf27c57728d9f081941769d540474fd005f4e411e23482e` |
| `GB.svg` | `3x2/GB.svg` | United Kingdom | `4a2e2eddd77a6653cf94cf53fa9a84a673843680709e311d6a99091f24cae5ea` |

## 2. Rules

2.1 Don't recolour or redraw a flag. The colours are artwork, not tokens.

2.2 To add a flag, copy `3x2/<ISO code>.svg` from the same version, add a row above and run `node tools/build.mjs`. The build reads `<path>` and `<g fill>` only and fails on anything else.
