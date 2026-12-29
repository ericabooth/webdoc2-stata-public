# webdoc2

**A Bootstrap‑5 reporting wrapper for Ben Jann's [`webdoc`](https://ideas.repec.org/c/boc/bocode/s458209.html): it turns a Stata do‑file into a full HTML report without writing HTML. This program builds heavily on Ben Jann's Stata programming; see [https://github.com/benjann](https://github.com/benjann)**

`webdoc2` is a thin layer of conveniences on top of `webdoc`. You keep writing Stata. `webdoc2` gives you short, semantic commands (`wputh1`, `button`, `graphbutton`, `wdnavbar`, `wdtoc`, …) that compile to a polished, responsive, Bootstrap‑5‑themed HTML document with collapsible code panels, an in‑page table of contents, a navbar with anchor‑linked dropdowns, captioned figures, and embedded iframes.

```stata
wdinit quickstart, replace

wputh1 Quickstart
wput   This page was generated from a 20-line Stata do-file by webdoc2.

wputh2 Run a regression and show the output inline
wd
sysuse auto, clear
regress price mpg weight
wdclose

wputh2 A second regression, collapsed by default
button
sysuse auto, clear
regress price mpg weight foreign
buttonclose

webdoc close
```

That's a complete, navigable HTML report. Run `webdoc2 quickstart.do, open` and your browser opens it.

> [!IMPORTANT]
> **webdoc2 is a wrapper, not a fork.** It calls into Ben Jann's `webdoc` for the heavy lifting. **Changes to `webdoc` upstream may break `webdoc2`**. This is the trade‑off for the convenience layer. Keep a copy of the `webdoc.ado` that works; if you hit a parse error after a `webdoc` update, go back to that copy or open an issue.

---

<img width="720" height="405" alt="webdoc2 turns a Stata do-file into a website without HTML: a short sample do-file beside the report page it makes" src="https://github.com/user-attachments/assets/91a8c759-0048-48d9-abfc-0d7b91580025" />

## Why you'd reach for this

- **Literate programming in plain Stata.** Headings, paragraphs, code blocks, graphs, lists, navbars: every output type is a one-word command (`wputh2`, `button`, `wdlist`, `wdnavbar`…). You write no `<div class="...">` boilerplate, no HTML escapes, and no JavaScript.
- **Click-to-expand code and graph panels.** `button`/`buttonclose` and `graphbutton`/`graphbuttonclose` wrap any logged block in a Bootstrap accordion. Readers see your narrative; they click to dig into the code.
- **Auto-anchored headings and TOC.** `wputh1 Summary Statistics` emits `<h1 id="summary-statistics">…</h1>` and JavaScript fills a `wdtoc` placeholder with links to every heading on the page, so you set no `id` by hand.
- **Responsive Bootstrap-5 navbar.** `wdnavbar` + `wdnavdropdown` give you a navbar with dropdown menus to in-page anchors and top-level external links. You write no HTML.
- **Embed dashboards.** `wdiframe sparkta_dashboard.html, height(800px)` drops an interactive dashboard into the report. It works with [`sparkta`](https://ideas.repec.org/c/boc/bocode/s459646.html) and `statashiny`.
- **Reproducible by default.** Every report is built by re-running the do-file. Numbers, figures, and panel contents always match the code that produced them.
- **Build, open, and clean up.** `webdoc2 myreport.do, open cleanup` runs the do-file, deletes the intermediate logs, and opens the HTML in your default browser.

---

<img width="720" height="405" alt="What webdoc2 builds: multi-page sites, a table of contents in each page, searchable tables, and captioned Stata graphs" src="https://github.com/user-attachments/assets/90835d58-5f33-4c3a-a58b-1888ba817583" />

## Installation

`webdoc2` is a wrapper, so install Ben Jann's `webdoc` first. `webdoc2` requires Stata 14 or newer.

### 1. Install the upstream dependency (Ben Jann's `webdoc`)

```stata
ssc install webdoc, replace
```

That comes from SSC and is a hard dependency. `webdoc2` will not work without it.

### 2. Install `webdoc2` itself from GitHub

```stata
net install webdoc2, from("https://raw.githubusercontent.com/ericabooth/webdoc2-stata-public/main/") replace
```

This puts the `.ado` files and the help file in your `PLUS` directory.

### 3. (Optional) Get an editable `header.html`

`net install` copies only recognised extensions (`.ado`, `.sthlp`, …), so `header.html` (the Bootstrap‑5 CSS/JS template) is an **ancillary** file. You do not need it: when no `header.html` is in the working directory or on the adopath, `wdinit` uses an identical built-in copy stored in `_webdoc2_header.ado`, which `net install` does place. Fetch the file only to edit it into a custom theme. To get the editable copy, run `net get`, which places it in the current directory:

```stata
net get webdoc2, from("https://raw.githubusercontent.com/ericabooth/webdoc2-stata-public/main/")
```

`wdinit` uses a `header.html` in the current directory first, so run your report build from the folder you dropped it in. To make it available everywhere instead, copy it once onto your adopath:

```stata
copy header.html "`c(sysdir_personal)'header.html", replace
```

### 4. Confirm it's wired up

```stata
which webdoc2          // should print the .ado path
findfile _webdoc2_header.ado      // built-in header that wdinit falls back to
help  webdoc2          // shows the full reference
```

If `header.html` is missing and no `headerfile()` is named, `wdinit` uses the built-in header. `headerfile()` accepts absolute paths, paths relative to the working directory, `~/` paths, and file names on the adopath. See [Troubleshooting](#troubleshooting) below.

### Re-installing later

Run the install line again:

```stata
net install webdoc2, from("https://raw.githubusercontent.com/ericabooth/webdoc2-stata-public/main/") replace
discard
which webdoc2
help webdoc2
```

If `ado uninstall webdoc2` stops because the name matches more than one package, Stata has recorded the package twice, for example once from GitHub and once from a folder. Type `ado dir webdoc2` to see each entry's number, uninstall the first with `ado uninstall [1]` (use the number shown), and then list and uninstall the other.

### Manual install (no internet)

Drop every file from this repo (every `.ado` including `_webdoc2_header.ado`, the `.sthlp`, and optionally `header.html`) into a folder on your Stata `adopath`, such as `c(sysdir_personal)`. Then `help webdoc2` should work.

---

## Quickstart

Save the example as `report.do` and run `webdoc2 report.do, open`. (Both [examples/quickstart.do](examples/quickstart.do) and [examples/mwe_full.do](examples/mwe_full.do) are in this repo.)

```stata
wdinit report, replace

wputh1 My first webdoc2 report
wput   Everything below was generated by Stata.

wputh2 Inline log
wd
sysuse auto, clear
summarize price mpg weight
wdclose

wputh2 Click-to-view code
button
sysuse auto, clear
regress price mpg weight
buttonclose

wputh2 Click-to-view graph
graphbutton
sysuse auto, clear
scatter price mpg
wgraph, width(600)
graphbuttonclose

webdoc close
```

That's a complete, working report. Run `webdoc2 report.do, open`.

---

## A fuller tour

```stata
wdinit report, replace

* Navbar with anchor-linked dropdown + external link
wdnavbar My Report
wdnavdropdown Contents
    wdnavdropdownitem Intro     , href(#intro)
    wdnavdropdownitem Analysis  , href(#analysis)
    wdnavdropdownitem Findings  , href(#findings)
wdnavdropdownclose
wdnavitem Stata , href(https://www.stata.com)
wdnavbarclose

* Intro + auto TOC
wputh1 Intro
wdtoc  Contents, depth(2)
wput   This report was built from a single Stata do-file.

* Analysis section
wputh1 Analysis
wputh2 Summary statistics
wd
sysuse auto, clear
summarize price mpg weight
wdclose

wputh2 Regression (collapsible)
button
regress price mpg weight foreign
buttonclose

wputh2 Scatter (collapsible graph)
graphbutton
twoway (scatter price mpg) (lfit price mpg), legend(off)
wgraph, width(700)
graphbuttonclose

* Findings as bullets
wputh1 Findings
wdlist
    wditem Price rises with weight.
    wditem MPG falls as weight rises.
    wditem Foreign cars are lighter on average.
wdlistend

* Optional: embed an interactive dashboard
* wdiframe dashboard.html, height(800px)

webdoc close
```

Build with `webdoc2 report.do, open cleanup`.

See [examples/mwe_full.do](examples/mwe_full.do) for a longer example that uses every command except `wdimg` and `wdiframe`.

---

## Command cheat sheet

| Command | What it emits |
| --- | --- |
| `wdinit [NAME] [, replace title(TEXT) headerfile(PATH) webdoc-init-options]` | Open a report (Bootstrap‑5 header injected). Quote a name with spaces. Without a name the report is `DOFILE.html`. `title()` names the browser tab. |
| `webdoc close` | Close and write the HTML. (Last line of every do‑file.) |
| `wput TEXT` | `<p>TEXT</p>` |
| `wputh1 TEXT` / `wputh2` / `wputh3` | `<h1 id="auto-slug">TEXT</h1>`; the `id` is auto-derived from the text |
| `wd [NAME] [, stlog-options]` … `wdclose` | Inline logged code block (`webdoc stlog`; not `nooutput`/`nodo`/`cmdlog`/`dosave`) |
| `button ["LABEL"] [, label(TEXT) open]` … `buttonclose` | Collapsible panel (runs the code, logs the output). The label is "Click to view code" unless you give one; `open` starts the panel expanded (1.1.12) |
| `graphbutton` … `graphbuttonclose` | Same as `button` but for graphs; pair with `wgraph` inside the block |
| `wgraph [NAME] [, width(N) webdoc-graph-options]` | Export the last graph (as `NAME.png` when named) at width `N` pixels; use inside `graphbutton`/`graphbuttonclose` |
| `wdnavbar BRAND [, color() bg() brandhref(URL) id()]` … `wdnavbarclose` | Responsive navbar (defaults `navbar-dark`, `bg-dark`, `#`, `mainNavbar`). To keep it in view while the reader scrolls, use `bg(bg-dark sticky-top)`. |
| `wdnavitem LABEL, href(URL) [active]` | Top‑level nav link (external URL or subpage) |
| `wdnavdropdown LABEL [, id()]` … `wdnavdropdownclose` | Dropdown menu inside the navbar |
| `wdnavdropdownitem LABEL, href(#anchor)` | One item inside a dropdown; `#anchor` matches a `wputh*` auto‑id |
| `wdtoc [TITLE] [, depth(N) id() center indent(CSS length)]` | In‑page table of contents (JS auto‑fills with heading links) |
| `wdwidth 1100px` | Set the width of the page and center it (any CSS length; `wdwidth` alone means 90%). A page without `wdwidth` fills the browser window. |
| `wdimg PATH [, width() alt() caption(TEXT) src()]` | Static image, optionally wrapped in `<figure>` |
| `wdiframe SRC [, width() height(H) class() border src()]` | Embed an iframe (dashboards, sub‑reports). For a `sparkta2` page, `height()` is the starting height and the header then fits the iframe to the page; to keep a fixed height, write the iframe with `webdoc put` and the attribute `data-skip-resize="1"` |
| `wdlist` / `wditemize` / `wdenumerate` … `wditem TEXT` … `wdlistend` | Dashed / round / numbered lists |
| `webdoc2 help` | Check that `webdoc` and the header are found, then show the help file |

Full reference: `help webdoc2` after install.

---

## Build options

```stata
webdoc2 myreport.do [, open cleanup OPTIONS]
```

| Option | What it does |
| --- | --- |
| `open` | After build, open the HTML in your default browser (`open` on macOS, `start` on Windows, `xdg-open` on Linux). |
| `cleanup` | Delete the intermediate `REPORT_1.log`, `REPORT_2.log`, … (and `.smcl`) files generated for each `wd`/`button`/`graphbutton` block. PNG/JPG graph files are kept (the HTML references them), and so are a `REPORT.log` of your own and logs numbered above the last section of the report. |
| `replace` | Not needed: `webdoc2` always passes `replace` to `webdoc do`, so rebuilding over an existing report works. |
| other | Any other option is passed through to `webdoc do` unchanged (e.g. `grdir()`, `nodo`). `logall` stops with r(198), because it would wrap `wdinit` and the other webdoc2 commands in stlog sections. |

A relative `wdinit` name is relative to Stata's working directory, not to the do-file: `webdoc2 sub/report.do` run from the parent folder writes `report.html` in the parent folder. Build from the do-file's folder, or add the `cd` option (`webdoc2 sub/report.do, cd`).

---

## Gotchas (memorize these; otherwise your do-file is misparsed without warning)

These are the lessons from building real reports with `webdoc2`. Some of these are in the help file too:

1. **Heading slugs are ASCII only.** `wputh1 Résumé` gets `id="r-sum"`: accented letters are dropped. For such headings, write the tag yourself with `webdoc put <h1 id="resume">Résumé</h1>`.
2. **`button … buttonclose` RUNS the code between them.** It does not just *show* it. To display a sample command in docs, use `webdoc put` with `<pre>` HTML, or escape the command.
3. **Don't put `/*` inside any `wput` / `wputh*` text.** Stata reads `/*` as the start of a block comment and treats the rest of the do‑file as a comment. Use HTML entities (`&#42;`) or rephrase.
4. **Compound quotes (`` `"..."' ``) are fine inside logged blocks,** also when a long command wraps across lines in the log.
5. **A left single quote starts a macro name.** ``wput use `name' here`` prints "use here", because Stata replaces `` `name' `` with the macro's contents. Use `&#96;` for the character. An apostrophe on its own (`Radyakin's`) is fine.
6. **`wdnavbar*` and `wdwidth` go OUTSIDE any `wd`/`button` block.** They emit HTML structure; the logger interprets them as Stata commands inside a stlog.
7. **`else` starts a line of its own.** `} else {` stops the build with "code follows on the same line as close brace", r(198), as in any do-file.
8. **`wd` takes `webdoc stlog` options, but not `nooutput`, `nodo`, `cmdlog`, or `dosave`.** `webdoc do` applies those only to literal `webdoc stlog` lines it finds when scanning the do-file, so `wd` stops with r(198) when you give it one of them. Write `webdoc stlog, nooutput` … `webdoc stlog close` for such sections.
9. **Iframes in a page opened from disk.** When you open the HTML via `file://`, some browsers may refuse to show an iframe whose file is in *another folder*. Either co-locate the iframe target with the report, or serve the directory with `python3 -m http.server`.

---

## Troubleshooting

**`wdinit: header.html not found ... built-in header (_webdoc2_header.ado) is not installed`**

This appears only when `_webdoc2_header.ado` is missing too (for example after copying files by hand). Check:

```stata
which webdoc2
findfile _webdoc2_header.ado
```

Reinstall with `net install webdoc2, ... replace`, fetch `header.html` with `net get webdoc2`, or name a theme: `wdinit myfile, replace headerfile("my_theme.html")`.

**`file ...file.tmp already exists`**

A stale tempfile from a prior crashed build. Copy the full path from the error, run `rm "paste_path_here"` in Stata, re-run `webdoc2`.

**`webdoc stlog not allowed within stlog section`, r(499)**

A `wd`, `button`, or `graphbutton` above that line was not closed. Add `wdclose`, `buttonclose`, or `graphbuttonclose`. `webdoc2 help` checks that `webdoc` and the header are found.

**The HTML built but the iframe is blank.**

Open the rendered HTML, open the browser's JS console (`Cmd-Option-J` in Chrome on Mac). Look for a missing file or a same-origin error. Check the file name, co-locate the iframe target with the report, or serve via `python3 -m http.server`.

**My `webdoc` updated and now everything breaks.**

`webdoc2` calls into `webdoc` internals. Go back to a copy of the `webdoc.ado` that worked, or open an issue with the `webdoc` version string from `which webdoc`.


An example site built with `webdoc2`: <https://ericabooth.github.io/Webdoc2_Example_Site/>

---

## Version history

- **1.1.12** (2026-12-27): `button` takes an optional label, as `button "Show code"` or `button, label(Show code)`, and `open` starts the panel expanded; a bare `button` is unchanged. The header sets the height of an iframe that holds a `sparkta2` page to the height that page reports; an iframe with the attribute `data-skip-resize` keeps its height. Text with a word in backticks, as in Markdown, no longer stops `wput`, `wditem`, the menu commands, and the heading commands with r(198) or r(132).
- **1.1.11** (2026-12-27): `cleanup` looks for the numbered log files where `logdir()` and `prefix()` of `wdinit` put them. When a build stops with an error before the do-file writes its report, an earlier `DOFILE.html` is kept. `cd` works from folders with spaces in their paths.
- **1.1.10** (2026-12-27): `cleanup` deletes the numbered log files up to the number of the last logged section in the report, and keeps files with higher numbers.
- **1.1.9** (2026-12-27): the text commands, menu labels, `alt()`, and `caption()` keep quoted words inside the text, as in `wput "A" and "B"`.
- **1.1.8** (2026-12-25): `wdwidth` sets the width of the whole page, navbar included, and centers it.
- **1.1.7** (2026-12-25): `wdinit` accepts `title()` for the browser tab, and a long `wdnavbar` menu continues on a second row.
- **1.1.6** (2026-11-09): `webdoc2 help` checks the setup and then opens the help file. `wdinit` works without a name, names and labels may be typed in quotes, `wgraph` accepts a graph name, `open` accepts `~/` paths, and `cleanup` deletes only the numbered log files that `webdoc` writes.
- **1.1.5** (2026-11-09): `wdinit` uses a built-in header when `header.html` is not installed, and `headerfile()` accepts absolute and `~/` paths. `wdimg` writes `width()` and `alt()` to the HTML. `wd` now stops when it is given `nooutput`, `nodo`, `cmdlog`, or `dosave` (earlier versions showed the output; `webdoc stlog, nooutput` hides it).
- **1.1.4** (2026-11-08): `wdnavbar` accepts `brandhref()`.

---

## Acknowledgments

`webdoc2` is built on top of **`webdoc`** by **Ben Jann** (University of Bern). Install it from SSC: `ssc install webdoc`. Without `webdoc` doing the actual literate‑programming work, none of this layer exists.

The Bootstrap‑5 theme draws from the upstream Bootstrap CDN and a small amount of hand‑rolled CSS in `header.html`.

---

## Companion book

`webdoc2` is used in Chapters 2 and 12 of:

Booth, E. A., and E. Teas. January 2027. *Applied Program Evaluation Using Stata:
A Practical Workflow from Data to Deliverables*. Austin, TX: Applied Evidence Press.
<https://ericabooth.github.io/applied-evaluation-stata/>

## Author

Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com).

Issues and PRs welcome at [github.com/ericabooth/webdoc2-stata-public](https://github.com/ericabooth/webdoc2-stata-public).
