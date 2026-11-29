component {

	cfsetting( requestTimeout = 2 );
	cfsetting( showDebugOutput = false );

	// Define application settings.
	this.name = "Dump4CSP";
	this.applicationTimeout = createTimeSpan( 1, 0, 0, 0 );
	this.sessionManagement =  false;
	this.setClientCookies = false;
	// As a security best practice, we DO NOT WANT to search for unscoped variables in any
	// scope other than the core variables, local, and arguments scope. The CGI, FORM,
	// URL, COOKIE, etc. should only ever be referenced explicitly.
	this.searchImplicitScopes = false;
	// Make sure that every struct key-case matches its original defining context. This
	// way, we don't get any unexpected upper-casing of keys (a legacy CFML behavior).
	this.serialization = {
		preserveCaseForStructKey: true,
		preserveCaseForQueryColumn: true,
	};
	// Make sure that all arrays are passed by reference. Historically, arrays have been
	// passed by value, which has no place in a modern language.
	this.passArrayByReference = true;
	// In addition to CFM/CFML files, only allow HTML files to be compiled and executed
	// as CFML code when transcluded with a cfinclude tag. All other includes will be
	// consumed as static content.
	this.compileExtForInclude = "html";
	// Stop ColdFusion from replacing "<script>" tags with "InvalidTag". This doesn't
	// really help us out.
	this.scriptProtect = "none";

	// Define the server mappings (for components and expandPath() calls).
	this.wwwRoot = getDirectoryFromPath( getCurrentTemplatePath() );
	this.mappings = [:];

}
