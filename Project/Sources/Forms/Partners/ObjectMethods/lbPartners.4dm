// lbPartners -- list box selection changed.

Case of
	: (FORM Event.code=On Selection Change)
		// save the previously selected entity before it leaves the detail pane
		If (Form.lastPartner#Null)
			Form.lastPartner.save()
		End if
		Form.lastPartner:=Form.partner
		Form.statusText:=""
		Partners_SyncNumberInput
End case
