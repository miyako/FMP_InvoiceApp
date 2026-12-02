// ApiSettings form method -- the API登録情報 editor.
//
// Form receives no parameters (4dform skill). The single AppInfo row is
// loaded on entry and saved by the 保存 button or when the window closes.

var $event : Object

$event:=FORM Event

Case of
	: ($event.code=On Load)
		Form.appInfo:=ds.AppInfo.all().first()
		If (Form.appInfo=Null)
			Form.appInfo:=ds.AppInfo.new()
			Form.appInfo.save()
		End if
		Form.statusText:=""
End case
