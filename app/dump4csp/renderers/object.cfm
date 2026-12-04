<cfscript>

	// Caution: complex Java reflection is quite a bit beyond my normal comfort zone. As
	// such, there's almost surely things here that either fall short in robustness or
	// fail to expose the full extent of the given Java object. But, ColdFusion developers
	// rarely output Java objects, so I am OK with these limitations for now.

	// ------------------------------------------------------------------------------- //
	// ------------------------------------------------------------------------------- //

	// Edge case: when you dump out the results of a `getMetadata()` call on a Java-based
	// value, what you pass-in is a raw `java.lang.Class` instance. Instead of dumping out
	// this Class instance, the caller almost certainly wants to dump out the class that
	// this instance represents. The native CFDump tag makes the same assumption.
	if ( isInstanceOf( context.var, "java.lang.Class" ) ) {

		javaClass = context.var;
		javaType = "Class";

	} else {

		javaClass = context.var.getClass();
		// When you create a Java object in ColdFusion, it's an instance of the JavaProxy
		// until the class has been initialized.
		javaType = ( getMetadata( context.var ).getName() == "coldfusion.runtime.java.JavaProxy" )
			? "Class"
			: "Object"
		;

	}

	className = javaClass.getName();
	modifier = new java( "java.lang.reflect.Modifier" );

	// Translate the Java methods into consumable ColdFusion data structures. This gathers
	// all of the methods made available to the given subclass by way of the entire class
	// hierarchy. In the return value, the "className" is the declaring class for the
	// given method. We'll use this to differentiate "self" from "inherited" method later.
	allMethods = arrayMap( javaClass.getMethods(), ( method ) => {

		var parameterTypes = arrayMap( method.getParameterTypes(), ( type ) => type.getTypeName() );
		var parameterList = parameterTypes.toList( ", " );
		var exceptionTypes = arrayMap( method.getExceptionTypes(), ( type ) => type.getTypeName() );
		var exceptionList = exceptionTypes.toList( ", " );
		var name = method.getName();
		var signature = "#name#(#parameterList#)";

		return {
			signature: signature,
			className: method.getDeclaringClass().getName(),
			exceptionList: exceptionList,
			returnType: method.getReturnType().getTypeName(),
			isInterface: method.getDeclaringClass().isInterface(),
			isStatic: modifier.isStatic( method.getModifiers() ),
			isBridge: method.isBridge(),
			isSynthetic: method.isSynthetic(),
		};

	});

	// Translate the Java constructors into the same data structure that we use for the
	// methods so that we can render them with the same table.
	constructorName = javaClass.getSimpleName().len()
		? javaClass.getSimpleName()
		: className
	;
	allConstructors = arrayMap( javaClass.getConstructors(), ( method ) => {

		var parameterTypes = arrayMap( method.getParameterTypes(), ( type ) => type.getTypeName() );
		var parameterList = parameterTypes.toList( ", " );
		var exceptionTypes = arrayMap( method.getExceptionTypes(), ( type ) => type.getTypeName() );
		var exceptionList = exceptionTypes.toList( ", " );
		var name = constructorName;
		var signature = "#name#(#parameterList#)";

		return {
			signature: signature,
			exceptionList: exceptionList,
			returnType: className,
			isStatic: false,
		};

	});

	// Translate the Java fields into consumable ColdFusion data structures. This gathers
	// all of the public fields made available to the given subclass by way of the entire
	// class hierarchy. For fields, we're not going to break them down by declaring class;
	// so we don't need to return a "className".
	allFields = arrayMap( javaClass.getFields(), ( field ) => {

		// Note: reading a public field can still be blocked by the Java module system. To
		// keep things simple, we're going to always include a fallback value rather than
		// deal with NULLs on output. Java dumps are not the primary use-case.
		try {

			var value = ( field.get( context.var ) ?? "{null}" );

		} catch ( any error ) {

			var value = "{error}";

		}

		// The primary use-case for a Java object dump is method signatures and field
		// names. If a field contains a complex value, then let's just output its type. If
		// the developer needs to know more, they can reach into the object and dump-out
		// the field directly from the calling context.
		if ( isComplexValue( value ) ) {

			value = "{#value.getClass().getTypeName()#}";

		}

		return {
			name: field.getName(),
			type: field.getType().getTypeName(),
			value: value,
			isStatic: modifier.isStatic( field.getModifiers() ),
		};

	});

	// ------------------------------------------------------------------------------- //
	// ------------------------------------------------------------------------------- //

	// Now that we've translated the Java structures into ColdFusion structures, let's
	// transform it into data that we can output.

	allMethods.sort(( a, b ) => compareNoCase( a.signature, b.signature ));
	allConstructors.sort(( a, b ) => compareNoCase( a.signature, b.signature ));
	allFields.sort(( a, b ) => compareNoCase( a.name, b.name ));

	// Bridge and synthetic methods are artifacts of the Java compiler and aren't helpful
	// in this context. We can omit them from the output.
	allMethods = allMethods.filter(( method ) => {

		return ( ! method.isBridge && ! method.isSynthetic );

	});
	allMethodsByClass = arrayGroupBy( allMethods, "className" );

	// Methods that are provided as default implementations on interfaces won't show up
	// when we walk the super-class chain. As such, let's pull the interface-only methods
	// out into a separate structure that we can append to the hierarchy.
	allInterfaceMethods = allMethods.filter(( method ) => {

		// If the root class that we're rendering is an interface, we have to filter it
		// out of the interface-only separation - the root class always has its methods
		// rendered, regardless of method source.
		return ( method.isInterface && ( method.className != className ) );

	});
	allInterfaceMethodsByClass = arrayGroupBy( allInterfaceMethods, "className" );

	// Now that we have all the methods, let's break them up by declaring class so that
	// we can clearly see which methods are declared vs inherited.
	classMethods = ( allMethodsByClass[ className ] ?? [] );
	parentClasses = [];
	parentClass = javaClass;

	while ( ! isNull( parentClass.getSuperclass() ) ) {

		parentClass = parentClass.getSuperclass();
		parentClassName = parentClass.getName();
		parentClassMethods = ( allMethodsByClass[ parentClassName ] ?? [] );

		// Every Java class ultimately extends the root Object class. We can omit these
		// from the dump since they're just noise.
		if ( parentClassName == "java.lang.Object" ) {

			continue;

		}

		// If the parent class has no associated methods, there's nothing to render.
		if ( ! parentClassMethods.len() ) {

			continue;

		}

		parentClasses.append({
			name: parentClassName,
			methods: parentClassMethods,
		});

	}

	// Now that we've created the concrete class hierarchy, let's append any interface-
	// only classes to the end of the hierarchy chain. We're not going to stress about the
	// order of the inheritances here, since it's really the methods that we're after.
	allInterfaceMethodsByClass.each(( name, methods ) => {

		parentClasses.append({
			name,
			methods,
		});

	});

