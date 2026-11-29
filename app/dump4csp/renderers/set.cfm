<cfscript>

	// Caution: using .toArray() to ensure that NULL values are included in the output.
	allElements = context.var.toArray();
	allSize = allElements.size();

	renderedSize = context.applyLimits
		? clampSize( allSize, context.maxElements )
		: allSize
	;

</cfscript>
<cfoutput>

	<details #openAttribute# class="dump4csp_set">
		<summary id="#dumpID#">
			Set
			#renderSizeMessage( allSize, renderedSize, "element" )#
		</summary>

		<table aria-labelledby="#dumpID#">
		<cfloop index="i" from="1" to="#renderedSize#" step="1">
			<tr>
				<th scope="row">
					#e( i )#
				</th>
				<td>
					#recurseValue( allElements[ i ] ?? nullValue() )#
				</td>
			</tr>
		</cfloop>
		</table>
	</details>

</cfoutput>
