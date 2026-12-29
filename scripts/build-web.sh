#!/usr/bin/env bash
# Build the zero-import WebAssembly preview into web/app.wasm.
# Needs clang with the wasm32 target; BLOOD_CC / BLOOD_WASM_LD override discovery.
# Windows (PowerShell) equivalent:
#   $env:BLOOD_CC = 'C:\Program Files\LLVM\bin\clang.exe'
#   $env:BLOOD_WASM_LD = 'C:\Program Files\LLVM\bin\wasm-ld.exe'
#   blood build app.web --cdylib --target wasm32-unknown-unknown -o web/app.wasm
set -eu
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

blood="${BLOOD:-}"
if [ -z "$blood" ]; then
  if [ -x "$HOME/.blood/bin/blood" ]; then
    blood="$HOME/.blood/bin/blood"
  else
    blood="$(command -v blood || true)"
  fi
fi
if [ -z "$blood" ] || [ ! -x "$blood" ]; then
  echo "build-web: Blood compiler not found; set BLOOD=/path/to/blood." >&2
  exit 1
fi

if [ -z "${BLOOD_CC:-}" ] && ! command -v clang >/dev/null 2>&1; then
  for llvm in "$HOME/.local/opt/blood-native/llvm23" "$HOME/.local/opt/llvm23" "/tmp/opencode/llvm23" "/tmp/opencode/llvm18/usr/lib/llvm-18"; do
    if [ -x "$llvm/bin/clang" ]; then
      BLOOD_CC="$llvm/bin/clang"
      BLOOD_WASM_LD="${BLOOD_WASM_LD:-$llvm/bin/wasm-ld}"
      export BLOOD_CC BLOOD_WASM_LD
      break
    fi
  done
fi

# app.web (src/web.blood) is the cdylib surface bridge: it exports open_surface /
# step_surface / edit_surface / read_surface_* and links in the app.
"$blood" build app.web --cdylib --target wasm32-unknown-unknown -o web/app.wasm