</cfscript>
<cfoutput>

	<details #openAttribute# class="dump4csp_object">
		<summary id="#dumpID#">
			Java
			#e( javaType )#:
			#e( className )#
		</summary>

		<table aria-labelledby="#dumpID#">
		<tr>
			<th scope="row">
				Class Name
			</th>
			<td>
				#e( className )#
			</td>
		</tr>
		<cfif allConstructors.len()>
			<tr>
				<th scope="row">
					Constructors
				</th>
				<td>
					<!---
						Note: the constructors section is always collapsed on purpose
						(ignoring the expand attribute of the root dump). Constructors
						aren't the primary use-case for dumping Java objects.
					--->
					<details class="dump4csp_object">
						<summary id="#dumpID#-constructors">
							Public Constructors
						</summary>

						#renderClassMethodsTable(
							methods = allConstructors,
							ariaLabelledBy = 'aria-labelledby="#dumpID#-constructors"'
						)#
					</details>
				</td>
			</tr>
		</cfif>
		<cfif classMethods.len()>
			<tr>
				<th scope="row">
					Methods
				</th>
				<td>
					#renderClassMethodsTable( classMethods )#
				</td>
			</tr>
		</cfif>
		<cfif parentClasses.len()>
			<tr>
				<th scope="row">
					Inherited
				</th>
				<td>
					<!---
						Note: the inherited method sections are always collapsed on
						purpose (ignoring the expand attribute of the root dump).
						Inherited methods are mostly noise.
					--->
					<cfloop array="#parentClasses#" item="entry" index="i">

						<details class="dump4csp_object">
							<summary id="#dumpID#-#i#">
								Methods inherited from #e( entry.name )#
							</summary>

							#renderClassMethodsTable(
								methods = entry.methods,
								ariaLabelledBy = 'aria-labelledby="#dumpID#-#i#"'
							)#
						</details>

					</cfloop>
				</td>
			</tr>
		</cfif>
		<cfif allFields.len()>
			<tr>
				<th scope="row">
					Fields
				</th>
				<td>

					<table>
					<tr>
						<th scope="col">
							Static
						</th>
						<th scope="col">
							Name
						</th>
						<th scope="col">
							Type
						</th>
						<th scope="col">
							Value
						</th>
					</tr>
					<cfloop array="#allFields#" item="field">
						<tr>
							<td>
								<cfif field.isStatic>
									<span class="dump4csp_meta">static</span>
								</cfif>
							</td>
							<td>
								#e( field.name )#
							</td>
							<td>
								#e( field.type )#
							</td>
							<td>
								#recurseValue( field.value )#
							</td>
						</tr>
					</cfloop>
					</table>

				</td>
			</tr>
		</cfif>
		</table>
	</details>

</cfoutput>

<cffunction name="renderClassMethodsTable" access="private" output="true">
	<cfargument name="methods" type="array" required="true" />
	<cfargument name="ariaLabelledBy" type="string" required="false" default="" />

	<table #ariaLabelledBy#>
	<tr>
		<th scope="col">
			Static
		</th>
		<th scope="col">
			Name
		</th>
		<th scope="col">
			Return Type
		</th>
		<th scope="col">
			Exception Types
		</th>
	</tr>
	<cfloop array="#methods#" item="local.method">
		<tr>
			<td>
				<cfif method.isStatic>
					<span class="dump4csp_meta">static</span>
				</cfif>
			</td>
			<td>
				#e( method.signature )#
			</td>
			<td>
				#e( method.returnType )#
			</td>
			<td>
				#e( method.exceptionList )#
			</td>
		</tr>
	</cfloop>
	</table>

</cffunction>
