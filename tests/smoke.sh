#!/usr/bin/env bash
set -euo pipefail
image="${1:?Usage: bash tests/smoke.sh IMAGE [PDF_OUTPUT_DIR]}"
pdf_output_dir="${2:-}"
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# Use a fresh temporary workspace to avoid stale auxiliary files.
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
cp -R "$root/." "$work/"
rm -rf -- "$work/sample/build"
docker run --rm --network none \
    --user "$(id -u):$(id -g)" \
    --mount "type=bind,source=$work,target=/work" \
    --workdir /work/sample \
    "$image"
bash "$root/check-build.sh" "$work/sample/build" lualatex

# Export only the PDF from a successful run; auxiliary files stay temporary.
if [[ -n "$pdf_output_dir" ]]; then
    mkdir -p -- "$pdf_output_dir"
    cp -- "$work/sample/build/main.pdf" "$pdf_output_dir/lualatex.pdf"
fi
