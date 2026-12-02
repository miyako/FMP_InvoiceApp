//%attributes = {"invisible":true}
// SeedData -- seed the sample data from Resources/seed.json, once.
//
// The seed file is extracted verbatim from the FileMaker source
// (Source/適格請求書発行事業者登録番号確認App.fmp12, kept out of the
// repository -- see the 4dfmp12 skill). Seeding is idempotent: it runs only
// when the Partners table is empty, so a second launch never duplicates rows.

var $seed : Object
var $i : Integer
var $entity : Object

$seed:=JSON Parse(File("/RESOURCES/seed.json").getText())

If (ds.Partners.all().length=0)
	For ($i; 0; $seed.partners.length-1)
		$entity:=ds.Partners.new()
		$entity.fmUUID:=$seed.partners[$i].fmUUID
		$entity.code:=$seed.partners[$i].code
		$entity.name:=$seed.partners[$i].name
		$entity.postalCode:=$seed.partners[$i].postalCode
		$entity.address1:=$seed.partners[$i].address1
		$entity.address2:=$seed.partners[$i].address2
		$entity.phone:=$seed.partners[$i].phone
		$entity.fax:=$seed.partners[$i].fax
		$entity.invoiceNumber:=$seed.partners[$i].invoiceNumber
		If ($seed.partners[$i].registrationDate#Null)
			$entity.registrationDate:=Date($seed.partners[$i].registrationDate)
		End if
		If ($seed.partners[$i].updateDate#Null)
			$entity.updateDate:=Date($seed.partners[$i].updateDate)
		End if
		If ($seed.partners[$i].cancelDate#Null)
			$entity.cancelDate:=Date($seed.partners[$i].cancelDate)
		End if
		If ($seed.partners[$i].expiredDate#Null)
			$entity.expiredDate:=Date($seed.partners[$i].expiredDate)
		End if
		$entity.registrationStatus:=$seed.partners[$i].registrationStatus
		$entity.save()
	End for
End if

If (ds.AppInfo.all().length=0)
	For ($i; 0; $seed.appInfo.length-1)
		$entity:=ds.AppInfo.new()
		$entity.fmUUID:=$seed.appInfo[$i].fmUUID
		$entity.applicationID:=$seed.appInfo[$i].applicationID
		$entity.corporateNumber:=$seed.appInfo[$i].corporateNumber
		$entity.corporateName:=$seed.appInfo[$i].corporateName
		$entity.save()
	End for
End if

If (ds.Util.all().length=0)
	For ($i; 0; $seed.util.length-1)
		$entity:=ds.Util.new()
		$entity.fmUUID:=$seed.util[$i].fmUUID
		$entity.save()
	End for
End if
