*********! button

*cap program drop button
program define   button
version 14
* 1.1.12: an optional label, and open to start expanded:
*   button                       "Click to view code", collapsed (as before)
*   button "Show build code"
*   button, label("Results") open
syntax [anything(name=label0 equalok everything)] [, Label(string asis) OPEN]
* strip the outer quotes only when they hold the whole label (as in wput)
foreach o in label0 label {
    gettoken text rest : `o'
    * (in Mata, so that a `name` in the text does not start a macro)
    mata: st_local(st_local("o"), strtrim(st_local("rest")) == "" ? st_local("text") : st_local(st_local("o")))
}
mata: st_local("label", st_local("label") == "" ? st_local("label0") : st_local("label"))
mata: st_local("label", st_local("label") == "" ? "Click to view code" : st_local("label"))
local bcls = cond("`open'" != "", "accordion-button text-primary", "accordion-button collapsed text-primary")
local ccls = cond("`open'" != "", "accordion-collapse collapse show", "accordion-collapse collapse")
local exp  = cond("`open'" != "", "true", "false")
* 1.1.6: one id per accordion (wdAcc1, wdAcc2, ...) instead of a repeated
* id="accordionExample"; the counter starts at 1 (the first id was "collapse").
if `"${tttt1}"' == "" global tttt1 1
local n = ${tttt1}
webdoc put <div class="mb-4"> <div class="accordion" id="wdAcc`n'"> <div class="accordion-item"> <h2 class="accordion-header"> <button class="`bcls'" type="button" data-bs-toggle="collapse" data-bs-target="#collapse`n'" aria-expanded="`exp'" aria-controls="collapse`n'"> <small>`label'</small> </button></h2> <div id="collapse`n'" class="`ccls'" data-bs-parent="#wdAcc`n'"><div class="accordion-body"> 
global tttt1 = `n' + 1
webdoc stlog
end
