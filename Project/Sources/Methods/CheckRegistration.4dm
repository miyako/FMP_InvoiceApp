// CheckRegistration -- look up one 適格請求書発行事業者登録番号 with the
// National Tax Agency 公表システム Web-API and update the partner record.
//
// #DECLARE($partner : 4D.Entity; $input : Text) -> $result : Object
//
// $result is a plain status object, never a modal dialog: the caller (the
// 確認 button or a headless test) displays it in a status line and logs it
// to stderr. Fields of $result:
//   ok            Boolean  the lookup produced a definitive answer
//   number        Text     the normalized number actually queried (T+13桁)
//   message       Text     user-facing status line text (Japanese)
//   registered    Boolean  登録状況 有 (issuer found and not cancelled/expired)
//   nameMatch     Boolean  会社名照合: API name equals the partner name
//
// API request (第二編 4.1, リソース定義書 1.5版):
//   https://web-api.invoice-kohyo.nta.go.jp/1/valid?id={アプリケーションID}
//     &number={登録番号}&day={YYYY-MM-DD}&type=21
// type=21 selects JSON; the response carries announcement[] with
// registrationDate / updateDate / disposalDate / expireDate / name / kana /
// address (note the API's own spelling "registratedNumber").
// Error responses arrive as CSV regardless of type, so any non-200 status
// is reported generically and the body goes to stderr for diagnosis.

#DECLARE($partner : 4D.Entity; $input : Text) -> $result : Object

var $appId : Text
var $number : Text
var $digits : Text
var $url : Text
var $day : Text
var $options : Object
var $request : 4D.HTTPRequest
var $response : Object
var $body : Text
var $json : Object
var $announcement : Collection
var $item : Object
var $i : Integer
var $apiName : Text
var $apiAddress : Text
var $appInfo : 4D.Entity

$result:={ok: False; number: ""; message: ""; registered: False; nameMatch: False}

// ---- 1. normalize the input ------------------------------------------------
// The form shows a fixed "T" label in front of the entry area, but accept a
// pasted full number too: strip spaces/hyphens, uppercase, prepend T when
// the 13 digits were typed without it.
$input:=Replace string($input; " "; "")
$input:=Replace string($input; "-"; "")
$input:=Replace string($input; "　"; "")  // full-width space
$input:=Uppercase($input)

If (Length($input)=13) && ($input[[1]]#"T")
	$input:="T"+$input
End if

$number:=$input

If (Length($number)#14) || ($number[[1]]#"T")
	$result.message:="登録番号は T＋13桁の数字で入力してください"
	return
End if

$digits:=Substring($number; 2; 13)
For ($i; 1; 13)
	If (Position($digits[[$i]]; "0123456789")=0)
		$result.message:="登録番号は T＋13桁の数字で入力してください"
		return
	End if
End for

$result.number:=$number

// ---- 2. the application ID must be registered ------------------------------
// .first() lives on EntitySelection, not on the dataclass (4dlsp flagged
// this and the runtime confirmed it: -10729 Unknown member method).
// The empty application ID seeded from JSON reads back as NULL, not ""
// (observed: Length(Null) raises error 59 and the assignment to a Text
// variable raises -10718), so every read goes through asText.
$appInfo:=ds.AppInfo.all().first()
var $storedId : Text
If ($appInfo#Null)
	$storedId:=asText($appInfo.applicationID)
End if
If (Length($storedId)=0)
	$result.message:="API登録情報 でアプリケーションIDを登録してください"
	return
End if
$appId:=$storedId

// ---- 3. build the request --------------------------------------------------
// 判定基準日 = today, YYYY-MM-DD, zero-padded. One statement per line (4D
// has no line-continuation character) and no assignment inside an
// expression (see the 4dlang pitfalls).
var $y; $m; $d : Integer
$y:=Year of(Current date)
$m:=Month of(Current date)
$d:=Day of(Current date)
$day:=String($y)+"-"+String($m; "00")+"-"+String($d; "00")

$url:="https://web-api.invoice-kohyo.nta.go.jp/1/valid"
$url:=$url+"?id="+$appId
$url:=$url+"&number="+$number
$url:=$url+"&day="+$day
$url:=$url+"&type=21"

log_stderr("CheckRegistration GET "+$url)

$options:={method: "GET"; dataType: "text"; timeout: 15}
$request:=4D.HTTPRequest.new($url; $options).wait()

If ($request.errors#Null) && ($request.errors.length>0)
	log_stderr("CheckRegistration transport error: "+JSON Stringify($request.errors))
	$result.message:="国税庁のWeb-APIに接続できませんでした"
	return
End if

$response:=$request.response
If ($response=Null)
	$result.message:="国税庁のWeb-APIに接続できませんでした"
	return
End if

If ($response.status#200)
	log_stderr("CheckRegistration HTTP "+String($response.status)+": "+String($response.body))
	$result.message:="Web-APIエラー (HTTP "+String($response.status)+")"
	return
End if

$body:=String($response.body)

// ---- 4. parse the response -------------------------------------------------
$json:=JSON Parse($body)
If ($json=Null)
	log_stderr("CheckRegistration body is not JSON: "+$body)
	$result.message:="Web-APIの応答を解析できませんでした"
	return
End if

$announcement:=$json.announcement
If ($announcement=Null) || ($announcement.length=0)
	// no record valid at the 判定基準日: the number is not (or no longer)
	// a registered qualified invoice issuer
	$result.registered:=False
	$result.ok:=True
	$result.message:="登録情報が見つかりません（無）"
Else
	// take the first row; /valid answers per number in request order.
	// Missing keys read as Undefined, so every field goes through apiText.
	$item:=$announcement[0]
	$apiName:=apiText($item; "name")
	$apiAddress:=apiText($item; "address")

	$partner.invoiceNumber:=apiText($item; "registratedNumber")
	$partner.apiName:=$apiName
	$partner.apiAddress:=$apiAddress
	$partner.registrationDate:=apiDateTo4D($item.registrationDate)
	$partner.updateDate:=apiDateTo4D($item.updateDate)
	$partner.cancelDate:=apiDateTo4D($item.disposalDate)
	$partner.expiredDate:=apiDateTo4D($item.expireDate)

	// 登録状況: the /valid endpoint returns the record in force at the
	// 判定基準日, so a row without 取消/失効 date is 有, a cancelled or
	// expired row is 無 (decision recorded in PORT_NOTES.md). Decided on
	// the converted dates: JSON Parse turns ISO date strings into real
	// dates, so apiDateTo4D is the single point that knows "absent" --
	// it maps absent/empty to the zero date !00-00-00!.
	var $disposal; $expire : Date
	$disposal:=apiDateTo4D($item.disposalDate)
	$expire:=apiDateTo4D($item.expireDate)
	$result.registered:=(($disposal=!00-00-00!) && ($expire=!00-00-00!))
	$partner.registrationStatus:=Choose($result.registered; "有"; "無")

	// 会社名照合: exact, trimmed comparison against the partner name;
	// the kana field is a second chance for katakana-only entries
	$result.nameMatch:=matchNames(asText($partner.name); $apiName)
	If ($result.nameMatch=False)
		$result.nameMatch:=matchNames($partner.name; apiText($item; "kana"))
	End if
	$partner.nameMatch:=$result.nameMatch

	$partner.save()

	$result.ok:=True
	$result.message:="登録情報を取得しました（"+$partner.registrationStatus+"）"
End if
