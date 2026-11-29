<cfscript>

	// Errors in ColdFusion are a bit of a black box. There are a limited set of core
	// properties that every ColdFusion error will surface. Then, there's an undocumented
	// number of type-specific properties that'll show up based on the underlying cause.
	// Since we can't know what extra properties will be present, the best thing to do is
	// ensure that the core properties are listed first.
	reshapedVar = structReshape(
		context.var,
		[
			"Type",
			"Message",
			"Detail",
			"ExtendedInfo",
			"ErrorCode",
			"TagContext",
		]
	);

	// Remove extranous field definition. I suspect these are bugs in the way ColdFusion
	// translates some low-level errors into ColdFusion errors.
	redundants = [
		[ "ExtendedInfo", "extended_info" ],
		[ "ErrorCode", "code" ],
	];

	for ( [ goodKey, badKey ] in redundants ) {

		if (
			reshapedVar.keyExists( goodKey ) &&
			reshapedVar.keyExists( badKey )
			) {

			reshapedVar.delete( badKey );

		}

	}

	allKeys = structKeyArray( reshapedVar );
	allSize = allKeys.len();

	filteredKeys = allKeys.filter( canRenderKey );
	filteredSize = filteredKeys.len();

</cfscript>
<cfoutput>

	<details #openAttribute# class="dump4csp_error">
		<summary id="#dumpID#">
			Error: #e( reshapedVar.type )#
			#renderSizeMessage( allSize, filteredSize, "key" )#
		</summary>

		<table aria-labelledby="#dumpID#">
		<cfloop array="#filteredKeys#" item="key">
			<tr>
				<th scope="row">
					#e( key )#
				</th>
				<td>
					#recurseValue( reshapedVar[ key ] ?? nullValue() )#
				</td>
			</tr>
		</cfloop>
		</table>
	</details>

</cfoutput>
