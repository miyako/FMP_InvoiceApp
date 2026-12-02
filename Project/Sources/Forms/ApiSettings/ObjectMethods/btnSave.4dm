// btnSave

Case of
	: (FORM Event.code=On Clicked)
		Form.appInfo.save()
		Form.statusText:="保存しました"
End case
