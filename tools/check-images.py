#!/usr/bin/env python3
"""Check image names and image references before a build.

Errors (exit 1, stopping the build):
  - a file in images/, or an output name in tools/shotlist.txt, that breaks the
    page[-part][-detail] naming convention (see "Image names" in CLAUDE.md)
  - two images whose names differ only by upper/lower case
  - a chapter or annotation that names an existing image with the wrong case
    (works on Windows/macOS, broken on a Linux web server)
Warnings (the build continues):
  - a chapter or annotation that names an image that does not exist (yet)

Usage: check-images.py [manual_dir]
"""
import glob
import os
import re
import sys

NAME = re.compile(r"[a-z][A-Za-z0-9]*(-[a-z][A-Za-z0-9]*){0,2}\.(png|jpg)")
REF = re.compile(r"\]\(images/([^)\s]+)")


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(
        os.path.dirname(os.path.abspath(__file__)))
    errors, warnings = [], []
    images = sorted(f for f in os.listdir(os.path.join(root, "images"))
                    if not f.startswith("."))
    exact, by_lower = set(images), {}
    for f in images:
        if not NAME.fullmatch(f):
            errors.append(f"images/{f}: name does not follow page[-part][-detail]")
        if f.lower() in by_lower:
            errors.append(f"images/{f}: differs only by case from {by_lower[f.lower()]}")
        by_lower[f.lower()] = f

    def check_ref(where, name):
        if name in exact:
            return
        if name.lower() in by_lower:
            errors.append(f"{where}: {name} should be {by_lower[name.lower()]}")
        else:
            warnings.append(f"{where}: images/{name} does not exist")

    for path in sorted(glob.glob(os.path.join(root, "chapters", "*.md"))):
        with open(path, encoding="utf-8") as fh:
            for n, line in enumerate(fh, 1):
                for name in REF.findall(line):
                    check_ref(f"chapters/{os.path.basename(path)}:{n}", name)

    for ext in ("yaml", "yml"):
        for path in sorted(glob.glob(os.path.join(root, "annotations", "*." + ext))):
            base = os.path.basename(path)
            check_ref(f"annotations/{base}", os.path.splitext(base)[0] + ".png")

    with open(os.path.join(root, "tools", "shotlist.txt"), encoding="utf-8") as fh:
        for n, line in enumerate(fh, 1):
            if line.strip() and not line.startswith("#"):
                name = line.split("\t")[0].strip()
                if not NAME.fullmatch(name):
                    errors.append(f"tools/shotlist.txt:{n}: {name} does not follow "
                                  "page[-part][-detail]")

    for w in warnings:
        print(f"check-images: warning: {w}", file=sys.stderr)
    for e in errors:
        print(f"check-images: ERROR: {e}", file=sys.stderr)
    if errors:
        print('check-images: see "Image names" in CLAUDE.md', file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
