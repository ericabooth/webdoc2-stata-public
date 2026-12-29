*==============================================================================*
* test_webdoc2.do -- battery for webdoc2 v1.1.12
* Run:  stata-mp -b do test_webdoc2.do ["/path/to/pkg"]
* Requires Ben Jann's webdoc (ssc install webdoc), which webdoc2 wraps.
* webdoc commands act only while -webdoc do- is processing a do-file, so the
* battery writes a small inner do-file and drives it through webdoc do, then
* checks the HTML that lands on disk.
* Judge the run by the log: no r(NNN) errors, no "assertion is false".
* File cleanup uses Mata (no shell), so the battery runs on any OS.
*==============================================================================*
clear all
set more off

* remove a scratch folder and everything in it (Mata, no shell)
capture mata: mata drop _wd2t_rmtree()
mata:
void _wd2t_rmtree(string scalar d)
{
    string colvector f
    real scalar      i
    if (!direxists(d)) return
    f = dir(d, "files", "*")
    for (i = 1; i <= rows(f); i++) unlink(pathjoin(d, f[i]))
    f = dir(d, "dirs", "*")
    for (i = 1; i <= rows(f); i++) _wd2t_rmtree(pathjoin(d, f[i]))
    (void) _rmdir(d)
}
end

* count Mata file handles left open (probe closes each one it finds)
capture program drop _wd2t_nopen
program _wd2t_nopen, rclass
    local n 0
    forvalues i = 0/60 {
        capture mata: (void) _fclose(`i')
        if !_rc local ++n
    }
    return scalar n = `n'
end

if `"`1'"' != "" global pkgroot `"`1'"'
if `"$pkgroot"' == "" {
    capture findfile webdoc2.ado
    if !_rc {
        local fp `"`r(fn)'"'
        local s = max(strrpos(`"`fp'"', "/"), strrpos(`"`fp'"', "\"))
        if `s' > 1 global pkgroot = substr(`"`fp'"', 1, `s' - 1)
    }
}
if `"$pkgroot"' == "" {
    di as err "test_webdoc2: cannot locate webdoc2.ado."
    exit 601
}
confirm file "$pkgroot/webdoc2.ado"
adopath ++ "$pkgroot"
discard

* dependency: webdoc2 wraps Ben Jann's webdoc
capture which webdoc
if _rc {
    di as err "test_webdoc2: requires -webdoc- (ssc install webdoc)."
    exit 111
}

* work in a scratch directory
local wd0 "`c(pwd)'"
local site "`c(tmpdir)'/wd2_test_site"
mata: _wd2t_rmtree(st_local("site"))
mkdir "`site'"
cd "`site'"

*--- (1) an inner do-file driven by webdoc do builds the page -----------------*
file open h using "inner.do", write replace
file write h `"wdinit testpage, replace"' _n
file write h `"wput This is the battery body text."' _n
file write h `"wputh1 Battery Heading One"' _n
file write h `"webdoc close"' _n
file close h
webdoc do inner.do
confirm file "`site'/testpage.html"
di as res "TEST 1 OK: webdoc do inner.do writes testpage.html"

*--- (2) the HTML holds the body text, the heading, and the injected header ---*
local html = fileread("`site'/testpage.html")
assert strpos(`"`html'"', "battery body text") > 0
assert strpos(`"`html'"', "Battery Heading One") > 0
assert strpos(lower(`"`html'"'), "bootstrap") > 0
di as res "TEST 2 OK: body, h1, and Bootstrap header all present"

*--- (3) the h1 is a real tag, not escaped text -------------------------------*
assert strpos(`"`html'"', "<h1") > 0
di as res "TEST 3 OK: heading rendered as an <h1> tag"

*--- (4) rerunning webdoc do over existing output must not r(602) -------------*
* webdoc do injects its own optionless -webdoc init "inner"- because wdinit is
* invisible to its textual scan for init commands. The stray inner.html that
* init created made every rerun die with r(602) before wdinit executed; wdinit
* now removes the stray when it takes over, so a second pass replaces cleanly.
confirm new file "`site'/inner.html"
capture noisily webdoc do inner.do
assert _rc == 0
confirm file "`site'/testpage.html"
local html = fileread("`site'/testpage.html")
assert strpos(`"`html'"', "battery body text") > 0
confirm new file "`site'/inner.html"
di as res "TEST 4 OK: rerun with existing HTML replaces cleanly (no r(602))"

*--- (5) outside webdoc do, the wrappers refuse gracefully --------------------*
capture noisily wdinit failpage, replace
assert _rc == 0
confirm new file "`site'/failpage.html"
di as res "TEST 5 OK: outside webdoc do, wdinit declines and writes nothing"

*--- (6) wdimg writes width= and alt= (1.1.5) ---------------------------------*
file open h using "img.do", write replace
file write h `"wdinit imgpage, replace"' _n
file write h `"wdimg figure1.png, width(600) alt(Distribution of price)"' _n
file write h `"wdimg, src(viasrc.png) caption(Cap) alt(Alt text) width(50%)"' _n
file write h `"webdoc close"' _n
file close h
webdoc2 img.do, cleanup
local html = fileread("`site'/imgpage.html")
assert strpos(`"`html'"', `"<img src="figure1.png" width="600" alt="Distribution of price""') > 0
assert strpos(`"`html'"', `"<img src="viasrc.png" width="50%" alt="Alt text">"') > 0
di as res "TEST 6 OK: wdimg width() and alt() reach the HTML"

*--- (7) wd rejects scan-only stlog options instead of ignoring them (1.1.5) -*
* webdoc do applies nooutput/nodo/cmdlog/dosave only to literal webdoc stlog
* lines; wd used to accept and ignore them, publishing hidden output.
local i 0
foreach opt in "nooutput" "noout" "nodo" "cmdlog" "dosave" {
    local ++i
    file open h using "wdopt`i'.do", write replace
    file write h `"wdinit wdoptpage`i', replace"' _n
    file write h `"wd, `opt'"' _n
    file write h `"display "WD-SHOULD-NOT-SHOW""' _n
    file write h `"wdclose"' _n
    file write h `"webdoc close"' _n
    file close h
    capture noisily webdoc2 wdopt`i'.do, cleanup
    assert _rc == 198
    capture webdoc close
}
* a nooutput default on wdinit is caught too; wd, output overrides it
file open h using "wdopt6.do", write replace
file write h `"wdinit wdoptpage6, replace nooutput"' _n
file write h `"wd"' _n
file write h `"display "X""' _n
file write h `"wdclose"' _n
file write h `"webdoc close"' _n
file close h
capture noisily webdoc2 wdopt6.do, cleanup
assert _rc == 198
capture webdoc close
file open h using "wdopt7.do", write replace
file write h `"wdinit wdoptpage7, replace nooutput"' _n
file write h `"wd named7, output"' _n
file write h `"display "WD-SHOWN-OUT""' _n
file write h `"wdclose"' _n
file write h `"webdoc stlog, nooutput"' _n
file write h `"display "NATIVE-HIDDEN-OUT""' _n
file write h `"webdoc stlog close"' _n
file write h `"webdoc close"' _n
file close h
webdoc2 wdopt7.do, cleanup
local html = fileread("`site'/wdoptpage7.html")
assert strpos(`"`html'"', `"<span class="stres">WD-SHOWN-OUT"') > 0
assert strpos(`"`html'"', `"<span class="stres">NATIVE-HIDDEN-OUT"') == 0
di as res "TEST 7 OK: wd rejects nooutput/nodo/cmdlog/dosave; webdoc stlog, nooutput hides"

*--- (8) logall is rejected up front, not r(499) mid-build (1.1.5) ------------*
capture noisily webdoc2 inner.do, logall
assert _rc == 198
capture webdoc close
di as res "TEST 8 OK: webdoc2, logall stops with r(198)"

*--- (9) no file handle leaks across builds (1.1.5) ---------------------------*
_wd2t_nopen
forvalues k = 1/5 {
    quietly webdoc2 inner.do
}
_wd2t_nopen
assert r(n) == 0
local fails 0
forvalues k = 1/55 {
    capture quietly webdoc2 inner.do
    if _rc local ++fails
}
assert `fails' == 0
di as res "TEST 9 OK: 60 builds in one session, no leaked handles, no r(3611)"

*--- (10) wdnavbar brandhref() sets the brand link (1.1.4) --------------------*
file open h using "nav.do", write replace
file write h `"wdinit navpage, replace"' _n
file write h `"wdnavbar Brand A, brandhref(pageA.html) bg(bg-primary)"' _n
file write h `"wdnavbarclose"' _n
file write h `"webdoc close"' _n
file close h
webdoc2 nav.do, cleanup
local html = fileread("`site'/navpage.html")
assert strpos(`"`html'"', `"<a class="navbar-brand" href="pageA.html">"') > 0
assert strpos(`"`html'"', "bg-primary") > 0
di as res "TEST 10 OK: wdnavbar brandhref() lands in the HTML"

*--- (11) headerfile(): absolute path, path with a space, ~ path (1.1.5) ------*
mkdir "`site'/sub dir"
file open h using "`site'/sub dir/my head.html", write replace
file write h "<style>/*WD2-CUSTOM-HEADER*/</style>" _n
file close h
local cases `""`site'/sub dir/my head.html""'
local home : env HOME
if `"`home'"' == "" local home : env USERPROFILE
local hl = strlen(`"`home'"')
if `hl' > 0 & substr(`"`site'"', 1, `hl') == `"`home'"' {
    local cases `"`cases' "~`=substr(`"`site'"', `hl' + 1, .)'/sub dir/my head.html""'
}
local i 0
foreach hf of local cases {
    local ++i
    file open h using "hf`i'.do", write replace
    file write h `"wdinit hfpage`i', replace headerfile("`hf'")"' _n
    file write h `"wput custom header body"' _n
    file write h `"webdoc close"' _n
    file close h
    webdoc2 hf`i'.do, cleanup
    local html = fileread("`site'/hfpage`i'.html")
    assert strpos(`"`html'"', "WD2-CUSTOM-HEADER") > 0
    di as txt `"  headerfile("`hf'") OK"'
}
di as res "TEST 11 OK: headerfile() accepts absolute, spaced and ~ paths (`i' case(s))"

*--- (12) built-in header: identical to header.html, used when it is absent ---*
_webdoc2_header "`site'/builtin.html"
checksum "`site'/builtin.html"
local ck1 = r(checksum)
checksum "$pkgroot/header.html"
assert `ck1' == r(checksum)
* package copy without header.html, in place of the full one on the adopath
mkdir "`site'/nohdr"
local ados : dir "$pkgroot" files "*.ado"
foreach f of local ados {
    copy "$pkgroot/`f'" "`site'/nohdr/`f'"
}
adopath - "$pkgroot"
adopath ++ "`site'/nohdr"
discard
capture findfile header.html
local hashdr = (_rc == 0)
if !`hashdr' {
    webdoc2 inner.do
    local html = fileread("`site'/testpage.html")
    assert strpos(`"`html'"', "battery body text") > 0
    assert strpos(lower(`"`html'"'), "bootstrap") > 0
    di as res "TEST 12 OK: no header.html installed, wdinit used the built-in copy"
}
else di as txt "TEST 12 partial: another header.html is on the adopath (`r(fn)'); fallback build skipped"
adopath - "`site'/nohdr"
adopath ++ "$pkgroot"
discard

