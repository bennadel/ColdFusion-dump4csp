<cfscript>

	renderDemo(
		title = "Set Values with No Content",
		payload = setNew()
	);

	renderDemo(
		title = "Set Values",
		payload = [
			setNew([ "a", "b", "c" ]),
			setNew([ "a", "b", javaCast( "null", "" ), "d" ]),
		]
	);

	renderDemo(
		title = "Set Values with Limits",
		payload = setNew([ "a", "b", "c", "d", "e" ]),
		cspArgs = {
			maxElements: 3,
		},
		nativeArgs = {
			top: 3,
		}
	);

</cfscript>
