<cfscript>

	// Since function information is bounded and coheseive, we don't want to apply any
	// limits as we recurse down through the function properties.
	context.applyLimits = false;

	metadata = getMetadata( context.var );
	// Function metadata includes both a standard set of properties and an unknown number
	// of user-defined properties (ex, "@extra value in docs"). Since we can't know what
	// extra properties will be present, we'll siphon the core properties off; and then
	// treat everything else as extra.
	coreProperties = [
		name: metadata.name,
		parameters: metadata.parameters,
		returnType: ( metadata.returnType ?? "any" ),
		access: ( metadata.access ?? "public" ),
		static: ( metadata.static ?? false ),
		output: ( metadata.output ?? "" ),
		displayName: ( metadata.displayName ?? "" ),
		hint: ( metadata.hint ?? "" ),
		description: ( metadata.description ?? "" ),
		// These two are ONLY defined on the closure definitions.
		closure: ( ( metadata.closure ?? false ) == true ),
		anonymousClosure: ( ( metadata.anonymousClosure ?? false ) == true ),
	];
	extraProperties = structFilter(
		metadata,
		( key ) => ! coreProperties.keyExists( key )
	);

</cfscript>
<cfoutput>

	<details #openAttribute# class="dump4csp_function">
		<summary id="#dumpID#">
			<cfif isClosure( context.var )>
				Closure:
			<cfelse>
				Function:
			</cfif>
			#e( coreProperties.name )#
		</summary>

		<table aria-labelledby="#dumpID#">
		<tr>
			<th scope="row">
				Arguments
			</th>
			<td>

				<table>
				<thead>
					<tr>
						<th scope="col">
							Name
						</th>
						<th scope="col">
							Required
						</th>
						<th scope="col">
							Type
						</th>
						<th scope="col">
							Default
						</th>
					</tr>
				</thead>
				<tbody>
					<cfloop array="#coreProperties.parameters#" item="element">
						<tr>
							<td>
								#recurseValue( element.name )#
							</td>
							<td>
								#recurseValue( element.required )#
							</td>
							<td>
								#recurseValue( element.type ?? "any" )#
							</td>
							<td>
								#recurseValue( element.default ?? nullValue() )#
							</td>
						</tr>
					</cfloop>
				</tbody>
				</table>

			</td>
		</tr>
		<tr>
			<th scope="row">
				ReturnType
			</th>
			<td>
				#recurseValue( coreProperties.returnType )#
			</td>
		</tr>
		<tr>
			<th scope="row">
				Access
			</th>
			<td>
				#recurseValue( coreProperties.access )#
			</td>
		</tr>
		<tr>
			<th scope="row">
				Static
			</th>
			<td>
				#recurseValue( coreProperties.static )#
			</td>
		</tr>
		<cfif coreProperties.output.len()>
			<tr>
				<th scope="row">
					Output
				</th>
				<td>
					#recurseValue( coreProperties.output )#
				</td>
			</tr>
		</cfif>
		<cfif coreProperties.displayName.len()>
			<tr>
				<th scope="row">
					DisplayName
				</th>
				<td>
					#recurseValue( coreProperties.displayName )#
				</td>
			</tr>
		</cfif>
		<cfif coreProperties.hint.len()>
			<tr>
				<th scope="row">
					Hint
				</th>
				<td>
					#recurseValue( coreProperties.hint )#
				</td>
			</tr>
		</cfif>
		<cfif coreProperties.description.len()>
			<tr>
				<th scope="row">
					Description
				</th>
				<td>
					#recurseValue( coreProperties.description )#
				</td>
			</tr>
		</cfif>

		<!--- Closure properties are only shown if TRUE. --->
		<cfif coreProperties.closure>
			<tr>
				<th scope="row">
					Closure
				</th>
				<td>
					#recurseValue( coreProperties.closure )#
				</td>
			</tr>
		</cfif>
		<cfif coreProperties.anonymousClosure>
			<tr>
				<th scope="row">
					AnonymousClosure
				</th>
				<td>
					#recurseValue( coreProperties.anonymousClosure )#
				</td>
			</tr>
		</cfif>

		<cfif extraProperties.count()>
			<tr>
				<th scope="row">
					Extra
				</th>
				<td>

					<table>
					<thead>
						<tr>
							<th scope="col">
								Name
							</th>
							<th scope="col">
								Value
							</th>
						</tr>
					</thead>
					<tbody>
						<cfloop array="#extraProperties.entries()#" item="element">
							<tr>
								<td>
									#recurseValue( element.key )#
								</td>
								<td>
									#recurseValue( element.value )#
								</td>
							</tr>
						</cfloop>
					</tbody>
					</table>

				</td>
			</tr>
		</cfif>
		</table>
	</details>

</cfoutput>
