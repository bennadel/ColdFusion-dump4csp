<cfscript>

	// Caution: the XML document will echo the root element (in addition to XmlRoot) as
	// its own key. That's OK - it's noisy, but it's the true shape of the data structure
	// and the developer should know about it.
	reshapedVar = structReshape(
		context.var,
		[
			"XmlComment",
			"XmlRoot",
		]
	);

	allKeys = reshapedVar.keyArray();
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

</cfscript>
<cfoutput>

	<details #openAttribute# class="dump4csp_xml">
		<summary id="#dumpID#">
			XML Document
			#renderSizeMessage( allSize, renderedSize, "key" )#
		</summary>

		<table aria-labelledby="#dumpID#">
		<cfloop array="#renderedKeys#" item="key">
			<tr>
				<th scope="row">
					#e( key )#
				</th>
				<td>
					#recurseValue( context.var[ key ] ?? nullValue() )#
				</td>
			</tr>
		</cfloop>
		</table>
	</details>

</cfoutput>
