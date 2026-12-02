// OpenAbout -- open the About window beside the hub.
//
// 4dstartup skill, "Hub Start Screen": second non-blocking window in the
// hub's process, with the already-open check.

var $title : Text
var $window : Integer
var $left; $top; $right; $bottom : Integer
var $i : Integer

$title:="このAppについて"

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

$window:=Open form window("About"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("About"; *)
