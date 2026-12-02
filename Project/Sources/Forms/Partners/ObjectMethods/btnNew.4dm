// btnNew -- create a partner and select it.

Case of
	: (FORM Event.code=On Clicked)
		var $entity : Object
		var $max : Variant  // .max() returns Null on an empty selection

		$entity:=ds.Partners.new()
		$max:=ds.Partners.all().max("code")
		If ($max=Null)
			$max:=0
		End if
		$entity.code:=String($max+1; "0000")
		$entity.registrationStatus:=""
		$entity.save()

		Form.partners:=ds.Partners.all().orderBy("code asc")
		Form.partner:=Form.partners.query("ID = :1"; $entity.ID).first()
		Form.lastPartner:=Form.partner
		Form.statusText:="新しい取引先を追加しました"
		Partners_SyncNumberInput
End case
