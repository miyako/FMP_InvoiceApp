//%attributes = {"invisible":true}
// apiDateTo4D($v) -> $date : Date
//
// Convert a Web-API date to a 4D date; absent/empty maps to the zero date
// !00-00-00! so an absent 取消日/失効日 clears the column instead of keeping
// a stale value from a previous check. A Date variable cannot hold Null
// (assigning Null raises -10718), so the zero date is the sentinel.
//
// Variant on purpose: JSON Parse silently converts ISO date strings
// ("2023-10-01") to 4D dates, so the same key can arrive as Is text or
// Is date depending on the value -- reading it through a text-only helper
// silently dropped every date (observed in the mock run).

#DECLARE($v : Variant) -> $date : Date

$date:=!00-00-00!

Case of
	: (Value type($v)=Is date)
		$date:=$v
	: (Value type($v)=Is text)
		If (Length($v)=10)
			$date:=Date($v)
		End if
End case
