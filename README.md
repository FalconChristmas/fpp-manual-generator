# FPP Manual Generator

Tooling and source for building the **Falcon Player (FPP) User Manual** (v10) in
three formats from a single set of Markdown chapters:

- a Microsoft Word `.docx` (Pandoc)
- a `.pdf` (LibreOffice converts the `.docx`, so it inherits the Word styling)
- a browsable **online web edition** — a searchable, sidebar-navigated site built
  with MkDocs + Material and published live at **<https://manual.falconplayer.com/>**

This lives in its own repository so the manual and its build tooling can be
installed *alongside* FPP on a device when the manual needs updating, without
adding manual‑related churn to the core `fpp` repo.

The manual is authored in Markdown and illustrated with real screenshots captured
from a running FPP web UI (optionally annotated with arrows, callouts and
redactions at build time). The `chapters/` folder is the single source of truth:
`./generate.sh` builds the `.docx` and `.pdf`, and `./generate-web.sh` builds the
web edition, which also offers both documents as downloads.

## Installing from Github

cd /opt && git clone https://github.com/FalconChristmas/fpp-manual-generator
cd /opt/fpp-manual-generator && ./install.sh

## Directory Structure

```
install.sh          Install the build/capture dependencies (Debian/Ubuntu)
generate.sh         Build FPP_Manual_v10.docx (+ .pdf) from the chapters (no FPP needed)
generate-web.sh     Build the browsable web edition into web/site/ (no FPP needed)
annotate.sh         Render annotated screenshots into build/images/ for preview
capture.sh          (Re)capture screenshots from a running FPP web UI -- also
                    supports touching up a single shot with --only; see
                    "Quick start" and "Screenshots" below for the use cases
metadata.yaml       Title-page metadata for the document
mkdocs.yml          MkDocs config for the web edition (theme, nav, search)
OUTLINE.md          Chapter plan / structure
COVERAGE.md         Coverage audit: every FPP UI page/tab vs. the chapter that
                    documents it; refreshed with tools/ui-inventory.py
chapters/           The manual, one Markdown file per chapter (combined in
                    filename order, e.g. 000-*, 002-*, 100-* ...)
images/             Raw screenshots referenced by the chapters (kept pristine)
annotations/        Optional YAML sidecars that mark up screenshots (see README there)
build/              Git-ignored: annotated screenshots baked by annotate.sh /
                    generate.sh / generate-web.sh (raw images/ stays untouched)
web/
  overrides/        MkDocs theme partial for the "Download PDF/Word" bar (tracked)
  css/              Extra stylesheet(s) for the web edition, e.g. nav indent (tracked)
  docs/             Git-ignored: chapters staged for MkDocs by build-web.sh
  site/             Git-ignored: the built static site (./generate-web.sh output)
tools/
  build.sh          Pandoc build (invoked by generate.sh)
  build-web.sh      MkDocs build (invoked by generate-web.sh)
  webify.py         Adapts a staged chapter for the web edition (strips Pandoc's
                    {-} markers, turns Note/Tip blockquotes into admonitions,
                    rewrites cross-chapter links); invoked by build-web.sh
  update_toc_and_export_pdf.py  Drives LibreOffice over its UNO API to
                    recalculate the .docx's table of contents before PDF
                    export; invoked by build.sh
  check-images.py   Checks image names and references before each build
  annotate.py       Bakes annotations/ onto images/ at build time (Pillow)
  shoot.py          Headless-Chromium screenshot driver (Chrome DevTools
                    Protocol; Python standard library only)
  filter_shotlist.py  Resolves capture.sh --only tokens (image name or page)
                      to shotlist lines
  shotlist.txt      The list of pages to screenshot
  shotlist-beaglebone.txt  Extra screenshots that need a BeagleBone Black
  reference.docx    Pandoc reference document (Word styles/template)
  settings-coverage.py  Reports FPP settings the manual doesn't mention yet, by
                    diffing a local FPP checkout's settings.json against
                    chapters/ (default /opt/fpp; no running FPP needed)
  ui-inventory.py   Prints a running FPP's web UI page/tab tree, to re-check
                    COVERAGE.md after an FPP release (needs a running FPP)
.github/workflows/  CI: builds all three deliverables and publishes the web
                    edition to GitHub Pages on every push to main
```

## Quick start

```bash
./install.sh          # one-time: pandoc, libreoffice, chromium, poppler-utils, python3,
                       # plus python3-uno (PDF table of contents), python3-pil/python3-yaml
                       # (screenshot annotations), and mkdocs-material (web edition)
./generate.sh         # build ./FPP_Manual_v10.docx (+ ./FPP_Manual_v10.pdf)
```

To refresh the screenshots against a live FPP (the device can be this one or a
remote):

