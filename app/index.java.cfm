<cfscript>

	renderDemo(
		title = "Java Values",
		payload = [
			new java( "java.util.regex.Pattern" ).compile( "\d+" ),
			new java( "java.util.LinkedHashMap" ),
			new java( "java.util.Map" ),
		]
	);

	renderDemo(
		title = "Java Enum Values",
		payload = new java( "java.time.DayOfWeek" ).MONDAY
	);

	renderDemo(
		title = "Java-Based Values",
		payload = getMetadata( echoArgsObject() )
	);


	/**
	* I return the arguments scope.
	*/
	private any function echoArgsObject() {

		return arguments;

	}

</cfscript>
