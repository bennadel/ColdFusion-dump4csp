
# Adobe ColdFusion &mdash; Dump4CSP

by [Ben Nadel][bennadel]

This is a Content Security Policy (CSP) aware version of Adobe ColdFusion's `CFDump` tag. It doesn't override ColdFusion's native `CFDump` tag or the `writeDump()` function. Instead, it provides an alternative, simplified dumping algorithm using a custom tag: `dump4csp.cfm`.

The core value proposition is that it uses the browser's native `<details>` disclosure widget to expand and collapse nodes in the given data structure. This allows me to **avoid all JavaScript calls**. That said, it does output a `<style>` tag; but the custom tag accepts a `nonce` attribute on the outside chance that your site prohibits `<style>` tags.


## Attributes API

The API for the `dump4csp.cfm` custom tag is _inspired_ by the `CFDump` tag, but differs in ways that make _my_ life easier.

* **`var`** - type: "any" - The value being dumped to the response.

* **`label`** - type: "string", default: "" - Optional label rendered above the dump output as a `<figcaption>`.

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

* **`cssClass`** - type: "string", default: "" - Custom CSS class to add to the output wrapper of the dump. This makes it easier to override the theme variables for a specific dump.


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

The styling is split into two tiers:

* **Theme** - the fonts and colors. These are all driven by CSS custom properties, defined at zero specificity (via `:where()`), so that your CSS can override them without the use of the `!important` flag (a huge anti-pattern).

* **Structure** - the layout, padding, border widths, etc. Every structural selector has a specificity of `(0,1,0)`, anchored to the `.dump4csp` wrapper. The structural styles are _not_ intended to be overridden.

You can also pass-in the `cssClass` attribute to add a custom CSS class hook to the `.dump4csp` root element. This lets your site's CSS set theme variables for a specific dump without having to worry that the `dump4csp` `<style>` tag is output lower in the page.

Every "variable" is defined on the root `.dump4csp` class, so overrides must target `.dump4csp` or your `cssClass`.

The global "variables" are:

* `--dump4csp-font-family`
* `--dump4csp-font-size`
* `--dump4csp-font-weight`
* `--dump4csp-margin`
* `--dump4csp-label-background`
* `--dump4csp-label-text`

And the accent color "variables" are "type" based:

* `--dump4csp-array-border`
* `--dump4csp-array-summary-background`
* `--dump4csp-array-summary-text`
* `--dump4csp-array-header-background`
* `--dump4csp-array-header-text`
* `--dump4csp-array-data-background`
* `--dump4csp-array-data-text`
* `--dump4csp-binary-border`
* `--dump4csp-binary-summary-background`
* `--dump4csp-binary-summary-text`
* `--dump4csp-binary-data-background`
* `--dump4csp-binary-data-text`
* `--dump4csp-component-border`
* `--dump4csp-component-summary-background`
* `--dump4csp-component-summary-text`
* `--dump4csp-component-header-background`
* `--dump4csp-component-header-text`
* `--dump4csp-component-data-background`
* `--dump4csp-component-data-text`
* `--dump4csp-error-border`
* `--dump4csp-error-summary-background`
* `--dump4csp-error-summary-text`
* `--dump4csp-error-header-background`
* `--dump4csp-error-header-text`
* `--dump4csp-error-data-background`
* `--dump4csp-error-data-text`
* `--dump4csp-function-border`
* `--dump4csp-function-summary-background`
* `--dump4csp-function-summary-text`
* `--dump4csp-function-header-background`
* `--dump4csp-function-header-text`
* `--dump4csp-function-data-background`
* `--dump4csp-function-data-text`
* `--dump4csp-object-border`
* `--dump4csp-object-summary-background`
* `--dump4csp-object-summary-text`
* `--dump4csp-object-header-background`
* `--dump4csp-object-header-text`
* `--dump4csp-object-data-background`
* `--dump4csp-object-data-text`
* `--dump4csp-query-border`
* `--dump4csp-query-summary-background`
* `--dump4csp-query-summary-text`
* `--dump4csp-query-header-background`
* `--dump4csp-query-header-text`
* `--dump4csp-query-data-background`
* `--dump4csp-query-data-text`
* `--dump4csp-set-border`
* `--dump4csp-set-summary-background`
* `--dump4csp-set-summary-text`
* `--dump4csp-set-header-background`
* `--dump4csp-set-header-text`
* `--dump4csp-set-data-background`
* `--dump4csp-set-data-text`
* `--dump4csp-struct-border`
* `--dump4csp-struct-summary-background`
* `--dump4csp-struct-summary-text`
* `--dump4csp-struct-header-background`
* `--dump4csp-struct-header-text`
* `--dump4csp-struct-data-background`
* `--dump4csp-struct-data-text`
* `--dump4csp-xml-border`
* `--dump4csp-xml-summary-background`
* `--dump4csp-xml-summary-text`
* `--dump4csp-xml-header-background`
* `--dump4csp-xml-header-text`
* `--dump4csp-xml-data-background`
* `--dump4csp-xml-data-text`


## Developing Locally With Docker

This code was developed using a CommandBox Docker image. To start the Adobe ColdFusion server, `cd` into this directory and run:

```sh
docker compose up
```

The site will be available at <a href="http://localhost/" target="_blank">`http://localhost/`</a>.


[bennadel]: https://www.bennadel.com/
