<div align="center">

<img src="docs/assets/hero.svg" alt="BloodUI Starter Kit" width="720">

**A full-shell starter for Blood desktop apps — navigation, routing, theming, demo auth, and headless tests — with [BloodUI](https://github.com/withden/blood-ui) built in as the default UI layer.**

[Blood language](https://github.com/anomalyco/blood) · [BloodUI components](https://github.com/withden/blood-ui) · [Get started](#get-started) · [Agent guide](AGENTS.md)

![License: MIT](https://img.shields.io/badge/license-MIT-blue)
![Blood 0.0.25](https://img.shields.io/badge/Blood-0.0.25-18181b)
![UI: BloodUI](https://img.shields.io/badge/UI-BloodUI-18181b)
![Tests: 57 passing](https://img.shields.io/badge/tests-57%20passing-brightgreen)

</div>

> [!WARNING]
> **Blood is early pre-alpha** and will change without backward compatibility before 1.0 — see the [language repo](https://github.com/anomalyco/blood). This kit also ships **demo authentication**: a local form check that wires the flow end to end. It is not a security boundary; replace `app.auth.validate` with a real backend before anything else matters.

BloodUI Starter Kit is a copy-and-own template for [Blood](https://github.com/anomalyco/blood) programs: clone it, rename the package, and build inside clear seams. It vendors [BloodUI](https://github.com/withden/blood-ui) — shadcn/ui-style components for Blood — so every screen is themed, accessible, and testable from day one.

- **Full app shell.** Icon sidebar with a collapsible mini-rail, submenu groups, routed pages, and a dark/light theme toggle.
- **Responsive.** Under 760 pt the sidebar column gives way to a hamburger + slide-over nav sheet with tighter content padding — the same `draw` powers native windows and the browser, so mobile layouts work in both (blood-ui's docs-shell behavior, ported).
- **Demo auth.** A sign-in card gates the shell; the session is pure state, verified headlessly. Sign out lives in Settings → Account.
- **Pure, testable core.** `State` / `Msg` / `on` / `draw` stay GPU-free — 57 tests run without a window.
- **Design tokens.** Colors, spacing, radii, and type come from `blood_ui.styles`; nothing is hard-coded. The kit ships a **Blood palette** — red-tinted neutrals, crimson accents — defined once in `app/src/styles/theme.blood` and applied in both light and dark mode.
- **Agent-first.** `AGENTS.md` and the code itself teach coding agents the conventions; `blood check` and `blood test` verify them.

<div align="center">
<img src="docs/assets/shell.svg" alt="The starter shell: sidebar navigation, header, and home page" width="760">
</div>

## Get started

Requires the Blood 0.0.25 toolchain — see the [install guide](https://github.com/anomalyco/blood#get-started).

```sh
git clone https://github.com/superbyte23/blood-starterkit.git
cd blood-starterkit
blood check             # type-checks both workspace members
blood test              # 57 tests: kit state, headless shell, vendored BloodUI
blood run app.main.main # opens the app window (or: cd app && blood run)
```

One click: **Continue as demo user** signs in as `dev@starter.app`. Or type any email containing `@` with a 6+ character password.

## What's inside

```text
workspace.blood              # members + toolchain pin (root-only field)
app/                         # YOUR program
  package.blood              # name "app", entry app.main.main, deps: ui + blood_ui
  src/
    main.blood               # State / Msg / on / draw + native entry
    main_tests.blood         # pure transitions + headless shell tests
    auth.blood               # demo validation rules — the real-backend seam
    pages/
      routes.blood           # Route + TaskTab enums, icons, titles, slugs
      layout.blood           # sidebar (collapsible), header, nav rows
      login.blood            # sign-in card that gates the shell
      home.blood             # hero, stat cards, counter + input demo
      tasks.blood            # tabs + switch-driven task list (bitmask state)
      settings.blood         # preferences, appearance, account / sign-out
    components/
      stat_card/             # component convention: <name>.blood + styles.blood
web/                         # browser preview host + committed app.wasm
scripts/                     # build-web.sh · serve-web.py
vendor/blood-ui/             # vendored BloodUI — MIT, see its LICENSE / NOTICE
```

## The BloodUI dependency

`app` depends on `blood_ui` as a workspace member: the kit **vendors** a copy of BloodUI at
`vendor/blood-ui/`, following BloodUI's own distribution model — copy the source into your
project and build on it. The only difference from upstream is the removed `toolchain:` field,
which is root-only in a workspace.

| Task | How |
|---|---|
| Update the copy | Re-copy `src/` and `package.blood` from [withden/blood-ui](https://github.com/withden/blood-ui), re-remove the `toolchain:` line, then `blood check && blood test` |
| Switch to a git pin | Once you have a mirror you can push and tag, replace the dep with `Dep { name: "blood_ui", source: .Git { url: "…", tag: "v0.1.0" } }`, drop `vendor/blood-ui` from the workspace, delete `vendor/`, and run `blood pkg lock` |
| Customize components | Edit `vendor/blood-ui` only as a deliberate fork — every edit must survive the next re-sync |

## Extend

**Add a page.** Add a `Route` variant plus `title`/`slug`/`icon` arms and an `all_routes` entry in
`pages/routes.blood`, create `pages/<name>.blood` taking `mut v: ui.View<app.main.Msg>`, and add the
dispatch arm in `main.blood`'s `draw`. The sidebar picks the route up automatically.

**Add a component.** `src/components/<name>/<name>.blood` for structure and behavior (generic over
`<Msg>` when reusable), `styles.blood` for `priv` style builders — see `stat_card`. Keep interaction
state in `State`, never inside components.

**Add state and behavior.** New `State` fields, a `Msg` variant, an arm in `on` — then a test in
`main_tests.blood`. Widget keys (`nav_<slug>`, `sub_<slug>`, `task_<i>`, `theme_toggle`,
`sidebar_toggle`) are stable handles for headless tests; keep them when renaming UI.

**Rename the package.** Change `name` in `app/package.blood`, the `entry`, and sweep the `app.*`
namespace prefixes.

## Authentication

`pages/login.blood` renders while `State.signed_in` is false; `draw` gates the whole shell on that
flag. `src/auth.blood` holds the pure demo rules (`LoginError` + `validate`). To go real, replace
`validate` with a backend call — Blood's [`http` package](https://github.com/anomalyco/blood) generates
routers and clients from one definition — and keep `LoginError` and the session fields as the UI
contract. Note: the engine's text field has no obscured mode, so the demo password echoes visibly.

## Web version

The kit ships a browser preview: `app/src/web.blood` is a zero-import WASM surface bridge, and
`web/` holds the generic host (copied from BloodUI's `web/`) plus the kit's `index.html`,
`route-meta.js`, and `favicon.svg`. A prebuilt `web/app.wasm` is committed, so the preview runs
without a toolchain.

```sh
# Rebuild after app changes (needs clang with the wasm32 target; BLOOD_CC / BLOOD_WASM_LD override discovery)
sh scripts/build-web.sh
# Serve → http://127.0.0.1:8091/
python3 scripts/serve-web.py web 8091
```

Windows without bash — point the build at your LLVM install and compile directly:

```pwsh
$env:BLOOD_CC = 'C:\Program Files\LLVM\bin\clang.exe'
$env:BLOOD_WASM_LD = 'C:\Program Files\LLVM\bin\wasm-ld.exe'
blood build app.web --cdylib --target wasm32-unknown-unknown -o web/app.wasm
```

- Route codes in `web/route-meta.js` must match `Route.to_code` / `from_code` in `app/src/pages/routes.blood`.
- The host guards optional exports: copy/link/toast are omitted until the app grows those features.
  Add them to `web.blood` and the `ffi` symbol list in `app/package.blood` when you do.
- The host JS files (`host.js`, `window.js`, `render.js`, `abi.js`, `editor.js`, `trap.js`, `ui.wgsl`)
  are generic BloodUI material — treat them like `vendor/`: re-copy from upstream, don't fork casually.

## Related repositories

| Repository | What it is |
|---|---|
| [anomalyco/blood](https://github.com/anomalyco/blood) | The Blood language, toolchain, and first-party packages (`ui`, `http`, `motion`, and more) |
| [withden/blood-ui](https://github.com/withden/blood-ui) | BloodUI — free, open-source UI components for Blood. Vendored here |
| [superbyte23/blood-starterkit](https://github.com/superbyte23/blood-starterkit) | This kit |

## License

MIT. The vendored BloodUI copy carries its own MIT `LICENSE` / `NOTICE`.
