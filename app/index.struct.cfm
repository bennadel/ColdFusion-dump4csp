<cfscript>

	renderDemo(
		title = "Struct Values with No Content",
		payload = [
			normal: {},
			ordered: [:],
		]
	);

	renderDemo(
		title = "Struct Values",
		payload = [
			nested: {
				arrayEmpty: [],
				arrayNull: [ javaCast( "null", "" ) ],
			},
		]
	);

	renderDemo(
		title = "Struct Values with Limits",
		payload = [
			a: "a",
			b: "b",
			c: "c",
			d: "d",
			e: "e",
			f: "f",
			g: "g",
		],
		cspArgs = {
			hide: "b,c",
			maxKeys: 3
		},
		nativeArgs = {
			hide: "b,c",
			keys: 3,
		}
	);

	// Testing non-string-based keys from struct-like Java objects.
	treeMap = new java( "java.util.TreeMap" ).init();
	treeMap.put( javaCast( "int", 1 ), "one" );
	treeMap.put( javaCast( "int", 2 ), "two" );

	renderDemo(
		title = "Struct Values from Java Maps",
		payload = treeMap,
		runNative = false // ACF throws error.
	);

</cfscript>
