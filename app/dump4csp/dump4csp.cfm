<cfscript>

	// Note: the DumpID acts both as a unique node identifier (in the data structure
	// rendering) and as the NULL fallback for an undefined `var` attribute.
	dumpID = createUuid();

	// ---
	// PUBLIC PARAMETERS.
	// ---

	// The value that we're dumping-out to the response.
	param name="attributes.var" type="any" default=dumpID;
	// The optional label to place at the top.
	param name="attributes.label" type="string" default="";
	// Determine if the following "max" attributes are applied to the rendering. But, this
	// does NOT CHANGE the maxDepth safe-guard as said guard is always needed to prevent
	// infinite recursion.
	param name="attributes.applyLimits" type="boolean" default=true;
	// Limit the number of recursive layers to walk down in the data structure.
	param name="attributes.maxDepth" type="numeric" default=10;
	// Limit the number of keys to output in a struct (does not apply to components).
	param name="attributes.maxKeys" type="numeric" default=50;
	// Limit the number of records to output in a query.
	param name="attributes.maxRecords" type="numeric" default=100;
	// Limit the number of elements to be rendered in an array or set.
	param name="attributes.maxElements" type="numeric" default=100;
	// Limit the number of hex-encoded bytes to output in a binary.
	param name="attributes.maxBytes" type="numeric" default=1024;
	// Limit the number of characters to output in a string.
	param name="attributes.maxChars" type="numeric" default=250;
	// Determines if the disclosure elements are expanded on initial rendering.
	param name="attributes.expand" type="boolean" default=true;
	// Applies a nonce attribute to the style element if populated.
	param name="attributes.nonce" type="string" default="";
	// List, array, or set of keys to show (applies to struct keys and column names).
	param name="attributes.show" type="any" default="";
	// List, array, or set of keys to hide (applies to struct keys and column names).
	param name="attributes.hide" type="any" default="";
	// Determines if component methods are included in the output.
	param name="attributes.showUDFs" type="boolean" default=true;
	// Determines if the style element is output in this dump.
	param name="attributes.includeCss" type="boolean" default=true;
	// Custom CSS class to apply to the output around the root rendering.
	param name="attributes.cssClass" type="string" default="";

	// ---
	// INTERNAL PARAMETERS.
	// ---

	// Tracks whether the current node is the root or a child.
	param name="attributes.$$isRoot" type="boolean" default=true;
	// Tracks the depth of the recursive traversal.
	param name="attributes.$$depth" type="numeric" default=1;

	// ------------------------------------------------------------------------------- //
	// ------------------------------------------------------------------------------- //

	context = structCopy( attributes );
	context.show = compileKeysTo( context.show );
	context.hide = compileKeysTo( context.hide );

	renderType = getRenderType( context.var );
	openAttribute = context.expand
		? "open"
		: ""
	;
	nonceAttribute = ( context.includeCss && context.nonce.len() )
		? 'nonce="#e4a( context.nonce )#"'
		: ""
	;

	if ( context.$$depth > context.maxDepth ) {

		renderType = "maxDepth";

	}

	include "./dump4csp.view.cfm";
	// Caution: this module is designed to only ever execute in Start mode.
	exit;

	// ------------------------------------------------------------------------------- //
	// ------------------------------------------------------------------------------- //

	/**
	* I group the given array by the value stored in the given key of each element.
	*/
	private struct function arrayGroupBy(
		required array collection,
		required string key
		) {

		var index = [:];

		for ( var element in collection ) {

			var value = element[ key ];

			if ( index.keyExists( value ) ) {

				index[ value ].append( element );

			} else {

				index[ value ] = [ element ];

			}

		}

		return index;

	}


	/**
	* I determine if the given key can be rendered based on the show/hide definitions.
	* Hide always takes precedence. Show is only used when non-empty.
	*/
	private boolean function canRenderKey( required string key ) {

		if ( context.hide.has( key ) ) {

			return false;

		}

		if ( ! context.show.size() ) {

			return true;

		}

		return context.show.has( key );

	}


	/**
	* I clamp the size value to the max size.
	*/
	private numeric function clampSize(
		required numeric size,
		required numeric maxSize
		) {

		size = fix( size );
		// Ensure that the USER-PROVIDED max size is never less than 1.
		maxSize = fix( max( 1, maxSize ) );

		return min( size, maxSize );

	}


	/**
	* I normalize the given show/hide key definitions as a case-insensitive Set for fast
	* look-up.
	*/
	private any function compileKeysTo( required any input ) {

		var inputAsSet = setNew( "nocase" );

		if ( isSimpleValue( input ) ) {

			// Caution: this treats "," and " " as two separate list delimiters, not as a
			// multi-character delimiter. This is a common convenience that allows the
			// developer to give the key list a little breathing room. If the developer
			// has actual keys/names that contain a space, they will have to use an array
			// (or set) instead of the list type.
			input = input.listToArray( ", " );

		} else if ( ! isArray( input ) ) {

			input = input.toArray();

		}

		for ( var element in input ) {

			inputAsSet.add( toString( element ) );

		}

		return inputAsSet;

	}


	/**
	* I provide a short-hand method for encoding output.
	*/
	private string function e( any value = "" ) {

		return encodeForHtml( value );

	}


	/**
	* I provide a short-hand method for encoding output.
	*/
	private string function e4a( any value = "" ) {

		return encodeForHtmlAttribute( value );

	}


	/**
	* I get the best-effort introspection of the passed-in value type. These types map
	* onto the rendering templates / algorithms that we have defined.
	*
	* Note: some types have been excluded due to the rarity of usage, such as WDDX and
	* XmlNode. All unsupported values will fall-through to "other" and a warning message
	* will be rendered in the output.
	*/
	private string function getRenderType( required any value ) {

		if ( isSimpleValue( value ) ) {

			if ( value == dumpID ) {

				return "undefined";

			}

			if ( isStrictBoolean( value ) ) {

				return "boolean";

			}

			if ( isStrictNumber( value ) ) {

				return "number";

			}

			if ( isStrictDate( value ) ) {

				return "date";

			}

			return "string";

		}

		if ( isBinary( value ) ) {

			return "binary";

		}

		if ( isError( value ) ) {

			return "error";

		}

		if ( isComponent( value ) ) {

			return "component";

		}

		if ( isQuery( value ) ) {

			return "query";

		}

		if ( isXmlElem( value ) ) {

			return "xmlElement";

		}

		if ( isXmlDoc( value ) ) {

			return "xmlDoc";

		}

		if ( isStruct( value ) ) {

			return "struct";

		}

		if ( isArray( value ) ) {

			return "array";

		}

		if ( isSet( value ) ) {

			return "set";

		}

		if ( isCustomFunction( value ) || isClosure( value ) ) {

			return "function";

		}

		if ( isObject( value ) ) {

			return "object";

		}

		return "other";

	}


	/**
	* I determine if the given value is a non-simple value. This is a convenience method
	* for improved code readability.
	*/
	private boolean function isComplexValue( any value ) {

		return (
			! isNull( arguments?.value ) &&
			! isSimpleValue( arguments?.value )
		);

	}


	/**
	* I determine if the given value is a ColdFusion component instance.
	*/
	private boolean function isComponent( required any value ) {

		if ( ! isObject( value ) ) {

			return false;

		}

		// The isObject() function will return true for both components and Java objects.
		// As such, we need to go one step further to see if we can get at the component
		// metadata before we can truly determine if the value is a ColdFusion component.
		try {

			var metadata = getMetadata( value );

			return ( metadata?.type == "component" );

		} catch ( any error ) {

			return false;

		}

	}


	/**
	* I determine if the given value is a ColdFusion error object (which is struct-like
	* but does not have struct member methods and doesn't always act like a struct).
	*/
	private boolean function isError( required any value ) {

		return isInstanceOf( value, "java.lang.Throwable" );

	}


	/**
	* I determine if the given value is a native Boolean (not just a castable Boolean).
	*/
	private boolean function isStrictBoolean( required any value ) {

		return (
			isInstanceOf( value, "java.lang.Boolean" ) ||
			isInstanceOf( value, "coldfusion.runtime.CFBoolean" )
		);

	}


	/**
	* I determine if the given value is a native date (not just a castable date).
	*/
	private boolean function isStrictDate( required any value ) {

		return isInstanceOf( value, "java.util.Date" );

	}


	/**
	* I determine if the given value is a native number (not just a castable number).
	*/
	private boolean function isStrictNumber( required any value ) {

		return isInstanceOf( value, "java.lang.Number" );

	}


	/**
	* I provide a null value generator (polyfill for the same Lucee CFML function).
	*/
	private void function nullValue() {

		// ... nothing to return ...

	}


	/**
	* I provide a centralized point for data structure recursion. This way we don't have
	* to include the CFModule tag everywhere or remember to pass-down all of the sidecar
	* data - we only have to pass-in the one value being recursed.
	*/
	private void function recurseValue(
		any value,
		boolean applyLimits = context.applyLimits
		) {

		// Simple values will always render on next output no matter which recursive depth
		// we're at since they're rendered as part of the current depth's data structure
		// leaf node. As such, we only want to consider depth to be increasing when we go
		// to render a complex value.
		var valueDepth = isComplexValue( arguments?.value )
			? ( context.$$depth + 1 )
			: context.$$depth
		;

		cfmodule(
			template = "./dump4csp.cfm",
			var = arguments?.value,
			applyLimits = applyLimits,
			$$isRoot = false,
			$$depth = valueDepth,
			// Pass the rest of the (possibly overridden) context. The explicit attributes
			// above take precedence over the same keys in the context collection.
			attributeCollection = context
		);

	}


	/**
	* I render the entries size message to indicate how much of the output is being
	* rendered vs. hidden.
	*/
	private string function renderSizeMessage(
		required numeric allSize,
		required numeric renderedSize,
		required string singularName,
		string pluralName = "#singularName#s"
		) {

		// If there is no truncation taking place, don't output any message. Otherwise,
		// we're just adding visual noise to the output.
		if ( allSize == renderedSize ) {

			return "";

		}

		var name = ( allSize == 1 )
			? singularName
			: pluralName
		;
		var parts = [
			renderedSize,
			"of",
			numberFormat( allSize ),
			name,
		];

		return e( "(#parts.toList( ' ' )#)" );

	}


	/**
	* I reshape the given struct, returning a new ordered struct with sorted keys. The
	* explicitly supplied keys will be appended to the struct in the specified order. Any
	* remaining keys will be appended to the struct in the sort order.
	*/
	private struct function structReshape(
		required any source,
		required array keys,
		string sortType = "default",
		string sortOrder = "asc",
		boolean localeSensitive = true,
		boolean excludeNulls = false
		) {

		var result = [:];
		var sortedKeys = structKeyArray( source );

		if ( sortType != "default" ) {

			sortedKeys.sort( sortType, sortOrder, localeSensitive );

		}

		var allKeys = []
			// First, we'll insert the priority keys in priority order.
			.append( keys, true )
			// Second, we'll insert the remaining keys in sort order.
			.append( sortedKeys, true )
		;

		for ( var key in allKeys ) {

			if ( excludeNulls && ! structKeyExists( source, key ) ) {

				continue;

			}

			// Note: we're not bothering to see if the given key already exists since
			// re-assigning it won't change the key order. If the key already exists, this
			// is basically a no-op; and keeps things simple.
			result[ key ] = ( source[ key ] ?? nullValue() );

		}

		return result;

	}

</cfscript>
