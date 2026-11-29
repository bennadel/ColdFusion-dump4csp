<cfscript>

	parent = { child: {} };
	parent.child.parent = parent;

	renderDemo(
		title = "Struct Values with Cycles",
		payload = parent,
		cspArgs = {
			maxDepth: 5,
		},
		nativeArgs = {
			top: 5,
		}
	);

	parent = [];
	parent.append( parent );

	renderDemo(
		title = "Array Values with Cycles",
		payload = parent,
		cspArgs = {
			maxDepth: 5,
		},
		runNative = false // It errors out with stack-overflow.
	);

</cfscript>
