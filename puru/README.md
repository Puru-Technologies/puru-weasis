# puru.V — Puru Labs build of Weasis

This fork keeps Weasis untouched on `master` (a mirror of `nroduit/Weasis`) and adds Puru-only files on `puru/main`, which is based on a Weasis release tag.

Everything Puru-specific lives in this `puru/` folder and in `.github/workflows/puru-build-windows.yml`; no upstream file is edited, so moving to a new Weasis release is a fast merge.

## Layout

| Path | Purpose |
|---|---|
| `branding/images/` | Splash (`about-round.png`), About box (`about.png`), toolbar logo (`logo-button.png`); replace the Weasis ones in `resources/images`. |
| `branding/svg/logo/` | In-app logos read by Weasis: `Weasis.svg` (window/Dock/taskbar icon) and `WeasisAbout.svg` (About box wordmark). |
| `branding/config/puru-ext.json` | Extension config loaded on top of `base.json`: `weasis.name` = puru.V, `weasis.profile` = puru-v (own preferences folder). |
| `package/launch-options-site.sh` | Weasis's site hook for `launch-options.sh`: adds `-Dfelix.extended.config.properties=file:conf/puru-ext.json`. |
| `package/windows/puru.V.ico`, `puru.V.properties` | Launcher icon and Windows version info. |
| `package/windows/msi/x86-64/main.wxs` | Copy of the Weasis MSI recipe; registers `weasis-puru://` instead of `weasis://` (the launcher only accepts `^weasis(-.*)?://`, so no code change is needed). Re-copy when moving to a new Weasis release. |

## Build

Run the **puru.V Windows installer** workflow (Actions → workflow_dispatch). It builds Weasis, applies this overlay and produces an unsigned per-user MSI (`puru.V-<version>-x86-64.msi`).

## Update to a new Weasis release

```bash
git fetch upstream --tags
git merge <new-release-tag>        # on puru/main
# then re-copy main.wxs from weasis-distributions/script/resources/windows/msi/x86-64/ and re-apply the URI-scheme change
```
