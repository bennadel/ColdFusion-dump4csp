component
	output = false
	extra:one = "I am user defined metadata."
	extra:two = "I am user defined metadata."
	hint = "I am the hint"
	{

	property name="source" type="string";

	this.ADMIN = { id: 1, name: "Admin" };
	this.MANAGER = { id: 2, name: "Manager" };
	this.AUDITOR = { id: 3, name: "Auditor" };
	this.ROLES = [
		this.ADMIN,
		this.MANAGER,
		this.AUDITOR,
	]

	public void function init( boolean debug = false ) {

	}

	public boolean function canPerformAction(
		required struct role,
		required string action
		) {

	}

	private void function logActionCheck() {

	}

}