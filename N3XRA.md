# N3XRA Support: start here

**What this is.** N3XRA's own remote-support app, built from RustDesk 1.5.3's open-source code (cloned 2026-12-17). It connects only to N3XRA's own RustDesk server on Google Cloud (`34.3.107.192`), so clients have nothing to paste. On first open it asks: **One-time help** or **Ongoing support**.

**Where things are**
- [n3xra/STATUS.md](n3xra/STATUS.md): where we are, what's next, blockers and costs.
- [n3xra/HISTORY.md](n3xra/HISTORY.md): a dated log of changes and decisions.
- [n3xra/CHANGES.md](n3xra/CHANGES.md): every file we changed versus RustDesk, and why. Use it to merge RustDesk releases.
- The branch is `n3xra/preset`, here and in the `libs/hbb_common` submodule.
- Our own code is in `flutter/lib/n3xra/`. The icon source and script are in `n3xra/brand/`. The build workflow is `.github/workflows/n3xra-build.yml`.
- The business plan is in the N3XRA repository at `docs/plans/n3xra-support-app.md`.

## Licence duties (AGPL-3.0)

RustDesk is licensed under the GNU AGPL-3.0, and so is our app. We must:
1. **Publish our source.** Anyone who gets the app must be able to get the full source of exactly that version, with our changes. A public GitHub fork of this repository and the `hbb_common` submodule does this. Do it before giving the app to anyone.
2. **Keep the licence and credits.** Keep the `LICENCE` file, RustDesk's copyright notices, the "Powered by RustDesk" line and the credit in Settings > About.
3. **Mark our changes.** `n3xra/CHANGES.md` and the git history do this.
4. **Don't present it as RustDesk's app.** It's named N3XRA Support, and the About screen says it isn't affiliated with RustDesk.

## How to build

This Mac has no build tools (no Rust, Flutter or vcpkg), so nothing has been compiled here yet.

- **Plan: GitHub Actions on a public fork.** Free for public repositories.
  1. Fork `rustdesk/rustdesk` and `rustdesk/hbb_common` into N3XRA's GitHub.
  2. Push branch `n3xra/preset` to both, and point `.gitmodules` at the forked `hbb_common`.
  3. Run **Actions > N3XRA Support build > Run workflow**.
  4. Download the artifacts. Windows: the portable zip, exe and MSI. Mac: dmg files for Apple Silicon and Intel.
- Builds are **unsigned**:
  - Windows SmartScreen warns about an unknown publisher.
  - On a Mac, the client right-clicks the app and chooses Open. Signing is in STATUS.md.
- **Local build (optional, not set up):** follow RustDesk's build guide for 1.5.3 (Rust, Flutter 3.24.5, vcpkg), then run `python3 build.py --flutter`.

To change the icon, replace `n3xra/brand/icon-source.png` with a 1024px square PNG, then run `bash n3xra/brand/make-icons.sh` and commit.
