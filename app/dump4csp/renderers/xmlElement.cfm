<cfscript>

	// Caution: the XML element will echo the child elements (in addition to XmlChildren)
	// as their own keys. That's OK - it's noisy, but it's the true shape of the data
	// structure and the developer should know about it.
	reshapedVar = structReshape(
		context.var,
		[
			"XmlName",
			"XmlNsPrefix",
			"XmlNsURI",
			"XmlText",
			"XmlComment",
			"XmlAttributes",
			"XmlChildren",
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
			XML Element
			#renderSizeMessage( allSize, renderedSize, "key" )#
		</summary>

		<table aria-labelledby="#dumpID#">
		<tr>
			<th scope="row">
				XmlParent
			</th>
			<td>
				<!---
					Note: ColdFusion doesn't list XmlParent as an interable key on an XML
					element, presumably because it would cause infinite recursion. I'm
					including it here as pseudo-documentation for the developer. But, we
					don't have to delete the key in our recursive traversal because it's
					never returned in the structKeyArray() call on an XML element.
				--->
				<span class="dump4csp_meta">[omitted]</span>
			</td>
		</tr>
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
