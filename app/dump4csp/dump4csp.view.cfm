<cfoutput>

	<!--- Root rendering gets special treatment. --->
	<cfif context.$$isRoot>

		<cfif context.includeCss>
			<style type="text/css" data-source="dump4csp" #nonceAttribute#>
				<cfinclude template="./dump4csp.styles.css" />
			</style>
		</cfif>

		<div class="dump4csp #e4a( context.cssClass )#">
			<div data-depth="#context.$$depth#" data-type="#renderType#">
				<cfinclude template="./renderers/#renderType#.cfm" />
			</div>
		</div>

	<!--- Nested node rendering is slimmer. --->
	<cfelse>

		<div data-depth="#context.$$depth#" data-type="#renderType#">
			<cfinclude template="./renderers/#renderType#.cfm" />
		</div>

	</cfif>

</cfoutput>
