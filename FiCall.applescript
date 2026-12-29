-- Fi Call: handles tel: links by opening Google Fi web calling with its "Call <number>?" box.
-- It never places a call: Fi dials only after you click Call in that box.
-- The number is also copied, as a backup in case Google changes the undocumented URL format.
use AppleScript version "2.4"
use framework "Foundation"
use scripting additions

on open location theURL
	try
		set parsed to parseTel(theURL)
	on error
		display alert "Fi Call" message "That link doesn't contain a valid phone number, so nothing was copied or opened." giving up after 30
		return
	end try

	set the clipboard to (phoneNumber of parsed)
	if extraDigits of parsed is not "" then
		display alert "Extension or extra digits" message "After the call connects, enter: " & (extraDigits of parsed) giving up after 60
	end if
	-- The URL holds only the validated number, base64-encoded, and is quoted for the shell.
	do shell script "/usr/bin/open -b " & browserID() & " " & quoted form of fiURL(phoneNumber of parsed)
end open location

on run
	display alert "Fi Call" message "This app opens phone number (tel:) links in Google Fi web calling. Click a phone number link to use it." giving up after 30
end run

-- Returns {phoneNumber, extraDigits}, or raises an error if the link isn't a phone number.
on parseTel(theURL)
	set decoded to (current application's NSString's stringWithString:(theURL as text))'s stringByRemovingPercentEncoding()
	if decoded is missing value then error "Bad percent-encoding"
	if (decoded's |length|()) > 200 then error "Too long"

	-- Group 1: number. Group 2: pause digits (",,123#"). Group 3: ";name=value" parameters.
	set thePattern to "\\A(?i:tel):(?://)?([+]?[0-9 ().\\-]+)([,][0-9,*#]*)?((?:;[A-Za-z0-9\\-]+(?:=[A-Za-z0-9+().*#\\-]*)?)*)\\z"
	set re to current application's NSRegularExpression's regularExpressionWithPattern:thePattern options:0 |error|:(missing value)
	set m to re's firstMatchInString:decoded options:0 range:{0, decoded's |length|()}
	if m is missing value then error "Not a phone number"

	set num to keepOnly(groupText(decoded, m, 1), "[^0-9+]")
	set digitCount to length of keepOnly(num, "[^0-9]")
	if digitCount < 3 or digitCount > 15 then error "Wrong number of digits"

	-- Give Fi the full number for US numbers written without +1.
	if num does not start with "+" then
		if digitCount is 10 then
			set num to "+1" & num
		else if digitCount is 11 and num starts with "1" then
			set num to "+" & num
		end if
	end if

	set extra to groupText(decoded, m, 2)
	set params to groupText(decoded, m, 3)
	set extRe to current application's NSRegularExpression's regularExpressionWithPattern:"(?i);ext=([0-9().\\-]+)" options:0 |error|:(missing value)
	set paramsNS to current application's NSString's stringWithString:params
	set em to extRe's firstMatchInString:paramsNS options:0 range:{0, paramsNS's |length|()}
	if em is not missing value then set extra to extra & groupText(paramsNS, em, 1)

	return {phoneNumber:num, extraDigits:extra}
end parseTel

-- build.sh records the browser choice in Info.plist. Only these two fixed values are used.
on browserID()
	set choice to current application's NSBundle's mainBundle()'s objectForInfoDictionaryKey:"FiCallBrowser"
	if choice is not missing value and (choice as text) is "firefox" then return "org.mozilla.firefox"
	return "com.google.Chrome"
end browserID

-- Fi reads the part after # as base64 of a small protobuf message: byte 0x0A, length, number.
on fiURL(num)
	set msg to (character id 10) & (character id (length of num)) & num
	set msgData to (current application's NSString's stringWithString:msg)'s dataUsingEncoding:(current application's NSUTF8StringEncoding)
	return "https://messages.google.com/fiwebcalls/calls#" & ((msgData's base64EncodedStringWithOptions:0) as text)
end fiURL

on groupText(ns, m, i)
	set r to m's rangeAtIndex:i
	if (|length| of r) is 0 then return ""
	return (ns's substringWithRange:r) as text
end groupText

on keepOnly(t, unwantedPattern)
	set s to current application's NSString's stringWithString:t
	return (s's stringByReplacingOccurrencesOfString:unwantedPattern withString:"" options:(current application's NSRegularExpressionSearch) range:{0, s's |length|()}) as text
end keepOnly
