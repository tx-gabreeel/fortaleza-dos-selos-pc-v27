#!/usr/bin/env bash
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-godot}"
OUT_DIR="$PROJECT_DIR/build/web"
mkdir -p "$OUT_DIR"

if ! command -v "$GODOT_BIN" >/dev/null 2>&1 && [[ ! -x "$GODOT_BIN" ]]; then
  echo "Não encontrei o executável Godot. Defina GODOT_BIN=/caminho/para/godot." >&2
  exit 1
fi

"$GODOT_BIN" --version
"$GODOT_BIN" --headless --editor --path "$PROJECT_DIR" --quit
"$GODOT_BIN" --headless --path "$PROJECT_DIR" --export-release "Web" "$OUT_DIR/index.html"
[[ -f "$OUT_DIR/index.html" ]] || { echo "index.html não foi criado." >&2; exit 1; }
(
  cd "$OUT_DIR"
  zip -r "$PROJECT_DIR/Fortaleza-dos-Selos-Web.zip" .
)
echo "Exportação criada em $OUT_DIR e Fortaleza-dos-Selos-Web.zip"
