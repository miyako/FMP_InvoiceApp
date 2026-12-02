// OpenApiSettings -- open the API登録情報 window beside the hub.
//
// 4dstartup skill, "Hub Start Screen": second non-blocking window in the
// hub's process, with the already-open check.

var $title : Text
var $window : Integer
var $left; $top; $right; $bottom : Integer
var $i : Integer

$title:="API登録情報"

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
For ($i; 1; Size of array($windows))
	$window:=$windows{$i}
	If (Window process($window)=Current process) && (Get window title($window)=$title)
		GET WINDOW RECT($left; $top; $right; $bottom; $window)
		SET WINDOW RECT($left; $top; $right; $bottom; $window)
		return
	End if
End for

$window:=Open form window("ApiSettings"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("ApiSettings"; *)
