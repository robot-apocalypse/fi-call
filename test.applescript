-- Parser tests: osascript test.applescript   (opens nothing, leaves the clipboard alone)
on run
	set here to do shell script "/usr/bin/dirname " & quoted form of POSIX path of (path to me)
	set lib to load script POSIX file (here & "/Fi Call.app/Contents/Resources/Scripts/main.scpt")
	set good to {{"tel:+15555550123", "+15555550123", ""}, {"tel:555-555-0123", "+15555550123", ""}, {"TEL:(555)%20555-0123", "+15555550123", ""}, {"tel:%2B1.555.555.0123", "+15555550123", ""}, {"tel://5555550123", "+15555550123", ""}, {"tel:1-555-555-0123", "+15555550123", ""}, {"tel:+442079460123", "+442079460123", ""}, {"tel:+15555550123;ext=42", "+15555550123", "42"}, {"tel:+15555550123,,987%23", "+15555550123", ",,987#"}, {"tel:5550123;phone-context=+1555", "5550123", ""}}
	set bad to {"tel:", "tel:12", "tel:1234567890123456", "tel:5555550123%0A", "tel:5555550123;rm%20-rf", "tel:$(whoami)", "tel:555`id`", "tel:555'\"&&ls", "tel:hello", "tel:*%2306%23", "tel:55+5550123", "tel:%ZZ", "https://example.com/5555550123", "tel:٥٥٥٥٥٥٠١٢٣"}
	set out to {}
	set fails to 0
	repeat with g in good
		try
			set r to lib's parseTel(item 1 of g)
			set ok to (phoneNumber of r is item 2 of g) and (extraDigits of r is item 3 of g)
		on error e
			set ok to false
			set end of out to e
		end try
		if not ok then set fails to fails + 1
		set end of out to (item ok_index(ok) of {"PASS", "FAIL"}) & " accept " & item 1 of g
	end repeat
	repeat with b in bad
		try
			lib's parseTel(contents of b)
			set ok to false
		on error
			set ok to true
		end try
		if not ok then set fails to fails + 1
		set end of out to (item ok_index(ok) of {"PASS", "FAIL"}) & " reject " & b
	end repeat
	set ok to (lib's fiURL("+15555550123")) is "https://messages.google.com/fiwebcalls/calls#CgwrMTU1NTU1NTAxMjM="
	if not ok then set fails to fails + 1
	set end of out to (item ok_index(ok) of {"PASS", "FAIL"}) & " Fi URL"
	set end of out to (fails as text) & " failures"
	set AppleScript's text item delimiters to linefeed
	return out as text
end run

on ok_index(ok)
	if ok then return 1
	return 2
end ok_index
