<cfscript>

	allKeys = structKeyArray( context.var );
	allSize = allKeys.len();

	filteredKeys = allKeys.filter( canRenderKey );
	filteredSize = filteredKeys.len();

	maxSize = context.applyLimits
		? clampSize( filteredSize, context.maxKeys )
		: filteredSize
	;

	renderedKeys = ( filteredSize > maxSize )
		? filteredKeys.slice( 1, maxSize )
		: filteredKeys
	;
	renderedSize = renderedKeys.len();

	isCaseSensitive = structIsCaseSensitive( context.var );
	isOrdered = structIsOrdered( context.var );

</cfscript>
<cfoutput>

	<details #openAttribute# class="dump4csp_struct">
		<summary id="#dumpID#">
			Struct
			<cfif isOrdered>
				&middot; Ordered
			</cfif>
			<cfif isCaseSensitive>
				&middot; Case-Sensitive
			</cfif>
			#renderSizeMessage( allSize, renderedSize, "key" )#
		</summary>

		<table aria-labelledby="#dumpID#">
		<cfloop array="#renderedKeys#" item="key">
			<tr>
				<th scope="row">
					#e( key )#
				</th>
				<td>
					<!---
						Edge case: ColdFusion structs only ever have string-based keys.
						But, a Java Map will pass the `isStruct()` decision function and
						may still have non-string-based keys. To work around this problem,
						we need to check to see if the key is a string. If not, we have to
						dip down into the Java layer for value access.
					--->
					<cfif isInstanceOf( key, "java.lang.String" )>
						#recurseValue( context.var[ key ] ?? nullValue() )#
					<cfelse>
						#recurseValue( context.var.get( key ) ?? nullValue() )#
					</cfif>
				</td>
			</tr>
		</cfloop>
		</table>
	</details>

</cfoutput>
