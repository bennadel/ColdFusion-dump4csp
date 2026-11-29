<cfscript>

	renderDemo(
		title = "Component Values with No Content",
		payload = new artifacts.EmptyTest()
	);

	renderDemo(
		title = "Component Values",
		payload = new artifacts.PopulatedTest()
	);

	renderDemo(
		title = "Component Values with Limits",
		payload = new artifacts.PopulatedTest(),
		cspArgs = {
			showUDFs: false,
			hide: "roles",
		},
		nativeArgs = {
			showUDFs: false,
			hide: "roles",
		}
	);

</cfscript>
