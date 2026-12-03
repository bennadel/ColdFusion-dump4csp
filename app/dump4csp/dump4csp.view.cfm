<cfoutput>

	<!--- Root rendering gets special treatment. --->
	<cfif context.$$isRoot>

		<cfif context.includeCss>
			<style type="text/css" data-source="dump4csp" #nonceAttribute#>
				<cfinclude template="./dump4csp.styles.css" />
			</style>
		</cfif>

		<figure class="dump4csp #e4a( context.cssClass )#">
			<cfif context.label.len()>
				<figcaption>
					#e( context.label )#
				</figcaption>
			</cfif>

			<div data-depth="#e4a( context.$$depth )#" data-type="#e4a( renderType )#">
				<cfinclude template="./renderers/#renderType#.cfm" />
			</div>
		</figure>

	<!--- Nested node rendering is slimmer. --->
	<cfelse>

		<div data-depth="#e4a( context.$$depth )#" data-type="#e4a( renderType )#">
			<cfinclude template="./renderers/#renderType#.cfm" />
		</div>

	</cfif>

</cfoutput>
