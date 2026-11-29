<cfscript>

	function minimalFunction() {

	}

	/**
	* This is a maximally defined function.
	* 
	* @output true
	* @hint I do things.
	* @description I do even more than you realize.
	* @extra1 I am user-defined metadata.
	* @extra2 I am user-defined metadata.
	*/
	private any function maximalFunction(
		required string requiredArg,
		string optionalStringWithDefault = "",
		array optionalArrayWithDefault = [],
		minimalArg
		) {

	}


	renderDemo(
		title = "Function Values",
		payload = [
			minimalFunction,
			maximalFunction,
			repeatString, // BIF.
			function() {}, // Closure.
			() => 1, // Arrow function.
		]
	);

</cfscript>
