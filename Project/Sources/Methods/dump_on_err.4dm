//%attributes = {"invisible":true}
// Runtime error handler (dump_on_err).
//
// Installed by On Startup for the whole session. A caught error is written
// to stderr with LOG EVENT(6; ...) -- channel 6 is the only channel visible
// in a tool4d run -- so a defect surfaces in the shell instead of blocking
// the desktop with a modal runtime-error alert.
//
// The handler swallows the error and lets execution continue: headless
// acceptance tests assert on data state afterwards, so a swallowed error
// still fails the run through its assertions.

var $msg : Text

$msg:="[FMP_InvoiceApp error "+String(Error)+"] "+Error method+" line "+String(Error line)
LOG EVENT(6; $msg)
