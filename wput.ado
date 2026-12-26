*********! webdoc put


*cap program drop wput
program define  wput
version 14
* Bypass syntax entirely so unquoted commas are allowed.
* outer quotes come off only when they enclose the whole text
gettoken text rest : 0
if trim(`"`macval(rest)'"') != "" local text `"`macval(0)'"'
webdoc put <p>`text'</p>
end
