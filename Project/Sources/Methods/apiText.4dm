//%attributes = {"invisible":true}
// apiText($obj; $key) -> $value : Text
//
// Read one JSON property as text, tolerating a missing key: an absent
// Web-API field (取消日/失効日 are absent for an active issuer) reads as
// Undefined, and passing Undefined into a typed Text parameter raises a
// runtime error. Empty text is the safe contract.

#DECLARE($obj : Object; $key : Text) -> $value : Text

$value:=""

If ($obj#Null)
	If (Value type($obj[$key])=Is text)
		$value:=$obj[$key]
	End if
End if
