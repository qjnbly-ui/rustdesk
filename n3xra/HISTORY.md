# N3XRA Support: history

A dated log of changes and decisions, newest last. Add an entry for every change.

## 2026-12-17: source cloned and server preset
- Quentin: "get started on building our own self-built app based on RustDesk… I'm not trying to set this new app up. I'm just trying to build it and have it making progress."
- Cloned RustDesk 1.5.3 (AGPL-3.0) here and made branch `n3xra/preset` in this repository and in `libs/hbb_common`.
- `hbb_common` commit `da20f2b`: the default server is `34.3.107.192` with N3XRA's **public** key, and the app name is "N3XRA Support".
- Commit `69f5291`: added `N3XRA.md`.

## 2026-12-17: branding, first-run choice, credit, build workflow
- Quentin: "Go ahead and build as much of the app as possible without having to pay anything… make progress and do that as good, but as quick, as possible." He also asked: "do you have good MD documents, tracking history, and where we are?"
- **Decision: the internal name is `N3XRA-Support`, with no space.** The app name becomes:
  - the Windows exe and service name;
  - the Mac `.app` name and the LaunchAgent paths;
  - the IPC paths;
  - the `n3xra-support://` link scheme.

  A space breaks the link scheme and the unquoted paths in RustDesk's Mac install scripts. On-screen text still shows "N3XRA Support": `src/lang.rs` turns the hyphen into a space.
- **Name and metadata:**
  - Windows version info: `Runner.rc`, `Cargo.toml`.
  - Mac: `PRODUCT_NAME = N3XRA-Support` and `CFBundleDisplayName "N3XRA Support"`.
- **Icons:** made from N3XRA's `MAINLOGO.png`, the "N" mark. We didn't use the retired `N3XRAlogoNEW.png`.
- **First-run choice and Settings card:** in `flutter/lib/n3xra/support_type.dart`.
  - One-time sets "one-time password only".
  - Ongoing allows a permanent password but never sets one.
- **About credit:** in `flutter/lib/n3xra/about_credit.dart`. RustDesk's own copyright block is unchanged.
- **Build workflow:** `.github/workflows/n3xra-build.yml`, trimmed from upstream `flutter-build.yml`. It builds unsigned Windows x64 and Mac arm64/x64, with signing gated off by `N3XRA_SIGN`.
- **Docs:** added `n3xra/STATUS.md`, `HISTORY.md` and `CHANGES.md`, and rewrote `N3XRA.md`.
- **Left for later:** bundle identifiers, the Mac tray icons, the About links, mobile. The reasons are in STATUS.md.
- **Not done (needs Quentin's yes):** the public fork, the first build, the Mac certificate and Windows signing (about $10 a month). Nothing was pushed, installed or bought.

## 2026-12-17: ready for the public fork
- Quentin approved a public GitHub copy for free builds. His words, via the master chat: "If a public copy on GitHub is the best and still cheap, we can do that." The master chat creates the forks under `qjnbly-ui` and pushes them; this session didn't.
- `.gitmodules` now points `libs/hbb_common` at `https://github.com/qjnbly-ui/hbb_common`.
- The workflow now builds on every push to `n3xra/preset`, except doc-only changes. A newer push cancels an older running build.
- Checked our whole diff against upstream for private data:
  - Nothing private is committed: only the public server address and public key.
  - The workflow names signing secrets, but those hold no values and stay off.
  - Commits carry Quentin's name and email as author, and that becomes public on push.

## 2026-12-17: local build tools, started then stopped
- Through the master chat, Quentin first approved installing build tools: "Double-check that I don't already have those on here, and then you're free to download them."
  - Checked first. Rust, Flutter, cmake, vcpkg and LLVM were all missing. Xcode 27.1, Homebrew, git and clang were present.
  - Cloned Flutter 3.44.9 and vcpkg `9e593bb` into `~/Developer`, from their official GitHub repositories.
  - Made a local build copy at `~/Developer/n3xra-build`.
  - Started `brew install` for rustup, cmake, ninja, nasm, yasm, pkg-config, llvm, create-dmg, gnu-sed, cocoapods, autoconf, automake and libtool.
- Quentin then changed the plan. He wants "the best way, it's easy, and it doesn't cost much." **Build only in GitHub Actions on the public fork; no local tools.**
  - The Homebrew install was stopped before it installed anything.
  - The leftovers are kept in place and listed in STATUS.md.

## 2026-12-17: first builds on the fork
- The forks went live at `qjnbly-ui/rustdesk` and `qjnbly-ui/hbb_common`, branch `n3xra/preset`.
- Run 1 ([50161944258](https://github.com/qjnbly-ui/rustdesk/actions/runs/50161944258)):
  - Windows failed. `subosito/flutter-action` v2.12.0 unpacks Flutter with `unzip`, which the current Windows runner no longer has. Fix: install `unzip` with Chocolatey first.
  - The Mac jobs were cancelled by a newer push ("Enable macOS signing and notarization", made on the fork directly). That push turned on Mac signing and notarization using secrets in the fork.
- Run 2 ([50187677717](https://github.com/qjnbly-ui/rustdesk/actions/runs/50187677717)):
  - **Windows x64 built**: installers (MSI and setup exe) and the portable exe.
  - **Mac Apple Silicon built**: `n3xra-support-1.5.3-macos-aarch64` (dmg).
  - Mac Intel hung for over 3 hours on `brew install llvm`. Homebrew dropped Intel Macs in September 2026, so it compiles LLVM from source. Fix: on Intel, skip Homebrew's llvm (nothing uses it) and install `create-dmg` from its own repository.
- The Intel fix is pushed (`8634a1a`), but the workflow had been switched off on the fork, so no run started. Waiting on whoever switched it off.
- Quentin said yes (via the master chat) to cancelling the stuck run and switching the workflow back on.
- Run 3 ([50224251465](https://github.com/qjnbly-ui/rustdesk/actions/runs/50224251465)), on `072d214`: **all three built.** Windows x64 (installers and portable), Mac Apple Silicon and Mac Intel. Both Mac dmgs went through the "Codesign app and create signed dmg" step (Developer ID signing and notarization), which succeeded.
