// btnClose -- save, then let the accept standard action close the window.

Case of
	: (FORM Event.code=On Clicked)
		Form.appInfo.save()
End case
