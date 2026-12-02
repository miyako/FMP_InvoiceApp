# PORT_NOTES — decisions made while porting app 0122 to 4D

## Data model

| FileMaker | 4D | notes |
|---|---|---|
| 取引先マスタ (20 cols, 3 rows) | `Partners` table | see column map below |
| アプリケーションID情報 (1 row) | `AppInfo` table | アプリケーションID / 法人番号 / 法人名 |
| Util (1 row, Logo container) | `Util` table | logo kept as a picture field; the FM token stored a PUA-private logo reference that cannot be extracted from the dump, so the UI uses an INVOICE text badge instead |
| Global (FM globals, 0 rows) | **no table** | FM globals become `Form.*` state (`Form.search`, `Form.statusText`, `Form.numberInput`, `Form.matchText`, …) |

Dropped columns (documented, not silently lost):

- audit columns 作成情報タイムスタンプ / 作成者 / 修正情報タイムスタンプ /
  修正者 and the FM-internal 主キー / UUID — 4D has an auto-sequence `ID`
  and no per-record audit trail in scope for a sample; `fmUUID` keeps the
  original row identity so a re-dump stays diffable.
- 登録番号桁数_c (calculation) — validation moved into
  `CheckRegistration` (T + 13 digits, digits only).
- TEL / FAX are kept as plain text (the Web-API has no phone/fax fields;
  they stay manual, as in the original).

## UI

- The FileMaker launcher's two cards (取引先情報 / API登録情報) become the
  `Main` hub form; per the 4dstartup "Hub Start Screen" pattern the
  children open as second non-blocking windows in the hub's process, with
  an already-open check on the window title.
- 登録状況 was a radio button (有/無) in FileMaker. Here it is a
  **non-enterable display**: the value is owned by the Web-API result, not
  by the user, so an editable radio would invite state the API did not
  confirm. The 確認 button drives it.
- The 登録番号 entry shows a fixed `T` label and holds the 13 digits;
  `CheckRegistration` still accepts a pasted full number (spaces,
  hyphens, full-width spaces and lowercase input are normalized).
- All feedback goes to a status line (`Form.statusText`) — no modal
  dialogs on any code path, so a failure can never block the desktop.
- Date displays use `dateFormat: "systemShort blankIfNull"`; the schema
  only accepts named formats, not custom patterns.
- Forms pin `colorScheme: "light"` so the fixed light palette renders the
  same on a dark-mode desktop.

## Web-API

- Endpoint `/1/valid` (not `/1/num`): it answers "is this number a
  registered issuer at 判定基準日" and returns the full announcement row,
  which is what the 登録日/更新日/取消日/失効日 columns need. 判定基準日 =
  today.
- 登録状況 semantics: `announcement` non-empty and no 取消日/失効日 → 有;
  a cancelled or expired row, or an empty announcement → 無.
- 会社名照合: trimmed, case-insensitive comparison of the partner name
  with the API `name`, falling back to `kana`; empty never matches.
- Max 10 numbers per request — the app queries one number per 確認 click,
  so the limit never binds; a batch mode would need request splitting.
- Error responses arrive as CSV regardless of the requested type; any
  non-200 is reported generically and the body goes to stderr.

## Testing

- `TestAll` (committed) covers the offline paths; the NTA Web-API needs a
  registered アプリケーションID, so the online path asserts a clean
  failure only.
- The full success path (announcement parsing, field mapping, 有/無
  decision, 会社名照合) was verified against a local canned-response
  server with three scratch-only `CheckRegistrationMock*` variants (not
  committed — the production code has no mock seam): 15/15 checks.
