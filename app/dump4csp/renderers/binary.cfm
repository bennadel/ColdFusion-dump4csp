<cfscript>

	allSize = arrayLen( context.var );

	renderedSize = context.applyLimits
		? clampSize( allSize, context.maxBytes )
		: allSize
	;
	renderedBytes = ( allSize > renderedSize )
		? arraySlice( context.var, 1, renderedSize )
		: context.var
	;

</cfscript>
<cfoutput>

	<details #openAttribute# class="dump4csp_binary">
		<summary id="#dumpID#">
			Binary
			#renderSizeMessage( allSize, renderedSize, "byte" )#
		</summary>

		<table aria-labelledby="#dumpID#">
		<tr>
			<td>
				<cfloop array="#renderedBytes#" item="byte">
					<!---
						Caution: Java bytes are signed (-128 to 127), which means that
						some bytes can be negative. The formatBaseN() function renders
						negative numbers using the two's complement value. Which means
						that 255 gets encoded as "ffffffff". To get back to a two-
						character hex output, we need to mask the byte with 255.
					--->
					#e( right( "0" & formatBaseN( bitAnd( byte, 255 ), 16 ), 2 ) )#
				</cfloop>
			</td>
		</tr>
		</table>
	</details>

</cfoutput>
