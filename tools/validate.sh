#!/usr/bin/env bash
set -euo pipefail

lua_compiler="${LUA_COMPILER:-}"
lua_runtime="${LUA_RUNTIME:-}"
if [[ -z "$lua_compiler" ]]; then lua_compiler="$(command -v luac5.1 || command -v luac || true)"; fi
if [[ -z "$lua_runtime" ]]; then lua_runtime="$(command -v lua5.1 || command -v lua || true)"; fi
if [[ -z "$lua_compiler" || -z "$lua_runtime" ]]; then
  echo "Lua compiler and runtime not found. Install Lua 5.1 or set LUA_COMPILER and LUA_RUNTIME." >&2
  exit 1
fi

first_party=(nop-*.lua Data/*.lua)
for file in "${first_party[@]}"; do
  # Some inherited locale files contain a UTF-8 BOM that Lua accepts in-game
  # but luac 5.1 does not, so validate them separately after stripping it.
  if [[ "$file" == nop-locale-* ]]; then
    sed '1s/^\xEF\xBB\xBF//' "$file" | "$lua_compiler" -p -
  else
    "$lua_compiler" -p "$file"
  fi
done

"$lua_runtime" tools/validate_rules.lua
"$lua_runtime" tools/test_rules.lua
"$lua_runtime" tools/test_button_style.lua
git diff --check