```bash
./capture.sh                      # captures from http://localhost
./capture.sh http://192.168.1.50  # ...or a remote FPP
./capture.sh --only multiSync.png   # ...or just one (or a few) shots, by name
./generate.sh                     # rebuild with the new images
```

## Web edition

The same chapters also build into a browsable web site with a chapter sidebar and
built-in search (in the style of the xLights manual), using
[MkDocs](https://www.mkdocs.org/) with the Material theme:

```bash
./generate-web.sh          # build the static site into web/site/
./generate-web.sh serve    # live preview at http://localhost:8000
```

Both commands run entirely on your machine; neither one publishes anything.

- **`./generate-web.sh`** writes the finished site to `web/site/` and exits. Use it
  to check that the build works, or to get a copy to host yourself.
- **`./generate-web.sh serve`** runs a temporary preview until you press `Ctrl+C`.
  Use it while reviewing or editing. It does not update `web/site/`. The preview
  is built from a staged copy of the chapters, so it does not pick up edits made in
  `chapters/` while it is running: stop it and run the command again to see them.

The public site is built separately by GitHub when you push to `main` (see
[Publishing to GitHub Pages](#publishing-to-github-pages)). Your local `web/site/`
is git-ignored and is never uploaded.

`web/site/` is a self-contained folder of static HTML — host it on any web server,
GitHub Pages, Netlify, etc., or open `web/site/index.html` locally. It needs only
`mkdocs-material` (installed by `./install.sh`), no running FPP. The chapters stay
the single source of truth: `generate-web.sh` stages a copy under `web/docs/`
(git-ignored) and never edits `chapters/`. Chapters appear in the sidebar in
filename order, with the lowest-numbered chapter (*About This Manual*) as the home
page; nav labels come from each chapter's top-level heading. A not-yet-captured
screenshot is a non-fatal warning here too, so the site still builds.

The staging step (`tools/webify.py`) also turns the manual's `> **Note:** …` /
`> **Tip:** …` blockquotes into Material's styled admonition callouts for the web
edition — the `.docx`/`.pdf` keep the plain blockquotes.

### Publishing to GitHub Pages

`.github/workflows/deploy-web.yml` builds and publishes the web edition on every
push to `main` that changes manual content (and on demand from the Actions tab).
Enable it once under **repo Settings → Pages → Build and deployment → Source =
"GitHub Actions"**; the site then goes live at the public URL
<https://manual.falconplayer.com/> (a custom domain in front of GitHub Pages, which
also serves it at <https://falconchristmas.github.io/fpp-manual-generator/>).

## Annotating screenshots

Screenshots can be marked up with arrows, boxes, numbered callouts, highlights,
text labels, and blur/redactions — **without touching the raw images**. The raw
captures in `images/` stay pristine (so `capture.sh` can re-shoot them); the markup
lives in small YAML sidecars under `annotations/` and is baked on at build time into
`build/images/`, which the `.docx`, `.pdf`, and web builds all use automatically.

```bash
# 1. describe the overlays for images/status.png in annotations/status.yaml
# 2. preview placement:
./annotate.sh                 # renders build/images/*.png (images/ untouched)
# 3. rebuild the deliverables (they apply annotations for you):
./generate.sh
./generate-web.sh
```

Coordinates are pixels from the top-left of the source screenshot. The full sidecar
format, the list of annotation types, and an example are in
[`annotations/README.md`](annotations/README.md). Rendering needs `python3-pil` and
`python3-yaml` (installed by `./install.sh`). If `annotations/` contains sidecars
but those libraries are missing, the build **fails with a clear error** rather than
silently shipping un-annotated images — install the libraries or remove the
sidecars. (A repo with no sidecars skips the step entirely and needs neither.)

## Requirements

- **pandoc** – Markdown → `.docx`.
- **libreoffice** – converts the `.docx` → `.pdf` (headless) so the PDF matches the
  Word styling. Optional: if it's missing, `generate.sh` still builds the `.docx`
  and skips the PDF (or run `PDF=0 ./generate.sh` to skip it deliberately).
- **python3-uno** – lets `build.sh` drive LibreOffice over its UNO API to
  recalculate the .docx's table of contents before PDF export (a plain headless
  conversion leaves it empty). Optional like libreoffice itself: without it the
  PDF step is skipped with a hint.
- **mkdocs-material** – builds the web edition (`./generate-web.sh`). Only needed
  for the web output; the `.docx`/`.pdf` build doesn't use it.
- **python3-pil** / **python3-yaml** – render the screenshot annotations. Only
  needed if `annotations/` is used; a build with sidecars but without these libs
  fails loudly rather than dropping the annotations. A repo with no sidecars builds
  fine without them.
- **chromium** – headless screenshots. Started detached by `shoot.py`.
- **python3** – build/capture scripts.
- **poppler-utils** – only used when refreshing content from a reference PDF.
- A **running FPP** reachable over HTTP is required for `capture.sh` (not for
  `generate.sh`).

Two more scripts help audit manual coverage against FPP itself; neither is needed
for the regular build:

- **`tools/ui-inventory.py`** – walks a *running* FPP's web UI and prints its
  page/tab tree, to re-check [`COVERAGE.md`](COVERAGE.md) after an FPP release.
  Python standard library only.
- **`tools/settings-coverage.py`** – diffs a *local FPP source checkout's*
  `settings.json` (default `/opt/fpp`, no running instance needed) against
  `chapters/` and reports settings the manual doesn't mention. Python standard
  library only.

## Editing the manual

- Edit the Markdown in `chapters/`. Files are combined in filename order (a plain
  string sort, not numeric), so the 3-digit, zero-padded prefixes (`000-`, `002-`,
  `100-` …) set the book order — leave gaps so new chapters can be inserted without
  renumbering everything else.
- Name images `page[-part][-detail].png` (e.g. `settings-av.png`,
  `playlists-entryModal.png`); the full rules are under *Image names* in
  [`CLAUDE.md`](CLAUDE.md), and the build stops on a name that breaks them.
- Reference images as `images/<name>.png`; the build adds `images/` to Pandoc's
  resource path.
- Each chapter file should have a single top-level `#` heading (its chapter
  title); use `##`/`###` for sections.
- To link to a section — in the same chapter or a different one — tag its
  heading with an explicit id and link to that id with a plain anchor link:
  ```markdown
  ## Localization {#localization}
  ...
  see [FPP Settings → Localization](#localization)
  ```
  This works unmodified in the `.docx`/PDF (Pandoc resolves it directly).
  `tools/webify.py` additionally rewrites it for the web edition, where each
  chapter is a separate page, so the link points at the right page there too.
  A heading also needing Pandoc's "unnumbered" marker merges both into one
  attribute block — `{- #localization}`, not two separate `{-} {#localization}`
  blocks (Pandoc only honours the last one).
- **Always run `./generate.sh` to rebuild `FPP_Manual_v10.docx` after any change to
  manual content** (a chapter, an image, or the build config). The `.docx` is the
  deliverable, so a content change isn't finished until it's regenerated. The build
  needs only Pandoc — no running FPP — and a not‑yet‑captured screenshot is only a
  warning, so the build still succeeds.
- **Adding, removing, or renaming a chapter also means updating `mkdocs.yml`'s
  `nav:` list** for the web edition. Unlike the `.docx`/`.pdf` build (every file
  in `chapters/` is picked up automatically in filename order), the web edition's
  sidebar is an explicit tree in `mkdocs.yml`, grouped to mirror FPP's four web UI
  menus (Status/Control, Content Setup, Input/Output Setup, Help) so related pages
  nest under the right group. Add the new chapter's staged filename (its `chapters/`
  name unchanged) under the matching group — or top-level for front-/back-matter —
  or it simply won't appear in the web sidebar even though it's in the `.docx`.

### Formatting reference

Chapters are plain Markdown, parsed by Pandoc with
`markdown+pipe_tables+backtick_code_blocks+implicit_figures` for the `.docx`/PDF
and by MkDocs with `tables`, `admonition`, `attr_list` and `md_in_html` for the
web edition. Beyond ordinary prose and the heading-id links above:

- **Callout blockquotes** — a blockquote whose first line is `> **Keyword:** …`
  is rendered as a styled admonition box on the web edition (`tools/webify.py`
  converts it during staging); the `.docx`/PDF keep it as a plain blockquote.
  Only these keywords convert — anything else bolded at the start of a
  blockquote (e.g. a button name) is left as an ordinary blockquote:

  | Write | Renders as (web) |
  |---|---|
  | `> **Note:** …` | note |
  | `> **Tip:** …` | tip |
  | `> **Warning:** …` | warning |
  | `> **Caution:** …` | warning |
  | `> **Important:** …` | info |
  | `> **Changed:** …` | info |
  | `> **Screenshots:** …` | note |

- **Tables** — standard pipe tables (`| A | B |`).
- **Code** — fenced/backtick code blocks.
- **Images** — a standalone `![Caption](images/x.png)` on its own line becomes a
  captioned figure; if the image is missing at build time, Pandoc substitutes the
  caption text instead of failing (see "Screenshots" below for capturing the
  images themselves, and "Annotating screenshots" above for overlaying arrows,
  callouts, highlights or redactions on top of one).

Not currently used anywhere in the manual, and best avoided for consistency even
though Pandoc/MkDocs support them: footnotes, task-list checkboxes, definition
lists.

### Editing tips (VSCode)

The [Markdown All in One](https://marketplace.visualstudio.com/items?itemName=yzhang.markdown-all-in-one)
extension is handy for editing `chapters/*.md` — list auto-continuation, a table
formatter, and these default shortcuts:

| Shortcut | Action |
|---|---|
| `Ctrl/Cmd+B` | Toggle **bold** |
| `Ctrl/Cmd+I` | Toggle *italic* |
| `Ctrl+Shift+]` / `Ctrl+Shift+[` | Increase / decrease heading level |
| `Alt+C` | Check/uncheck a task list item |
| `Ctrl/Cmd+Shift+V` | Toggle Markdown preview |
| `Ctrl/Cmd+K V` | Open Markdown preview to the side |

## Screenshots

`tools/shotlist.txt` lists every page to capture. Each line is tab‑separated:

```
outfile.png <TAB> path_or_url <TAB> settle_ms [ <TAB> js_after_load [ <TAB> clip_height_px [ <TAB> crop_selector ] ] ]
```

- **settings tabs** are captured with a `#hash` so the page's onload JavaScript
  selects the correct tab (the driver forces a full reload per shot).
- an optional **`js_after_load`** expression runs after the page settles — used to
  open a modal (e.g. `showModelPreview('...')`) or click a sub‑tab before the shot.
- an optional **`clip_height_px`** captures just that many pixels from the top of a
  fixed‑height viewport — used to frame a centred modal or the top of a very tall
  page.
- an optional **`crop_selector`** (CSS) crops the shot to one element, leaving out the
  page header and footer — e.g. `.pageContent` for the main panel. Leave
  `clip_height_px` empty (two tabs in a row) if you only need the crop.

### Capturing a tab

Some pages select their tab from a URL `#hash` on load; others need the tab link
clicked with JavaScript. Check whether the page reads `location.hash` (as
`settings.php` does) to tell which one applies:

- **Hash-driven tab** — append `#tab-id` to the page column, no `js_after_load`
  needed:
  ```
  settings-mqtt.png	settings.php#settings-mqtt	4000
  ```
- **Click-driven tab** (e.g. `networkconfig.php`, `filemanager.php`) — put the JS
  that clicks the tab's link in the `js_after_load` column:
  ```
  fileManager-images.png	filemanager.php	4500	document.getElementById('tab-images-tab').click()
  ```

Either way, add the line to `tools/shotlist.txt` and capture just that shot with:

```bash
./capture.sh --only fileManager-images.png
```

### Capturing a modal

Add a `js_after_load` expression that opens the dialog — a helper function the
page already defines, or a jQuery `.click()` on the button that opens it — plus a
`clip_height_px` to frame it tightly instead of the whole page:

```
global-commandEditorModal.png	commandPresets.php	6000	ShowCommandEditor('demo',{command:'Start Playlist'},function(){})	1150
```

Then capture just that shot the same way:

```bash
./capture.sh --only global-commandEditorModal.png
```

By default `./capture.sh` (re)captures *every* line in the shotlist. To touch up
just one or a few shots without re-shooting (and potentially changing) everything
else, pass `--only` with a comma-separated list of tokens — each can be the
output image name *or* the page it's captured from (whichever you actually know
at the time), resolved by `tools/filter_shotlist.py`:

```bash
./capture.sh --only network-interface-eth0.png        # by output image name
./capture.sh --only networkconfig.php                  # by page (every shot of that page)
./capture.sh --only settings.php                       # by page's base, no #tab --
                                                         # captures every settings.php#... tab at once
./capture.sh --only network-global.png,multiSync.png http://192.168.1.50  # multiple tokens, remote FPP
```

A page can have more than one shotlist entry (a plain shot plus one or more
modal shots, e.g. `scheduler.php` has three) — matching by page captures all of
its entries, and `--only` always prints what each token resolved to before
capturing, so that's never a silent surprise. A token matching nothing (neither
an image name nor a page) prints a warning instead of failing silently.

Some screens require hardware or data that a given device may not have:

- **Cape screens** (Pixel Strings / LED Panel ports, Cape Info, EEPROM signing,
  Current Monitor) only render on a device with the relevant cape/hat. Their lines
  are commented at the bottom of `tools/shotlist.txt`; enable them on a
  cape‑enabled device.
- **BeagleBone screens** are listed in `tools/shotlist-beaglebone.txt`. Capture them
  with `./capture.sh http://<beaglebone-address> tools/shotlist-beaglebone.txt`.
- **Pixel Overlay preview modals** reference example model/submodel names; edit
  them to models present on your device, or remove those lines.

## Notes

- The manual's prose builds on the community FPP Manual originally written by Rick
  Harris (Poporacer), updated for FPP 10.
- `generate.sh` writes `FPP_Manual_v10.docx` (and `FPP_Manual_v10.pdf`) to the
  repository root; they are build artifacts and are git‑ignored by default.
