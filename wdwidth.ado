*! wdwidth - Set or change the page content width
*!           Writes a <style> block that limits the page body to this width,
*!           centers it, and overrides --wd-page-width.
*!           Usage:  wdwidth 80%   (any valid CSS width: %, px, vw, etc.)
*!                   wdwidth       (same as wdwidth 90%)
* A .container block fills the body, so its own limit is lifted here; two
* percentages would otherwise multiply.
*cap program drop wdwidth
program define wdwidth
version 14
syntax [anything(equalok everything)]
local anything = `"`anything'"'
if `"`anything'"' == "" local anything "90%"
webdoc put <style>:root { --wd-page-width: `anything'; } body { max-width: var(--wd-page-width); margin-left: auto; margin-right: auto; } body .container, body .container-sm, body .container-md, body .container-lg, body .container-xl, body .container-xxl { max-width: 100% !important; }</style>
end
