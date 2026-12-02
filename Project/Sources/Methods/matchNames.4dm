//%attributes = {"invisible":true}
// matchNames($a; $b) -> $match : Boolean
//
// Company-name comparison for 会社名照合: trim both sides, drop whitespace
// variants, and compare case-insensitively. Either side empty never matches
// (an empty API name proves nothing). Variants on purpose: a nullable
// entity attribute passed as a typed Text parameter would raise error 59
// on the first string operation (4dlang pitfalls).

#DECLARE($a : Variant; $b : Variant) -> $match : Boolean

$match:=False

$a:=asText($a)
$b:=asText($b)

$a:=Replace string($a; " "; "")
$a:=Replace string($a; "　"; "")
$b:=Replace string($b; " "; "")
$b:=Replace string($b; "　"; "")

If (Length($a)>0) && (Length($b)>0)
	$match:=((Lowercase($a))=(Lowercase($b)))
End if
