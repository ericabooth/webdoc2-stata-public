*! wditem - Insert one list item. Use inside any wdlist/wditemize/wdenumerate
*!          block (closed by wdlistend). Accepts free-form text including commas.
*cap program drop wditem
program define wditem
version 14
* outer quotes come off only when they enclose the whole text
gettoken text rest : 0
if trim(`"`macval(rest)'"') != "" local text `"`macval(0)'"'
webdoc put <li>`text'</li>
end
