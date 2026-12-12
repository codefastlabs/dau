-- Discards the untitled TextEdit document in window id (argument 1): empties it, clicks that
-- window's close button, and answers "Delete" when TextEdit asks whether to keep the document.
-- AppleScript's `close … saving no` and `delete` leave the autosaved copy, which TextEdit opens
-- again, with the text, at its next launch; only "Delete" removes it. Nothing is typed, and no
-- other window is touched. Returns "gone" or "deleted"; errors when the window is still open.
on run argv
	set wid to (item 1 of argv) as integer
	with timeout of 10 seconds
		tell application "TextEdit"
			if not (exists window id wid) then return "gone"
			set n to name of window id wid
			set d to document of window id wid
			set text of d to ""
			if (count characters of (text of d)) is not 0 then error "the document is not empty"
		end tell
		tell application "System Events" to tell process "TextEdit"
			click (first button of window n whose subrole is "AXCloseButton")
		end tell
		repeat 25 times
			tell application "TextEdit"
				if not (exists window id wid) then return "deleted"
			end tell
			tell application "System Events" to tell process "TextEdit"
				if exists sheet 1 of window n then
					set g to UI element 1 of sheet 1 of window n
					if exists button "Delete" of g then click button "Delete" of g
				end if
			end tell
			delay 0.2
		end repeat
	end timeout
	error "the window is still open"
end run
