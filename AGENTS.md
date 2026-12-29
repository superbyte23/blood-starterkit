# Agent guide — BloodUI starter kit

This is a Blood workspace with two members: `app` (the program to edit) and
`vendor/blood-ui` (a vendored copy of BloodUI — treat as read-only upstream material).

## Commands

```sh
blood check    # after every edit; auto-syncs disk
blood test     # 55 tests: kit state/headless + vendored suite
blood run app.main.main   # native window (or: cd app && blood run)
blood guide            # syntax/laws; `blood guide std` typed stdlib; `blood guide list` topics
```

## Blood rules (quick list)

- Files use `namespace a.b`; there are no imports — dot paths, never `::`.
- Omit semicolons. `let` bindings are mutable by default (no `let mut`). Use `.len()`.
- Function parameters borrow unless marked `mut` or `move`; repeat ownership at call sites.
- `if` and `match` are expressions; `match` must cover every variant.
- Effects: declare with `needs`, failures with `fails`, propagate with `?`.
- `@derive(Copy)` only for values that are safe to copy; never invent clone implementations.

## App conventions (the blueprint)

- `app/src/main.blood` owns `State` (plain `@derive(Eq)` values), `Msg`
  (`@derive(Eq, Show)`), pure `on`, `draw`, and the `ui.run` entry under
  `provide { ui.WindowHost }`. State transitions stay GPU-free so tests run headlessly.
- Pages take a concrete `mut v: ui.View<app.main.Msg>` (generic `<Msg>` will not unify
  with concrete `app.main.Msg` arguments). Reusable components (like `stat_card`) stay
  generic over `<Msg>`.
- Theme: `app.styles.theme.tokens(s.mode)` (the Blood palette) — a drop-in replacement for
  `blood_ui.styles.theme.tokens`; edit `app/src/styles/theme.blood` to re-skin, never hard-code
  colors in pages. Use `theme.*` fields and `blood_ui.styles.{spacing,radius,typography,box}` helpers.
  Palette trap: in the zinc tokens `secondary == muted == accent` — never put an
  active/hover fill on a surface of the same token (nav active states would vanish).
- Widget keys are stable test handles. Nav/submenu rows are stacks keyed
  `nav_<slug>` / `sub_<slug>` whose clickable node is the `action` child
  (`task_<i>` switches, `theme_toggle`, and `sidebar_toggle` likewise expose
  `action`); headless
  tests find nodes via `ui.key(...).child(...)` chains and activate with
  `w.input_with(mut state, .Activate { id }, draw, on)`.
- Routes: variant + `title`/`slug` arms + `all_routes()` entry + dispatch arm in `draw`.
  The sidebar iterates `all_routes()`, so new routes need no layout edits.
- Responsive: `draw` switches to compact below 760 pt (blood-ui's rule) — sidebar column
  hidden, header shows `menu_trigger`, `nav_sheet` overlays the nav, content padding tightens.
  Navigation messages close the sheet. Headless tests cover it with a narrow 420 pt scene;
  keep both paths rendering when changing the shell.
- Auth: `draw` gates the shell on `State.signed_in`; `src/auth.blood` is the pure demo
  validator. For a real backend replace `validate` (keep `LoginError` + session fields as
  the UI contract). Headless shell tests set `signed_in = true` first; the login screen
  hangs off `login_root`.
- Web: `src/web.blood` is the zero-import WASM surface bridge; rebuild `web/app.wasm` with
  `scripts/build-web.sh` (pwsh equivalent in the README) after app changes. Keep
  `web/route-meta.js` codes in sync with `Route.to_code/from_code`. Host JS (`host.js`,
  `window.js`, `render.js`, `abi.js`, `editor.js`, `trap.js`, `ui.wgsl`) is generic BloodUI
  material — re-copy from upstream rather than forking. Optional exports (copy/link/toast)
  are guarded by the host; add them to `web.blood` + the `ffi` list only when the app needs them.

## Vendored BloodUI

- Do not edit `vendor/blood-ui` except deliberate forks; every edit must be re-applied
  on re-sync. Its only intentional difference from upstream: no `toolchain:` field
  (root-only in workspaces).
- Prefer existing `blood_ui.components.*` / `blood_ui.primitives.*` / `blood_ui.styles.*`
  helpers over writing parallel abstractions in `app`.
