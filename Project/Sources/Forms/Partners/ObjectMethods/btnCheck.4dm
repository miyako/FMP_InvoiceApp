// btnCheck -- 確認: query the NTA Web-API for the entered number.
//
// The result is reported in the status line, never in a modal dialog: the
// global error handler plus a status line keeps a failure visible without
// blocking the desktop.

Case of
	: (FORM Event.code=On Clicked)
		var $result : Object

		// edits made before the check belong to the record too
		If (Form.partner#Null)
			Form.partner.save()
			$result:=CheckRegistration(Form.partner; Form.numberInput)
			Form.statusText:=$result.message
			Partners_RefreshList($result.number)
			Partners_SyncNumberInput
		End if
End case
