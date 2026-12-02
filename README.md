# FMP_InvoiceApp — 適格請求書発行事業者登録番号確認App (4D port)

A 4D 21.2 LTS port of the Claris FileMaker sample app
**適格請求書発行事業者登録番号確認** (app 0122, by 株式会社イエスウィキャン,
distributed by Claris Japan). The original `.fmp12` is kept out of the
repository (see `.gitignore`); `fmp/dump.json` is its `fmp2json` dump and
`fmp/ss1.png` / `fmp/ss2.png` are screenshots of the original.

The app manages a small 取引先 (business partner) master and checks each
partner's 適格請求書発行事業者登録番号 (`T` + 13 digits) against the
National Tax Agency 適格請求書発行事業者公表システム Web-API
(`https://web-api.invoice-kohyo.nta.go.jp/1/valid`), storing 登録日 /
更新日 / 取消日 / 失効日, a 登録状況 flag (有/無) and a 会社名照合 result
back on the partner record.

## Running

Open `Project/FMP_InvoiceApp.4DProject` with 4D 21.2 LTS (or run
`tool4d`/`4D` with `--project`). On first launch `SeedData` fills the
tables from `Resources/seed.json` (3 sample partners, 1 empty
アプリケーションID row) — idempotent, it only seeds empty tables.

1. **API登録情報** — register your アプリケーションID (issued free of
   charge by the NTA 公表サイト Web-API機能 発行届出).
2. **取引先情報** — pick a partner, type the 13 digits after the fixed
   `T`, press 確認. The result is reported in a status line (never a
   modal dialog) and written to the record.

## Headless test

```sh
tool4d --project "$PWD/Project/FMP_InvoiceApp.4DProject" \
  --data "$PWD/Data/data.4DD" --create-data \
  --skip-onstartup --startup-method TestAll \
  --user-param '{"report":"/tmp/report.json"}'
```

13 checks: seed contents, input normalization/validation, the
missing-アプリケーションID guard, and a clean failure when the Web-API is
unreachable. `PORT_NOTES.md` documents the porting decisions,
`FINDINGS.md` the 4D chokepoints hit on the way.

## Attribution

- Original FileMaker sample: 株式会社イエスウィキャン / Claris (app 0122).
- Registration data comes from 国税庁 適格請求書発行事業者公表システム
  Web-API機能. This service is built on information obtained through that
  API and is not endorsed by the National Tax Agency:
  このサービスは、適格請求書発行事業者公表システムWeb-API機能を利用して取得した情報をもとに作成しているが、サービスの内容は国税庁によって保証されたものではない
