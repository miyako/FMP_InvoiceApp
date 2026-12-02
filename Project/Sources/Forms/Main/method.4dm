// Main form method -- launcher.
//
// Form receives no parameters (4dform skill): read everything off Form.

var $event : Object

$event:=FORM Event

Case of
	: ($event.code=On Load)
		Form.loginInfo:="ログイン："+Current user
End case
