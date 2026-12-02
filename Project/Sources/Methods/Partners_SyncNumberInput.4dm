//%attributes = {"invisible":true}
// Partners_SyncNumberInput -- fill the 登録番号 entry from the current
// partner: the form shows a fixed "T" label, so the entry holds the 13
// digits only.

var $number : Text

If (Form.partner#Null)
	$number:=asText(Form.partner.invoiceNumber)
	If (Length($number)>0) && ($number[[1]]="T")
		$number:=Substring($number; 2)
	End if
	Form.numberInput:=$number
Else
	Form.numberInput:=""
End if
