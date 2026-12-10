# AGENTS.md

Keep the package repo simple and honest.

## Writing

- Use comments rarely. Only explain non-obvious code or security rules.
- No comment banners or comments that repeat obvious lines.
- Docs should sound like a person, not a company. Short sentences, simple English.
- Avoid em dashes, corporate words, repeated info and huge heading/table/bullet structures.
- Keep security requirements and important technical details.

## Recipes

- Every source needs a real checksum. Never invent one.
- Mark examples as examples, and don't call them tested until they are.
- Keep runtime and build dependencies separate.
- `build()` must not touch the host. `package()` only writes into `$pkgdir`.
- Don't upload fake binaries, releases or repository signatures.
- Keep folders predictable: `core/`, `extra/`, `desktop/`.

## Repository

- There is one official rolling repository. Don't add stable or testing channels.
- `core/`, `extra/` and `desktop/` are categories, not channels.
- The repository index is plain text and must never be sourced or evaluated.
- Signing and verification come later. Don't fake them.
