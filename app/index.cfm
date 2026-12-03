<cfscript>

	param name="url.filter" type="string" default="";
	param name="url.open" type="boolean" default=false;

	examples = [
		"simple",
		"array",
		"set",
		"struct",
		"query",
		"binary",
		"function",
		"component",
		"error",
		"xml",
		"java",
		"infinite",
		"label",
	];

	// If we're including all examples, default the disclosure widgets to closes. If we're
	// limiting the output of examples, default the disclosure widgets to opened.
	openAttribute = ( url.filter.len() || url.open )
		? "open"
		: ""
	;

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

<!doctype html>
<html lang="en">
<head>
	<meta charset="utf-8">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<meta http-equiv="Content-Security-Policy" content="script-src 'self'">
	<title>
		Dump4CSP
	</title>
	<style type="text/css">

		html {
			font-family: monospace ;
			font-size: 18px ;
			line-height: 1 ;
		}

		.demo {
			border-top: 1px solid #cccccc ;
			margin-block: 30px ;
		}
		.demo_summary {
			cursor: pointer ;
			font-weight: bold ;
			padding: 20px ;
			user-select: none ;
		}
		.demo_body {
			align-items: flex-start ;
			display: flex ;
		}
		.demo_csp {
			flex: 2 1 0 ;
			min-width: 0 ;
		}
		.demo_acf {
			flex: 1 1 0 ;
			min-width: 0 ;
		}

	</style>
</head>
<body>

	<h1>
		ColdFusion Dump4CSP - Demos
	</h1>

	<cfloop array="#examples#" item="stub">
		<cfif ( ! url.filter.len() || ( url.filter eq stub ) )>
			<cfinclude template="./index.#stub#.cfm" />
		</cfif>
	</cfloop>

	<p>
		<em>Woot! All ColdFusion <code>dump4csp</code> examples rendered without error.</em>
	</p>

</body>
</html>

<cffunction name="renderDemo" output="true" access="private">
	<cfargument name="title" type="string" required="true" />
	<cfargument name="payload" type="any" />
	<cfargument name="cspArgs" type="struct" default="#structNew()#" />
	<cfargument name="nativeArgs" type="struct" default="#structNew()#" />
	<cfargument name="runNative" type="boolean" default="true" />

	<details #openAttribute# class="demo">
		<summary class="demo_summary">
			#encodeForHtml( title )#
			<!--- Caution: assumes that "stub" is available because of examples loop. --->
			<cfif ( url.filter eq stub )>
				<small>(<a href="./index.cfm">Clear Filter</a>)</small>
			<cfelse>
				<small>(<a href="./index.cfm?filter=#encodeForUrl( stub )#">Filter #encodeForHtml( stub )#</a>)</small>
			</cfif>
		</summary>
		<section class="demo_body">
			<div class="demo_csp">
				<!--- For reference --
				<cfset dump4csp(
					var = arguments?.payload,
					argumentCollection = cspArgs
				) />
				--->
				<cfmodule
					template="./dump4csp/dump4csp.cfm"
					var="#arguments?.payload#"
					attributeCollection="#cspArgs#"
				/>
			</div>
			<div class="demo_acf">
				<!---
					Some inputs cause Adobe ColdFusion to break. As such, in our demo we
					need the ability to bypass the ACF side of some examples.
				--->
				<cfif runNative>
					<cfdump
						var="#arguments?.payload#"
						attributeCollection="#nativeArgs#"
					/>
				<cfelse>
					<mark>Skipped due to ACF error.</mark>
				</cfif>
			</div>
		</section>
	</details>
</cffunction>
