<cfscript>

	renderDemo(
		title = "Array Values with No Content",
		payload = []
	);

	renderDemo(
		title = "Array Values",
		payload = [
			[
				"Nested Value",
				"Another Value",
			],
			true,
			1234,
			now(),
			javaCast( "null", "" ),
		]
	);

	renderDemo(
		title = "Array Values with Limits",
		payload = [
			"First",
			"Second",
			"Third",
			"Fourth",
			"Fifth",
		],
		cspArgs = {
			maxElements: 3,
		},
		nativeArgs = {
			top: 3,
		}
	);

</cfscript>
