*! wditem - Insert one list item. Use inside any wdlist/wditemize/wdenumerate
*!          block (closed by wdlistend). Accepts free-form text including commas.
*cap program drop wditem
program define wditem
version 14
* outer quotes come off only when they enclose the whole text
gettoken text rest : 0
* (in Mata, so that a `name` in the text does not start a macro)
mata: st_local("text", strtrim(st_local("rest")) != "" ? st_local("0") : st_local("text"))
webdoc put <li>`text'</li>
end
