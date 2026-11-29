<cfscript>

	renderDemo(
		title = "Query Values with No Content",
		payload = [
			queryNew( "" ),
			queryNew( "id, name" ),
		]
	);

	renderDemo(
		title = "Query Values",
		payload = queryNew(
			"id, name, data1, data2",
			"integer, varchar, object, object",
			[
				[ id: 1, name: "A", data1: { nested: "data" }, data2: [ "data" ] ],
				[ id: 2, name: "B", data1: { nested: "data" }, data2: [ "data" ] ],
				[ id: 3, name: "C", data1: { nested: "data" }, data2: [ "data" ] ],
			]
		)
	);

	renderDemo(
		title = "Query Values with Limits",
		payload = queryNew(
			"id, name, data1, data2",
			"integer, varchar, object, object",
			[
				[ id: 1, name: "A", data1: { nested: "data" }, data2: [ "data" ] ],
				[ id: 2, name: "B", data1: { nested: "data" }, data2: [ "data" ] ],
				[ id: 3, name: "C", data1: { nested: "data" }, data2: [ "data" ] ],
			]
		),
		cspArgs = {
			maxRecords: 2,
			hide: "name,data2",
		},
		nativeArgs = {
			top: 2,
			hide: "name,data2",
		}
	);

</cfscript>
