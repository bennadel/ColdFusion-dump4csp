
# Adobe ColdFusion &mdash; Dump4CSP

by [Ben Nadel][bennadel]

This is a Content Security Policy (CSP) aware version of Adobe ColdFusion's `CFDump` tag. It doesn't override ColdFusion's native `CFDump` tag or the `writeDump()` function. Instead, it provides an alternative, simplified dumping algorithm using a custom tag: `dump4csp.cfm`.

The core value proposition is that it uses the browser's native `<details>` disclosure widget to expand and collapse nodes in the given data structure. This allows me to **avoid all JavaScript calls**. That said, it does output a `<style>` tag; but the custom tag accepts a `nonce` attribute on the outside chance that your site prohibits `<style>` tags.


## Attributes API

The API for the `dump4csp.cfm` custom tag is _inspired_ by the `CFDump` tag, but differs in ways that make _my_ life easier.

* **`var`** - type: "any" - The value being dumped to the response.

* **`applyLimits`** - type: "boolean", default: true - Determines if the following "max" attributes are applied to the rendering. This does _not change_ the `maxDepth` safe-guard as said guard is always needed to prevent infinite recursion.

* **`maxDepth`** - type: "numeric", default: 10 - Limits the number of recursive levels to walk down in the data structure.

* **`maxKeys`** - type: "numeric", default: 50 - Limits the number of keys to output in a struct and XML element.

* **`maxRecords`** - type: "numeric", default: 100 - Limits the number of records to output in a query.

* **`maxElements`** - type: "numeric", default: 100 - Limits the number of elements to be rendered in an array or set.

* **`maxBytes`** - type: "numeric", default: 1024 - Limits the number of hex-encoded bytes to output in a binary.

* **`maxChars`** - type: "numeric", default: 250 - Limits the number of characters to output in a string.

* **`expand`** - type: "boolean", default: true - Determines if the disclosure elements are expanded on initial rendering.

* **`nonce`** - type: "string", default: "" - Applies the nonce attribute to the style element if populated.

* **`show`** - type: "any", default: "" - List, array, or set of keys to include in the output (applies to struct keys, component keys, XML keys, error keys, and column names).

* **`hide`** - type: "any", default: "" - List, array, or set of keys to omit from the output (applies to struct keys, component keys, XML keys, error keys, and column names). Takes precedence over `show` keys upon collision.

* **`showUDFs`** - type: "boolean", default: true - Determines if component methods are included in the output.

* **`includeCss`** - type: "boolean", default: true - Determines if the style element is output in the top-level rendering. When recursing through the data structure, the style is only ever emitted on the first render; or, not at all if overridden by the calling context.

* **`cssClass`** - type: "string", default: "" - Custom CSS class to add the output wrapper of the dump. This makes it easier to override render styles.


## CFScript Function Wrapper

If you want a more CFScript-friendly version of the custom tag, creating a wrapper around the `CFModule` tag is quite easy:

```cfm
<cfscript>

	/**
	* FOR REFERENCE: I provide simplified CFScript-based access to the Dump4CSP custom
	* tag. In addition to `var` attribute, all other arguments are blindly passed through
	* to the custom tag via the `attributeCollection`.
	*/
	private void function dump4csp( any var ) {

		cfmodule(
			template = "./dump4csp/dump4csp.cfm",
			var = arguments?.var,
			attributeCollection = arguments
		);

	}

</cfscript>
```


## CSS Overrides

One of the main gripes that I have with Adobe's `CFDump` tag - other than it being incompatible with my CSP - is that it makes it very challenging to override styles. Which is especially frustrating for my old-eyes because `CFDump` sets its font sizes to `xx-small`. My `dump4csp.cfm` custom tag plays nicely with your CSS by defining a single root class:

`.dump4csp`

And then applying all styling via the `:where()` pseudo-selector. This leaves every single CSS selector at a specificity of `(0,1,0)`, which you can easily override without the use of the `!important` flag (a huge anti-pattern).

You can also pass-in the `cssClass` attribute to add a custom CSS class hook to the `.dump4csp` root element. This let's your site's CSS define overrides without having to worry that the `dump4csp` `<style>` tag is output lower in the page.

The font and access colors are all driven by CSS custom properties. Which you can override as you see fit. The font "variables" are defined on the root `.dump4csp` block:

* `--dump4csp-font-family`
* `--dump4csp-font-size`
* `--dump4csp-font-weight`

And the accent color "variables" are all defined on per-type blocks (ex, `.dump4csp_array`, `.dump4csp_array`):

* `--dump4csp-border`
* `--dump4csp-data-background`
* `--dump4csp-data-text`
* `--dump4csp-header-background`
* `--dump4csp-header-text`
* `--dump4csp-summary-background`
* `--dump4csp-summary-text`


## Developing Locally With Docker

This code was developed using a CommandBox Docker image. To start the Adobe ColdFusion server, `cd` into this directory and run:

```sh
docker compose up
```

The site will be available at <a href="http://localhost/" target="_blank">`http://localhost/`</a>.


[bennadel]: https://www.bennadel.com/