*--- (13) replace is an option, not a substring to delete (1.1.6) -----------
mkdir "`site'/replacefigs"
mkdir "`site'/figs"
file open h using "gr.do", write replace
file write h "wdinit grpage, replace" _n "graphbutton" _n "sysuse auto, clear" _n
file write h "scatter price mpg" _n "wgraph named13" _n "graphbuttonclose" _n "webdoc close" _n
file close h
webdoc2 gr.do, replace grdir(replacefigs) cleanup
confirm file "`site'/replacefigs/named13.png"
local g : dir "`site'/figs" files "*.png"
assert `"`g'"' == ""
di as res "TEST 13 OK: grdir(replacefigs) kept; wgraph passes its name"

*--- (14) quoted names and labels lose their quotes (1.1.6) -------------------
file open h using "q.do", write replace
file write h `"wdinit "qpage", replace"' _n
file write h `"wdnavbar "Quoted Brand", brandhref(home.html)"' _n
file write h `"wdnavitem "Quoted Item", href(a.html)"' _n
file write h `"wdnavbarclose"' _n
file write h `"wdtoc "Quoted Toc""' _n
forvalues k = 1/2 {
    file write h "button" _n `"display "b`k'""' _n "buttonclose" _n
}
file write h `"webdoc close"' _n
file close h
global tttt1 ""
webdoc2 q.do, cleanup
local html = fileread("`site'/qpage.html")
assert strpos(`"`html'"', `"href="home.html">Quoted Brand</a>"') > 0
assert strpos(`"`html'"', `"href="a.html">Quoted Item</a>"') > 0
assert strpos(`"`html'"', `"wd-toc-title">Quoted Toc</strong>"') > 0
assert strpos(`"`html'"', `"id="wdAcc1""') > 0 & strpos(`"`html'"', `"id="wdAcc2""') > 0
assert strpos(`"`html'"', "accordionExample") == 0
di as res "TEST 14 OK: quoted wdinit/wdnavbar/wdnavitem/wdtoc; unique accordion ids"

*--- (15) bare wdinit keeps webdoc's default document (1.1.6) -----------------
file open h using "bare.do", write replace
file write h "wdinit" _n "wput hello bare" _n "webdoc close" _n
file close h
webdoc2 bare.do
local html = fileread("`site'/bare.html")
assert strpos(`"`html'"', "hello bare") > 0 & strpos(lower(`"`html'"'), "bootstrap") > 0
di as res "TEST 15 OK: bare wdinit builds bare.html with the header"

*--- (16) wrapped compound-quoted command; cleanup keeps the user's log ------
file open h using "ml.log", write replace
file write h "MY OWN LOG" _n
file close h
file open h using "ml.do", write replace
file write h "wdinit ml, replace" _n "wd" _n `"local who "world""' _n
file write h "display " _char(96) _char(34) "Hello " _char(96) "who' this is a deliberately long compound-quoted display command that wraps past the log linesize" _char(34) "'" _n
file write h "wdclose" _n "webdoc close" _n
file close h
webdoc2 ml.do, cleanup
confirm file "`site'/ml.log"
confirm new file "`site'/ml_1.log"
local html = fileread("`site'/ml.html")
assert strpos(`"`html'"', "<span class=" + char(34) + "stinp" + char(34) + ">. wdclose") == 0
di as res "TEST 16 OK: no r(132) on wrapped compound quotes; ml.log kept"

*--- (17) a report next to a do-file run from elsewhere survives (1.1.6) ------
mkdir "`site'/sub"
file open h using "sub/rerun.do", write replace
file write h "wdinit rerun, replace" _n "wput hello rerun" _n "webdoc close" _n
file close h
cd "`site'/sub"
webdoc2 rerun.do
cd "`site'"
checksum "`site'/sub/rerun.html"
local len0 = r(filelen)
webdoc2 sub/rerun.do
checksum "`site'/sub/rerun.html"
assert r(filelen) == `len0' & `len0' > 0
confirm file "`site'/rerun.html"
di as res "TEST 17 OK: sub/rerun.html kept when built from the parent folder"

*--- (18) relative subfolder name + cd in the do-file; help returns 0 --------
mkdir "`site'/out"
mkdir "`site'/other"
file open h using "cd.do", write replace
file write h "wdinit out/cdtest, replace" _n "wd" _n `"display "x""' _n "wdclose" _n "cd other" _n "webdoc close" _n
file close h
webdoc2 cd.do, cleanup
cd "`site'"
confirm new file "`site'/out/cdtest_1.log"
capture noisily webdoc2 help
assert _rc == 0
di as res "TEST 18 OK: cleanup finds out/cdtest after cd; webdoc2 help returns 0"

*--- (19) title() names the browser tab; the menu wraps (1.1.7) --------------
file open h using "tt.do", write replace
file write h `"wdinit tt, replace title("Prices, wages, and rents")"' _n "wdnavbar Demo" _n "wdnavitem One, href(#one)" _n "wdnavbarclose" _n "wput hello" _n "webdoc close" _n
file close h
webdoc2 tt.do
local html = fileread("`site'/tt.html")
assert strpos(`"`html'"', "<title>Prices, wages, and rents</title>") > 0
assert strpos(`"`html'"', "navbar-nav flex-wrap") > 0
file open h using "tt2.do", write replace
file write h "wdinit, title(Bare title)" _n "wput hello" _n "webdoc close" _n
file close h
webdoc2 tt2.do
local html = fileread("`site'/tt2.html")
assert strpos(`"`html'"', "<title>Bare title</title>") > 0
file open h using "tt3.do", write replace
file write h "wdinit tt3, replace" _n "wput hello" _n "webdoc close" _n
file close h
webdoc2 tt3.do
local html = fileread("`site'/tt3.html")
assert strpos(`"`html'"', "<title>tt3.html</title>") > 0
di as res "TEST 19 OK: title() in named and bare wdinit; default title; wrapping menu"

*--- (20) wdwidth limits the page body; pages without it have no limit -------
file open h using "wt.do", write replace
file write h "wdinit wt, replace" _n "wdwidth 700px" _n "wput hello" _n "webdoc close" _n
file close h
webdoc2 wt.do
local html = fileread("`site'/wt.html")
assert strpos(`"`html'"', "--wd-page-width: 700px; } body { max-width: var(--wd-page-width)") > 0
file open h using "wt2.do", write replace
file write h "wdinit wt2, replace" _n "wdwidth" _n "wput hello" _n "webdoc close" _n
file close h
webdoc2 wt2.do
local html = fileread("`site'/wt2.html")
assert strpos(`"`html'"', "--wd-page-width: 90%; } body {") > 0
local html = fileread("`site'/tt3.html")
assert strpos(`"`html'"', "} body { max-width") == 0
di as res "TEST 20 OK: wdwidth sets the page width; pages without it fill the window"

*--- (21) quoted words inside free text and labels stay as typed (1.1.9) -----
file open h using "qt.do", write replace
file write h "wdinit qt, replace" _n `"wput "A" and "B""' _n `"wputh1 "Good" and bad"' _n `"wputh2 "Whole, quoted""' _n
file write h "wput = equals first" _n `"wdimg a.png, alt(Say "hi")"' _n "wdlist" _n `"wditem "x" or "y""' _n "wdlistend" _n "webdoc close" _n
file close h
webdoc2 qt.do
local html = fileread("`site'/qt.html")
assert strpos(`"`html'"', `"<p>"A" and "B"</p>"') > 0
assert strpos(`"`html'"', `"<h1 id="good-and-bad">"Good" and bad</h1>"') > 0
assert strpos(`"`html'"', `"<h2 id="whole-quoted">Whole, quoted</h2>"') > 0
assert strpos(`"`html'"', "<p>= equals first</p>") > 0
assert strpos(`"`html'"', "Say &quot;hi&quot;") > 0
assert strpos(`"`html'"', `"<li>"x" or "y"</li>"') > 0
di as res "TEST 21 OK: quoted words in text, labels, and alt()"

*--- (22) button label and open; the script that sizes sparkta2 iframes (1.1.12) ---
file open h using "bt.do", write replace
file write h "wdinit bt, replace" _n `"button "Show code""' _n "display 1" _n "buttonclose" _n "button, label(Results, all) open" _n "display 2" _n "buttonclose" _n
file write h `"button "A" and "B""' _n "display 3" _n "buttonclose" _n `"button, label(Say "hi")"' _n "display 4" _n "buttonclose" _n
file write h "button" _n "display 5" _n "buttonclose" _n "webdoc close" _n
file close h
webdoc2 bt.do
local html = fileread("`site'/bt.html")
assert strpos(`"`html'"', "<small>Show code</small>") > 0
assert strpos(`"`html'"', "<small>Results, all</small>") > 0
assert strpos(`"`html'"', `"<small>"A" and "B"</small>"') > 0
assert strpos(`"`html'"', `"<small>Say "hi"</small>"') > 0
assert strpos(`"`html'"', "<small>Click to view code</small>") > 0
assert strpos(`"`html'"', "accordion-collapse collapse show") > 0
assert strpos(`"`html'"', `"aria-expanded="true""') > 0 & strpos(`"`html'"', `"aria-expanded="false""') > 0
assert strpos(`"`html'"', "sparkta2-resize") > 0
di as res "TEST 22 OK: button labels and open; iframe script in the header"

*--- (23) Markdown-style `name` in text and labels builds as typed (1.1.12) ----
local b = char(96)
file open h using "mk.do", write replace
file write h "wdinit mk, replace" _n "wdnavbar My `b'site`b'" _n "wdnavitem The `b'nav`b' one, href(#a)" _n "wdnavbarclose" _n
file write h "wputh1 A `b'h1`b' head" _n "wputh2 A `b'h2`b' head" _n "wputh3 A `b'h3`b' head" _n "wput Text (e.g. `b'yn_lbl`b')." _n
file write h "wdlist" _n "wditem Value labels: lowercase (e.g. `b'yn_lbl`b')." _n "wdlistend" _n
file write h "button Show `b'code`b'" _n "display 1" _n "buttonclose" _n "webdoc close" _n
file close h
webdoc2 mk.do
local html = fileread("`site'/mk.html")
mata: _wd2_h = subinstr(st_local("html"), char(96), "@")
mata: st_local("nbt", strofreal(sum(strpos(J(1, 8, _wd2_h), (">My @site@", "The @nav@ one", "A @h1@ head", "A @h2@ head", "A @h3@ head", "<p>Text (e.g. @yn_lbl@).</p>", "<li>Value labels: lowercase (e.g. @yn_lbl@).</li>", "<small>Show @code@</small>")) :== 0)))
assert `nbt' == 0
di as res "TEST 23 OK: backticks in text and labels"

cd "`wd0'"
mata: _wd2t_rmtree(st_local("site"))
di as res _n "ALL TESTS PASSED: webdoc2 battery complete"
