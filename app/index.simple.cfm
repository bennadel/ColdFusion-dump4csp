<cfscript>

	simpleValues = [
		stringEmpty: "",
		stringPopulated: "Hello there",
		booleanTrue: true,
		booleanFalse: false,
		booleanYes: "YES",
		booleanNo: "no",
		booleanJava: javaCast( "boolean", true ),
		numberNative: 1234.567,
		numberLong: javaCast( "long", 1234 ),
		numberFloat: javaCast( "float", 1234 ),
		numberDouble: javaCast( "double", 1234.567 ),
		dateNumeric: ( now() + 1 ),
		dateNative: now(),
		dateString: now().dateFormat( "short" ),
		nullValue: javaCast( "null", "" ),
	];

	for ( key in simpleValues ) {

		renderDemo(
			title = "Simple Values In Root (#key#)",
			payload = ( simpleValues[ key ] ?? javaCast( "null", "" ) )
		);

	}

	renderDemo(
		title = "Simple Values In Struct",
		payload = simpleValues
	);

	renderDemo(
		title = "Simple Values In Array",
		payload = simpleValues.valueArray()
	);

	// Note: when creating the set from the array of values, ACF breaks when one of the
	// array elements is null. As such, we're going to POP off the last value which we
	// know is the NULL value.
	simpleValuesForSet = simpleValues.valueArray();
	simpleValuesForSet.pop();

	renderDemo(
		title = "Simple Values In Set",
		payload = setNew( simpleValuesForSet )
	);

	renderDemo(
		title = "Simple Values with Limits",
		payload = [
			stringTruncated: repeatString( "1234567890", 3 ),
		],
		cspArgs = {
			maxChars: 20,
		}
	);

	renderDemo(
		title = "Simple Values with Limits (0)",
		payload = [
			stringTruncated: repeatString( "1234567890", 3 ),
		],
		cspArgs = {
			maxChars: 0,
		}
	);

	renderDemo(
		title = "Null Values",
		payload = [
			inArray: [
				javaCast( "null", "" )
			],
			inStruct: [
				key: javaCast( "null", "" )
			],
			inSet: setNew([ javaCast( "null", "" ) ]),
			inQuery: queryNew(
				"value",
				"object",
				[{ value: javaCast( "null", "" ) }]
			)
		]
	);

</cfscript>
