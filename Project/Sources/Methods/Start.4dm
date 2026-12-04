// Start -- open the main window (4dstartup pattern).
//
// Called without parameters by On Startup (and by the home menu item):
// hops to worker 1, reuses an open main window if there is one, and opens
// the Main launcher form non-modally. Called with a parameter (CALL WORKER),
// it does the actual work in worker 1.

#DECLARE($params : Object)

var $title : Text
var $window : Integer
var $left; $top; $right; $bottom : Integer
var $i : Integer

If (Count parameters=0)
	// always hop to the application process first (4dstartup pattern)
	CALL WORKER(1; Current method name; {})
	return
End if

// install the menu bar on EVERY worker-1 pass, before any early return:
// the reuse loop below returns when the window is already open, and a
// process left without a menu bar has no working menus while no form is
// displayed (a form's associated menu bar only covers while it shows)
SET MENU BAR(1)

$title:="適格請求書発行事業者登録番号確認"

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
For ($i; 1; Size of array($windows))
	$window:=$windows{$i}
	If (Window process($window)=Current process) && (Get window title($window)=$title)
		// already open: bring it to the front instead of opening a duplicate
		GET WINDOW RECT($left; $top; $right; $bottom; $window)
		SET WINDOW RECT($left; $top; $right; $bottom; $window)
		return
	End if
End for

$window:=Open form window("Main"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("Main"; $params; *)
