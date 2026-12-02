// On Startup database method.
//
// Installs the global error handler first: any runtime error is logged to
// stderr instead of raising a modal error alert that would block the
// desktop (the whole point for headless/CI runs and unattended demos).
// Then seeds the sample data once and opens the main window.

#DECLARE()

ON ERR CALL("dump_on_err")

SeedData

Start
