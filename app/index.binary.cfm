<cfscript>

	renderDemo(
		title = "Binary Values with No Content",
		payload = charsetDecode( "", "utf-8" )
	);

	renderDemo(
		title = "Binary Values",
		payload = charsetDecode( "Hello World", "utf-8" )
	);

	renderDemo(
		title = "Binary Values with Non-ASCII Bytes",
		payload = charsetDecode( "Héllo ✓", "utf-8" )
	);

	renderDemo(
		title = "Binary Values with Limits",
		payload = charsetDecode( "Hello World, How's It Going?", "utf-8" ),
		cspArgs = {
			maxBytes: 5,
		}
	);

</cfscript>
