//%attributes = {"invisible":true}
// log_stderr($text) -- write one diagnostic line to stderr.
//
// LOG EVENT channel 6 writes to stderr, the only channel visible in a
// tool4d run (measured on 4D 21.2). The named constant Into system log is
// not known to Check Syntax; always pass the numeric channel.

#DECLARE($text : Text)

LOG EVENT(6; $text)
