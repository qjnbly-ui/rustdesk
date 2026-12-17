# N3XRA Support: changes versus upstream RustDesk

**Upstream base:** RustDesk 1.5.3.
- Parent: commit `95cca3f`.
- `libs/hbb_common`: commit `fae47e0`.

Every file we added or changed is listed below. When merging a new RustDesk release, re-apply or check each one. `git diff 95cca3f..n3xra/preset` shows them all, and the same goes for the submodule against `fae47e0`.

## Changed upstream files

| File | Change | Why |
|---|---|---|
| `libs/hbb_common/src/config.rs` | `RENDEZVOUS_SERVERS = ["34.3.107.192"]`; `RS_PUB_KEY` = N3XRA's public key; `APP_NAME = "N3XRA-Support"` | Built-in N3XRA server, so nothing to paste. The app name drives exe, service, `.app`, config folder and link scheme names, so no space. |
| `src/lang.rs` (one line) | When replacing "RustDesk" in on-screen text, use the app name with `-` turned into a space | Shows "N3XRA Support" while the internal name stays `N3XRA-Support`. |
| `Cargo.toml` (`[package.metadata.winres]`) | ProductName, FileDescription "N3XRA Support"; OriginalFilename `N3XRA-Support.exe`; copyright line credits RustDesk | Windows file properties. |
| `flutter/windows/runner/Runner.rc` | CompanyName "N3XRA", ProductName/FileDescription "N3XRA Support", file names, copyright line credits RustDesk | Windows file properties, shown in Task Manager and the installer. |
| `flutter/macos/Runner/Configs/AppInfo.xcconfig` | `PRODUCT_NAME = N3XRA-Support`; copyright credits RustDesk | The `.app` and binary name must equal the app name; RustDesk's Mac code builds `/Applications/<name>.app` paths from it. |
| `flutter/macos/Runner/Info.plist` | Added `CFBundleDisplayName` "N3XRA Support" | Name in the Mac menu bar and Dock. |
| `flutter/lib/desktop/pages/desktop_home_page.dart` | One import, plus one call `n3xraShowSupportTypeOnFirstRun(context)` in `initState` | Shows the first-run choice. |
| `flutter/lib/desktop/pages/desktop_setting_page.dart` | Two imports; "Support type" card in General; `N3xraAboutCredit()` in About | Change the choice later; licence credit. |
| `.gitmodules` | `libs/hbb_common` URL is `https://github.com/qjnbly-ui/hbb_common` (was `rustdesk/hbb_common`) | Our submodule commits live only in N3XRA's fork; builds must fetch from there. When merging upstream, keep this URL. |
| Icons: `res/icon.png`, `res/mac-icon.png`, `res/32x32.png`, `res/64x64.png`, `res/128x128.png`, `res/128x128@2x.png`, `res/icon.ico`, `res/tray-icon.ico`, `flutter/windows/runner/resources/app_icon.ico`, `flutter/macos/Runner/AppIcon.icns` | Replaced with the N3XRA mark | Branding. Regenerate with `n3xra/brand/make-icons.sh`. |

## Added files

| File | What |
|---|---|
| `N3XRA.md` | Start-here doc. |
| `n3xra/STATUS.md`, `n3xra/HISTORY.md`, `n3xra/CHANGES.md` | Tracking. |
| `n3xra/brand/icon-source.png`, `n3xra/brand/make-icons.sh` | Icon source (N3XRA `MAINLOGO.png`) and the script that makes every icon from it. |
| `flutter/assets/icon.png`, `flutter/assets/logo.png` | In-app icon and home-screen logo. RustDesk loads these when present. They're gitignored upstream (`*png`), so they're added with `git add -f`. |
| `flutter/lib/n3xra/support_type.dart` | First-run choice dialog and the Settings card. Stores `n3xra-support-type` as a local option; sets `verification-method`. |
| `flutter/lib/n3xra/about_credit.dart` | AGPL credit and links in About. |
| `.github/workflows/n3xra-build.yml` | Unsigned Windows x64 and Mac builds on push to `n3xra/preset` (not doc-only pushes) or by hand; signing off (`N3XRA_SIGN`). Renames `rustdesk.exe` to `N3XRA-Support.exe` and patches `build.py`'s `RustDesk.app` path at build time. |

## Deliberately unchanged (and why)

- **Bundle and package identifiers:**
  - Mac: `com.carriez.rustdesk` (`project.pbxproj`, `Info.plist`); `src/manual_update.rs` and the Mac permission code refer to it.
  - Android: `com.carriez.flutter_hbb`.
  - Change them after the first working build.
- **The Windows binary name** in `flutter/windows/CMakeLists.txt` (`rustdesk`) and `librustdesk.dll`. The workflow renames the exe instead; the dll name is looked up by `main.cpp`.
- **`res/msi/Package/*.wxs`** still name RustDesk internally. `preprocess.py --app-name` handles the visible name. Check after the first MSI build.
- **The Mac tray icons** (`res/mac-tray-*.png`), the About "Privacy Statement" and "Website" links, and the "Powered by RustDesk" link.
- **Upstream workflows** in `.github/workflows/` are unchanged. Their push triggers only fire on `master` or version tags, so pushing `n3xra/preset` runs only ours. GitHub turns off scheduled workflows on forks.
