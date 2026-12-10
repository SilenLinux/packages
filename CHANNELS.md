# Channels

The packages repository uses two channels:

| Channel | Purpose |
| --- | --- |
| `testing` | New or updated recipes; local build and smoke test required |
| `stable` | Recipes promoted from testing after recorded validation |

## Promotion

1. Recipe changes enter `testing`.
2. The recipe builds with a real `spk build` and its source checksum is
   verified.
3. Package metadata and the installed file list are reviewed.
4. The recipe is promoted to `stable` and the validation is recorded in the
   change description.

No recipe is promoted merely because it exists.

## Binary distribution

Binary `.spk` packages will eventually be attached to GitHub Releases. Release
tags will distinguish testing and stable snapshots. The exact tag scheme,
repository index format, signing keys, and mirror policy are not finalized.

Until the SPK implementation, signing pipeline, and reproducible build checks
exist:

- no binaries are uploaded;
- no repository indexes are published;
- no signatures are generated;
- no release is claimed.

See `docs/SPKBUILD.md` for recipe rules.
