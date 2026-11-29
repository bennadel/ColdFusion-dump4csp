<cfscript>

	allKeys = getMetadata( context.var )
		.map( ( element ) => element.name )
	;
	allSize = allKeys.len();

	filteredKeys = allKeys.filter( canRenderKey );
	filteredSize = filteredKeys.len();

	size = context.var.recordCount;
	renderSize = context.applyLimits
		? clampSize( size, context.maxRecords )
		: size
	;

</cfscript>
<cfoutput>

	<details #openAttribute# class="dump4csp_query">
		<summary id="#dumpID#">
			Query
			#renderSizeMessage( size, renderSize, "row" )#
			#renderSizeMessage( allSize, filteredSize, "column" )#
		</summary>

		<table aria-labelledby="#dumpID#">
		<tr>
			<th>
				<!--- Noop corner cell. --->
			</th>
			<cfloop array="#filteredKeys#" item="key">
				<th scope="col">
					#e( key )#
				</th>
			</cfloop>
		</tr>
		<cfloop index="i" from="1" to="#renderSize#" step="1">
			<tr>
				<th scope="row">
					#e( i )#
				</th>
				<cfloop array="#filteredKeys#" item="key">
					<td>
						#recurseValue( context.var[ key ][ i ] ?? nullValue() )#
					</td>
				</cfloop>
			</tr>
		</cfloop>
		</table>
	</details>

</cfoutput>
