# FINDINGS — chokepoints, fails and valuable findings (4D 21.2 LTS 100695)

Findings from porting the Claris FileMaker sample 適格請求書発行事業者登録番号確認
(app 0122) to a 4D project, with headless `tool4d` runs, GUI captures and a
whole-project compile. Env: macOS arm64, dark mode, project
`compatibilityVersion 2102`, `tokenizedText: false`.

## ORDA: `.count()`, `.first()`, `.max()` are not dataclass members

`ds.Partners.count()`, `ds.AppInfo.first()` and `ds.Partners.max("code")`
all abort at runtime with `[-10729] Unknown member method`. The dataclass
exposes **`getCount()`**; `.first()` and `.max()` live on **EntitySelection**
(`ds.X.all().first()`, `ds.X.all().max("attr")` — `.max()` returns Null on
an empty selection). `tool4d-lsp-stdio` flagged exactly these three as
`warning 550.2` ("function or property … does not exist on type cs.X")
while reporting 0 errors everywhere else — the warnings were right and
easy to dismiss because the same names exist one class down. Beware:
`EntitySelection.count(path)` *does* exist but means "count non-null
values of an attribute", not "number of entities" (that is `.length`).

## JSON Parse silently converts ISO date strings to dates

`JSON Parse('{"d":"2023-10-01"}')` yields a **C_DATE**, not text (verified:
`Value type` = Is date). A text-only reader built to tolerate missing keys
(`Value type(...) = Is text` → `""`) therefore **silently dropped every
date field** of the Web-API response — dates, 取消日, 失効日 all read as
empty, which also flipped the 有/無 decision derived from them, with no
error anywhere. The same key can arrive as text or date depending on the
value, so date-bearing JSON needs a Variant-typed helper that handles
`Is date` and `Is text` (see `apiDateTo4D.4dm`). Found only because the
mock-server test asserted the converted dates; the offline TestAll passed
either way.

## An empty string seeded from JSON reads back as NULL

Seeding `"applicationID": ""` from JSON and reading the attribute back
gives **Null**, not `""`: `Length($appInfo.applicationID)` raises
`[59] 4D was expecting a text expression` and assigning it to a typed
`Text` variable raises `[-10718] The 'null' value cannot be assigned…`.
Because `ON ERR CALL` swallowed both, execution continued past the guard
and the app queried the API with an empty `id` (HTTP 404). Every nullable
text read goes through an `asText()` guard here, and the missing-ID guard
copies the value into a local before testing it.

## CONFIRM is a procedure, not a function

`$ok:=CONFIRM("…"; "削除")` — the natural FileMaker habit — compiles to
`Cannot make an assignment with those types` in `Compile project`.
CONFIRM sets the `OK` system variable: `CONFIRM(…)` then `$ok:=(OK=1)`.
Notably `tool4d-lsp-stdio validate` reported **0 diagnostics** for that
line; only the whole-project compile caught it — a concrete case for the
4dlsp caveat that the LSP does not run the compiled-mode type checker.

## tool4d `--data` wants the `.4DD`, and wrong paths fall back silently

With `--data …/Data/test.4DB --create-data` tool4d ignored the argument
and failed with `[-10524] current data file not found at last known
location: '…:Data:data.4DD'` — in project mode the data file is a
**`.4DD`**, and an unusable `--data` falls back to the project's default
name instead of erroring on the given path. `--data <abs>/Data/data.4DD
--create-data` works.

## 4D.HTTPRequest `dataType:"text"` rejects non-text Content-Types

With `dataType: "text"`, a response served as `application/octet-stream`
makes `.wait()` return `.errors` = `[{"errCode":9,"componentSignature":
"HTCL","message":"Unsupported type for \"body\" attribute."}]` — which
the app then reports as "could not connect", though the connection was
fine. `text/html` and `application/json` bodies decode fine; the real
NTA endpoint is unaffected, but any mock/quiet server must send a text
Content-Type. (Also: the NTA API host is reachable from 4D's HTTP stack
even where other tooling in the same environment was not.)

## Form JSON details

- The input event is **`onDataChange`** — `"onChange"` does not exist in
  the form schema (boon catches it); a search-as-you-type field wants
  `onDataChange`.
- `dateFormat` accepts only the named enums (`systemShort`,
  `iso8601`, …, optionally ` blankIfNull`) — custom patterns like
  `yyyy/MM/dd` fail schema validation.
- `#FFFFFF` fills render transparent at runtime in dark mode; `#FEFEFE`
  paints. Pin `colorScheme: "light"` per form to keep a light palette
  predictable on dark-mode desktops (21.2 LTS honours it).
- boon CLI is positional: `boon SCHEMA INSTANCE…` (there is no
  `validate` subcommand; the error message points at a bogus relative
  path if you try).

## Test-harness observations

- `dump_on_err` line numbers drift on 21.2 LTS: errors were attributed to
  blank/comment lines up to 2 lines off (matches the 4dlsp note about
  drifting line numbers). Localize with `LOG EVENT` step markers, not by
  trusting the line.
- `rsync --delete` of the repo over a scratch copy silently deletes the
  scratch-only test methods (mock variants, capture chain) — exclude or
  re-create them after every sync; the symptom is `[-10508] Project
  method not found` at startup.
- Compile project (`targets: arm64_macOS_lib; x86_64_generic`) via
  `tool4d --dataless` writes `compile.json` next to the **project folder**
  (`/PACKAGE` resolves there), not into `Project/`.
- The whole-project compile came back clean after the CONFIRM fix; the
  `Form.*`-bound dataSources needed no `Compiler_*` declarations because
  every dynamic value is a `Form` property, not a process variable.
