// searchField -- filter the list as the user types.

Case of
	: (FORM Event.code=On Data Change)
		If (Form.search="")
			Form.partners:=ds.Partners.all().orderBy("code asc")
		Else
			Form.partners:=ds.Partners.query("name = :1 or code = :1"; "@"+Form.search+"@").orderBy("code asc")
		End if
		Form.partner:=Form.partners.first()
		Partners_SyncNumberInput
End case
