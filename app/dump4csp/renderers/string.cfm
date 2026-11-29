<cfscript>

	value = toString( context.var );
	size = value.len();
	renderSize = context.applyLimits
		? clampSize( size, context.maxChars )
		: size
	;

</cfscript>
<cfoutput>
	<cfif size>
		<span title="string">#e( value.left( renderSize ) )#</span>
		#renderSizeMessage( size, renderSize, "character" )#
	<cfelse>
		<span title="string" class="dump4csp_meta">[empty string]</span>
	</cfif>
</cfoutput>
