# Channels

The packages repo has two channels.

`testing` is for new and updated recipes. A recipe needs a real build and a
smoke test before it stays here.

`stable` is for recipes promoted from testing after the check is recorded.

## Promotion

1. The recipe goes to `testing`.
2. `spk build` works and the source checksum is checked.
3. The metadata and installed file list get reviewed.
4. The recipe moves to `stable` and the validation is written down.

A recipe doesn't get promoted just because it exists.

## Binaries

Binary `.spk` files will go to GitHub Releases. Tags will tell testing and
stable apart. The exact tag scheme, repo index format, signing keys and mirror
policy aren't final.

Until SPK, signing and reproducible checks exist, we don't upload binaries,
publish indexes, make signatures or claim a release.

See `docs/SPKBUILD.md` for recipe rules.
