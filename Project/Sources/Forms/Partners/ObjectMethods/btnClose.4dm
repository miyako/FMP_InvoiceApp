// btnClose -- save, then let the accept standard action close the window.

Case of
	: (FORM Event.code=On Clicked)
		If (Form.lastPartner#Null)
			Form.lastPartner.save()
		End if
		If (Form.partner#Null)
			Form.partner.save()
		End if
End case
