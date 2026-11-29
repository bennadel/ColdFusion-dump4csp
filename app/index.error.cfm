<cfscript>

	try {

		x = __not_defined__;

	} catch ( any error ) {

		renderDemo(
			title = "Error Values",
			payload = error,
			cspArgs = {
				hide: "suppressed,stacktrace",
			},
			nativeArgs = {
				hide: "suppressed,stacktrace",
			}
		);

	}

	try {

		throw(
			type = "AppError",
			message = "This is a manually thrown error",
			detail = "With detail information",
			extendedInfo = "And extended metadata",
			errorCode = "And an error code"
		);

	} catch ( any error ) {

		renderDemo(
			title = "Error Values From Throw",
			payload = error,
			cspArgs = {
				hide: "suppressed,stacktrace",
			},
			nativeArgs = {
				hide: "suppressed,stacktrace",
			}
		);

	}

</cfscript>
