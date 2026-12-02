// Partners form method -- the 取引先情報 browser.
//
// Form receives no parameters (4dform skill). On Load the list box data
// source is filled with an entity selection and the first row selected;
// Form.lastPartner tracks the previously selected entity so edits made in
// the detail pane are saved when the selection moves (FileMaker auto-saved
// on record exit).

var $event : Object

$event:=FORM Event

Case of
	: ($event.code=On Load)
		Form.partners:=ds.Partners.all().orderBy("code asc")
		Form.partner:=Form.partners.first()
		Form.lastPartner:=Null
		Form.statusText:=""
		Partners_SyncNumberInput
End case
