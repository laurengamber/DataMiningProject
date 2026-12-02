#!/bin/sh
# Run from any directory. Requires Python 3 and a TeX distribution with Beamer.
set -eu
presentation_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
build_dir=$(mktemp -d "${TMPDIR:-/tmp}/av-news-presentation.XXXXXX")
trap 'rm -rf "$build_dir"' EXIT HUP INT TERM
cd "$presentation_dir"
python3 prepare-presentation-data.py
for source in av-news-presentation av-news-presenter; do
    if ! latexmk -pdf -interaction=nonstopmode -halt-on-error -outdir="$build_dir" "$source.tex" > "$build_dir/$source.build.log" 2>&1; then
        cat "$build_dir/$source.build.log"
        exit 1
    fi
    if grep -E 'Overfull \\[hv]box|Missing character' "$build_dir/$source.log"; then
        echo "Resolve the layout or font warnings before using the presentation."
        exit 1
    fi
    cp "$build_dir/$source.pdf" "generated/$source.pdf"
done
echo "Built generated/av-news-presentation.pdf and generated/av-news-presenter.pdf"
