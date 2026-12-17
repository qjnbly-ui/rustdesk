# N3XRA Support (our build of RustDesk)

This folder is RustDesk 1.5.3's open-source code (AGPL-3.0), cloned 2026-12-17 on Quentin's yes. N3XRA's changes live on the branch `n3xra/preset`, in this repository and in `libs/hbb_common`. The plan is in the N3XRA repository at `docs/plans/n3xra-support-app.md`.

## Changes so far
- `libs/hbb_common/src/config.rs`:
  - The default server is N3XRA's (`34.3.107.192`), with its **public** key.
  - The app name is "N3XRA Support".

  Neither grants access: every session still needs the client's Accept or their one-time password.

## Next, not done
- Icons and app names in the Flutter project (Windows and Mac).
- The first screen that asks One-time help or Ongoing support.
- A build. It needs Rust, Flutter and vcpkg installed here, or GitHub Actions on a fork. **Both need Quentin's yes.**
- Signing:
  - Mac: a Developer ID certificate from the existing Apple account.
  - Windows: a code-signing certificate, cost to be decided.
- Publishing: the AGPL requires publishing our changes, for example in a public fork, before handing the app to anyone.
