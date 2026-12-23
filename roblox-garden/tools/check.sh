#!/bin/bash
# Type check and lint. Needs rojo, luau-lsp and Roblox's type definitions.
set -e
cd "$(dirname "$0")/.."
DEFS=${DEFS:-$HOME/globalTypes.d.luau}
rojo sourcemap default.project.json -o build/sourcemap.json
luau-lsp analyze --sourcemap=build/sourcemap.json --definitions=@roblox="$DEFS" --no-strict-dm-types src
echo "types ok"
