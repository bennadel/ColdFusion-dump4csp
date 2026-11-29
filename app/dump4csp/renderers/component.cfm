<cfscript>

	// Todo: Components, like Functions, can have "extra" metadata - both native and user-
	// defined. But it exists at several levels. As such, I'm going to defer a more robust
	// dump of the component extras for now.

	metadata = getMetadata( context.var );

	allKeys = structKeyArray( context.var );
	allSize = allKeys.len();

	componentAsStruct = [:];
	componentMethods = [:];

	for ( key in allKeys ) {

		if ( ! canRenderKey( key ) ) {

			continue;

		}

		if (
			structKeyExists( context.var, key ) &&
			isCustomFunction( context.var[ key ] )
			) {

			componentMethods[ key ] = context.var[ key ];
			continue;

		}

		componentAsStruct[ key ] = ( context.var[ key ] ?? nullValue() );

	}

	renderedSize = ( componentAsStruct.count() + componentMethods.count() );

</cfscript>
<cfoutput>

	<details #openAttribute# class="dump4csp_component">
		<summary id="#dumpID#">
			Component: #e( metadata.name )#
			#renderSizeMessage( allSize, renderedSize, "key" )#

			<cfif ! context.showUDFs>
				(methods skipped)
			</cfif>
		</summary>

		<table aria-labelledby="#dumpID#">
		<cfloop collection="#componentAsStruct#" item="key">
			<tr>
				<th scope="row">
					#e( key )#
				</th>
				<td>
					#recurseValue( componentAsStruct[ key ] ?? nullValue() )#
				</td>
			</tr>
		</cfloop>

		<cfif ( context.showUDFs && componentMethods.count() )>
			<tr>
				<th scope="row">
					Methods
				</th>
				<td>
					<!---
						Functions implicitly render without limits. But since we're
						rendering the component methods as an ordered Struct, we have to
						explicitly disable limits in this sub-branch of the output.
					--->
					#recurseValue( componentMethods, false )#
				</td>
			</tr>
		</cfif>
		</table>
	</details>

</cfoutput>
