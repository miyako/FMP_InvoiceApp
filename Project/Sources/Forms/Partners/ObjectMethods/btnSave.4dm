// btnSave

Case of
	: (FORM Event.code=On Clicked)
		If (Form.partner#Null)
			Form.partner.save()
			Form.statusText:="保存しました"
			Partners_RefreshList("")
		End if
End case
