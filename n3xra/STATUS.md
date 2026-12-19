# N3XRA Support: status

_Last updated 2026-12-17._

## Where we are
**First complete build, 2026-12-17:** run [50224251465](https://github.com/qjnbly-ui/rustdesk/actions/runs/50224251465) built **Windows x64** (installers and portable, unsigned), **Mac Apple Silicon** and **Mac Intel** (dmgs, signed and notarized by the workflow). Nothing has been installed or tested on a real machine yet.

Earlier notes:
The source changes for the first version are written and committed on `n3xra/preset`. **Nothing has been compiled or run yet.** This Mac has no build tools. Quentin approved public forks for free builds on 2026-12-17. The master chat creates them under `qjnbly-ui` and pushes `n3xra/preset`. Each push then builds automatically. The repository is ready for that: the submodule points at the fork, and it holds nothing private.

## Builds happen only on GitHub
Quentin decided on 2026-12-17: build only in GitHub Actions on the public fork, and don't install build tools on this Mac. He wanted "the best way, it's easy, and it doesn't cost much." An install had started before that, and it was stopped. **What it left on this Mac, kept in place:**
- `~/Developer/flutter-3.44.9`: Flutter 3.44.9, cloned from github.com/flutter/flutter (217 MB). It was never run, so no engine was downloaded.
- `~/Developer/vcpkg`: vcpkg at commit `9e593bb`, from github.com/microsoft/vcpkg, with its tool bootstrapped (85 MB). It has no packages installed.
- `~/Developer/n3xra-build`: a local copy of this repository, made for building (40 MB). It isn't needed now.
- Homebrew: **nothing was installed.** `brew install` was stopped before it installed anything. 21 downloaded files from it are in Homebrew's download cache (`~/Library/Caches/Homebrew/downloads`). `brew cleanup` removes them.
- Not installed: Rust (rustup/cargo), cmake, LLVM, nasm, yasm, CocoaPods, flutter_rust_bridge_codegen.

To remove all of it: `rm -rf ~/Developer/flutter-3.44.9 ~/Developer/vcpkg ~/Developer/n3xra-build`, then `brew cleanup`.

## Done
- **Server preset:** N3XRA's server (`34.3.107.192`) and its public key are built in.
- **Name:**
  - The internal name is `N3XRA-Support`. It names files, Windows services, the Mac `.app` and the `n3xra-support://` link, so it can't contain a space.
  - On-screen text shows "N3XRA Support", in every translation.
  - Windows file details show "N3XRA Support".
  - The Mac menu shows "N3XRA Support".
- **Icons:** the N3XRA "N" mark is the icon for the Windows exe, the installer, the tray, the Mac app and the in-app logo. One script regenerates them all.
- **First-run choice:** "One-time help" or "Ongoing support" (Mac and Windows desktop app).
  - **One-time:** shows the ID and the one-time password with the instruction "Read these to your N3XRA technician, then click Accept when asked." It switches the app to one-time passwords only, so no permanent password can work.
  - **Ongoing:** explains that the client sets a unique password themselves with the technician, and how to turn it off. It allows a permanent password but never sets one.
  - The choice can be changed in **Settings > General > Support type**.
- **Credit:** Settings > About keeps RustDesk's copyright and licence and adds an AGPL credit. The home screen shows "Powered by RustDesk".
- **Build workflow:** `.github/workflows/n3xra-build.yml`. It runs on every push to `n3xra/preset` (except doc-only pushes) or by hand. It builds unsigned Windows x64 and Mac (Apple Silicon and Intel). Its signing steps are present but switched off.

## Unverified until the first build
1. **Compiling at all.** The Dart files are `flutter/lib/n3xra/*.dart` plus three small hooks, and the `src/lang.rs` line is in Rust. None of them has been compiled.
2. **The first-run dialog.** How it looks, and that it appears once over the home screen.
3. **Mac:**
   - The app builds as `N3XRA-Support.app` with `PRODUCT_NAME = N3XRA-Support`.
   - The workflow's step that points `build.py` at the new name works.
   - The install step (LaunchAgent/LaunchDaemon) works with the new name.
4. **Windows:**
   - The workflow renames `rustdesk.exe` to `N3XRA-Support.exe`, and the portable service still starts.
   - The MSI builds with `--app-name N3XRA-Support`. The MSI's `.wxs` and printer-driver names still say RustDesk inside and may need changes.
5. **Icons:**
   - They're plain resizes with a transparent background, made with `sips` and `iconutil`.
   - The `.ico` files use PNG entries, which Windows Vista and later support.
   - The home-screen logo's size and look haven't been checked.
6. **The workflow** has never run. It's based on RustDesk's `flutter-build.yml` and only checked to be valid YAML.

## Left as-is on purpose (see CHANGES.md)
- **Bundle identifiers.** The Mac `com.carriez.rustdesk` and the package names are unchanged.
  - Changing them touches the update checker and Mac permission handling.
  - The catch: on a Mac that also has real RustDesk, the two apps share Screen Recording and Accessibility permissions.
  - Change it to `com.n3xra.support` after the first build works.
- **The Mac tray icons** (`res/mac-tray-*.png`) are still RustDesk's monochrome shape.
- **The Privacy Statement and Website links** in About still go to rustdesk.com.
- **Android, iPhone, Linux and web** are untouched and not built. The first-run choice is desktop only.
- **Language.** The new strings are English only. They don't go through the translation files.

## Next
1. **Create the forks and push.** Quentin said yes on 2026-12-17, and the master chat does it. It costs nothing. See N3XRA.md > How to build.
2. Fix whatever the first build reports, then test both choices on a real Windows PC and a Mac against the N3XRA server.
3. Change the bundle ID to `com.n3xra.support`, and point the About links at N3XRA's privacy page.
4. Signing (below), then put the downloads on `/remote-support/`.

## Blockers and costs
| Item | Needs | Cost |
|---|---|---|
| Public forks plus GitHub Actions builds | Approved 2026-12-17; the master chat creates them | Free (public repositories) |
| Mac signing and notarization | A Developer ID Application certificate in the existing Apple Developer account, plus Quentin's yes | No new fee (the account is already paid) |
| Windows signing | Microsoft Trusted Signing, plus Quentin's yes | About $10 a month |

Without signing, the app still works, but clients see an "unknown publisher" (Windows) or "unidentified developer" (Mac) warning.


## Build plan: server setup prompt

**Observed:** On the Windows test, the app recorded the N3XRA rendezvous server and had TCP connections to the VM on ports 21116 and 21117, while the ID/Relay fields were blank and the "set up your own server" prompt remained. This is evidence for that test, not proof of the root cause or every connection path.

**Hypothesis to verify:** The preset or effective server may not be represented by the custom-server option used by the prompt and fields. Trace the actual N3XRA build's preset, configuration precedence, effective endpoint, field values, and prompt predicate before changing behavior.

**Implementation:** Make the UI distinguish the built-in preset, an explicit override, and no configured server. Base setup guidance on the effective configuration, not simply live traffic. Preserve meaningful offline and misconfiguration feedback. Do not change the server address, public key, relay settings, or security behavior as part of this UI fix.

**Tests:** Cover fresh installs and existing configurations on Windows and macOS; preset, override, and no preset; online and offline; restart and upgrade. Confirm the effective server is explained accurately, the prompt is absent when the preset is configured, and a genuinely missing configuration still gets guidance. Verify an end-to-end session and no unintended fallback or server change.

**Build and review:** After the cause and fix are reviewed, build with the existing GitHub Actions workflow, record the commit and artifacts, and test on clean machines. Do not sign, publish, deploy, or install a new build as part of this plan alone.

## Build plan: support mode and password feedback

**Observed:** In One-time help, a permanent password was rejected with "Wrong password". After switching the Mac to Ongoing support, the permanent password login succeeded on retry. The error did not explain that One-time help disables permanent-password access.

**Correction:** Make the support-mode choice and host UI clearly explain which password works in each mode and how to change modes. Replace the misleading failure message with accurate, actionable mode-aware guidance where it can be shown safely; otherwise direct the user to check the host's support mode. Preserve the existing authentication policy and do not expose passwords or weaken access controls.

**Tests:** Verify One-time help rejects permanent-password access with clear guidance while its one-time password still works; verify Ongoing support accepts a correctly configured permanent password; verify an actually wrong password remains a failure. Test switching modes and both Windows and macOS clients.
