#!/bin/bash
# Build the FPP v10 manual .docx (and, when possible, a matching .pdf) from the
# Markdown chapters.
#
# Usage:  ./build.sh            # builds ../FPP_Manual_v10.docx (+ .pdf)
#         OUT=/path/x.docx ./build.sh
#         PDF=0 ./build.sh      # build the .docx only, skip the PDF
#
# The PDF is produced by converting the just-built .docx with LibreOffice, so it
# matches the Word styling exactly. If LibreOffice isn't installed the PDF step is
# skipped with a hint (the .docx still builds). Install it via ./install.sh.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
MANUAL_DIR="$(dirname "$HERE")"
CHAPTERS_DIR="$MANUAL_DIR/chapters"
IMAGES_DIR="$MANUAL_DIR/images"
OUT="${OUT:-$MANUAL_DIR/FPP_Manual_v10.docx}"

# Chapters are combined in filename order (00-, 01-, 02- ...).
mapfile -t CH < <(find "$CHAPTERS_DIR" -maxdepth 1 -name '*.md' | sort)

if [ "${#CH[@]}" -eq 0 ]; then
    echo "No chapter markdown files found in $CHAPTERS_DIR" >&2
    exit 1
fi

echo "Building manual from ${#CH[@]} chapters ->"
printf '  %s\n' "${CH[@]##*/}"

# Stop on badly named images or wrong-case references; missing ones only warn.
python3 "$HERE/check-images.py" "$MANUAL_DIR"

# If any screenshot annotations exist, bake them onto a mirror of images/ in
# build/images/ and use that instead (raw images/ stays pristine). See
# annotations/README.md. Falls back to images/ if the annotate step fails.
IMG_DIR="$IMAGES_DIR"
RESOURCE_PATH="$MANUAL_DIR:$IMAGES_DIR:$CHAPTERS_DIR"
shopt -s nullglob
ANN_SPECS=( "$MANUAL_DIR"/annotations/*.yaml "$MANUAL_DIR"/annotations/*.yml )
if [ "${#ANN_SPECS[@]}" -gt 0 ]; then
    # Annotations exist, so they must render (annotate.py exits non-zero if the
    # imaging libs are missing); set -e then aborts rather than silently shipping
    # un-annotated images. Repos with no sidecars skip this and need no Pillow.
    python3 "$HERE/annotate.py" "$IMAGES_DIR" "$MANUAL_DIR/annotations" \
        "$MANUAL_DIR/build/images"
    IMG_DIR="$MANUAL_DIR/build/images"
    RESOURCE_PATH="$MANUAL_DIR/build:$RESOURCE_PATH"
fi

# --resource-path lets image paths in the markdown be relative to images/.
pandoc \
    "$MANUAL_DIR/metadata.yaml" \
    "${CH[@]}" \
    --from=markdown+pipe_tables+backtick_code_blocks+implicit_figures \
    --reference-doc="$HERE/reference.docx" \
    --resource-path="$RESOURCE_PATH" \
    --toc --toc-depth=4 \
    --number-sections \
    --top-level-division=chapter \
    -o "$OUT"

echo "Wrote $OUT"
ls -la "$OUT"

# --- PDF (optional) --------------------------------------------------------
# Convert the .docx to .pdf with LibreOffice so the PDF matches the Word styling
# from reference.docx exactly. Set PDF=0 to skip.
if [ "${PDF:-1}" != "0" ]; then
    SOFFICE="$(command -v libreoffice || command -v soffice || true)"
    # python3-uno (apt) only binds to the system interpreter, but a CI step like
    # actions/setup-python puts its own python3 first on PATH — that one is a
    # different interpreter with no `uno` module. Try the PATH python3 first,
    # then fall back to the system one, rather than silently skipping the PDF.
    UNO_PYTHON=""
    for candidate in python3 /usr/bin/python3; do
        if command -v "$candidate" >/dev/null 2>&1 \
            && "$candidate" -c 'import uno' >/dev/null 2>&1; then
            UNO_PYTHON="$candidate"
            break
        fi
    done
    if [ -n "$SOFFICE" ] && [ -n "$UNO_PYTHON" ]; then
        PDF_OUT="${OUT%.docx}.pdf"
        # Use a throwaway profile dir so headless runs don't clash with a desktop
        # LibreOffice session or a locked default profile.
        PROFILE="$(mktemp -d)"

        # Pandoc's TOC is a Word field with no cached entries (Word/LibreOffice
        # normally compute it when a human opens the file). A plain
        # `--convert-to pdf` skips that step, so the exported PDF's table of
        # contents comes out empty. update_toc_and_export_pdf.py drives
        # LibreOffice over its UNO API to recalculate the TOC before exporting.
        echo "Converting to PDF with $(basename "$SOFFICE") (updating TOC first) ->"
        "$UNO_PYTHON" "$HERE/update_toc_and_export_pdf.py" "$OUT" "$PDF_OUT" "$PROFILE"
        rm -rf "$PROFILE"
        if [ -f "$PDF_OUT" ]; then
            echo "Wrote $PDF_OUT"
            ls -la "$PDF_OUT"
        else
            echo "PDF conversion did not produce $PDF_OUT" >&2
            exit 1
        fi
    elif [ -n "$SOFFICE" ]; then
        echo "Skipping PDF: python3-uno not found (needed to update the table of" \
             "contents before export; install it with ./install.sh, or set PDF=0" \
             "to silence this)." >&2
    else
        echo "Skipping PDF: LibreOffice not found (install it with ./install.sh," \
             "or set PDF=0 to silence this)." >&2
    fi
fi
