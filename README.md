# BloodUI Starter

A full-shell starter kit for [Blood](https://github.com/anomalyco/blood) desktop programs: sidebar
navigation, routed pages, dark/light theming, and headless tests — with
[BloodUI](https://github.com/withden/blood-ui) as the default UI layer. Copy this folder, rename
the package, and build your app inside the seams.

## Quickstart

```sh
blood check          # type-checks both workspace members
blood test           # kit tests + vendored BloodUI suite (55 tests)
blood run app.main.main   # opens the app window (or: cd app && blood run)
```

Requires the Blood 0.0.25 toolchain (pinned in `workspace.blood`).

## Layout

```
workspace.blood              # members + toolchain pin (root-only field)
app/                         # YOUR program
  package.blood              # name "app", entry app.main.main, deps: ui + blood_ui
  src/
    main.blood               # State / Msg / on / draw + native entry (pure, testable)
    main_tests.blood         # pure transitions + headless shell smoke test
    pages/
      routes.blood           # Route enum + title()/slug()/all_routes()
      layout.blood           # sidebar + header (theme toggle)
      home.blood             # hero, stat cards, counter + input demo
      tasks.blood            # tabs + switch-driven task list (bitmask state)
      settings.blood         # preference switches + appearance card
    components/
      stat_card/             # component convention: <name>.blood + styles.blood
vendor/blood-ui/             # vendored BloodUI copy (see below)
```

The sidebar collapses to a mini icon rail via the toggle in its brand band
(`State.sidebar_collapsed`); submenu children hide while collapsed and the Tasks
icon expands the rail instead. Icon tooltips on the rail are a future seam —
BloodUI ships a `tooltip` component.

## The BloodUI dependency

`app` depends on `blood_ui` as a workspace member: the kit **vendors** a copy of BloodUI at
`vendor/blood-ui/` (BloodUI's own model: copy the source into your project and build on it).
The only difference from upstream is the removed `toolchain:` line, which is root-only in a
workspace.

- **Update the copy:** re-copy `src/` and `package.blood` from your BloodUI source, then
  re-remove the `toolchain:` line and run `blood check && blood test`.
- **Switch to a git pin** (once you have a mirror you can push and tag): replace the dep in
  `app/package.blood` with
  `Dep { name: "blood_ui", source: .Git { url: "https://github.com/<you>/blood-ui.git", tag: "v0.1.0" } }`,
  drop `vendor/blood-ui` from `workspace.blood` members, delete `vendor/`, and run
  `blood pkg lock`.
- Treat `vendor/` as read-only otherwise: edits there are yours to maintain on every re-sync.

## How to extend

**Add a page:** add a `Route` variant + `title`/`slug` arms + `all_routes` entry in
`pages/routes.blood`, create `pages/<name>.blood` taking
`mut v: ui.View<app.main.Msg>`, and add the dispatch arm in `main.blood`'s `draw`.
The sidebar picks it up automatically.

**Add a component:** `src/components/<name>/<name>.blood` for structure/behavior (generic over
`<Msg>` when reusable) and `styles.blood` for `priv` style builders, following `stat_card`.
Keep interaction state in `State`, never inside components.

**Add state/behavior:** new fields on `State`, a `Msg` variant, an arm in `on` — then a test in
`main_tests.blood`. Widget keys (`nav_tasks`, `task_0`, `theme_toggle`) are stable handles for
headless tests; keep them when renaming UI.

**Authentication:** the kit ships a demo auth flow — `pages/login.blood` gates the shell via
`State.signed_in` (see the gate at the top of `main.blood`'s `draw`), `src/auth.blood` holds the
pure demo rules, and sign-out lives in Settings → Account. To go real, replace `app.auth.validate`
with a backend call (Blood's `http` package — needs `.Net` caps and grants) and keep `LoginError`
and the session `State` fields as the UI contract. Note: the engine's text field has no obscured
mode, so the demo password echoes visibly.

**Rename the package:** change `name` in `app/package.blood`, the `entry`, and sweep the `app.*`
namespace prefixes.

## Verification workflow

After any edit: `blood check && blood test`. Both sync from disk. Headless tests drive the real
`draw`/`on` through `ui.Scene.open` + `w.input_with` — see `main_tests.blood` for the idiom.

## Web (future seam)

This kit is native-only. To add a browser host, mirror BloodUI's pattern: a `src/web.blood`
cdylib surface (`open_surface`/`step_surface`/... exports), a static `web/` loader, and a build
step (`blood build app.web --cdylib --target wasm32-unknown-unknown`). See the BloodUI repo's
`web/` and `scripts/build-web.sh`.

## License

MIT. The vendored BloodUI copy carries its own MIT `LICENSE`/`NOTICE`.
