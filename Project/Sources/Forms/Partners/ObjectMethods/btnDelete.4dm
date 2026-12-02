// btnDelete -- delete the selected partner after confirmation.
//
// The confirmation is a modal dialog on purpose: deleting a record is
// destructive, and a headless run never exercises this button.

Case of
	: (FORM Event.code=On Clicked)
		var $ok : Boolean

		If (Form.partner#Null)
			// CONFIRM is a procedure: it sets the OK system variable instead
			// of returning a value (the compiler caught the assignment)
			CONFIRM("取引先 "+asText(Form.partner.name)+" を削除しますか？"; "削除")
			$ok:=(OK=1)
			If ($ok)
				Form.partner.drop()
				Form.lastPartner:=Null
				Form.partners:=ds.Partners.all().orderBy("code asc")
				Form.partner:=Form.partners.first()
				Form.statusText:="削除しました"
				Partners_SyncNumberInput
			End if
		End if
End case
