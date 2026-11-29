<cfscript>

	allSize = arrayLen( context.var );

	renderedSize = context.applyLimits
		? clampSize( allSize, context.maxElements )
		: allSize
	;

</cfscript>
<cfoutput>

	<details #openAttribute# class="dump4csp_array">
		<summary id="#dumpID#">
			Array
			#renderSizeMessage( allSize, renderedSize, "element" )#
		</summary>

		<table aria-labelledby="#dumpID#">
		<cfloop index="i" from="1" to="#renderedSize#" step="1">
			<tr>
				<th scope="row">
					#e( i )#
				</th>
				<td>
					#recurseValue( context.var[ i ] ?? nullValue() )#
				</td>
			</tr>
		</cfloop>
		</table>
	</details>

</cfoutput>
