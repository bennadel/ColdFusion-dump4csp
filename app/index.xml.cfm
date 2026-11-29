<cfscript>

	renderDemo(
		title = "XML Values with No Content",
		payload = xmlParse( "<doc></doc>" )
	);

	renderDemo(
		title = "XML Values",
		payload = xmlParse(trim("
			<?xml version='1.0' encoding='UTF-8'?>
			<!-- This is an XML example. -->
			<doc  xmlns:ben='https://example.com' id='123'>
				<ben ben:age='46'>
					<head>
						<![CDATA[
							These are some <mark>CRAZY</mark> thoughts!
						]]>
					</head>
					<arms>
						<arm>Left</arm>
						<arm>Right</arm>
					</arms>
					<legs>
						<leg type='left' />
						<leg type='right' />
					</legs>
				</ben>
			</doc>
		"))
	);

	renderDemo(
		title = "XML Values with Limits",
		payload = xmlParse(trim("
			<?xml version='1.0' encoding='UTF-8'?>
			<!-- This is an XML example. -->
			<doc>
				<child age='4' />
				<child age='8' />
				<child age='12' />
				<child age='16' />
				<child age='10' />
			</doc>
		")),
		cspArgs = {
			hide: "XmlComment, age",
			maxElements: 3,
		},
		nativeArgs = {
			hide: "XmlComment, age",
			top: 3,
		}
	);

</cfscript>
