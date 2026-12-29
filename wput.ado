*********! webdoc put


*cap program drop wput
program define  wput
version 14
* Bypass syntax entirely so unquoted commas are allowed.
* outer quotes come off only when they enclose the whole text
gettoken text rest : 0
* (in Mata, so that a `name` in the text does not start a macro)
mata: st_local("text", strtrim(st_local("rest")) != "" ? st_local("0") : st_local("text"))
webdoc put <p>`text'</p>
end
