*! wdnavdropdownitem - Add one item to a wdnavdropdown menu
*!   Usage: wdnavdropdownitem [label] [, href(url)]
*cap program drop wdnavdropdownitem
program define wdnavdropdownitem
version 14
syntax [anything(equalok everything)] [, Href(string)]
* 1.1.6: strip outer quotes (a quoted label kept them in the HTML)
gettoken label rest : anything
* (in Mata, so that a `name` in the text does not start a macro)
mata: st_local("anything", strtrim(st_local("rest")) == "" ? st_local("label") : st_local("anything"))
webdoc put <li><a class="dropdown-item" href="`href'">`anything'</a></li>
end
