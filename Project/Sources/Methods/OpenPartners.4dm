// OpenPartners -- open the 取引先情報 browser window beside the hub.
//
// 4dstartup skill, "Hub Start Screen": a project form that is itself a
// browser opens as a second non-blocking window in the hub's process; look
// for a window of Current process with the title first and bring it to the
// front instead of opening a duplicate.

var $title : Text
var $window : Integer
var $left; $top; $right; $bottom : Integer
var $i : Integer

$title:="取引先情報"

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

$window:=Open form window("Partners"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("Partners"; *)
