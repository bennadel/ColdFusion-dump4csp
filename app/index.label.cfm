<cfscript>

	renderDemo(
		title = "Simple Value With Label",
		payload = "Hello world",
		cspArgs = {
			label: "Demo",
		},
		nativeArgs = {
			label: "Demo",
		}
	);

	renderDemo(
		title = "Struct Value With Label",
		payload = {
			key: "value",
		},
		cspArgs = {
			label: "Demo",
		},
		nativeArgs = {
			label: "Demo",
		}
	);

	renderDemo(
		title = "Array Value With Label",
		payload = [ "value" ],
		cspArgs = {
			label: "Demo",
		},
		nativeArgs = {
			label: "Demo",
		}
	);

	renderDemo(
		title = "Set Value With Label",
		payload = setNew([ "value" ]),
		cspArgs = {
			label: "Demo",
		},
		nativeArgs = {
			label: "Demo",
		}
	);

	renderDemo(
		title = "XML Value With Label",
		payload = xmlParse( "<doc></doc>" ),
		cspArgs = {
			label: "Demo",
		},
		nativeArgs = {
			label: "Demo",
		}
	);

</cfscript>
