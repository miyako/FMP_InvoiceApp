// TestAll -- headless smoke test entry point for tool4d.
//
// tool4d --project <abs .4DProject> --skip-onstartup --startup-method TestAll \
//   --data <abs Data/test.4DB> --create-data \
//   --user-param "{\"report\":\"<abs report.json>\"}"
//
// Verifies the seed data and the offline paths of CheckRegistration (the
// NTA Web-API is not reachable from every environment, so the online path
// is only asserted to fail cleanly). Results go to stderr (LOG EVENT
// channel 6) and to the JSON report file. The method just ends: QUIT 4D
// does not terminate tool4d early.

var $report : Object
var $checks : Collection
var $failures : Integer
var $p1 : 4D.Entity
var $p2 : 4D.Entity
var $p3 : 4D.Entity
var $r : Object
var $check : Object
var $appInfo : 4D.Entity
var $text : Text
var $reportFile : 4D.File

ON ERR CALL("dump_on_err")

$checks:=New collection

// ---- 1. seed ----------------------------------------------------------------
SeedData

// getCount() is the dataclass member; .count() does not exist on a
// dataclass (runtime -10729) and EntitySelection.count(path) means
// something else entirely
$checks.push({name: "Partners seeded"; pass: (ds.Partners.getCount()=3); actual: String(ds.Partners.getCount()); expected: "3"})
$checks.push({name: "AppInfo seeded"; pass: (ds.AppInfo.getCount()=1); actual: String(ds.AppInfo.getCount()); expected: "1"})
$checks.push({name: "Util seeded"; pass: (ds.Util.getCount()=1); actual: String(ds.Util.getCount()); expected: "1"})

$p1:=ds.Partners.query("code = :1"; "0001").first()
$p2:=ds.Partners.query("code = :1"; "0002").first()
$p3:=ds.Partners.query("code = :1"; "0003").first()

$checks.push({name: "0001 name"; pass: (asText($p1.name)="株式会社東京みなと不動産"); actual: asText($p1.name); expected: "株式会社東京みなと不動産"})
$checks.push({name: "0001 registrationStatus"; pass: (asText($p1.registrationStatus)="有"); actual: asText($p1.registrationStatus); expected: "有"})
$checks.push({name: "0001 registrationDate"; pass: ($p1.registrationDate=Date("2023-10-01")); actual: String($p1.registrationDate); expected: "2023-10-01"})
$checks.push({name: "0002 registrationStatus empty"; pass: (asText($p2.registrationStatus)=""); actual: asText($p2.registrationStatus); expected: ""})
$checks.push({name: "0003 registrationStatus"; pass: (asText($p3.registrationStatus)="無"); actual: asText($p3.registrationStatus); expected: "無"})

// ---- 2. input validation (no network, no appId needed) ----------------------
$r:=CheckRegistration($p1; "123")
$checks.push({name: "short input rejected"; pass: (($r.ok=False) && (Position("13桁"; $r.message)>0)); actual: $r.message; expected: "登録番号は T＋13桁の数字で入力してください"})

$r:=CheckRegistration($p1; "T30106001A234X")
$checks.push({name: "non-digit rejected"; pass: (($r.ok=False) && (Position("13桁"; $r.message)>0)); actual: $r.message; expected: "登録番号は T＋13桁の数字で入力してください"})

// normalization: spaces, hyphens, lowercase t, 13 digits without the T
$r:=CheckRegistration($p1; "t 3010-600012345")
$checks.push({name: "input normalized"; pass: ($r.number="T3010600012345"); actual: $r.number; expected: "T3010600012345"})

// ---- 3. missing application ID ---------------------------------------------
$r:=CheckRegistration($p1; "3010600012345")
$checks.push({name: "missing appId reported"; pass: (($r.ok=False) && (Position("アプリケーションID"; $r.message)>0)); actual: $r.message; expected: "API登録情報 でアプリケーションIDを登録してください"})

// ---- 4. online path: must fail cleanly when the API is unreachable ---------
$appInfo:=ds.AppInfo.all().first()
$appInfo.applicationID:="TESTAPPID"
$appInfo.save()

$r:=CheckRegistration($p1; "3010600012345")
$checks.push({name: "offline API fails cleanly"; pass: (($r.ok=False) && (Length($r.message)>0)); actual: $r.message; expected: "a Japanese error message"})

// ---- 5. report ---------------------------------------------------------------
$failures:=0
For each ($check; $checks)
	If ($check.pass)
		LOG EVENT(6; "PASS "+$check.name)
	Else
		$failures:=$failures+1
		LOG EVENT(6; "FAIL "+$check.name+" -- actual: "+$check.actual+" / expected: "+$check.expected)
	End if
End for each

$report:={project: "FMP_InvoiceApp"; checks: $checks; failures: $failures}

If (Get database parameter(User param value; $text)=0)
	If (Length($text)>0)
		var $config : Object
		$config:=JSON Parse($text)
		If ($config.report#Null)
			$reportFile:=File($config.report; fk posix path)
			$reportFile.create()
			$reportFile.setText(JSON Stringify($report; *))
		End if
	End if
End if

LOG EVENT(6; "TestAll done: "+String($checks.length-$failures)+"/"+String($checks.length)+" checks passed")
