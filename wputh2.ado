*! wputh2 - Insert an <h2> with an auto-generated id slug for anchor navigation.
*!          Slug rule: lowercase, runs of non-alphanumeric chars → "-", trimmed.
*cap program drop wputh2
program define wputh2
version 14
* outer quotes come off only when they enclose the whole text
gettoken text rest : 0
* (in Mata, so that a `name` in the text does not start a macro)
mata: st_local("text", strtrim(st_local("rest")) != "" ? st_local("0") : st_local("text"))

mata: st_local("id", ustrregexra(strlower(st_local("text")), "[^a-z0-9]+", "-"))
local id = ustrregexra("`id'", "^-+|-+$", "")
if `"`id'"' == "" local id "section"

webdoc put <h2 id="`id'">`text'</h2>
end
