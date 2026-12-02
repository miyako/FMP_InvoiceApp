//%attributes = {"invisible":true}
// Partners_RefreshList -- requery the list box data source and keep the
// given partner selected (by number, falling back to the current one).

#DECLARE($selectNumber : Text)

var $id : Integer
var $selection : Object

If (Form.partner#Null)
	$id:=Form.partner.ID
End if

Form.partners:=ds.Partners.all().orderBy("code asc")

If ($selectNumber="")
	$selectNumber:=asText(Form.partner.invoiceNumber)
End if

If (Length($selectNumber)>0)
	$selection:=Form.partners.query("invoiceNumber = :1"; $selectNumber)
	If ($selection.length>0)
		Form.partner:=$selection.first()
		return
	End if
End if

If ($id>0)
	$selection:=Form.partners.query("ID = :1"; $id)
	If ($selection.length>0)
		Form.partner:=$selection.first()
	End if
End if
