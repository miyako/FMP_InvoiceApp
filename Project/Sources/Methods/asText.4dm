//%attributes = {"invisible":true}
// asText($v) -> $t : Text
//
// Coerce any value (a nullable entity attribute, a missing JSON key) to a
// text: Null and non-text values become "". Length(Null) raises error 59,
// so every nullable text goes through here before string operations
// (4dlang pitfalls).

#DECLARE($v : Variant) -> $t : Text

$t:=""

If (Value type($v)=Is text)
	$t:=$v
End if
