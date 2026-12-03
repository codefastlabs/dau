#!/bin/zsh
# Types a sentence into real apps with the Dấu input method and checks the text.
# Side effects: builds, takes the screen, changes input source, changes user settings, kills processes
# (webstorm, webstormterm: WebStorm adds the run's temporary project to its trusted-paths.xml and
# recentProjects.xml; the script puts both files back only when it launched WebStorm itself and
# quit it normally, and says what else changed. A WebStorm it launched is quit at the end.)
# Needs the Accessibility permission for the process running the script
# (CGEvents, or System Events keystrokes, see --sender); the input method must be installed
# (Debug for the per-key timings: a Release build types the same but logs nothing per key, D8), the Dấu input
# source enabled (scripts/dev/install-app.sh, with --debug for a Debug build; the first
# time, "Bật Dấu" in Dấu.app), and the apps installed. Terminal and Ghostty are driven
# through AppleScript too, and Notes for deleting its test note: the Automation
# permission for each, asked by macOS once.
#
# Usage:
#   scripts/selftest/typing/run.sh [options] <app>...
#     app:  safari | chrome | vscode | terminal | edge | firefox | notes | mail | cursor
#           | cursoragents (the prompt box of Cursor's agents window) | cursorchat (the agent
#           prompt box inside an IDE window of Cursor, opened with ⌘L; same app, other kind
#           of window) | vscodefile (VS Code
#           opened on a file, as cursor is) | sublime (Sublime Text) | zed (Zed) | xcode (the
#           Xcode source editor, on a file opened with xed) | antigravity (the message box
#           of Antigravity 2.x; nothing is sent) | obsidian (a note in a temporary vault of
#           this run; the vault list is put back after) | notion (a new private page of
#           this run, moved to Trash after) | ghostty (Ghostty)
#           | ghosttyvim (vim in insert mode in a Ghostty window) | xterm (xterm.js in a
#           Chrome page: the terminal of Electron apps such as the Claude desktop app)
#           | tiptap (a TipTap/ProseMirror editor in a Chrome page: the message box of the
#           Claude desktop app and of claude.ai)
#           | vscodeterm (the integrated terminal of VS Code: xterm.js in Electron, a cell
#           of the same kind as ghostty's runs in it) | vscodeswitch (vscodeterm, then the
#           focus moves to an empty editor of the same VS Code window and --keys2 is typed there)
#           | webstorm (the editor of WebStorm, on an empty file of this run) | webstormterm (the
#           integrated terminal of WebStorm: a cell of the same kind as vscodeterm's runs in it)
#           | telegram (the message box of the "Saved Messages" chat in the native Telegram app;
#           nothing is sent, the box is emptied at the end)
#           | gdocs, gdocssafari, wordweb (a new Google Docs document in Chrome or in Safari, or
#           a new Word for the web document in Chrome, created by the run in the account signed
#           in in that browser; one of them per run, see below)
#           | all (= the first four)
#     Safari's test page is the AppKit/WebKit reference.
#   --delay MS        pause between keys in ms (default 30). Through System Events (the
#                     --sender default for 0), 0 sends the whole string in one keystroke
#                     (about 1 ms per key): a stress test, results in
#                     docs/internal/Compatibility.md 5.1. Only when --keys holds none of
#                     ⌫ ← ⇱ ↩ ⇄ and there is no --jitter; otherwise 0 sends the keys one by
#                     one with no pause, as fast as System Events sends them (number in
#                     docs/internal/Compatibility.md 5.1). 120 is close to normal typing.
#   --keys "…"        keys to type (default: the sample sentence below). Five marks are
#                     not typed as characters: ⌫ sends the Delete key; ← the left arrow
#                     key; ⇱ ⇧⌥←, which selects the word before the caret (a key typed next
#                     overtypes it, N3 "Ngoại lệ gõ đè vùng chọn"); ↩ the Return key (ghostty, the xterm page, vscodeterm,
#                     vscodeswitch and webstormterm only: nothing runs. In ghostty Return ends the line; in
#                     the xterm page, the VS Code cells and webstormterm it is recorded as ↩ in the line
#                     and typing goes on; any other app is an error); ⇄ switches the
#                     input source to U.S. (com.apple.keylayout.US, must be enabled) and
#                     back to Dấu with TISSelectInputSource from this script's process.
#                     The field keeps its input method (TIS reports the change, the field
#                     does not), so this checks only that the input method's observer
#                     reacts to the notification, not a real switch
#                     (docs/internal/Architecture.md, "Đổi nguồn đầu vào không qua
#                     `activateServer`"). Example (D20): --keys "hoc ⌫j " --expect "học "
#                     Five more marks, terminal only and sent as CGEvents only: ⇥ Tab, ↑
#                     the up arrow, → the right arrow, ␗ ⌃W, ␕ ⌃U (keys a shell's line
#                     editor acts on; docs/internal/research/UnseenEdits.md).
#   --terminal-command CMD
#                     terminal only: the window runs CMD (Terminal's `do script`) instead of
#                     just showing the default shell's prompt, so a run can use a shell set
#                     up for it (scripts/research/terminal-unseen-keys/run.sh). CMD should
#                     `exec` that shell, so closing the window asks nothing.
#   --expect "…"      expected text (default: what the sample sentence must give). With --keys
#                     and no --expect there is no answer: the text read back is printed, with no
#                     verdict (neither ✓ nor ✗), and the exit status is 0 unless the run stopped.
#   --keys2 "…"       vscodeswitch only (required there): keys typed in the editor after
#                     the focus moved from the terminal; same marks as --keys except ↩.
#   --expect2 "…"     expected text of the editor for --keys2 (U+007F shown as ␡ in the
#                     report). Without it the editor's text is printed with no verdict.
#                     --expect is then the terminal's line, as for vscodeterm.
#   --source ID       type with this input source instead of Dấu (an enabled one, such as
#                     com.apple.inputmethod.VietnameseIM.VietnameseTelex); used by
#                     scripts/research/compare-ims/run.sh. Dấu must still be installed;
#                     the verdict still compares with --expect. Text that comes back as the
#                     keys typed means the source did not take: an invalid cell (status 4).
#                     The source wanted (this one, or Dấu) is switched to only when it is
#                     not the current one, with macOS's own "Select next source in Input
#                     menu" shortcut, and switched back the same way at the end.
#   --keep-source     leave the input source as it is at the end instead of switching
#                     back: for a caller that runs several calls in a row with the same
#                     source and puts the first one back itself (load/heavy.sh), so the
#                     source is switched once per source, not twice per call.
#   --word-pause MS   an extra pause of MS ms after each space, on top of --delay and
#                     --jitter: people type a word in one burst and stop between words.
#                     Example close to everyday typing: --delay 80 --jitter 30 --word-pause 250
#   --settle MS       wait MS ms after the last key before reading the text back (default
#                     800): apps that apply text asynchronously may still be catching up.
#   --jitter MS       each pause is --delay plus a random whole number of ms between -MS
#                     and +MS (never below 0), drawn per key: closer to a human than an
#                     even pace. With --delay 0 the keys still go one by one.
#   --sender S        how the test keys of --keys and --keys2 are sent (other keys, such as
#                     the shortcuts that open or empty a field, always go through System Events):
#                     auto (default) is cgevent, except system-events when the keys hold ⇄ or
#                     --delay is 0, so those cells keep the stimulus of the numbers already in
#                     docs/internal/Compatibility.md.
#                     cgevent: CGEvents with a timed pause (KeySender.swift), so the gap between
#                     two sent keys is --delay; ⇄ and --delay 0 are errors (keys posted with no
#                     pause are lost before the app: docs/internal/Compatibility.md 4.2). With --save, <app>.sent
#                     holds the measured gap between two sent keys.
#                     system-events: one System Events command per key, which adds its own time
#                     to every pause, so keys arrive at least about 10 ms apart whatever --delay
#                     (docs/internal/Compatibility.md 4.2).
#                     The app may still hand the keys to the input method in bunches: the perf
#                     log gives how they arrived.
#   --cgevent         same as --sender cgevent.
#   --busy MS:PERIOD  browsers only (safari chrome edge firefox; any other app is an
#                     error): the local test page runs a JavaScript loop that blocks the
#                     page's main thread for MS ms every PERIOD ms (MS < PERIOD), from when
#                     the page loads until its tab closes. The app stays responsive to the
#                     window server; only the page (the renderer, which applies the text) is
#                     late. The clean "busy app" condition.
#   --doc-file FILE   gdocs, gdocssafari, wordweb: FILE holds the link of a document an earlier
#                     run created, typed into again (several runs, one document). Missing or
#                     empty: the run creates a new document and writes its link there. Without
#                     this option every run creates a new document. The link is private: FILE
#                     belongs under build/ (git-ignored).
#   --save DIR        also write, per app, to DIR: <app>.txt (the text read back);
#                     <app>.perf.log (the input method's perf and diag log, ReplaceDiag:
#                     positions of each replacement, from the start of that app's run;
#                     `log show --style compact`, numbers and bundle IDs only, D8; lines
#                     of other apps too, if any typed meanwhile), for
#                     `scripts/perf/perf-report.sh --input`. Also: ghostty and ghosttyvim:
#                     <app>.raw (the raw bytes Ghostty sent to the terminal); xterm:
#                     xterm.data (the onData chunks); tiptap: tiptap.events (the
#                     beforeinput events); vscodeterm, vscodeswitch, webstormterm: <app>.raw (the raw
#                     bytes the terminal sent to the cell), <app>.phases (the time of each
#                     phase, to read next to the perf log's activations) and, for
#                     vscodeswitch, <app>.editor.txt (the editor's text); with CGEvents:
#                     <app>.sent (the measured gap between two sent keys, in ms, one per line;
#                     <app>.sent2 for --keys2); with --shot:
#                     <app>.png. In a Debug build, <app>.perf.log also holds the
#                     input method's `name=activate`, `name=deactivate` and
#                     `name=commit-composition` lines (perf category).
#   --underline       force underline mode (D13: marked text, committed at the word end)
#                     for each app tested, without touching the user's Dấu settings.
#                     Debug input method only: the script writes the bundle ID into the
#                     global defaults key DauDebugForceUnderline (`defaults write -g`,
#                     the only domain both a shell can write and the sandboxed input
#                     method can read) before the app runs, and deletes the key at exit.
#                     The input method reads it at activation; the report shows
#                     `underline-on` when it took effect. By hand:
#                       defaults write -g DauDebugForceUnderline -array com.google.Chrome
#                       defaults delete -g DauDebugForceUnderline
#   --shot            with --save: a picture of the app's window right after the keys, before
#                     the last word is committed (ghostty, ghosttyvim, xterm, safari, chrome, gdocs,
#                     gdocssafari, wordweb), to DIR/<app>.png.
#
# For each app: opens a new, empty window, selects the Dấu input source (which must be
# enabled already; nothing is enabled or disabled, N4), types, reads the text back,
# closes the window without saving, prints the text, a ✓/✗ verdict and the input method's
# counts and timings for that app (scripts/perf/perf-report.sh; the script sets the global
# defaults key DauPerfLog for the run and at exit puts back what was there: the same value
# and type, or deletes the key if it was absent, D8). The input source selected
# before and the clipboard (read through ⌘C in browsers, editors, Notes, Mail) are
# restored; the clipboard is emptied before each ⌘C so a failed copy cannot pass. A new
# document whose first letter the app capitalized by itself counts as a pass (noted).
#
# Edge, Firefox: the same local test page as Safari/Chrome, closed with ⌘W.
# gdocs, gdocssafari, wordweb: the run types only into a document it created itself, in the
# account signed in in that browser (Chrome; Safari for gdocssafari): a link of someone else's
# document would ask that account for edit access. A new document is https://docs.new or
# https://word.new opened in a new tab; it stays in that account's Drive or OneDrive, and its
# link is printed so the user can delete it. With --doc-file the front tab is used when it
# shows that link already, otherwise the link opens in a new tab. One click into the page (the
# middle of the window), the input source selected, and the keys typed; nothing is selected
# before them (⌘A right before typing makes Word for the web drop the first marked-text
# composition of an empty document). They are read back with ⌘A ⌘C, the whole text being the
# result (empty: the keys did not reach the document, no result). The document is then emptied
# (⌘A, Delete), so the next run starts empty. A read-back longer than the keys, or not starting
# with their first letter, means the document held other text: the run stops and deletes
# nothing. The tab stays open (closing it right after an edit makes the page ask "Leave site?"
# while it saves).
# Notes: a new note (⌘N) in the folder shown; it syncs while it exists. The script
# empties it and deletes it through Notes' AppleScript (to Recently Deleted).
# Mail: a new message (⌘N), keys go to the body focused through Accessibility, the To
# field stays empty, Send is never pressed; the body is emptied and the window closed
# with "Don't Save". Apps launched by the script stay running.
#
# Terminal: the keys go to the shell prompt of a new window. The script never presses
# Return; it clears the line with ⌃U before closing the window. Keys must not contain
# a newline.
#
# Sublime Text: `subl -n` opens an empty file of this run in a new window; read with ⌘A ⌘C
# (nothing is saved: an unregistered copy may ask to buy a license on save); before the
# close the buffer is reverted to the empty file on disk (`subl --command revert`), so it is
# clean and ⌘W closes the tab without any save prompt (no dialog, no button label to match);
# Sublime closes the window once its last tab is closed (close_windows_when_empty, on by
# default on macOS). Other windows are not touched.
#
# Ghostty: a new window (Ghostty's AppleScript `new window`, which needs the Automation
# permission for Ghostty once) runs a line editor of its own instead of a shell; the keys
# go there, ⌃D ends the line and the window closes by itself. Two results: the line as
# zsh's line editor ends up with it (the verdict, what a zsh prompt shows), and the raw
# bytes Ghostty wrote to the terminal (printed with ⌫ for DEL, also in DIR/ghostty.raw
# with --save). Details at run_ghostty. A Ghostty launched by the script opens no window
# of its own (--initial-window=false).
#
# VS Code terminal (vscodeterm, vscodeswitch): a new, empty VS Code window (`code --new-window`
# with no file: empty windows are trusted by default), found as the one window whose frame
# was not there before: no key is sent unless the focused window of VS Code has exactly that
# frame, no sheet and no "Restricted" in its title (not found or not unique: the run stops, exit
# 3). Then ⌘N for an empty Untitled editor (the guard title is "Untitled"),
# a new integrated terminal (⌃⇧`). The command that starts the cell is put on the clipboard
# and pasted with ⌘V, then Return, so it never goes through the input method, whatever the
# current source is (the clipboard is put back at the end); it lands in the user's zsh
# history. The cell takes the terminal like Ghostty's does (raw bytes teed to a file, a zsh
# line editor, ⌃D ends the line). The cell writes a file when it runs and another when its line
# editor is about to read: both must be there, within a bounded wait, before any test key (the
# terminal had the keyboard focus, the paste ran), or the run stops (exit 3) with nothing
# typed. Nothing is saved: a window with text in the editor is closed with
# "Don't Save", and only this run's window is closed, by its frame, also at exit after Ctrl-C or a
# stop (the cell still running in the terminal is killed first). vscodeswitch then clicks in the editor area of the window (a real mouse
# click, as the user does, so the input method gets no deactivation from this script), then
# ⌘1 (focus first editor group) for a click that landed elsewhere; nothing is typed or selected
# to check the focus: the editor's read-back after the keys shows where they went.
#
# WebStorm (webstorm, webstormterm; process "webstorm", bundle com.jetbrains.WebStorm, found in
# ~/Applications or /Applications): `webstorm --temp-project <file>` (the command-line option
# of the IDE, always a new window) opens an empty file of this run in a temporary project of
# its own: a window titled with the file's name (dau-selftest-webstorm.txt, or
# dau-selftest-webstormterm.txt), found by that title only; no other window is touched. The
# IDE marks that project's folder trusted itself, so no trust dialog is expected; any other
# window that takes the focus (a dialog) fails the title check and the run stops (exit 3) with
# the title of the window that has the keys. Nothing is typed or selected to probe the window:
# webstorm types the keys into the new empty file once its window has the keys (a fixed wait for
# the editor to take the focus), its read-back showing where they went; webstormterm starts the
# cell as vscodeterm does and waits for its two files.
#   webstorm: ⌘A ⌘C read-back; the text is emptied (⌘A, Delete) before the window is closed.
#   webstormterm: ⌥F12 (Terminal tool window, the macOS keymap's own shortcut) opens the terminal
#     and gives it the focus; the cell of vscodeterm (same file, raw bytes, line, ⌃D) is pasted
#     with ⌘V and Return (the input method is not in that path); the line, the raw bytes
#     (<app>.raw), the phases and, with --shot, the pictures (webstormterm-1-before-paste,
#     webstormterm-2-after-paste, webstormterm right after the keys) are recorded as for
#     vscodeterm. The terminal engine in use (reworked or classic) is read, read only, from
#     the IDE's terminal.xml and printed with the IDE's version; with --save also in
#     DIR/webstormterm.engine. Nothing there means the IDE's default, which the source of
#     the IDE (branch 263) says is the reworked one.
# Both close this run's window by its close button (the cell is stopped first), also at exit
# after Ctrl-C or a stop. A WebStorm that was not running is launched by the script and quit at the
# end with a normal quit (never Force Quit); one that was running is left running. Settings:
# the IDE writes the temporary project into options/trusted-paths.xml and options/recentProjects.xml
# of its settings folder (~/Library/Application Support/JetBrains/<dataDirectoryName>, read from
# product-info.json); the script copies both before opening anything, and, only when it launched
# WebStorm and the IDE is gone after the quit, puts them back, deletes the temporary folders of
# this run and lists any other file of options/ that changed. Left as it was (and said
# in the output) when WebStorm was already running: its files are not rewritten under it.
#
# Safety: keys and shortcuts (⌘A ⌘C ⌘W ⌃U ⌃D) are only sent while the app under test is
# frontmost (browsers: with the test page in front and the keyboard focus in its text
# field; VS Code: an Untitled editor; Mail: the New Message window; Sublime Text, Ghostty:
# the window titled dau-selftest; WebStorm: the window titled with this run's file). If a check fails (another app in front, the focus
# outside the test field, another window, a Cursor Agents box that is not empty, the
# typing command failing), the script stops sending keys and exits with status 3, also
# when that happens during the last app. The last message names the check that failed.
#
# After selecting the Dấu input source the script checks that Dấu is the current source
# (TIS is trusted for the current source only); if not, it stops and exits with status 4.
# The "Dấu is enabled" check is cross-checked against com.apple.inputsources ›
# AppleEnabledThirdPartyInputSources (InputSource.swift).
#
# Exit status, one meaning each:
#   0  every app gave the expected text (or, with --keys and no --expect, the run finished: no verdict);
#   1  the text was read back and an app gave other text (and no app is a 3, 4 or 5);
#   2  not run: a bad call, or a failed preparation (input method not installed, screen locked,
#      --source not enabled, a Swift tool that did not build, DauPerfLog of an unsupported type);
#   3  the run stopped on a failed front/focus/window check, or before the first app without the
#      Accessibility permission;
#   4  it stopped on the input source (not selected, not the current one right after the keys, or
#      without effect in the field);
#   5  no result: the text could not be read back (empty read-back, no window, a missing line
#      file). Not a wrong text. When a run has apps of several kinds the order is 3 or 4, then 5,
#      then 1.
# Per app, <app>.status in the evidence folder holds ok, wrong, none (no result), stopped or
# read (no answer given), a line "timing: ok" or the reason the per-key timings are missing (Release
# build, log show failed, empty log, no line of the app, no t_ns), and a line "underline: missing" when --underline was asked and the
# input method did not report underline-on: the text of that cell was typed in place, not in
# underline mode, so the cell is invalid for the mode (a warning says so; the exit status is
# the text's). The summary block (--- tóm tắt) has the three counts apart: pass, wrong,
# no_result; and evidence: the folder with the text read back, the perf log and the full
# perf-report output of every app. It is DIR with --save; without --save a run that did not pass
# every cell copies it to build/typing/<time>-<reason>/ (a run that passed everything keeps
# nothing). Per-key timings are reported only for Dấu, and only when the installed input method
# is a Debug build (a Release one prints a line saying so).
# Messages: Vietnamese, through
# scripts/lib/log.sh (the per-app text and verdict go to stdout, stops and warnings to stderr).
set -uo pipefail

SELF="${0:A}"   # $0 inside a function is the function name in zsh
ROOT="${SELF:h:h:h:h}"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/wait.sh"
source "$ROOT/scripts/lib/bundle-config.sh"
HERE="$ROOT/scripts/selftest/typing"
source "$ROOT/scripts/lib/swift-tool.sh"
LOG=/usr/bin/log

# "carr" comes first: after Vietnamese text, macOS 27.2 autocorrect turns a typed "car"
# into "cả" (D4, known limit), which would hide what Dấu did.
KEYS='windows carr tooi yeeu tieengs Vieetj, Sunrise '
EXPECT='windows car tôi yêu tiếng Việt, Sunrise '
KEYS_GIVEN=0
EXPECT_GIVEN=0
KEYS2=""
KEYS2_GIVEN=0
EXPECT2=""
EXPECT2_GIVEN=0
DELAY_MS=30
UNDERLINE=0
SHOT=0
SOURCE_ID=""
SAVE_DIR=""
KEEP_SOURCE=0
JITTER_MS=0
WORD_PAUSE_MS=0
SETTLE_MS=800
SENDER=auto
BUSY=""
DOC_FILE=""
TERMINAL_COMMAND=""
FORCE_KEY=DauDebugForceUnderline
APPS=()
# Prints the whole leading comment block.
usage() { log_usage "$SELF"; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --delay) DELAY_MS="${2:?--delay cần số ms}"; shift 2 ;;
    --keys) KEYS="${2?}"; KEYS_GIVEN=1; shift 2 ;;
    --expect) EXPECT="${2?}"; EXPECT_GIVEN=1; shift 2 ;;
    --keys2) KEYS2="${2?}"; KEYS2_GIVEN=1; shift 2 ;;
    --expect2) EXPECT2="${2?}"; EXPECT2_GIVEN=1; shift 2 ;;
    --underline) UNDERLINE=1; shift ;;
    --shot) SHOT=1; shift ;;
    --source) SOURCE_ID="${2:?--source cần ID nguồn}"; shift 2 ;;
    --save) SAVE_DIR="${2:?--save cần thư mục}"; shift 2 ;;
    --keep-source) KEEP_SOURCE=1; shift ;;
    --jitter) JITTER_MS="${2:?--jitter cần số ms}"; shift 2 ;;
    --word-pause) WORD_PAUSE_MS="${2:?--word-pause cần số ms}"; shift 2 ;;
    --settle) SETTLE_MS="${2:?--settle cần số ms}"; shift 2 ;;
    --sender) SENDER="${2:?--sender cần auto, cgevent hoặc system-events}"; shift 2 ;;
    --cgevent) SENDER=cgevent; shift ;;
    --busy) BUSY="${2:?--busy cần MS:PERIOD, ví dụ 300:1000}"; shift 2 ;;
    --doc-file) DOC_FILE="${2:?--doc-file cần đường dẫn file}"; shift 2 ;;
    --terminal-command) TERMINAL_COMMAND="${2:?--terminal-command cần một lệnh}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    all) APPS+=(safari chrome vscode terminal); shift ;;
    safari|chrome|vscode|terminal|edge|firefox|notes|mail|cursor|cursoragents|cursorchat|vscodefile|sublime|zed|xcode|antigravity|obsidian|notion|ghostty|ghosttyvim|xterm|tiptap|vscodeterm|vscodeswitch|webstorm|webstormterm|telegram|gdocs|gdocssafari|wordweb) APPS+=("$1"); shift ;;
    *) log_die 2 "Tham số không hợp lệ: $1" ;;
  esac
done
[[ ${#APPS[@]} -gt 0 ]] || { usage; exit 2; }
(( SHOT == 0 )) || [[ -n "$SAVE_DIR" ]] || log_die 2 "--shot cần --save DIR"
# Custom keys without --expect: the default sample's answer says nothing about them, so
# there is no answer to compare with (the text read back is printed, no verdict).
NO_ANSWER=0
(( KEYS_GIVEN && ! EXPECT_GIVEN )) && NO_ANSWER=1
[[ "$JITTER_MS" =~ ^[0-9]+$ ]] || log_die 2 "--jitter phải là số nguyên ms"
[[ "$WORD_PAUSE_MS" =~ ^[0-9]+$ ]] || log_die 2 "--word-pause phải là số nguyên ms"
[[ "$SETTLE_MS" =~ ^[0-9]+$ ]] || log_die 2 "--settle phải là số nguyên ms"
case "$SENDER" in
  auto) if [[ "$KEYS$KEYS2" == *"⇄"* ]] || [[ "$DELAY_MS" == 0 ]]; then SENDER=system-events; else SENDER=cgevent; fi ;;
  cgevent) [[ "$KEYS$KEYS2" != *"⇄"* ]] || log_die 2 "CGEvent không gửi được ⇄ (dùng --sender system-events)"
    [[ "$DELAY_MS" != 0 ]] || log_die 2 "CGEvent ở --delay 0 làm mất phím trước khi tới app (dùng --delay 1 trở lên)" ;;
  system-events) ;;
  *) log_die 2 "--sender cần auto, cgevent hoặc system-events (nhận: $SENDER)" ;;
esac
# --save DIR need not exist yet (compare-ims and load/run.sh create theirs; a call by hand may not).
[[ -z "$SAVE_DIR" ]] || mkdir -p "$SAVE_DIR" || log_die 2 "Không tạo được thư mục $SAVE_DIR"
BUSY_MS=0; BUSY_PERIOD=0
if [[ -n "$BUSY" ]]; then
  [[ "$BUSY" =~ ^[0-9]+:[0-9]+$ ]] || log_die 2 "--busy phải có dạng MS:PERIOD (số nguyên ms), ví dụ 300:1000"
  BUSY_MS=${BUSY%%:*}; BUSY_PERIOD=${BUSY##*:}
  (( BUSY_MS > 0 && BUSY_MS < BUSY_PERIOD )) || log_die 2 "--busy cần 0 < MS < PERIOD"
  for app in "${APPS[@]}"; do
    [[ $app == (safari|chrome|edge|firefox) ]] \
      || log_die 2 "--busy chỉ dùng với trình duyệt (safari chrome edge firefox), không với $app"
  done
fi
# A locked screen (or one asleep behind the lock, e.g. a run started from another device)
# keeps every app from coming to the front: nothing would be typed, and the test pages
# opened would be left behind. Refuse before opening anything.
if ioreg -n Root -d1 -a | grep -A1 CGSSessionScreenIsLocked | grep -q '<true/>'; then
  log_die 2 "Màn hình Mac đang khoá: không mở app, không gõ. Mở khoá rồi chạy lại."
fi
US_SOURCE=com.apple.keylayout.US
if [[ "$KEYS" == *$'\n'*|| "$KEYS" == *$'\r'* ]]; then
  log_die 2 "Phím gõ không được có xuống dòng (không bao giờ nhấn Return trong Terminal)."
fi
if [[ "$KEYS" == *↩* ]]; then
  for app in "${APPS[@]}"; do
    [[ $app == (ghostty|xterm|vscodeterm|vscodeswitch|webstormterm) ]] || log_die 2 "↩ (Return) chỉ dùng với ghostty, xterm, vscodeterm, vscodeswitch và webstormterm, không với $app"
  done
fi
if [[ "$KEYS" == *[⇥↑→␗␕]* || -n "$TERMINAL_COMMAND" ]]; then
  [[ "${APPS[*]}" == terminal ]] || log_die 2 "⇥ ↑ → ␗ ␕ và --terminal-command chỉ dùng với terminal (một mình), không với ${APPS[*]}"
  [[ "$SENDER" == cgevent || "$KEYS" != *[⇥↑→␗␕]* ]] || log_die 2 "⇥ ↑ → ␗ ␕ chỉ gửi được bằng CGEvent (--delay 1 trở lên, không ⇄)"
fi
WEBDOC_APPS=(${(M)APPS:#(gdocs|gdocssafari|wordweb)})
if (( ${#WEBDOC_APPS} )); then
  (( ${#WEBDOC_APPS} == 1 )) || log_die 2 "Mỗi lần chạy chỉ một ô gdocs, gdocssafari hoặc wordweb (mỗi ô một tài liệu)."
elif [[ -n "$DOC_FILE" ]]; then
  log_die 2 "--doc-file chỉ dùng với gdocs, gdocssafari hoặc wordweb"
fi
if [[ "$KEYS2" == *$'\n'*|| "$KEYS2" == *$'\r'* || "$KEYS2" == *↩* ]]; then
  log_die 2 "--keys2 không được có xuống dòng hay ↩ (không nhấn Return trong trình soạn thảo)."
fi
if (( ${APPS[(Ie)vscodeswitch]} )); then
  (( KEYS2_GIVEN )) || log_die 2 "vscodeswitch cần --keys2 (phím gõ trong trình soạn thảo)"
elif (( KEYS2_GIVEN || EXPECT2_GIVEN )); then
  log_die 2 "--keys2 và --expect2 chỉ dùng với vscodeswitch"
fi

# --- helpers -------------------------------------------------------------------------
INPUT_SOURCE="$(dau_swift_tool input-source "$ROOT/scripts/lib/InputSource.swift")" || exit 2
CLIPBOARD="$(dau_swift_tool clipboard "$HERE/Clipboard.swift")" || exit 2
POINTER="$(dau_swift_tool pointer "$HERE/Pointer.swift")" || exit 2
[[ "$SENDER" != cgevent ]] || KEY_SENDER="$(dau_swift_tool key-sender "$HERE/KeySender.swift")" || exit 2

IM_PLIST="$HOME/Library/Input Methods/DauInputMethod.app/Contents/Info.plist"
[[ -f "$IM_PLIST" ]] || log_die 2 "Chưa cài bộ gõ: chạy scripts/dev/install-app.sh, rồi mở Dấu trong /Applications và bấm \"Bật Dấu\"."
IM_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$IM_PLIST")"
# Debug or Release (scripts/lib/bundle-config.sh): only Debug logs per key (D8).
IM_CONFIG="$(bundle_config "${IM_PLIST:h:h}")"
DAU_SOURCE="$("$INPUT_SOURCE" enabled "$IM_ID" | grep '\.vi$' | head -1)"
# The helper cross-checks TIS with com.apple.inputsources and says on stderr when they
# disagree (TIS alone has been wrong on macOS 27.2).
[[ -n "$DAU_SOURCE" ]] || {
  log_error "Nguồn đầu vào Dấu – Tiếng Việt chưa được bật (hoặc TIS và com.apple.inputsources không khớp, xem dòng trên)."
  log_hint "Mở Dấu trong /Applications rồi bấm \"Bật Dấu\" (không bật được: docs/internal/Compatibility.md mục 4.1)."
  exit 2
}
if [[ -n "$SOURCE_ID" ]]; then
  # Another source in place of Dấu: it must be enabled already (nothing is enabled, N4).
  (( ${${(f)"$("$INPUT_SOURCE" enabled "$SOURCE_ID")"}[(Ie)$SOURCE_ID]} )) \
    || log_die 2 "Nguồn $SOURCE_ID chưa được bật (script không tự bật, N4)."
  DAU_SOURCE="$SOURCE_ID"
fi
if [[ "$KEYS" == *"⇄"* ]] && (( ! ${${(f)"$("$INPUT_SOURCE" enabled "$US_SOURCE")"}[(Ie)$US_SOURCE]} )); then
  log_die 2 "⇄ cần nguồn $US_SOURCE đã bật (script không tự bật, N4)."
fi

WORK="$(mktemp -d)"
# Written when the run must stop: "front" (another app came to the front) or "source"
# (the input source did not become the one selected).
STOP_FILE="$WORK/stop"
# This run's VS Code window (its frame), for cleanup to close it after a stop or Ctrl-C: the
# cells run in a subshell, so the shell that cleans up reads it from here.
VSCODE_WINID_FILE="$WORK/vscode.winid"
# The reason of the stop, in words, for the last message of the run: the check that failed.
STOP_REASON_FILE="$WORK/stop-reason"
stop_run() { # kind (front|source) reason
  echo "$1" > "$STOP_FILE"
  [[ -e "$STOP_REASON_FILE" ]] || print -r -- "$2" > "$STOP_REASON_FILE"
}
# The text of the cell could not be read back: not a wrong text, no result (exit 5). Unlike
# stop_run the run goes on to the next app. A file, because the cell runs in a subshell.
NO_RESULT_FILE="$WORK/no-result"
no_result() { # reason
  [[ -e "$NO_RESULT_FILE" ]] || print -r -- "$1" > "$NO_RESULT_FILE"
  log_error "Không đọc được chữ: $1"
}
# What every cell leaves behind: the text read back, the perf log, the perf-report output. With
# --save it is that folder; otherwise a folder of the work directory that the end of the run
# copies to build/typing/ unless every cell passed.
EVID="${SAVE_DIR:-$WORK/evidence}"
mkdir -p "$EVID" || log_die 2 "Không tạo được thư mục $EVID"
# ⇄: U.S., then back to Dấu, from this (unsandboxed) process. AppleScript's `do shell
# script` runs it with /bin/sh. Each select waits (3 s at most) until TIS reports the new
# source as current; if it never does, "source" goes into the stop file and the keys stop.
# The 0.3 s after that stays fixed: the input method learns of the switch through a
# notification this script cannot observe.
SWITCH_CMD="$(printf 'sw() { %q select "$1" >/dev/null || exit 1; i=0; while [ "$(%q current)" != "$1" ]; do i=$((i+1)); if [ $i -ge 30 ]; then echo source > %q; exit 1; fi; sleep 0.1; done; sleep 0.3; }; sw %q; sw %q' \
  "$INPUT_SOURCE" "$INPUT_SOURCE" "$STOP_FILE" "$US_SOURCE" "$DAU_SOURCE")"
ORIGINAL_SOURCE="$("$INPUT_SOURCE" current)"
"$CLIPBOARD" save "$WORK/clipboard.plist" || exit 2
# The per-key log is off unless DauPerfLog is set (D8); turn it on for this run only.
PERF_KEY=DauPerfLog
# Remember the key exactly: absent, or its type and value, so cleanup can put it back.
PERF_TYPE=""; PERF_VALUE=""
if PERF_TYPE="$(defaults read-type -g "$PERF_KEY" 2>/dev/null)"; then
  PERF_TYPE="${PERF_TYPE#Type is }"
  PERF_VALUE="$(defaults read -g "$PERF_KEY")"
  case "$PERF_TYPE" in
    boolean|integer|float|string) ;;
    *) log_error "$PERF_KEY có kiểu $PERF_TYPE: script không khôi phục được kiểu này."
       log_hint "Xoá hoặc đổi tay (defaults delete -g $PERF_KEY) rồi chạy lại."
       exit 2 ;;
  esac
else
  PERF_TYPE=""
fi
restore_perf_key() {
  case "$PERF_TYPE" in
    "") defaults delete -g "$PERF_KEY" >/dev/null 2>&1 ;;
    boolean) defaults write -g "$PERF_KEY" -bool "$([[ "$PERF_VALUE" == 1 ]] && echo true || echo false)" ;;
    integer) defaults write -g "$PERF_KEY" -int "$PERF_VALUE" ;;
    float) defaults write -g "$PERF_KEY" -float "$PERF_VALUE" ;;
    string) defaults write -g "$PERF_KEY" -string "$PERF_VALUE" ;;
  esac
}
defaults write -g "$PERF_KEY" -bool true
cleanup() {
  # VS Code's terminal cell and window of this run, if any (functions defined further down).
  (( $+functions[vscode_cleanup] )) && vscode_cleanup
  # WebStorm's window of this run, the IDE if the script launched it, its settings files.
  (( $+functions[ws_cleanup] )) && ws_cleanup
  # Obsidian's vault list as it was, and what the temporary vault left in its settings.
  (( $+functions[obs_cleanup] )) && obs_cleanup
  [[ $UNDERLINE == 1 ]] && defaults delete -g "$FORCE_KEY" >/dev/null 2>&1
  restore_perf_key
  "$CLIPBOARD" restore "$WORK/clipboard.plist" 2>/dev/null || log_warn "Không khôi phục được clipboard"
  if (( ! KEEP_SOURCE )) && [[ "$("$INPUT_SOURCE" current)" != "$ORIGINAL_SOURCE" ]]; then
    cycle_to_source "$ORIGINAL_SOURCE" || true
  fi
  rm -rf "$WORK"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

PAGE="$WORK/dau-selftest.html"
# The window title the guards look for; also the page's <title>.
PAGE_TITLE="Dấu self test"
# The title the page shows only while its text area has the keyboard focus (the page
# sets it). Keys and ⌘A ⌘C are sent only under this title: a window title alone does not
# say where the focus is, and keys sent while the address bar had it went into the
# address bar (and its read-back passed, because ⌘A ⌘C copied the same text from there).
FOCUS_TITLE="$PAGE_TITLE [focus]"
cat > "$PAGE" <<HTML
<!doctype html><meta charset="utf-8"><meta name="color-scheme" content="light dark"><title>$PAGE_TITLE</title>
<textarea autofocus spellcheck="false" autocomplete="off" style="width:96vw;height:90vh"></textarea>
<script>
var t = document.querySelector("textarea");
function mark() {
  document.title = document.hasFocus() && document.activeElement === t ? "$FOCUS_TITLE" : "$PAGE_TITLE";
}
["focus", "blur"].forEach(function (e) { t.addEventListener(e, mark); window.addEventListener(e, mark); });
setInterval(mark, 200);
mark();
</script>
HTML
if (( BUSY_MS > 0 )); then
  # --busy: block the page's main thread for BUSY_MS of every BUSY_PERIOD ms. A timer, not
  # a loop on keys, so the load does not depend on what is typed.
  cat >> "$PAGE" <<HTML
<script>
setInterval(function () {
  var end = performance.now() + $BUSY_MS;
  while (performance.now() < end) {}
}, $BUSY_PERIOD);
</script>
HTML
fi

[[ "$DELAY_MS" =~ ^[0-9]+$ ]] || log_die 2 "--delay phải là số nguyên ms"

# Selects Dấu and checks it is the current source (TIS is trusted for the current source
# only). Stops the run (status 4) with a message if not. Prints nothing on stdout: it runs
# inside the command substitution that collects an app's text.
is_current_source() { [[ "$("$INPUT_SOURCE" current 2>/dev/null)" == "$1" ]]; }
source_changed_from() { [[ "$("$INPUT_SOURCE" current 2>/dev/null)" != "$1" ]]; }
select_dau() {
  stopped && return 1
  # --underline: the input method reads $FORCE_KEY when it is activated. A field that was
  # already in front with Dấu (an online document's tab, opened before the run) gets no
  # activation, and the run types in place ("Không thấy underline-on"): leave
  # Dấu for U.S., then come back, both with the system's shortcut. Leaving through the API
  # is not enough: Chrome sent no activation on the way back in 1 of 3 runs.
  if [[ $UNDERLINE == 1 && -z "$SOURCE_ID" ]] && is_current_source "$DAU_SOURCE"; then
    cycle_to_source "$US_SOURCE"
    wait_until 3 is_current_source "$US_SOURCE"
  fi
  # Already the current source: nothing to switch. The script never selects a source
  # through the API on this path, so what macOS reports is what the system switched to.
  if ! is_current_source "$DAU_SOURCE"; then
    cycle_to_source "$DAU_SOURCE"
  fi
  if wait_until 3 is_current_source "$DAU_SOURCE"; then
    # Fixed: the input method is activated for the focused app after the switch, and
    # nothing outside it shows when that is done.
    sleep 0.3
    return 0
  fi
  local now="$("$INPUT_SOURCE" current 2>/dev/null)"
  log_error "Dừng: sau khi chọn $DAU_SOURCE, nguồn đầu vào hiện tại là \"${now:-không đọc được}\". nguồn đó chưa được chọn nên không gõ gì."
  log_hint "Kiểm tra Dấu có trong System Settings › Keyboard › \"All Input Sources\"."
  stop_run source "nguồn đầu vào hiện tại là \"${now:-không đọc được}\", không phải $DAU_SOURCE (sau khi chọn, đợi 3 giây)"
  return 1
}

# Every keystroke goes through a check that the app under test is frontmost (and, for
# browsers, that the test page is the front tab of its focused window), in the same osascript as the keys: if
# the user switches app while the script runs, nothing is typed into their window. A
# failed check stops the whole run (exit 3).
front_guard() { # process [window-title-substring] → AppleScript that errors if not front
  cat <<OSA
  tell application "System Events"
    set fp to name of first process whose frontmost is true
    if fp is not "$1" then error "frontmost is " & fp & ", not $1"
    if "${2:-}" is not "" then
      -- The focused window is the one that receives keys. "front window" can be a
      -- floating helper window instead (an Edge extension's popup).
      try
        set fw to name of (value of attribute "AXFocusedWindow" of process "$1")
      on error
        set fw to name of front window of process "$1"
      end try
      if fw does not contain "${2:-}" then error "front window of $1 is " & fw & ", not the test page"
    end if
$(vscode_guard_extra "$1")
  end tell
OSA
}
# For process Code once this run's window is known (VSCODE_WIN_ID): the focused window must be
# that one, with no sheet and not in Restricted Mode. Nothing for any other process.
vscode_guard_extra() { # process
  [[ "$1" == Code && -n "${VSCODE_WIN_ID:-}" ]] || return 0
  cat <<OSA
    set w2 to value of attribute "AXFocusedWindow" of process "Code"
    set p2 to position of w2
    set s2 to size of w2
    if (((item 1 of p2) as text) & "_" & ((item 2 of p2) as text) & "_" & ((item 1 of s2) as text) & "_" & ((item 2 of s2) as text)) is not "$VSCODE_WIN_ID" then error "front window of Code is not this run's window"
    if (count of sheets of w2) > 0 then error "front window of Code has a sheet (a dialog): not sending keys"
    if (name of w2) contains "Restricted" then error "front window of Code is in Restricted Mode: not sending keys"
OSA
}
# The guard alone: status 0 when process $1 is frontmost (with $2 in its focused window's
# title, if given). Sends nothing.
front_ok() { osascript -e "$(front_guard "$1" "${2:-}")" -e 'return' >/dev/null 2>&1; }
# The failed check of front_guard, in words, from its error text: which app was in front,
# whether the focus was outside the test field, or which window had the keys.
guard_reason() { # error-text process title where
  local fw
  if [[ "$1" =~ 'frontmost is (.*), not ' ]]; then
    print -r -- "app ở trước là \"${match[1]}\", không phải $2"
  elif [[ "$1" =~ 'front window of .* is (.*), not the test page' ]]; then
    fw="${match[1]%%[[:space:]]#\(-[0-9]#\)}"
    if [[ "$3" == "$FOCUS_TITLE" && "$fw" == *"$PAGE_TITLE"* ]]; then
      print -r -- "focus không nằm trong ô gõ của trang thử (cửa sổ \"$fw\" của $2 không có [focus]; focus đang ở: ${4:-không đọc được})"
    else
      print -r -- "cửa sổ nhận phím của $2 là \"$fw\", không phải cửa sổ thử \"$3\""
    fi
  else
    print -r -- "kiểm tra trước khi gõ không đạt: ${1%%$'\n'*}"
  fi
}
# Runs AppleScript $3 only if the guard for process $1 (title $2) passes, in one osascript.
# A failed check is retried (15 s at most) before the run stops: right after `open`, Safari 27
# may briefly report an untitled front window. Keys are still only sent once the check passes.
guarded() {
  local out start=$SECONDS waited=0 where
  out="$(osascript -e "$(front_guard "$1" "$2")" -e "$3" 2>&1)" && { printf '%s' "$out"; return 0; }
  # Only a failed check is retried: an error of $3 itself may come after it sent keys.
  # 15 s: on a Mac under heavy load the test page has been seen not to report the focus
  # within 3 s (docs/internal/history/LogM6.md). A longer wait that passes is reported, and
  # a failure says where the keyboard focus is, to tell a slow page from a focus elsewhere.
  if [[ "$out" == *"frontmost is "* || "$out" == *"front window of "* || "$out" == *"Can’t get"* || "$out" == *"Can't get"* ]]; then
    wait_until -i 0.4 15 front_ok "$1" "$2"
    waited=$(( SECONDS - start ))
    (( waited >= 3 )) && log_warn "$1: chờ $waited giây mới tới kiểm tra cửa sổ và focus"
    out="$(osascript -e "$(front_guard "$1" "$2")" -e "$3" 2>&1)" && { printf '%s' "$out"; return 0; }
  fi
  where="$(osascript -e "tell application \"System Events\" to tell process \"$1\" to get {role, description} of (value of attribute \"AXFocusedUIElement\")" 2>&1)"
  log_error "Dừng: $out — không gửi phím nào nữa (sau $waited giây; focus của $1 đang ở: ${where:-không đọc được})"
  stop_run front "$(guard_reason "$out" "$1" "${2:-}" "$where")"
  return 1
}
stopped() { [[ -e "$STOP_FILE" ]]; }

# Switches to source $1 the way the user does: macOS's own "Select next source in Input
# menu" shortcut, read from the user's settings (symbolic hot key 61), pressed until
# macOS reports the wanted source. The system then switches the source for the focused
# field itself; a source selected from this script's process (TISSelectInputSource) is
# reported as current, and shown in the menu bar, while the field keeps the old input
# method (docs/internal/history/LogM6.md). Only called when the wanted source is not the
# current one. Shortcut off or unreadable: falls back to the API, and says so.
cycle_to_source() { # source-id
  local json key mods using="" n
  json="$(plutil -extract AppleSymbolicHotKeys.61 json -o - "$HOME/Library/Preferences/com.apple.symbolichotkeys.plist" 2>/dev/null)"
  if [[ "$json" == *'"enabled":true'* && "$json" =~ '"parameters":\[[0-9]+,([0-9]+),([0-9]+)\]' ]]; then
    key=$match[1]; mods=$match[2]
    (( mods & 131072 )) && using+="shift down, "
    (( mods & 262144 )) && using+="control down, "
    (( mods & 524288 )) && using+="option down, "
    (( mods & 1048576 )) && using+="command down, "
    using="${using%, }"
    local before
    for n in 1 2 3 4 5 6 7 8 9 10; do
      before="$("$INPUT_SOURCE" current 2>/dev/null)"
      osascript -e "tell application \"System Events\" to key code $key using {$using}" >/dev/null 2>&1
      # Each press moves to the next source: wait for that move, not a fixed time.
      wait_until -i 0.05 1 source_changed_from "$before"
      is_current_source "$1" && return 0
    done
    log_warn "Phím tắt chuyển nguồn của macOS không đưa tới $1 sau 10 lần nhấn: chọn bằng API"
  else
    log_warn "Không đọc được phím tắt \"Select next source in Input menu\" (hoặc đang tắt): chọn nguồn bằng API"
  fi
  "$INPUT_SOURCE" select "$1" >&2 || true
}


type_keys() { # process [window-title-substring]
  stopped && return 1
  # Safari has been seen to take the focus back to its address field after the page
  # reported it (busy Mac): put it back once more right before typing.
  [[ "${2:-}" == "$FOCUS_TITLE" ]] && focus_test_field "$1"
  # The delay goes in as whole milliseconds: coercing "0.030" to a real follows the
  # user's locale (Vietnamese uses a decimal comma, so it became 30 seconds).
  guarded "$1" "${2:-}" 'return' >/dev/null || return 1
  if ! if [[ "$SENDER" == cgevent ]]; then
    "$KEY_SENDER" --keys "$KEYS" --delay "$DELAY_MS" --jitter "$JITTER_MS" --word-pause "$WORD_PAUSE_MS" \
      ${SAVE_DIR:+--trace} ${SAVE_DIR:+$SAVE_DIR/$app.sent${SENT_SUFFIX:-}} 2>"$WORK/osa.err"
  else
  osascript - "$KEYS" "$DELAY_MS" "$1" "$SWITCH_CMD" "$JITTER_MS" "$WORD_PAUSE_MS" 2>"$WORK/osa.err" <<'OSA'
on run argv
  set s to item 1 of argv
  set dms to (item 2 of argv) as integer
  set d to dms / 1000
  set p to item 3 of argv
  set sw to item 4 of argv
  set j to (item 5 of argv) as integer
  set wp to (item 6 of argv) as integer
  tell application "System Events"
    if (name of first process whose frontmost is true) is not p then error "frontmost changed"
    if d = 0 and j = 0 and s does not contain "⌫" and s does not contain "←" and s does not contain "⇱" and s does not contain "↩" and s does not contain "⇄" then
      keystroke s
    else
      set i to 0
      repeat with c in characters of s
        -- Re-check now and then; not every key, so the delay stays close to d.
        set i to i + 1
        if i mod 8 = 0 then
          if (name of first process whose frontmost is true) is not p then error "frontmost changed"
        end if
        if (c as text) is "⌫" then
          key code 51
        else if (c as text) is "←" then
          key code 123
        else if (c as text) is "⇱" then
          key code 123 using {shift down, option down}
        else if (c as text) is "↩" then
          key code 36
        else if (c as text) is "⇄" then
          tell current application to do shell script sw
          if (name of first process whose frontmost is true) is not p then error "frontmost changed"
        else
          keystroke (c as text)
        end if
        -- Fixed on purpose: the pace the user asked for (--delay, --jitter), between keys.
        if j > 0 then
          -- random number is a scripting addition: run it here, not in System Events.
          tell current application to set r to random number from (0 - j) to j
          set pms to dms + r
          if pms > 0 then delay pms / 1000
        else if d > 0 then
          delay d
        end if
        -- --word-pause: a person stops after a word, not inside it.
        if wp > 0 and (c as text) is " " then delay wp / 1000
      end repeat
    end if
  end tell
end run
OSA
  fi
  then
    if [[ "$(cat "$STOP_FILE" 2>/dev/null)" == source ]]; then
      log_error "Dừng: sau ⇄, nguồn đầu vào không thành nguồn vừa chọn trong 3 giây; không gõ tiếp."
      stop_run source "sau ⇄, nguồn đầu vào không thành nguồn vừa chọn trong 3 giây"
    else
      local oerr; oerr="$(<"$WORK/osa.err")"
      if [[ "$oerr" == *"no Accessibility permission"* ]]; then
        log_error "Dừng: tiến trình chạy script chưa có quyền Trợ năng để gửi phím bằng CGEvent (key-sender); không gửi phím nào."
        stop_run front "key-sender không có quyền Trợ năng"
      elif [[ "$oerr" == *"frontmost changed"* ]]; then
        log_error "Dừng: app đang thử không còn ở trước giữa lúc gõ."
        stop_run front "app đang thử không còn ở trước giữa lúc gõ"
      else
        log_error "Dừng: lệnh gõ phím lỗi giữa chừng: ${oerr:-không có thông báo}"
        stop_run front "lệnh gõ phím (osascript) lỗi giữa chừng: ${oerr%%$'\n'*}"
      fi
    fi
    return 1
  fi
  # The source in effect right after the last key. The check in select_dau is from before
  # the keys: with macOS's "Automatically switch to a document's input source" on, the
  # focused document may have its own source.
  # Another source means the keys may have been typed by it: the text read back would be
  # that source's, printed as if it were the wanted one's (a control cell typed by Dấu).
  # No verdict for this app: status 4.
  local after="$("$INPUT_SOURCE" current 2>/dev/null)"
  if [[ "$after" != "$DAU_SOURCE" ]]; then
    log_error "Dừng: nguồn đầu vào ngay sau khi gõ là \"$after\", không phải $DAU_SOURCE; chữ đọc lại không phải của nguồn cần đo."
    stop_run source "nguồn đầu vào sau khi gõ là \"$after\", không phải nguồn cần đo"
    return 1
  fi
  # Apps that apply text asynchronously (browsers, Electron) may still be catching up
  # with the last keys, and their text can only be read through ⌘A ⌘C, which changes
  # the selection; no state to poll for that is common to every app.
  sleep $(( SETTLE_MS / 1000 )).$(printf "%03d" $(( SETTLE_MS % 1000 )))
}

# ⌘A ⌘C in the focused text field of process $1 (front tab title $2), then the plain
# text of the clipboard. Nothing on the clipboard is no result (no_result), except with
# COPY_ALLOW_EMPTY=1, for the check that a box holds no draft: an empty box is the answer there.
copy_all() {
  stopped && return 1
  # Empty the clipboard first so a failed copy cannot return an earlier run's text.
  printf '' | pbcopy
  # The 0.2 s between ⌘A and ⌘C stays fixed: the selection is not read anywhere.
  guarded "$1" "${2:-}" 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.2
    keystroke "c" using {command down}
  end tell' >/dev/null || return 1
  # The copy lands on the clipboard emptied above. No text after 3 s: the copy failed or
  # the field is empty, and the comparison reports it.
  wait_until 3 clipboard_has_text
  if ! clipboard_has_text && [[ -z "${COPY_ALLOW_EMPTY:-}" ]]; then
    no_result "⌘A ⌘C không chép ra chữ nào (trường rỗng, hoặc phím không tới $1)"
    return 1
  fi
  "$CLIPBOARD" text
}
clipboard_has_text() { [[ -n "$("$CLIPBOARD" text 2>/dev/null)" ]]; }

# --- one function per app; each prints the text typed ---------------------------------
# Safari and Chrome are driven with `open` and System Events keystrokes only: scripting
# them directly needs a separate Automation permission per browser.
# Names of the windows of process $1 (System Events; the window name is the tab title).
window_names() {
  osascript -e 'on run argv' -e 'tell application "System Events" to get name of every window of process (item 1 of argv)' \
    -e 'end run' "$1" 2>/dev/null
}
# Closes the test page's tab with ⌘W (the browser is frontmost), then checks no window of
# process $1 still shows it; tries again a few times.
close_test_tab() {
  for _ in 1 2 3; do
    # Only when the browser is frontmost with the test page in front.
    guarded "$1" "$PAGE_TITLE" 'tell application "System Events" to keystroke "w" using {command down}' \
      >/dev/null || break
    wait_until 3 test_page_closed "$1" && return 0
  done
  log_warn "Còn tab \"$PAGE_TITLE\" trong $1, đóng tay giúp"
}

test_page_closed() { [[ "$(window_names "$1")" != *"$PAGE_TITLE"* ]]; }

# Opens the test page in browser $1 (app name) and waits until process $2 is frontmost
# with the page in its focused window (the title comes from the loaded page). Not there in
# time: type_keys's guard reports it and stops the run.
open_test_page() { open_test_page_of "$PAGE" "$1" "$2"; }
open_test_page_of() { # page file, browser app name, process
  local file="$1"; shift
  open -a "$1" "$file"
  wait_until -i 0.3 5 front_ok "$2" "$PAGE_TITLE" && return 0
  # `open -a` on a running Safari has been seen to load the page without bringing Safari
  # to the front (another browser stayed frontmost for 15 s); `activate`
  # then did (docs/internal/history/LogM6.md). Only the app being tested is activated.
  osascript -e "tell application \"$1\" to activate" >/dev/null 2>&1
  wait_until -i 0.3 10 front_ok "$2" "$PAGE_TITLE"
}

# Puts the keyboard focus in the test page's text field of browser process $1 when the
# page does not report it (title without "[focus]"): Safari has been seen to open the
# page with the focus in its address field (docs/internal/history/LogM6.md), and the
# page's autofocus does not take it back. When the focus is in Safari's address field
# (confirmed through Accessibility), sends Tab to reach the page's first field; otherwise
# clicks the middle of the browser's focused window. Tries up to three times. Acts only while the browser is frontmost with the test page in that window: the
# text field fills the page (96vw × 90vh) so that the middle of the window is inside
# it. A click, not a script in the page: it needs
# no browser setting.
# Whether it worked is not judged here: type_keys's guard still checks the title.
# Called before select_dau, so the source is chosen with the field focused (scripts/CLAUDE.md):
# with macOS's "Automatically switch to a document's input source" on, a source chosen while
# the address field had the focus can be switched back when the focus moves into the field
# (Safari: the source became U.S. while typing, 5 of 36 runs; cause not shown).
focus_test_field() { # process
  stopped && return 1
  wait_until -i 0.3 2 front_ok "$1" "$FOCUS_TITLE" && return 0
  log_warn "$1: ô nhập của trang thử chưa có focus, bấm vào ô"
  # Under a busy Mac one click has been seen not to move the focus out of Safari's
  # address field within 15 s (heavy.sh): click again, up to three times.
  local err try
  for try in 1 2 3; do
    # Focus in Safari's address field ("smart search field"): clicks have been seen not to
    # take it out under load; Tab moves it to the page's first field. Sent only
    # when that field is confirmed to hold the focus, never into a page's text field.
    err="$(osascript -e "$(front_guard "$1" "$PAGE_TITLE")" -e "
    tell application \"System Events\" to tell process \"$1\"
      try
        if description of (value of attribute \"AXFocusedUIElement\") is \"smart search field\" then
          key code 48
          return
        end if
      end try
      set w to value of attribute \"AXFocusedWindow\"
      set {x, y} to position of w
      set {sw, sh} to size of w
      click at {x + sw / 2, y + sh / 2}
    end tell" 2>&1 >/dev/null)" || log_warn "$1: không bấm được vào ô nhập của trang thử: $err"
    wait_until -i 0.3 5 front_ok "$1" "$FOCUS_TITLE" && return 0
    (( try < 3 )) && log_warn "$1: vẫn chưa có focus, bấm lại (lần $((try + 1)))"
  done
  return 0
}

run_safari() {
  open_test_page Safari Safari
  focus_test_field Safari; select_dau; type_keys Safari "$FOCUS_TITLE"
  shot_window Safari safari
  copy_all Safari "$FOCUS_TITLE"
  close_test_tab Safari
}

run_chrome() {
  open_test_page "Google Chrome" "Google Chrome"
  focus_test_field "Google Chrome"; select_dau; type_keys "Google Chrome" "$FOCUS_TITLE"
  shot_window "Google Chrome" chrome
  copy_all "Google Chrome" "$FOCUS_TITLE"
  close_test_tab "Google Chrome"
}

# gdocs, gdocssafari, wordweb: a document this run created (header). Its tab title (the
# document's name, then " - Google Docs" or, with a Vietnamese Google interface, " - Google Tài
# liệu"; Word: the name ending in ".docx") is the window title every key checks. WD_APP /
# WD_PROC: the browser of the cell (Chrome; Safari for gdocssafari).
WD_APP="Google Chrome"; WD_PROC="Google Chrome"
webdoc_front_title() {
  osascript - "$WD_PROC" <<'OSA' 2>/dev/null
on run argv
  set p to item 1 of argv
  tell application "System Events"
    set fp to name of (first process whose frontmost is true)
    if fp is not p then return ""
    return name of (value of attribute "AXFocusedWindow" of process p)
  end tell
end run
OSA
}
# The link of the front tab, from the browser's own AppleScript dictionary.
webdoc_front_url() {
  case "$WD_APP" in
    Safari) osascript -e 'tell application "Safari" to return URL of current tab of front window' 2>/dev/null ;;
    *) osascript -e "tell application \"$WD_APP\" to return URL of active tab of front window" 2>/dev/null ;;
  esac
}
# The front tab's title without the browser's suffix (Chrome adds " - Google Chrome - <profile>",
# Safari adds nothing), if it is such a document.
webdoc_doc_title() { # gdocs | gdocssafari | wordweb
  local w="$(webdoc_front_title)"
  w="${w%% - Google Chrome*}"
  case "$1" in
    gdocs|gdocssafari) [[ "$w" == *" - Google Docs" || "$w" == *" - Google Tài liệu" ]] || return 1 ;;
    wordweb) [[ "$w" == *".docx" ]] || return 1 ;;
  esac
  print -r -- "$w"
}
webdoc_has_doc() { webdoc_doc_title "$1" >/dev/null; }
webdoc_title_changed() { [[ "$(webdoc_front_title)" != "$1" ]]; }
# The link a new document settles on: docs.new and word.new redirect (through the sign-in
# page when the browser is not signed in) before the editor's own link.
webdoc_url_settled() { # gdocs | gdocssafari | wordweb
  local u="$(webdoc_front_url)"
  case "$1" in
    gdocs|gdocssafari) [[ "$u" == https://docs.google.com/document/d/* ]] ;;
    wordweb) [[ "$u" == https://* && "$u" != https://word.new* && "$u" != *login* ]] ;;
  esac
}
# The front tab has finished loading: the document's body comes after its tab title. Chrome
# says so in its AppleScript dictionary; Safari's has no such property, so a Safari tab counts
# as loaded once its title and link are there.
webdoc_loaded() {
  [[ "$WD_APP" == Safari ]] && return 0
  [[ "$(osascript -e "tell application \"$WD_APP\" to return loading of active tab of front window" 2>/dev/null)" == false ]]
}
# The document's tab in front: the --doc-file link (the front tab when it already shows it), or
# a new document. Status 1 (run stopped) when no such tab comes up.
webdoc_open() { # gdocs | gdocssafari | wordweb
  local url="" before
  [[ -n "$DOC_FILE" && -s "$DOC_FILE" ]] && url="$(<"$DOC_FILE")"
  if [[ -n "$url" && "$(webdoc_front_url)" == "$url" ]] && webdoc_has_doc "$1"; then
    return 0
  fi
  before="$(webdoc_front_title)"
  if [[ -n "$url" ]]; then
    open -a "$WD_APP" "$url"
  else
    case "$1" in
      gdocs|gdocssafari) open -a "$WD_APP" https://docs.new ;;
      wordweb) open -a "$WD_APP" https://word.new ;;
    esac
  fi
  wait_until -i 0.2 3 webdoc_title_changed "$before"
  # 60 s: a new Word document goes through several pages before its editor.
  if ! wait_until -i 0.2 60 webdoc_has_doc "$1" || ! wait_until -i 0.2 10 webdoc_url_settled "$1"; then
    log_error "Dừng: sau 60 giây tab trước của $WD_APP chưa là tài liệu $1 (đang là \"$(webdoc_front_title)\"); không gõ gì."
    log_hint "Đăng nhập tài khoản Google hay Microsoft trong $WD_APP rồi chạy lại."
    stop_run front "tab tài liệu $1 không lên trước trong 60 giây"
    return 1
  fi
  wait_until -i 0.1 15 webdoc_loaded
  # Fixed: Word for the web still moves the caret after its tab has loaded (the first keys
  # landed at the end of the text), and nothing readable says when its editor is ready.
  [[ "$1" == wordweb ]] && sleep 2
  if [[ -z "$url" ]]; then
    url="$(webdoc_front_url)"
    log_detail "$WD_APP: tài liệu mới $url (nằm lại trong tài khoản, xoá tay khi không cần)" >&2
    [[ -z "$DOC_FILE" ]] || print -r -- "$url" > "$DOC_FILE"
  fi
}
# One click into the middle of the front window, below the browser's toolbar and inside the
# page: the document's body takes the keyboard focus, as when the user clicks into it.
webdoc_click_body() { # title
  stopped && return 1
  guarded "$WD_PROC" "$1" 'tell application "System Events" to tell process "'"$WD_PROC"'"
    set w to value of attribute "AXFocusedWindow"
    set {x, y} to position of w
    set {sw, sh} to size of w
    click at {x + sw / 2, y + sh * 0.55}
  end tell' >/dev/null
}
run_webdoc() { # gdocs | gdocssafari | wordweb
  local title
  osascript -e "tell application \"$WD_APP\" to activate" >/dev/null 2>&1
  wait_until -i 0.2 3 front_ok "$WD_PROC"
  webdoc_open "$1" || return 0
  title="$(webdoc_doc_title "$1")"
  # As a user: click into the body and type. Nothing is selected before the keys: ⌘A right
  # before typing makes Word for the web drop the first marked-text composition.
  webdoc_click_body "$title" || return 0
  select_dau
  type_keys "$WD_PROC" "$title"
  shot_window "$WD_PROC" "$1"
  local text
  text="$(COPY_ALLOW_EMPTY=1 copy_all "$WD_PROC" "$title")"
  if [[ -z "$text" ]]; then
    log_error "Dừng: ⌘A ⌘C sau khi gõ không chép ra chữ nào: phím không tới tài liệu, không có kết quả."
    stop_run front "phím không tới tài liệu: đọc lại không có chữ"
    return 0
  fi
  # The keys never give more characters than they have keys, and the text they give starts
  # with their first letter: anything else was in the document before (it is not deleted).
  local LC_ALL=en_US.UTF-8  # lengths and letters in characters, not bytes
  if (( ${#text} > ${#KEYS} + 2 )) || [[ "${(L)text[1]}" != "${(L)KEYS[1]}" ]]; then
    log_error "Dừng: tài liệu trong tab \"$title\" có chữ khác ngoài phím vừa gõ (\"${text[1,80]}\"); không xoá gì."
    stop_run front "tài liệu trong tab trước của $WD_APP không trống"
    return 0
  fi
  print -r -- "$text"
  guarded "$WD_PROC" "$title" 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.2
    key code 51
  end tell' >/dev/null
}
run_gdocs() { run_webdoc gdocs; }
run_gdocssafari() { WD_APP=Safari; WD_PROC=Safari; run_webdoc gdocssafari; }
run_wordweb() { run_webdoc wordweb; }

run_edge() {
  open_test_page "Microsoft Edge" "Microsoft Edge"
  focus_test_field "Microsoft Edge"; select_dau; type_keys "Microsoft Edge" "$FOCUS_TITLE"
  copy_all "Microsoft Edge" "$FOCUS_TITLE"
  close_test_tab "Microsoft Edge"
}

run_firefox() {
  open_test_page Firefox firefox
  focus_test_field firefox; select_dau; type_keys firefox "$FOCUS_TITLE"
  copy_all firefox "$FOCUS_TITLE"
  close_test_tab firefox
}

# Notes: a new note (⌘N) in the folder shown; read with ⌘A ⌘C, then emptied and deleted
# through Notes' AppleScript (it goes to Recently Deleted). Notes keeps an empty note
# while it is selected, so emptying alone leaves one behind after each run.
# The note syncs while it exists. When the selected note is already empty, ⌘N selects
# it again instead of making another, so the note to type in is "the selected note once
# it is empty", new or reused.
notes_selected_empty_id() {
  osascript -e 'tell application "Notes"' -e 'set s to selection' \
    -e 'if (count of s) is 1 and plaintext of item 1 of s is "" then return id of item 1 of s' \
    -e 'end tell' 2>/dev/null
}
notes_empty_selected() { [[ -n "$(notes_selected_empty_id)" ]]; }
run_notes() {
  open -a Notes
  wait_until -i 0.3 15 front_ok Notes
  guarded Notes "" 'tell application "System Events" to keystroke "n" using {command down}' \
    >/dev/null || return 0
  local note=""
  wait_until -i 0.2 5 notes_empty_selected && note="$(notes_selected_empty_id)"
  [[ -n "$note" ]] || log_warn "Không đọc được ghi chú mới (quyền Automation cho Notes?): sẽ không xoá được nó"
  select_dau; type_keys Notes
  copy_all Notes
  # The delay between the keys stays fixed: pacing, nothing read in between.
  guarded Notes "" 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.1
    key code 51
  end tell' >/dev/null
  # Only the note this run created, and only once it is empty.
  [[ -n "$note" ]] || return 0
  osascript - "$note" <<'OSA' >/dev/null 2>&1 || log_warn "Không xoá được ghi chú thử trong Notes: xoá tay"
on run argv
  tell application "Notes"
    set n to note id (item 1 of argv)
    if plaintext of n is "" then delete n
  end tell
end run
OSA
}

# Mail: a new message (⌘N); the keys go to the body (focused through Accessibility), the
# To field stays empty and Send is never pressed. Read with ⌘A ⌘C, emptied, closed with
# ⌘W; if Mail asks to save the draft, "Don't Save"/"Delete" is chosen.
MAIL_COMPOSE="New Message"
MAIL_BODY='UI element 1 of scroll area 1 of group 1 of group 1 of front window'
mail_body_focused() {
  [[ "$(osascript -e "tell application \"System Events\" to tell process \"Mail\" to get value of attribute \"AXFocused\" of $MAIL_BODY" 2>/dev/null)" == true ]]
}
run_mail() {
  open -a Mail
  wait_until -i 0.3 15 front_ok Mail
  guarded Mail "" 'tell application "System Events" to keystroke "n" using {command down}' \
    >/dev/null || return 0
  wait_until -i 0.3 10 front_ok Mail "$MAIL_COMPOSE"
  guarded Mail "$MAIL_COMPOSE" "tell application \"System Events\" to tell process \"Mail\"
    set value of attribute \"AXFocused\" of $MAIL_BODY to true
  end tell" >/dev/null || return 0
  # Not focused in time: the keys go wherever Mail put the focus, and the comparison
  # reports it.
  wait_until 3 mail_body_focused
  select_dau; type_keys Mail "$MAIL_COMPOSE"
  copy_all Mail "$MAIL_COMPOSE"
  discard_front_document Mail "$MAIL_COMPOSE"
}

# Status 0 when process $1 has no window titled with $2 left without a sheet: the window
# closed, or it asks whether to save.
document_closed_or_asking() {
  [[ "$(osascript - "$1" "$2" <<'OSA' 2>/dev/null
on run argv
  tell application "System Events" to tell process (item 1 of argv)
    repeat with w in windows
      if name of w contains (item 2 of argv) and (count of sheets of w) = 0 then return "open"
    end repeat
  end tell
  return "done"
end run
OSA
)" == done ]]
}

# Empties the focused text (⌘A ⌫), closes the front window (⌘W) of process $1 whose
# title contains $2, and answers a save prompt with the button that discards.
discard_front_document() {
  # The short delays between the keys stay fixed: pacing, nothing read in between.
  guarded "$1" "$2" 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.1
    key code 51
    delay 0.3
    keystroke "w" using {command down}
  end tell' >/dev/null || return 0
  # Until the window is gone or shows its save sheet; the step below says which.
  wait_until 5 document_closed_or_asking "$1" "$2"
  discard_save_sheet "$1" "$2"
}

# Answers the save prompt of the window of process $1 titled with $2 with the button that
# discards; warns when the window is still there (no sheet, or no such button).
discard_save_sheet() { # process title
  osascript - "$1" "$2" <<'OSA' >/dev/null 2>&1 || log_warn "Còn cửa sổ \"$2\" của $1, đóng tay giúp (không lưu)"
on run argv
  set p to item 1 of argv
  set t to item 2 of argv
  tell application "System Events" to tell process p
    repeat with w in windows
      if name of w contains t then
        if (count of sheets of w) = 0 then error "window still open"
        set done to false
        repeat with b in buttons of sheet 1 of w
          if name of b is in {"Don't Save", "Don’t Save", "Delete", "Delete Draft", "Revert Changes", "Terminate"} then
            click b
            set done to true
            exit repeat
          end if
        end repeat
        if not done then error "no discard button"
      end if
    end repeat
  end tell
end run
OSA
}

run_vscode() {
  open -a "Visual Studio Code"
  osascript -e 'tell application "Visual Studio Code" to activate' >/dev/null
  wait_until -i 0.3 15 front_ok Code
  guarded Code "" 'tell application "System Events" to keystroke "n" using {command down}' \
    >/dev/null || return 0
  # Not there in time: type_keys's guard reports it and stops the run.
  wait_until -i 0.3 10 front_ok Code Untitled
  select_dau; type_keys Code Untitled
  copy_all Code Untitled
  # Empty the untitled editor so ⌘W closes it without asking to save. The delays between
  # the keys stay fixed: pacing, nothing read in between.
  guarded Code Untitled 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.1
    key code 51
    delay 0.2
    keystroke "w" using {command down}
  end tell' >/dev/null
}

# An editor built on VS Code, opened on an empty file of this run: $1 the process name,
# $2 its command-line tool. The file's name is the window title the guard asks for. After
# the text is read back the file is emptied and saved (it is this run's own file), so
# closing the window asks nothing.
file_editor() {
  local proc="$1" cli="$2" file="$WORK/dau-selftest.txt"
  open_editor_window "$proc" "$cli" "$file"
  select_dau; type_keys "$proc" dau-selftest
  copy_all "$proc" dau-selftest
  guarded "$proc" dau-selftest 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.1
    key code 51
    delay 0.2
    keystroke "s" using {command down}
    delay 0.5
  end tell' >/dev/null
  osascript -e "tell application \"System Events\" to tell process \"$proc\" to click (first button of (first window whose name contains \"dau-selftest\") whose subrole is \"AXCloseButton\")" >/dev/null 2>&1
  # After a stop the text was not emptied and saved, so closing asks whether to save; a
  # window left open is restored the next time the editor launches. The file is this run's
  # own: discard it.
  sleep 0.5
  osascript -e "tell application \"System Events\" to tell process \"$proc\" to click button \"Don't Save\" of sheet 1 of (first window whose name contains \"dau-selftest\")" >/dev/null 2>&1
}

# A new window of the editor $1 (process name; $2 its command-line tool) on the empty file
# $3 (created here), raised until it is the focused one. Not there in time: the caller's
# guard reports it and stops the run.
open_editor_window() { # process cli file
  local proc="$1" cli="$2" file="$3"
  : > "$file"
  "$cli" --new-window "$file" >/dev/null 2>&1
  osascript -e "tell application \"System Events\" to set frontmost of process \"$proc\" to true" >/dev/null 2>&1
  # Not there in time: type_keys's guard reports it and stops the run.
  # The new window can open behind another window of the app (an editor can keep another
  # of its windows focused): raise it until it is the focused one.
  local i
  for i in {1..40}; do
    osascript -e "tell application \"System Events\" to tell process \"$proc\" to perform action \"AXRaise\" of (first window whose name contains \"dau-selftest\")" >/dev/null 2>&1
    front_ok "$proc" dau-selftest && break
    # The first call after a while can bring the app up without opening the file: ask again.
    (( i % 10 == 0 )) && "$cli" "$file" >/dev/null 2>&1
    sleep 0.5
  done
}

# Cursor's editor, as run_vscode does it: `--classic` opens an editor window instead of
# the Agent Window (`cursor --help`), with no workspace and no file; ⌘N there opens an
# untitled editor (in the Agent Window ⌘N starts a new agent).
run_cursor() {
  /Applications/Cursor.app/Contents/Resources/app/bin/cursor --classic --new-window >/dev/null 2>&1
  osascript -e 'tell application "Cursor" to activate' >/dev/null
  wait_until -i 0.3 20 front_ok Cursor
  guarded Cursor "" 'tell application "System Events" to keystroke "n" using {command down}' \
    >/dev/null || return 0
  # Not there in time: type_keys's guard reports it and stops the run.
  wait_until -i 0.3 10 front_ok Cursor Untitled
  # This run's window, by its frame: an untitled window has no name of its own, and closing
  # another one would discard the user's text.
  local frame
  frame="$(osascript -e 'tell application "System Events" to tell process "Cursor" to get {position, size} of front window' 2>/dev/null)"
  select_dau; type_keys Cursor Untitled
  copy_all Cursor Untitled
  if stopped; then
    # A stop leaves the typed text: close this run's window without saving, or Cursor
    # restores it at its next launch.
    # Compared as text: a list of the same numbers read back does not compare equal.
    frame="${frame//[[:space:]]/}"
    [[ "$frame" =~ '^-?[0-9]+,-?[0-9]+,[0-9]+,[0-9]+$' ]] && osascript -e "tell application \"System Events\" to tell process \"Cursor\"
      repeat with w in windows
        set p to position of w
        set s to size of w
        if ((item 1 of p as integer) as text) & \",\" & ((item 2 of p as integer) as text) & \",\" & ((item 1 of s as integer) as text) & \",\" & ((item 2 of s as integer) as text) is \"$frame\" then
          click (first button of w whose subrole is \"AXCloseButton\")
          delay 0.5
          if exists sheet 1 of w then click button \"Don't Save\" of sheet 1 of w
          exit repeat
        end if
      end repeat
    end tell" >/dev/null 2>&1
    return 0
  fi
  # Empty the untitled editor so ⌘W closes it without asking to save, then close the
  # window it leaves. The delays between the keys stay fixed: pacing, nothing read.
  guarded Cursor Untitled 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.1
    key code 51
    delay 0.2
    keystroke "w" using {command down}
    delay 0.3
    keystroke "w" using {shift down, command down}
  end tell' >/dev/null
}
# VS Code opened on a file, as file_editor does: the control for that way of opening an editor.
run_vscodefile() { file_editor Code "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"; }

# --- VS Code terminal (vscodeterm, vscodeswitch) ---------------------------------------
# What runs, how the keys are known to reach the terminal and the editor: the leading
# comment ("VS Code terminal"). The cell is Ghostty's (ghostty_cell) with two differences:
# Return does not end
# the line: it is recorded as ↩ in it (as the xterm page does), so the keys after a Return
# are typed at the start of a new line of the terminal, as in a real shell.
VSCODE_CLI="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
VSCODE_TITLE=Untitled          # the title of the empty editor, in the window title
VSCODE_RAW="$WORK/vscode.raw"
VSCODE_LINE="$WORK/vscode.line"
VSCODE_CELL="$WORK/vscode-cell.zsh"
VSCODE_STARTED="$WORK/vscode.started"   # the cell runs (its pid inside)
VSCODE_READY="$WORK/vscode.ready"       # the line editor is about to read
VSCODE_EDITOR_TEXT="$WORK/vscodeswitch.editor"
VSCODE_PHASES="$WORK/vscode.phases"
# The cell, a zsh script: $1 raw bytes file, $2 line file, $3 started, $4 ready.
vscode_cell() {
  cat <<'CELL'
# Runs in the integrated terminal of VS Code (run_vscodeterm) or WebStorm (run_webstormterm),
# opened by scripts/selftest/typing/run.sh.
export LC_ALL=en_US.UTF-8
size=(${=$(stty size </dev/tty 2>/dev/null)})
stty raw -echo </dev/tty
print -r -- $$ > $3
/usr/bin/script -q /dev/null /bin/zsh -f -c '
  (( $1 > 0 )) && stty rows $1 cols $2 2>/dev/null
  zmodload zsh/zle
  bindkey -e
  bindkey "^D" accept-line
  dau-return() { LBUFFER+="↩" }
  zle -N dau-return
  bindkey "^M" dau-return
  line=
  : > $4
  vared -p "dau> " line
  print -rn -- "$line" > $3
' zsh "${size[1]:-0}" "${size[2]:-0}" "$2" "$4" < <(exec /usr/bin/tee "$1" </dev/tty)
/usr/bin/pkill -P $$ -x tee
stty sane </dev/tty
exit 0
CELL
}
phase() { print -r -- "$(strftime '%H:%M:%S' $EPOCHSECONDS) $1" >> "$VSCODE_PHASES"; }
# --- this run's VS Code window ------------------------------------------------------------
# Every key to VS Code goes through front_guard, which for process Code also asks that the
# focused window is this run's window (VSCODE_WIN_ID: its position and size, "x_y_w_h", taken
# from the one window that appeared after `code --new-window`; no window of the user's has
# that frame) and that it has no sheet and is not in Restricted Mode. A VS Code dialog that is
# HTML in the page (Workspace Trust) is not seen through Accessibility: in an empty window
# VS Code trusts by default, so none is expected; one that appeared anyway would have to take
# the keyboard focus out of the editor or terminal, which the title check
# and the cell's started and ready files catch. No id, or not unique: stop_run, no key sent.
VSCODE_WIN_ID=""
# One line "x_y_w_h" for each window of VS Code.
vscode_geoms() {
  osascript 2>/dev/null <<'OSA'
tell application "System Events" to tell process "Code"
  set out to ""
  repeat with w in windows
    set p to position of w
    set s to size of w
    set out to out & ((item 1 of p) as text) & "_" & ((item 2 of p) as text) & "_" & ((item 1 of s) as text) & "_" & ((item 2 of s) as text) & linefeed
  end repeat
  return out
end tell
OSA
}
# "open", "sheet" (a save prompt or another sheet on it) or "gone" for the window whose frame is $1.
vscode_win_state() {
  local st
  st="$(osascript - "$1" 2>/dev/null <<'OSA'
on run argv
  tell application "System Events" to tell process "Code"
    repeat with w in windows
      set p to position of w
      set s to size of w
      if (((item 1 of p) as text) & "_" & ((item 2 of p) as text) & "_" & ((item 1 of s) as text) & "_" & ((item 2 of s) as text)) is (item 1 of argv) then
        if (count of sheets of w) > 0 then return "sheet"
        return "open"
      end if
    end repeat
  end tell
  return "gone"
end run
OSA
)"
  print -r -- "${st:-gone}"
}
# Opens an empty VS Code window and takes its frame as VSCODE_WIN_ID. An empty window, not a
# file: VS Code trusts empty windows by default (security.workspace.trust.emptyWindow), while a
# file in this run's temporary folder opens in Restricted Mode, where a new terminal first asks
# "Do you trust the authors…?" (the paste went to that dialog and Return
# trusted the folder). Status 1, the run stopped, when exactly one new window is not found.
vscode_open_window() {
  local -a before after new
  local g i
  before=("${(@f)$(vscode_geoms)}")
  "$VSCODE_CLI" --new-window >/dev/null 2>&1
  for i in {1..60}; do
    after=("${(@f)$(vscode_geoms)}"); new=()
    for g in $after; do [[ -n $g ]] && (( ! ${before[(Ie)$g]} )) && new+=($g); done
    (( $#new >= 1 )) && break
    sleep 0.25
  done
  # Fixed: a second new window (restored by a VS Code that was not running) would appear
  # within this time; nothing observable says "no more are coming".
  sleep 1
  after=("${(@f)$(vscode_geoms)}"); new=()
  for g in $after; do [[ -n $g ]] && (( ! ${before[(Ie)$g]} )) && new+=($g); done
  if (( $#new != 1 )); then
    log_error "Dừng: không tìm được đúng một cửa sổ VS Code mới (thấy $#new cửa sổ có khung chưa có trước đó); không gửi phím."
    stop_run front "không xác định được cửa sổ VS Code của lượt này (thấy $#new cửa sổ mới, cần đúng 1)"
    return 1
  fi
  VSCODE_WIN_ID="$new[1]"
  print -r -- "$VSCODE_WIN_ID" > "$VSCODE_WINID_FILE"
  osascript - "$VSCODE_WIN_ID" >/dev/null 2>&1 <<'OSA'
on run argv
  tell application "System Events" to tell process "Code"
    repeat with w in windows
      set p to position of w
      set s to size of w
      if (((item 1 of p) as text) & "_" & ((item 2 of p) as text) & "_" & ((item 1 of s) as text) & "_" & ((item 2 of s) as text)) is (item 1 of argv) then
        perform action "AXRaise" of w
        set frontmost to true
      end if
    end repeat
  end tell
end run
OSA
  # Not in front in time: the first guard says why and stops the run.
  wait_until -i 0.3 10 front_ok Code
  return 0
}
# Closes this run's window (found by its frame, focused or not) with its close button, no key,
# and says "Don't Save" to a save prompt on it. Does nothing when the run never opened one.
vscode_close_window() {
  local id st i
  [[ -s "$VSCODE_WINID_FILE" ]] || return 0
  id="$(<"$VSCODE_WINID_FILE")"
  [[ "$(vscode_win_state "$id")" == gone ]] || osascript - "$id" >/dev/null 2>&1 <<'OSA'
on run argv
  tell application "System Events" to tell process "Code"
    repeat with w in windows
      set p to position of w
      set s to size of w
      if (((item 1 of p) as text) & "_" & ((item 2 of p) as text) & "_" & ((item 1 of s) as text) & "_" & ((item 2 of s) as text)) is (item 1 of argv) then
        click (first button of w whose subrole is "AXCloseButton")
      end if
    end repeat
  end tell
end run
OSA
  for i in {1..40}; do
    st="$(vscode_win_state "$id")"
    if [[ $st == gone ]]; then rm -f "$VSCODE_WINID_FILE"; return 0; fi
    if [[ $st == sheet ]]; then
      # "Terminate" is the terminal's confirm button when VS Code is set to ask on exit (label not seen on screen).
      osascript - "$id" >/dev/null 2>&1 <<'OSA'
on run argv
  tell application "System Events" to tell process "Code"
    repeat with w in windows
      set p to position of w
      set s to size of w
      if (((item 1 of p) as text) & "_" & ((item 2 of p) as text) & "_" & ((item 1 of s) as text) & "_" & ((item 2 of s) as text)) is (item 1 of argv) then
        repeat with b in buttons of sheet 1 of w
          if name of b is in {"Don't Save", "Don’t Save", "Terminate"} then click b
        end repeat
      end if
    end repeat
  end tell
end run
OSA
    fi
    sleep 0.25  # Poll step of this bounded loop (40 × 0.25 s)
  done
  log_warn "Còn cửa sổ VS Code của lượt này, đóng tay giúp (không lưu)"
}
# Stops the cell still running in the terminal (the process the cell wrote to the started
# file), only when that process's command line holds this run's cell file.
vscode_stop_cell() {
  local pid
  [[ -s "$VSCODE_STARTED" ]] || return 0
  pid="$(head -1 "$VSCODE_STARTED")"
  [[ "$pid" =~ '^[0-9]+$' ]] || return 0
  [[ "$(ps -p "$pid" -o command= 2>/dev/null)" == *"$VSCODE_CELL"* ]] || return 0
  pkill -P "$pid" 2>/dev/null
  kill "$pid" 2>/dev/null
  return 0
}
# At exit, also after Ctrl-C or a stop: the cell, then the window.
vscode_cleanup() { vscode_stop_cell; vscode_close_window; }

# A new window with an empty Untitled editor and a new integrated terminal, the cell started
# in it, its line editor ready. Status 0 when the keys can go into the
# line editor; otherwise the run is stopped (stop_run) or the source did not take.
vscode_start_cell() {
  rm -f "$VSCODE_RAW" "$VSCODE_LINE" "$VSCODE_STARTED" "$VSCODE_READY" "$VSCODE_PHASES"
  vscode_cell > "$VSCODE_CELL"
  vscode_open_window || return 1
  # The empty document of the switch (also here: one way to open for both cells).
  guarded Code "" 'tell application "System Events" to keystroke "n" using {command down}' \
    >/dev/null || return 1
  # Not there in time: the guard below reports it and stops the run.
  wait_until -i 0.3 10 front_ok Code "$VSCODE_TITLE"
  # ⌃⇧` opens a new terminal and gives it the focus (⌃` alone toggles the panel).
  guarded Code "$VSCODE_TITLE" 'tell application "System Events" to key code 50 using {control down, shift down}' \
    >/dev/null || return 1
  # Fixed: the terminal's shell starts after the panel shows and nothing says when it is ready
  # to take the paste (its own start-up files may take seconds). The paste is held by the
  # terminal's tty until the shell reads it, so a late shell loses nothing; only a paste
  # before the panel has the focus would go astray, and the missing started file below catches that.
  sleep 3
  shot_window Code vscode-1-before-paste
  # The command goes by the clipboard, not by keys: no input method between the script and
  # the shell, whatever the current source is. A leading space keeps it out of some histories.
  print -rn -- " /bin/zsh -f ${(qq)VSCODE_CELL} ${(qq)VSCODE_RAW} ${(qq)VSCODE_LINE} ${(qq)VSCODE_STARTED} ${(qq)VSCODE_READY}" | pbcopy
  # Two guarded steps: the guard (this run's window, no sheet, not Restricted Mode) is
  # checked again right before Return, after the paste.
  guarded Code "$VSCODE_TITLE" 'tell application "System Events" to keystroke "v" using {command down}' >/dev/null || return 1
  # Fixed: lets the terminal take the paste before Return; nothing to read.
  sleep 0.3
  guarded Code "$VSCODE_TITLE" 'tell application "System Events" to key code 36' >/dev/null || return 1
  # Fixed: lets the terminal draw the line for the picture
  sleep 1; shot_window Code vscode-2-after-paste
  if ! wait_until -i 0.3 20 test -e "$VSCODE_STARTED"; then
    log_error "Dừng: cell không chạy trong terminal của VS Code sau 20 giây (lệnh dán không tới terminal?); không gõ gì thêm."
    stop_run front "cell không chạy trong terminal của VS Code (không có tệp báo đã chạy sau 20 giây): lệnh dán không tới terminal, hoặc shell của terminal không chạy được nó"
    return 1
  fi
  select_dau || return 1
  if ! wait_until -i 0.2 5 test -e "$VSCODE_READY"; then
    log_error "Dừng: trình sửa dòng của cell chưa sẵn sàng sau 5 giây; không gõ gì thêm."
    stop_run front "trình sửa dòng của cell trong terminal VS Code chưa sẵn sàng"
    return 1
  fi
}

# ⌃D: the cell's line editor accepts the line; again once if the line file has not come
# (⌃D may only commit marked text, as in Ghostty).
vscode_end_line() { # [process [window title]]: VS Code unless given (WebStorm passes its own)
  stopped && return 1
  local proc="${1:-Code}" title="${2:-$VSCODE_TITLE}"
  guarded "$proc" "$title" 'tell application "System Events" to keystroke "d" using {control down}' >/dev/null || return 1
  if ! wait_until 2 test -e "$VSCODE_LINE"; then
    log_warn "$proc: dòng chưa kết thúc 2 giây sau ⌃D (⌃D chỉ chốt chữ gạch chân?), gửi lại ⌃D"
    guarded "$proc" "$title" 'tell application "System Events" to keystroke "d" using {control down}' >/dev/null || return 1
    wait_until 3 test -e "$VSCODE_LINE"
  fi
}

# The terminal half of both cells: start, type --keys, end the line; prints the line.
vscode_terminal_part() {
  vscode_start_cell || return 1
  phase "terminal-keys"
  type_keys Code "$VSCODE_TITLE" || return 1
  phase "terminal-keys-done"
  vscode_end_line || return 1
  if [[ -e "$VSCODE_LINE" ]]; then print -r -- "$(<"$VSCODE_LINE")"
  else stopped || no_result "cell của terminal không ghi tệp dòng (dòng chưa kết thúc sau ⌃D)"; fi
  return 0
}

run_vscodeterm() {
  vscode_terminal_part
  vscode_close_window
  return 0
}

# --keys2 in the editor: type_keys reads $KEYS, so it gets --keys2 under that name.
type_keys2() { local KEYS="$KEYS2" SENT_SUFFIX=2; type_keys "$@"; }
# The focus from the terminal to the empty editor, as a user moves it: a click in the window's
# editor area (so the input method hears no deactivation from this script, and no keybinding of
# VS Code or the terminal can swallow it), at 60 % of the width and 25 % of the height: right of
# the side bar, above the terminal panel; then ⌘1, "focus first editor group", for a click that
# landed elsewhere. Nothing is typed or selected to check it: the editor's read-back after the
# keys shows where they went.
vscode_focus_editor() {
  stopped && return 1
  guarded Code "$VSCODE_TITLE" 'tell application "System Events" to tell process "Code"
    set w to value of attribute "AXFocusedWindow"
    set {x, y} to position of w
    set {sw, sh} to size of w
    click at {x + sw * 0.6, y + sh * 0.25}
  end tell' >/dev/null || return 1
  # Fixed: the focus change shows nowhere readable (VS Code is an Electron page).
  sleep 0.5
  guarded Code "$VSCODE_TITLE" 'tell application "System Events" to keystroke "1" using {command down}' >/dev/null || return 1
  sleep 0.5  # Fixed: time for VS Code to move the focus
  return 0
}

# vscodeswitch prints the terminal's line; the editor's text goes to VSCODE_EDITOR_TEXT.
run_vscodeswitch() {
  rm -f "$VSCODE_EDITOR_TEXT"
  if vscode_terminal_part && vscode_focus_editor; then
    phase "editor-focus"
    if type_keys2 Code "$VSCODE_TITLE"; then
      phase "editor-keys-done"
      copy_all Code "$VSCODE_TITLE" > "$VSCODE_EDITOR_TEXT"
      # Empty, so closing asks nothing (if it still does, the window is closed with
      # "Don't Save").
      stopped || guarded Code "$VSCODE_TITLE" 'tell application "System Events"
        keystroke "a" using {command down}
        delay 0.1
        key code 51
      end tell' >/dev/null
    fi
  fi
  vscode_close_window
  return 0
}

# --- WebStorm (webstorm, webstormterm) ---------------------------------------------------
# What runs, how the window is found, which settings files are touched: the leading comment
# ("WebStorm"). `webstorm --temp-project <file>` opens the file in a new window of a temporary
# project of its own, whether or not the IDE is running (CommandLineProcessor and
# PlatformProjectOpenProcessor, intellij-community branch 263: a temporary project is always
# a new frame, and its folder is marked trusted by the IDE itself).
WS_BUNDLE_ID=com.jetbrains.WebStorm
WS_APP=""
for _d in "$HOME/Applications/WebStorm.app" /Applications/WebStorm.app; do
  [[ -x "$_d/Contents/MacOS/webstorm" ]] && { WS_APP="$_d"; break; }
done
unset _d
WS_PROC=webstorm   # the executable's name, as for sublime_text; ws_proc_resolve asks System Events once it runs
WS_EDITOR_FILE=dau-selftest-webstorm.txt
WS_TERM_FILE=dau-selftest-webstormterm.txt
WS_LAUNCHED_FILE="$WORK/ws.launched"   # exists when this run launched the IDE
WS_PROC_FILE="$WORK/ws.proc"           # the process name, for cleanup (a subshell ran the cell)
WS_TITLES_FILE="$WORK/ws.titles"       # the window titles (file names) this run opened
WS_START_MARK="$WORK/ws.start"         # temporary folders newer than this are this run's
WS_BACKUP="$WORK/ws-backup"            # options/ of the IDE's settings folder, before the run

# The IDE's settings folder, from product-info.json (dataDirectoryName); status 1 if unknown.
ws_settings_dir() {
  local name
  [[ -n "$WS_APP" ]] || return 1
  name="$(plutil -extract dataDirectoryName raw -o - "$WS_APP/Contents/Resources/product-info.json" 2>/dev/null)" || return 1
  [[ -n "$name" ]] || return 1
  print -r -- "$HOME/Library/Application Support/JetBrains/$name"
}
ws_running() {
  [[ "$(osascript -e "tell application \"System Events\" to count (processes whose bundle identifier is \"$WS_BUNDLE_ID\")" 2>/dev/null)" == [1-9]* ]]
}
ws_gone() { ! ws_running; }
# The process name System Events knows the IDE by (read once it runs; the default stays if not).
ws_proc_resolve() {
  local n
  n="$(osascript -e "tell application \"System Events\" to get name of first process whose bundle identifier is \"$WS_BUNDLE_ID\"" 2>/dev/null)"
  [[ -n "$n" ]] && { WS_PROC="$n"; print -r -- "$n" > "$WS_PROC_FILE"; }
  return 0
}
# One line: version, and the terminal engine read (read only) from options/terminal.xml.
# The setting is written only when it is not the default, which the source says is REWORKED.
ws_engine_line() {
  local dir v ver
  ver="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$WS_APP/Contents/Info.plist" 2>/dev/null) (build $(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$WS_APP/Contents/Info.plist" 2>/dev/null))"
  dir="$(ws_settings_dir)" || { print -r -- "WebStorm $ver; terminal engine: unknown (settings folder not found)"; return 0; }
  v="$(sed -n 's/.*name="terminalEngine" value="\([A-Z_]*\)".*/\1/p' "$dir/options/terminal.xml" 2>/dev/null | head -1)"
  if [[ -n "$v" ]]; then
    print -r -- "WebStorm $ver; terminal engine: $v (options/terminal.xml)"
  else
    print -r -- "WebStorm $ver; terminal engine: not set in options/terminal.xml, so the IDE's default, REWORKED according to the source of branch 263 (not seen on screen)"
  fi
}
# Copies options/ before the run touches anything (once per run).
ws_snapshot() {
  local dir
  [[ -d "$WS_BACKUP" ]] && return 0
  dir="$(ws_settings_dir)" || return 0
  [[ -d "$dir/options" ]] || return 0
  mkdir -p "$WS_BACKUP" && cp -Rp "$dir/options" "$WS_BACKUP/options" && print -r -- "$dir" > "$WS_BACKUP/dir"
}
ws_raise() { # window title substring
  osascript -e "tell application \"System Events\" to tell process \"$WS_PROC\"
    set frontmost to true
    perform action \"AXRaise\" of (first window whose name contains \"$1\")
  end tell" >/dev/null 2>&1
}
ws_title_present() { [[ "$(window_names "$WS_PROC")" == *"$1"* ]]; }
# Opens the file $1 (a name; the file is created empty in this run's folder) in a temporary
# project window and waits (120 s at most; a cold start takes a while) until that window is the
# focused one. Nothing but the window's title is trusted: a dialog in front, or no window, stops
# the run with the reason (status 1), and no key is sent.
ws_open_file() {
  local title="$1" file="$WORK/$1" i names fw
  if [[ -z "$WS_APP" ]]; then
    log_error "Dừng: không thấy WebStorm.app trong ~/Applications hay /Applications; không gửi phím."
    stop_run front "không có WebStorm.app trong ~/Applications hay /Applications"
    return 1
  fi
  : > "$file"
  [[ -e "$WS_START_MARK" ]] || : > "$WS_START_MARK"
  ws_snapshot
  print -r -- "$title" >> "$WS_TITLES_FILE"
  # Launched by this run only if it was not running when the first cell started.
  if [[ ! -e "$WS_LAUNCHED_FILE" && ! -e "$WORK/ws.seen-running" ]]; then
    if ws_running; then : > "$WORK/ws.seen-running"; else : > "$WS_LAUNCHED_FILE"; fi
  fi
  # The launcher hands the arguments to the running IDE and exits, or becomes the IDE; either
  # way the script does not wait for it.
  "$WS_APP/Contents/MacOS/webstorm" --temp-project "$file" </dev/null >/dev/null 2>&1 &!
  for i in {1..240}; do
    ws_proc_resolve
    if ws_title_present "$title"; then
      ws_raise "$title"
      front_ok "$WS_PROC" "$title" && return 0
    fi
    sleep 0.5  # Poll step of this bounded loop
  done
  names="$(window_names "$WS_PROC")"
  fw="$(osascript -e "tell application \"System Events\" to get name of (value of attribute \"AXFocusedWindow\" of process \"$WS_PROC\")" 2>&1)"
  log_error "Dừng: sau 120 giây không có cửa sổ \"$title\" của WebStorm đang nhận phím (cửa sổ nhận phím: \"${fw:-không đọc được}\"; các cửa sổ: ${names:-không có}); không gửi phím."
  stop_run front "cửa sổ WebStorm của lượt này (\"$title\") không thành cửa sổ nhận phím sau 120 giây; cửa sổ nhận phím: \"${fw:-không đọc được}\" (một hộp thoại?)"
  return 1
}
# Closes this run's window (by its title) with its close button, no key; says so if it stays.
ws_close_window() { # window title
  local i
  ws_title_present "$1" || return 0
  osascript -e "tell application \"System Events\" to tell process \"$WS_PROC\" to click (first button of (first window whose name contains \"$1\") whose subrole is \"AXCloseButton\")" >/dev/null 2>&1
  for i in {1..20}; do
    ws_title_present "$1" || return 0
    sleep 0.5  # Poll step of this bounded loop (20 × 0.5 s)
  done
  log_warn "Còn cửa sổ WebStorm \"$1\" của lượt này (có thể đang hỏi gì đó), đóng tay giúp"
}
# At exit, also after Ctrl-C or a stop: the cell, the windows, the IDE if this run launched it,
# the settings files (what the header says).
ws_cleanup() {
  local t dir f gone=1 changed
  [[ -s "$WS_TITLES_FILE" ]] || return 0
  [[ -s "$WS_PROC_FILE" ]] && WS_PROC="$(<"$WS_PROC_FILE")"
  vscode_stop_cell
  for t in ${(f)"$(<"$WS_TITLES_FILE")"}; do ws_close_window "$t"; done
  if [[ -e "$WS_LAUNCHED_FILE" ]]; then
    osascript -e "tell application \"$WS_APP\" to quit" >/dev/null 2>&1
    wait_until 40 ws_gone || { gone=0; log_warn "WebStorm chưa thoát sau 40 giây (có thể đang hỏi xác nhận): thoát tay giúp (không Force Quit); script không khôi phục tệp cài đặt khi IDE còn chạy."; }
  else
    gone=0
  fi
  # Temporary folders of this run's projects: only once their windows are gone.
  local still=0
  for t in ${(f)"$(<"$WS_TITLES_FILE")"}; do ws_title_present "$t" && still=1; done
  (( still )) || find "${TMPDIR:-/tmp}" -maxdepth 1 -type d -name 'dau-selftest-webstorm*' -newer "$WS_START_MARK" -exec rm -rf {} + 2>/dev/null
  [[ -s "$WS_BACKUP/dir" ]] || return 0
  dir="$(<"$WS_BACKUP/dir")"
  if (( gone )); then
    for f in trusted-paths.xml recentProjects.xml; do
      if [[ -e "$WS_BACKUP/options/$f" ]]; then cp -p "$WS_BACKUP/options/$f" "$dir/options/$f"; else rm -f "$dir/options/$f"; fi
    done
    log_detail "WebStorm: trusted-paths.xml và recentProjects.xml đã trả về như trước lượt chạy"
    changed="$(diff -rq "$WS_BACKUP/options" "$dir/options" 2>/dev/null | sed -e 's|.*/options/||' -e 's| differ$||' -e 's|^Only in .*: ||' | tr '\n' ' ')"
    [[ -z "$changed" ]] || log_warn "WebStorm đã đổi thêm trong options/ (không khôi phục): $changed"
  else
    changed="$(diff -rq "$WS_BACKUP/options" "$dir/options" 2>/dev/null | sed -e 's|.*/options/||' -e 's| differ$||' -e 's|^Only in .*: ||' | tr '\n' ' ')"
    [[ -z "$changed" ]] || log_warn "WebStorm đang chạy nên script không sửa tệp cài đặt của nó; trong options/ đã khác lúc đầu (có thể do lượt này): $changed"
  fi
}

run_webstorm() {
  local title="$WS_EDITOR_FILE"
  # Fixed: the editor takes the keyboard focus a moment after the window shows; nothing common to poll.
  if ws_open_file "$title" && sleep 2 && select_dau; then
    if type_keys "$WS_PROC" "$title"; then
      shot_window "$WS_PROC" webstorm
      copy_all "$WS_PROC" "$title"
      # Emptied, as the other editor cells do (the IDE saves this run's own file by itself).
      stopped || guarded "$WS_PROC" "$title" 'tell application "System Events"
        keystroke "a" using {command down}
        delay 0.1
        key code 51
        delay 0.2
      end tell' >/dev/null
    fi
  fi
  ws_close_window "$title"
  return 0
}

# The terminal half: the file opened (the IDE is up), then
# ⌥F12 opens the Terminal tool window and the cell is pasted, as vscode_start_cell does it.
ws_terminal_part() {
  local title="$WS_TERM_FILE" engine
  rm -f "$VSCODE_RAW" "$VSCODE_LINE" "$VSCODE_STARTED" "$VSCODE_READY" "$VSCODE_PHASES"
  vscode_cell > "$VSCODE_CELL"
  ws_open_file "$title" || return 1
  engine="$(ws_engine_line)"
  log_detail "$engine" >&2
  [[ -n "$SAVE_DIR" ]] && print -r -- "$engine" > "$SAVE_DIR/webstormterm.engine"
  # ⌥F12 is "Terminal" in the macOS keymaps (the user's keymap inherits it and does not change it).
  guarded "$WS_PROC" "$title" 'tell application "System Events" to key code 111 using {option down}' >/dev/null || return 1
  # Fixed: the terminal's shell starts after the tool window shows (as in vscode_start_cell).
  sleep 3
  shot_window "$WS_PROC" webstormterm-1-before-paste
  print -rn -- " /bin/zsh -f ${(qq)VSCODE_CELL} ${(qq)VSCODE_RAW} ${(qq)VSCODE_LINE} ${(qq)VSCODE_STARTED} ${(qq)VSCODE_READY}" | pbcopy
  guarded "$WS_PROC" "$title" 'tell application "System Events" to keystroke "v" using {command down}' >/dev/null || return 1
  # Fixed: lets the terminal take the paste before Return; nothing to read.
  sleep 0.3
  guarded "$WS_PROC" "$title" 'tell application "System Events" to key code 36' >/dev/null || return 1
  # Fixed: lets the terminal draw the line for the picture
  sleep 1; shot_window "$WS_PROC" webstormterm-2-after-paste
  if ! wait_until -i 0.3 20 test -e "$VSCODE_STARTED"; then
    log_error "Dừng: cell không chạy trong terminal của WebStorm sau 20 giây (⌥F12 không mở terminal? lệnh dán không tới terminal?); không gõ gì thêm."
    stop_run front "cell không chạy trong terminal của WebStorm (không có tệp báo đã chạy sau 20 giây): ⌥F12 không mở terminal, hoặc lệnh dán không tới terminal"
    return 1
  fi
  select_dau || return 1
  if ! wait_until -i 0.2 5 test -e "$VSCODE_READY"; then
    log_error "Dừng: trình sửa dòng của cell chưa sẵn sàng sau 5 giây; không gõ gì thêm."
    stop_run front "trình sửa dòng của cell trong terminal WebStorm chưa sẵn sàng"
    return 1
  fi
  phase "terminal-keys"
  type_keys "$WS_PROC" "$title" || return 1
  phase "terminal-keys-done"
  shot_window "$WS_PROC" webstormterm
  vscode_end_line "$WS_PROC" "$title" || return 1
  [[ -e "$VSCODE_LINE" ]] && print -r -- "$(<"$VSCODE_LINE")"
  return 0
}
run_webstormterm() {
  ws_terminal_part
  # The cell first (it may still hold the terminal after a stop), then the window.
  vscode_stop_cell
  ws_close_window "$WS_TERM_FILE"
  return 0
}

# The prompt box of the "Cursor Agents" window of Cursor (one app, one process, two kinds of
# window: this one and the IDE windows; the agent prompt box exists in both, run_cursorchat).
# ⌘N starts a new agent with an empty
# prompt; a prompt that is not empty (the user's draft) stops the run before anything is
# typed. Return is never sent: nothing goes to an agent. The prompt is emptied at the end.
run_cursoragents() {
  open -a Cursor
  osascript -e 'tell application "System Events" to tell process "Cursor"
    set frontmost to true
    perform action "AXRaise" of (first window whose name is "Cursor Agents")
  end tell' >/dev/null 2>&1
  wait_until -i 0.3 15 front_ok Cursor "Cursor Agents"
  guarded Cursor "Cursor Agents" 'tell application "System Events" to keystroke "n" using {command down}' \
    >/dev/null || return 0
  sleep 0.5  # Fixed: time for Cursor to open the new draft; read back next
  local draft
  draft="$(COPY_ALLOW_EMPTY=1 copy_all Cursor "Cursor Agents")"
  if [[ -n "$draft" ]]; then
    log_error "Dừng: ô nhập của Cursor Agents không trống — không gõ gì"
    stop_run front "ô nhập của Cursor Agents không trống"
    return 0
  fi
  select_dau; type_keys Cursor "Cursor Agents"
  copy_all Cursor "Cursor Agents"
  guarded Cursor "Cursor Agents" 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.1
    key code 51
  end tell' >/dev/null
}

# The message box of Antigravity 2.x (an Electron agent app: one window, "Antigravity", no
# editor of its own). Seen in Antigravity 2.33.0: ⌘N starts a new conversation
# and moves the focus into the box, the focused element is AXTextArea "Message input".
# A box that is not empty (a draft) stops the run before anything is typed. Return is never
# sent: nothing goes to an agent. The box is emptied at the end.
ag_focus() {
  osascript -e 'tell application "System Events" to tell process "Antigravity" to set value of attribute "AXManualAccessibility" to true' >/dev/null 2>&1
  [[ "$(osascript -e 'tell application "System Events" to tell process "Antigravity" to get {role, description} of (value of attribute "AXFocusedUIElement")' 2>/dev/null)" == "AXTextArea, Message input" ]]
}
run_antigravity() {
  open -a Antigravity
  osascript -e 'tell application "System Events" to tell process "Antigravity"
    set frontmost to true
    perform action "AXRaise" of (first window whose name is "Antigravity")
  end tell' >/dev/null 2>&1
  wait_until -i 0.3 15 front_ok Antigravity Antigravity
  guarded Antigravity Antigravity 'tell application "System Events" to keystroke "n" using {command down}' \
    >/dev/null || return 0
  if ! wait_until 5 ag_focus; then
    log_error "Dừng: focus của Antigravity không ở ô Message input sau ⌘N — không gõ gì"
    stop_run front "focus của Antigravity không ở ô Message input"
    return 0
  fi
  local draft
  draft="$(COPY_ALLOW_EMPTY=1 copy_all Antigravity Antigravity)"
  if [[ -n "$draft" ]]; then
    log_error "Dừng: ô nhập của Antigravity không trống — không gõ gì"
    stop_run front "ô nhập của Antigravity không trống"
    return 0
  fi
  select_dau; type_keys Antigravity Antigravity
  copy_all Antigravity Antigravity
  guarded Antigravity Antigravity 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.1
    key code 51
  end tell' >/dev/null
}

# The same prompt box in the IDE window. Cursor is one app and one process with two kinds
# of window: the "Cursor Agents" window (run_cursoragents) and IDE windows (run_cursor opens
# one with `cursor --new-window <file>`). Observed on Cursor 3.30.14: ⌘L in an IDE window
# opens a "New Agent" tab on the left of the window, with the same prompt box (placeholder
# "Plan, Build, / for skills, @ for context") and the editor pushed to the right. That is
# where IDE users write to the agent, and it is the cell this one measures.
# Steps: the IDE window on an empty file of this run (raised, as Cursor may keep the agents
# window focused); ⌘L through the guard, so the key only goes to that window; then the
# focus must be in the prompt box before anything is typed (Accessibility: the focused
# element is the prompt, role AXTextArea, description "Prompt"); a box that is not empty
# (a draft) stops the run. Return is never sent: nothing goes to an agent. At the end the
# box is emptied, the agent tab closed with ⌘W, and the window closed without saving (the
# file is this run's own and empty).
# Seen in Cursor 3.30.14: ⌘L moves the focus into the box by itself, and the
# focused element is AXTextArea "Prompt"; the placeholder is not exposed through
# AXPlaceholderValue, AXDescription, AXTitle or AXValue. Not checked yet: that ⌘A ⌘C in the
# box puts its text on the clipboard; that the window title stays the file's name while the
# agent tab is in front.
# Status 0 when the focused element of Cursor is the agent prompt box.
cursor_chat_focus() {
  local out
  # Electron builds its accessibility tree only when asked: without AXManualAccessibility
  # the process has no focused element at all (seen). Setting it lasts for this
  # Cursor process only.
  osascript -e 'tell application "System Events" to tell process "Cursor" to set value of attribute "AXManualAccessibility" to true' >/dev/null 2>&1
  out="$(osascript -e 'tell application "System Events" to tell process "Cursor" to get {role, description} of (value of attribute "AXFocusedUIElement")' 2>/dev/null)"
  [[ "$out" == "AXTextArea, Prompt" ]]
}
run_cursorchat() {
  local file="$WORK/dau-selftest.txt" draft
  open_editor_window Cursor /Applications/Cursor.app/Contents/Resources/app/bin/cursor "$file"
  # The window takes a moment to load after it is in front: a ⌘L sent at once was lost
  # three times out of three, after 3 s it opened the agent tab.
  osascript -e 'tell application "System Events" to tell process "Cursor" to set value of attribute "AXManualAccessibility" to true' >/dev/null 2>&1
  sleep 3
  guarded Cursor dau-selftest 'tell application "System Events" to keystroke "l" using {command down}' \
    >/dev/null || { cursorchat_close; return 0; }
  if ! wait_until -i 0.3 10 cursor_chat_focus; then
    log_error "Dừng: focus của Cursor không nằm trong ô nhập của agent (phần tử focus không phải ô \"Prompt\") — không gõ gì"
    stop_run front "focus không nằm trong ô nhập agent của cửa sổ IDE Cursor, hoặc ô không trống"
    cursorchat_close
    return 0
  fi
  draft="$(COPY_ALLOW_EMPTY=1 copy_all Cursor dau-selftest)"
  if [[ -n "$draft" ]]; then
    log_error "Dừng: ô nhập agent của Cursor không trống — không gõ gì"
    stop_run front "ô nhập agent của cửa sổ IDE Cursor không trống"
    cursorchat_close
    return 0
  fi
  select_dau; type_keys Cursor dau-selftest
  copy_all Cursor dau-selftest
  cursorchat_close
}
# Empties the box, closes the agent tab, then the window without saving. The keys go
# through the guard; if the guard refuses (the window is not the front one), nothing is
# sent and the window is left for the user to close.
cursorchat_close() {
  guarded Cursor dau-selftest 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.1
    key code 51
    delay 0.2
    keystroke "w" using {command down}
    delay 0.5
  end tell' >/dev/null
  osascript -e 'tell application "System Events" to tell process "Cursor" to click (first button of (first window whose name contains "dau-selftest") whose subrole is "AXCloseButton")' >/dev/null 2>&1
}


# Telegram (the native macOS app, process "Telegram", not Telegram Desktop): the message box of
# the "Saved Messages" chat. Nothing is sent: Return goes to Telegram once, in its Quick Search
# field (⌘K) to open the chat, and only after the focus has been seen to move to another element
# than the one that had it; it never goes to a message box. The box is emptied at the end.
# A Telegram that was running before the run is left running; one the run opened is quit.
# Assumptions, none seen running yet (the app's code is not readable, and its menus say only
# "Quick Search ⌘K" and "Global Search ⌘F"):
#   - `open -a` on a running Telegram that has no window (menu bar only) brings the window back;
#   - ⌘K opens a search field that takes the focus, and pasting "Saved Messages" into it then
#     Return opens that chat, whose message box takes the focus (an AXTextArea);
#   - the chat title is exposed as an AXStaticText "Saved Messages" in the right part of the
#     window (the chat list is on the left, so a row of that name does not count), which needs
#     the app in English; ⌘A ⌘C in the box puts its text on the clipboard.
# When a check fails the run stops and prints the focused element and the static texts it saw
# (to stderr: stdout of a cell is the text read back).
TG_QUERY="Saved Messages"
tg_running() { pgrep -x Telegram >/dev/null; }
tg_gone() { ! tg_running; }
tg_has_window() { [[ "$(osascript -e 'tell application "System Events" to count windows of process "Telegram"' 2>/dev/null)" == <1-> ]]; }
# "role|position|size" of the focused element, "" when there is none.
tg_focus_id() {
  osascript -e 'tell application "System Events" to tell process "Telegram"
    set f to value of attribute "AXFocusedUIElement"
    return (role of f as text) & "|" & (position of f as text) & "|" & (size of f as text)
  end tell' 2>/dev/null
}
tg_focus_changed() { local now; now="$(tg_focus_id)"; [[ -n "$now" && "$now" != "$1" ]]; }
tg_focus_value() {
  osascript -e 'tell application "System Events" to tell process "Telegram"
    set f to value of attribute "AXFocusedUIElement"
    try
      return value of f as text
    on error
      return ""
    end try
  end tell' 2>/dev/null
}
tg_focus_in_box() { [[ "$(tg_focus_id)" == AXTextArea\|* ]]; }
tg_pasted() { [[ "$(tg_focus_value)" == "$TG_QUERY" ]]; }
# Lines "x|y|window width|text" of the static texts of the focused window, x and y relative
# to the window. `entire contents` can take a few seconds on a long chat list.
tg_texts() {
  osascript <<'OSA' 2>/dev/null
tell application "System Events" to tell process "Telegram"
  try
    set w to value of attribute "AXFocusedWindow"
  on error
    set w to window 1
  end try
  set wp to position of w
  set ww to item 1 of (size of w)
  set out to ""
  repeat with e in (entire contents of w)
    try
      if role of e is "AXStaticText" then
        set t to value of e as text
        set p to position of e
        set out to out & ((item 1 of p) - (item 1 of wp)) & "|" & ((item 2 of p) - (item 2 of wp)) & "|" & ww & "|" & t & linefeed
      end if
    end try
  end repeat
  return out
end tell
OSA
}
tg_quit() { # 1 when this run opened Telegram
  (( ${1:-0} )) || return 0
  osascript -e 'tell application id "ru.keepcoder.Telegram" to quit' >/dev/null 2>&1
  wait_until 8 tg_gone || log_warn "Telegram chưa thoát (quyền Automation cho Telegram?), thoát tay giúp"
}
# Stops the run with reason $1, after saying where the focus was and what texts the window
# showed (to adjust this cell on the first run), and quits Telegram if $2 is 1.
tg_stop() { # reason launched
  local l
  log_error "Dừng: $1 — không gõ gì"
  log_hint "phần tử focus (vai trò|vị trí|cỡ): $(tg_focus_id)"
  tg_texts | head -40 | while IFS= read -r l; do log_hint "chữ tĩnh (x|y|rộng cửa sổ|chữ): $l"; done
  stop_run front "$1"
  tg_quit "$2"
}
tg_key() { # AppleScript statement for System Events; sent only if the guard passes
  guarded Telegram "" "tell application \"System Events\" to $1" >/dev/null
}
run_telegram() {
  local launched=1 before draft
  tg_running && launched=0
  open -a Telegram
  if ! wait_until -i 0.3 15 tg_has_window || ! wait_until -i 0.3 15 front_ok Telegram; then
    tg_stop "Telegram không có cửa sổ ở phía trước (đang chạy trên thanh menu mà không mở lại cửa sổ?)" $launched
    return 0
  fi
  before="$(tg_focus_id)"
  tg_key 'keystroke "k" using {command down}' || { tg_quit $launched; return 0; }
  # Nothing is pasted until the focus has left the element it was in: if ⌘K did nothing the
  # focus may be in a message box, where the paste and the Return would go to a chat.
  if ! wait_until -i 0.2 5 tg_focus_changed "$before"; then
    tg_stop "⌘K không chuyển focus sang ô tìm kiếm" $launched
    return 0
  fi
  printf '%s' "$TG_QUERY" | pbcopy
  tg_key 'keystroke "v" using {command down}' || { tg_quit $launched; return 0; }
  if ! wait_until -i 0.2 3 tg_pasted; then
    tg_stop "ô tìm kiếm không có chữ \"$TG_QUERY\" sau khi dán (xem phần tử focus ở dưới)" $launched
    return 0
  fi
  # The results arrive asynchronously and nothing here tells when the list is complete.
  sleep 1
  tg_key 'key code 36' || { tg_quit $launched; return 0; }
  if ! wait_until -i 0.3 10 tg_focus_in_box; then
    tg_stop "sau Return, focus không nằm trong ô soạn tin (vai trò AXTextArea)" $launched
    return 0
  fi
  # The chat's title is not checked: Telegram 13.1.0 exposes no text in the chat header to
  # Accessibility (seen: no element of the window holds "Saved Messages" as value
  # or description, and nothing at all in the header area), while the window, after Quick
  # Search's first result, showed Saved Messages. What keeps the user's chats safe is the
  # rest: Return is never sent in the message box, a box holding a draft is left alone, and
  # the box is emptied and checked empty at the end.
  draft="$(COPY_ALLOW_EMPTY=1 copy_all Telegram)"
  if [[ -n "$draft" ]]; then
    tg_stop "ô soạn tin của \"$TG_QUERY\" đã có bản nháp (không đụng tới)" $launched
    return 0
  fi
  select_dau
  if ! tg_focus_in_box; then
    tg_stop "sau khi chọn Dấu, focus không còn trong ô soạn tin" $launched
    return 0
  fi
  type_keys Telegram
  copy_all Telegram
  # Empties the box (⌘A ⌫); never Return. The delay between the keys stays fixed: pacing.
  guarded Telegram "" 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.1
    key code 51
  end tell' >/dev/null
  [[ -z "$(tg_focus_value)" ]] || log_warn "Ô soạn tin của $TG_QUERY có thể chưa trống: kiểm tra và xoá tay (không gửi)"
  tg_quit $launched
}

# Sets $win to Terminal's front window, if it has one.
terminal_front_window() {
  win="$(osascript -e 'tell application "Terminal" to if (count of windows) > 0 then return id of front window' 2>/dev/null)"
  [[ -n "$win" ]]
}
# The non-blank text of Terminal window $1 (empty while the shell has printed nothing).
terminal_text() {
  local text
  text="$(osascript -e "tell application \"Terminal\" to get contents of selected tab of window id $1" 2>/dev/null)"
  [[ "$text" == *[^[:space:]]* ]] && print -r -- "$text"
}

run_terminal() {
  # Remember the window used here: it is the only one read and closed. When Terminal is
  # not running, launching it opens its startup window, and `do script ""` would open a
  # second one that is the only one closed, leaving the startup window behind. So a
  # Terminal launched here types into its startup window instead.
  local running
  win=""
  running="$(osascript -e 'application "Terminal" is running')"
  if [[ "$running" == false ]]; then
    osascript -e 'tell application "Terminal" to activate' >/dev/null \
      || { no_result "Terminal không mở được (activate lỗi, quyền Automation?)"; return 0; }
    wait_until 5 terminal_front_window
  fi
  # Already running, or set to open no window at launch: a new window of our own.
  [[ -n "$win" ]] || win="$(osascript -e 'tell application "Terminal"' -e 'activate' -e 'do script ""' \
    -e 'return id of front window' -e 'end tell')" \
    || { no_result "Terminal không mở được cửa sổ mới (do script lỗi, quyền Automation?)"; return 0; }
  if [[ -n "$TERMINAL_COMMAND" ]]; then
    # Wait for the default shell first: a command typed before it reads input is lost.
    local shown
    shown="$(wait_settled 8 3 terminal_text "$win")"
    osascript - "$TERMINAL_COMMAND" "$win" <<'OSA' >/dev/null \
      || { no_result "Terminal không chạy được --terminal-command (do script lỗi)"; return 0; }
on run argv
  tell application "Terminal" to do script (item 1 of argv) in window id ((item 2 of argv) as integer)
end run
OSA
    # The command's shell is up once the window shows more than before and stops changing.
    terminal_changed() { [[ "$(terminal_text "$win")" != "$shown" ]]; }
    wait_until 8 terminal_changed \
      || { no_result "cửa sổ Terminal không đổi sau --terminal-command trong 8 giây"; return 0; }
  fi
  # Wait for the shell prompt: keys sent before the shell is ready (a slow zsh theme
  # takes ~3 s) are lost and never reach the input method. Ready: the window shows some
  # text and it stays the same on 3 reads (a theme may redraw its prompt). Not settled in
  # time: typing goes on and the comparison reports lost keys.
  wait_settled 8 3 terminal_text "$win" >/dev/null
  select_dau; type_keys Terminal
  # The keys sit after the prompt on its last line, or on its last rows when they wrap
  # (long --keys): print the last non-blank rows joined, the caller compares by suffix.
  # Under 60 characters, one row; longer, enough rows for the text plus a prompt
  # of up to one row at the 80 columns of a new window of the default profile.
  local rows=1
  (( ${#EXPECT} < 60 )) || rows=$(( 2 + ${#EXPECT} / 80 ))
  osascript -e "tell application \"Terminal\" to get contents of selected tab of window id $win" \
    | grep -v '^[[:space:]]*$' | tail -$rows | tr -d '\n'
  # ⌃U clears the line; never Return. Then close that window (only the shell runs in it).
  guarded Terminal "" 'tell application "System Events" to keystroke "u" using {control down}' >/dev/null
  # Fixed: lets the shell take ⌃U before its window closes; nothing read in between.
  sleep 0.2
  osascript -e "tell application \"Terminal\" to close window id $win" >/dev/null 2>&1
}

# Sublime Text (System Events process "sublime_text"): an empty file of this run in a new
# window of its own (`subl -n`), so ⌘W and the save prompt only ever concern this file.
# Read with ⌘A ⌘C, not by saving and reading the file back: an unregistered copy may ask
# to buy a license after a save, a dialog the script must not answer for the user.
SUBLIME_PROC=sublime_text
SUBLIME_CLI="/Applications/Sublime Text.app/Contents/SharedSupport/bin/subl"
SELFTEST_TITLE=dau-selftest
# Status 0 when this run's Sublime window is the focused one; if not, raises it (it can
# open behind another window of the app).
sublime_front() {
  front_ok "$SUBLIME_PROC" "$SELFTEST_TITLE" && return 0
  osascript -e "tell application \"System Events\" to tell process \"$SUBLIME_PROC\"
    set frontmost to true
    perform action \"AXRaise\" of (first window whose name contains \"$SELFTEST_TITLE\")
  end tell" >/dev/null 2>&1
  return 1
}
sublime_closed() { [[ "$(window_names "$SUBLIME_PROC")" != *"$SELFTEST_TITLE"* ]]; }
run_sublime() {
  local file="$WORK/$SELFTEST_TITLE.txt"
  : > "$file"
  "$SUBLIME_CLI" -n "$file" >/dev/null 2>&1
  # Not there in time: type_keys's guard reports it and stops the run.
  wait_until -i 0.5 15 sublime_front
  select_dau; type_keys "$SUBLIME_PROC" "$SELFTEST_TITLE"
  copy_all "$SUBLIME_PROC" "$SELFTEST_TITLE"
  # Why revert and not answer the prompt: the typed text makes the buffer dirty, and ⌘W on a
  # dirty buffer opens a save dialog whose button has to be found by its English label and
  # that has been left open twice. Reverting to the empty file on disk makes the buffer clean,
  # so ⌘W never asks. `subl --command` acts on the focused window, so it runs only while
  # this run's window is the focused one (front_ok checks its title); otherwise nothing runs
  # and the user's windows are never touched.
  front_ok "$SUBLIME_PROC" "$SELFTEST_TITLE" && "$SUBLIME_CLI" --background --command revert >/dev/null 2>&1
  sleep 0.5
  # ⌘W on this tab (the guard checks its title). Its window closes with its last tab
  # (close_windows_when_empty, on by default on macOS).
  guarded "$SUBLIME_PROC" "$SELFTEST_TITLE" \
    'tell application "System Events" to keystroke "w" using {command down}' >/dev/null || return 0
  wait_until 5 sublime_closed
  sublime_closed || log_warn "Còn tab \"$SELFTEST_TITLE\" của Sublime Text (có thể còn hộp thoại lưu), đóng tay giúp (Don't Save)"
}

# An editor with its own text engine (Zed, Xcode), opened by its command-line tool on an
# empty file of this run, in a window of its own: $1 the System Events process, the rest
# the command that opens a file (the file is appended). After the text is read back the
# file is emptied and saved (it is this run's own file), so ⌘W closes it without asking.
editor_front() { # process
  front_ok "$1" "$SELFTEST_TITLE" && return 0
  osascript -e "tell application \"System Events\" to tell process \"$1\"
    set frontmost to true
    perform action \"AXRaise\" of (first window whose name contains \"$SELFTEST_TITLE\")
  end tell" >/dev/null 2>&1
  return 1
}
editor_closed() { [[ "$(window_names "$1")" != *"$SELFTEST_TITLE"* ]]; }
cli_editor() { # process command...
  local proc="$1"; shift
  local file="$WORK/$SELFTEST_TITLE.txt"
  : > "$file"
  "$@" "$file" >/dev/null 2>&1
  # Not there in time: type_keys's guard reports it and stops the run.
  # An app started by the command can drop the file while it restores its own windows
  # (Xcode at launch: the welcome window and the last project, no file): ask again.
  local i
  for i in {1..60}; do
    editor_front "$proc" && break
    (( i % 10 == 0 )) && "$@" "$file" >/dev/null 2>&1
    sleep 0.5
  done
  select_dau; type_keys "$proc" "$SELFTEST_TITLE"
  copy_all "$proc" "$SELFTEST_TITLE"
  # The delays between the keys stay fixed: pacing, nothing read in between.
  guarded "$proc" "$SELFTEST_TITLE" 'tell application "System Events"
    keystroke "a" using {command down}
    delay 0.1
    key code 51
    delay 0.2
    keystroke "s" using {command down}
    delay 0.5
    keystroke "w" using {command down}
  end tell' >/dev/null || return 0
  # Zed closes the tab but keeps the window, named after the file it was opened on.
  # Closed one at a time: the list of windows shrinks with each click.
  wait_until 3 editor_closed "$proc" || osascript -e "tell application \"System Events\" to tell process \"$proc\"
    repeat 5 times
      if not (exists (first window whose name contains \"$SELFTEST_TITLE\")) then exit repeat
      click (first button of (first window whose name contains \"$SELFTEST_TITLE\") whose subrole is \"AXCloseButton\")
      delay 0.5
    end repeat
  end tell" >/dev/null 2>&1
  wait_until 10 editor_closed "$proc"
  editor_closed "$proc" || log_warn "Còn cửa sổ \"$SELFTEST_TITLE\" của $proc, đóng tay giúp (không lưu)"
}
# Obsidian (CodeMirror in Electron), in a temporary vault of this run: the user's vaults may
# sync (iCloud), so nothing is written to them. Obsidian keeps its vault list in
# obsidian.json; it is copied, the temporary vault added and the user's vaults marked not
# open (so none of their windows opens), then the copy is put back and whatever the run
# added next to it (the vault's own settings file, snapshot and Quick Look folders) removed,
# in cleanup, also after a stop. Obsidian has to be closed while the file is changed: a
# running Obsidian is quit (normally, as from its menu). Seen in Obsidian 1.15.1:
# obsidian://open?vault=…&file=… opens the note in a window titled
# "dau-selftest - dau-selftest - Obsidian <version>" with the caret in the empty body.
OBS_DIR="$HOME/Library/Application Support/obsidian"
OBS_ID=da5e1f7e5700beef
OBS_SAVED=0
obs_gone() { ! pgrep -xq Obsidian; }
obs_quit() {
  obs_gone && return 0
  osascript -e 'tell application "Obsidian" to quit' >/dev/null 2>&1
  wait_until 10 obs_gone
}
obs_cleanup() {
  (( OBS_SAVED )) || return 0
  obs_quit || log_warn "Obsidian chưa thoát; vẫn khôi phục danh sách kho"
  cp "$WORK/obsidian.json" "$OBS_DIR/obsidian.json"
  local f
  for f in "$OBS_DIR"/*(N); do
    grep -qxF "${f:t}" "$WORK/obsidian.before" || rm -rf "$f"
  done
  OBS_SAVED=0
}
run_obsidian() {
  local vault="$WORK/$SELFTEST_TITLE" key
  [[ -f "$OBS_DIR/obsidian.json" ]] || { log_error "Dừng: không thấy $OBS_DIR/obsidian.json"; stop_run front "Obsidian chưa mở lần nào trên máy"; return 0; }
  pgrep -xq Obsidian && log_detail "Obsidian đang chạy: thoát Obsidian để thêm kho tạm"
  obs_quit || { log_error "Dừng: Obsidian không thoát"; stop_run front "Obsidian không thoát"; return 0; }
  mkdir -p "$vault"; : > "$vault/$SELFTEST_TITLE.md"
  cp "$OBS_DIR/obsidian.json" "$WORK/obsidian.json"
  ls "$OBS_DIR" > "$WORK/obsidian.before"
  OBS_SAVED=1
  for key in $(plutil -extract vaults raw "$OBS_DIR/obsidian.json" 2>/dev/null); do
    plutil -replace "vaults.$key.open" -bool false "$OBS_DIR/obsidian.json"
  done
  plutil -insert "vaults.$OBS_ID" -json "{\"path\":\"$vault\",\"ts\":${EPOCHSECONDS}000,\"open\":true}" "$OBS_DIR/obsidian.json"
  open "obsidian://open?vault=$SELFTEST_TITLE&file=$SELFTEST_TITLE"
  wait_until -i 0.5 20 editor_front Obsidian
  select_dau; type_keys Obsidian "$SELFTEST_TITLE"
  copy_all Obsidian "$SELFTEST_TITLE"
  obs_cleanup
}
# Notion (Electron, its own block editor): a new private page of this run, moved to Trash at
# the end. Its accessibility tree comes and goes (empty for minutes after a while), so the
# steps check the window title, the one thing it always reports. Seen in Notion
# 7.44.1, English UI:
# - ⌘N shows a menu (New page, New chat, …); "1" picks New page, which opens in a new tab of
#   the front window, titled "New page", in Private, the focus in its title. From a titled page,
#   a title that stays the old one means the menu did not come (Notion still loading): stop.
# - The title is pasted (the input source must not touch it), Return moves the caret into
#   the empty body, and the window title becomes the page's.
# - The page menu is the "•••" pop-up button "Actions" 24 pt from the window's right edge,
#   61 pt below its top (clicked there: the button is not always in the tree). It opens
#   with a search field focused; "Move to Trash" pasted there
#   and Return trash the page, and its tab shows the page that was open before; ⌘W closes
#   that tab, the one ⌘N opened.
notion_paste() { # text: pasted into Notion's focus through the clipboard (restored by cleanup)
  printf '%s' "$1" | LC_ALL=en_US.UTF-8 pbcopy  # pbcopy reads bytes in the locale's encoding
  guarded Notion "" 'tell application "System Events" to keystroke "v" using {command down}' >/dev/null
}
notion_title_is() { front_ok Notion "$1"; }
notion_front_title() { osascript -e 'tell application "System Events" to tell process "Notion" to get name of window 1' 2>/dev/null; }
# The language Notion shows, told apart by the name of its File menu, the only text checked
# in each language (Notion 7.43, macOS 27); prints the page menu's "Move to Trash" and the
# title of a page that has none yet.
notion_ui_text() { # trash | untitled
  local vi=0
  [[ "$(osascript -e 'tell application "System Events" to tell process "Notion" to get name of menu bar item 3 of menu bar 1' 2>/dev/null)" == "Tệp" ]] && vi=1
  case "$1:$vi" in
    trash:1) print -r -- "Chuyển vào Thùng rác" ;;
    trash:0) print -r -- "Move to Trash" ;;
    untitled:1) print -r -- "Trang mới" ;;
    untitled:0) print -r -- "New page" ;;
  esac
}
notion_trash_label() { notion_ui_text trash; }
# The window on the main display, inside it, for the run: the page menu's "•••" sits at the
# window's top right, and a window wider than the display or on another display puts it
# where the click cannot reach. NOTION_FRAME keeps the frame to put back.
NOTION_FRAME=""
notion_fit_window() {
  NOTION_FRAME="$(osascript -e 'tell application "System Events" to tell process "Notion" to get {position, size} of window 1' 2>/dev/null)"
  osascript -e 'tell application "System Events" to tell process "Notion"
    set position of window 1 to {40, 60}
    set size of window 1 to {1200, 800}
  end tell' >/dev/null 2>&1
}
notion_restore_window() {
  local f="${NOTION_FRAME//[[:space:]]/}"
  [[ "$f" =~ '^(-?[0-9]+),(-?[0-9]+),([0-9]+),([0-9]+)$' ]] || return 0
  osascript -e "tell application \"System Events\" to tell process \"Notion\"
    set position of window 1 to {$match[1], $match[2]}
    set size of window 1 to {$match[3], $match[4]}
  end tell" >/dev/null 2>&1
}
notion_trash() { # title the page has now
  local title="$1" xy
  # Only while this run's page is in front, so the click can only reach its "•••". Esc first:
  # with the text still selected after the read-back, the click did not open the menu (the
  # paste and Return then went into the page). The page bar, and its "•••", is drawn only
  # while the pointer hovers over it, hence a real pointer move before the click (Pointer.swift).
  if ! xy="$(osascript -e "tell application \"System Events\" to tell process \"Notion\"
    if not frontmost then error \"not front\"
    if name of window 1 is not \"$title\" then error \"not the page\"
    key code 53
    set {x, y} to position of window 1
    set {w, h} to size of window 1
    return ((x + w - 24) as text) & \" \" & ((y + 61) as text)
  end tell" 2>/dev/null)"; then
    log_warn "Không bấm được menu của trang Notion: trang \"$title\" còn trong mục riêng tư, xoá tay giúp"
    return 0
  fi
  sleep 0.3
  $POINTER click ${=xy}
  sleep 0.8  # Fixed: the menu fades in before its search field takes keys; nothing to read
  notion_paste "$(notion_trash_label)"
  sleep 0.8  # Fixed: the list filters as the text arrives; nothing to read
  guarded Notion "" 'tell application "System Events" to key code 36' >/dev/null
  # Trashed: the tab shows the page open before. Not: the paste and Return went into this
  # run's own page (the menu did not open), and the page is left for the user.
  if wait_until 5 eval '! notion_title_is "$title"'; then
    guarded Notion "" 'tell application "System Events" to keystroke "w" using {command down}' >/dev/null
  else
    log_warn "Trang Notion \"$title\" chưa vào Thùng rác, xoá tay giúp"
  fi
}
run_notion() {
  local before untitled
  open -a Notion
  wait_until -i 0.5 30 front_ok Notion ""
  notion_fit_window
  before="$(notion_front_title)"
  untitled="$(notion_ui_text untitled)"
  guarded Notion "" 'tell application "System Events"
    keystroke "n" using {command down}
    delay 1
    keystroke "1"
  end tell' >/dev/null || {
    # Notion lost the front after ⌘N may have run: a page that is new is in front.
    [[ "$(notion_front_title)" == "$untitled" && "$before" != "$untitled" ]] && notion_trash "$untitled"
    notion_restore_window
    return 0
  }
  # A new page is titled "Untitled" in Notion's language ("New page", "Trang mới"). From a
  # page with another title the change shows it. From an untitled page the title does not
  # change (the window title is the one thing the tree always reports, and the tab count is
  # not in it), so ⌘N is taken as done and the next step decides: the title pasted into the
  # focused field must become the window's, or the page is moved to Trash.
  local page=""
  notion_new_page() {
    page="$(notion_front_title)"
    [[ -n "$page" && ( "$page" != "$before" || "$page" == "$untitled" ) ]]
  }
  if ! wait_until 5 notion_new_page; then
    log_error "Dừng: Notion chưa mở trang mới (cửa sổ vẫn là \"$before\"); có thể Notion còn đang tải — không gõ gì"
    stop_run front "Notion chưa mở trang mới"
    notion_restore_window
    return 0
  fi
  [[ "$page" == "$untitled" ]] && sleep 1  # Fixed: a title that stays untitled gives no signal that the new tab drew
  sleep 0.5  # Fixed: the title field takes keys once the page is drawn; nothing to read
  notion_paste "$SELFTEST_TITLE"
  sleep 0.5
  # No title in the guard: the window title follows the title field as the paste lands.
  guarded Notion "" 'tell application "System Events" to key code 36' >/dev/null
  if ! wait_until 5 notion_title_is "$SELFTEST_TITLE"; then
    log_error "Dừng: trang mới của Notion không nhận tiêu đề \"$SELFTEST_TITLE\" — không gõ gì"
    stop_run front "trang mới của Notion không nhận tiêu đề"
    notion_trash "$page"
    notion_restore_window
    return 0
  fi
  select_dau; type_keys Notion "$SELFTEST_TITLE"
  copy_all Notion "$SELFTEST_TITLE"
  notion_trash "$SELFTEST_TITLE"
  notion_restore_window
}
# Zed: GPUI, its own text input, not AppKit's text system.
run_zed() { cli_editor Zed /Applications/Zed.app/Contents/MacOS/cli -n; }
# Xcode's source editor; xed opens the file in Xcode.
run_xcode() { cli_editor Xcode /usr/bin/xed; }

# Ghostty (System Events process "ghostty"). Its AppleScript cannot read a window's text,
# so the new window runs a small line editor of this run's own (the cell below) in place
# of the user's shell, through the `command` of a Ghostty surface configuration. The cell:
# - puts Ghostty's terminal in raw mode and copies every byte Ghostty writes to it, as is,
#   to the raw file (tee): DEL bytes, text sent again after a replacement, everything;
# - passes the same bytes, through a terminal of its own (script(1)), to zsh's line editor
#   (`vared` in `zsh -f`: emacs keys, none of the user's configuration). There ⌫ (DEL)
#   deletes one character, as at a zsh prompt, and the line it ends with is the result
#   compared with --expect: what a zsh prompt would hold. ⌃D is bound to accept the line,
#   so no Return is needed (keys ending with ↩ show whether Ghostty passes Return on: the
#   raw bytes then hold <0d>). Ghostty drops most keys that commit marked text (Return, ⌃C…,
#   docs/internal/research/GhosttyInput.md), so with --underline and keys that do not
#   end a word, the first ⌃D may only commit it: run_ghostty sends a second one;
# - sets the window title to dau-selftest just before the line editor reads its first
#   key: the guard waits for that title, so no key is sent before the editor is ready.
# Not used: the terminal's own line mode (`cat` in canonical mode), whose erase is not a
# zsh prompt's line editor and takes one byte unless iutf8 is set; and a named pipe in
# place of the pipe into script(1), which macOS's script refuses as its input.
# The cell ends after ⌃D; Ghostty then closes the window (wait-after-command is off by default).
GHOSTTY_PROC=ghostty
GHOSTTY_RAW="$WORK/ghostty.raw"
GHOSTTY_LINE="$WORK/ghostty.line"
GHOSTTY_CELL="$WORK/ghostty-cell.zsh"
# The cell, a zsh script: $1 raw bytes file, $2 line file, $3 window title.
ghostty_cell() {
  cat <<'CELL'
# Runs in the Ghostty window opened by scripts/selftest/typing/run.sh (run_ghostty).
export LC_ALL=en_US.UTF-8
size=(${=$(stty size </dev/tty 2>/dev/null)})
stty raw -echo </dev/tty
/usr/bin/script -q /dev/null /bin/zsh -f -c '
  (( $1 > 0 )) && stty rows $1 cols $2 2>/dev/null
  zmodload zsh/zle
  bindkey -e
  bindkey "^D" accept-line
  print -n "\e]2;$4\a"
  line=
  vared -p "dau> " line
  print -rn -- "$line" > $3
' zsh "${size[1]:-0}" "${size[2]:-0}" "$2" "$3" < <(exec /usr/bin/tee "$1" </dev/tty)
/usr/bin/pkill -P $$ -x tee
exit 0
CELL
}
# The command line Ghostty runs (with arguments, Ghostty runs it through /bin/sh -c).
ghostty_command() { print -r -- "/bin/zsh -f ${(qq)GHOSTTY_CELL} ${(qq)GHOSTTY_RAW} ${(qq)GHOSTTY_LINE} ${(qq)SELFTEST_TITLE}"; }
# A new Ghostty window running command $1; prints the window's id. The app ID is written
# out: AppleScript needs it at compile time to know Ghostty's terms.
ghostty_new_window() {
  osascript - "$1" <<'OSA'
on run argv
  tell application id "com.mitchellh.ghostty"
    activate
    set cfg to new surface configuration
    set command of cfg to (item 1 of argv)
    set w to new window with configuration cfg
    return id of w
  end tell
end run
OSA
}
ghostty_running() { [[ "$(osascript -e "application id \"$(bundle_id ghostty)\" is running" 2>/dev/null)" == true ]]; }
ghostty_window_gone() { # window id
  [[ ", $(osascript -e 'tell application id "com.mitchellh.ghostty" to get id of every window' 2>/dev/null), " != *", $1, "* ]]
}
# Status 0 when this run's Ghostty window is the focused one with the cell's title; if
# not, brings that window to the front.
ghostty_front() { # window id
  front_ok "$GHOSTTY_PROC" "$SELFTEST_TITLE" && return 0
  osascript -e "tell application id \"com.mitchellh.ghostty\" to activate window (first window whose id is \"$1\")" >/dev/null 2>&1
  return 1
}
# ⌃D: the cell's line editor accepts the line.
ghostty_end_line() {
  guarded "$GHOSTTY_PROC" "$SELFTEST_TITLE" \
    'tell application "System Events" to keystroke "d" using {control down}' >/dev/null
}
# Closes Ghostty window $1 when the cell did not end. Ghostty asks before closing a window
# whose program still runs: "Close" is clicked in that sheet of this window only.
ghostty_close() { # window id
  osascript -e "tell application id \"com.mitchellh.ghostty\" to close window (first window whose id is \"$1\")" >/dev/null 2>&1
  wait_until 3 ghostty_window_gone "$1" && return 0
  osascript - "$GHOSTTY_PROC" "$SELFTEST_TITLE" <<'OSA' >/dev/null 2>&1
on run argv
  tell application "System Events" to tell process (item 1 of argv)
    repeat with w in windows
      if name of w contains (item 2 of argv) and (count of sheets of w) > 0 then
        repeat with b in buttons of sheet 1 of w
          if name of b is "Close" then
            click b
            return
          end if
        end repeat
      end if
    end repeat
  end tell
end run
OSA
  wait_until 3 ghostty_window_gone "$1" || log_warn "Còn cửa sổ Ghostty \"$SELFTEST_TITLE\", đóng tay giúp"
}
run_ghosttyvim() { run_ghostty vim; }
run_ghostty() { # [vim]
  local win mode="${1:-}"
  rm -f "$GHOSTTY_RAW" "$GHOSTTY_LINE"
  if [[ $mode == vim ]]; then ghostty_vim_cell; else ghostty_cell; fi > "$GHOSTTY_CELL"
  # Not running: launch it without the window it opens at launch, so that only this run's
  # window is opened (and closed). It stays running afterwards, as other apps do.
  if ! ghostty_running; then
    open -a Ghostty --args --initial-window=false
    wait_until 10 ghostty_running
  fi
  if ! win="$(ghostty_new_window "$(ghostty_command)" 2>&1)" || [[ -z "$win" ]]; then
    log_error "Không mở được cửa sổ Ghostty: ${win:-không rõ lý do}"
    log_hint "Cần quyền Automation cho Ghostty (System Settings › Privacy & Security › Automation) và macos-applescript chưa tắt trong cấu hình Ghostty."
    no_result "không mở được cửa sổ Ghostty: ${win:-không rõ lý do}"
    return 0
  fi
  # Not there in time: type_keys's guard reports it and stops the run.
  wait_until -i 0.3 15 ghostty_front "$win"
  select_dau
  if [[ $mode == vim ]]; then
    # vim writes the buffer once typing pauses; then the window is closed with vim running.
    if type_keys "$GHOSTTY_PROC" "$SELFTEST_TITLE"; then
      shot_window "$GHOSTTY_PROC" ghosttyvim
      wait_until 4 test -s "$GHOSTTY_LINE" || log_warn "Ghostty (vim): vim chưa ghi tệp sau 4 giây"
    fi
    ghostty_close "$win"
    ghostty_print_line
    return 0
  fi
  # Keys ending with ↩: if Ghostty passed Return on, the line editor has ended already and
  # the window is closing, so no ⌃D (its guard would find no window and stop the run).
  type_keys "$GHOSTTY_PROC" "$SELFTEST_TITLE" && shot_window "$GHOSTTY_PROC" ghostty
  if ! stopped \
      && { [[ "$KEYS" == *↩* ]] && wait_until 2 test -e "$GHOSTTY_LINE" || ghostty_end_line; }; then
    if ! wait_until 2 test -e "$GHOSTTY_LINE" && ! stopped; then
      log_warn "Ghostty: dòng chưa kết thúc 2 giây sau ⌃D (⌃D chỉ chốt chữ gạch chân?), gửi lại ⌃D"
      ghostty_end_line && wait_until 3 test -e "$GHOSTTY_LINE"
    fi
  fi
  wait_until 5 ghostty_window_gone "$win" || ghostty_close "$win"
  ghostty_print_line
  return 0
}
# Prints the line the cell wrote; no file is no result, unless the run was stopped.
ghostty_print_line() {
  if [[ -e "$GHOSTTY_LINE" ]]; then print -r -- "$(<"$GHOSTTY_LINE")"
  else stopped || no_result "Ghostty: cell không ghi tệp dòng (dòng chưa kết thúc)"; fi
}
# The bytes of file $1 for reading: DEL as ⌫, ⌃D as ⌃D, ESC as ⎋, other control bytes as
# <hex>, text as is.
visible_bytes() {
  local LC_ALL=en_US.UTF-8 s c out=""
  s="$(cat -- "$1"; print -n x)"; s="${s%x}"
  for c in "${(@s::)s}"; do
    case "$c" in
      $'\x7f') out+="⌫" ;;
      $'\x04') out+="⌃D" ;;
      $'\e') out+="⎋" ;;
      [[:cntrl:]]) out+="<$(printf '%02x' "'$c")>" ;;
      *) out+="$c" ;;
    esac
  done
  print -r -- "$out"
}

# Ghostty with vim (ghosttyvim): the same window, but the cell runs vim in insert mode
# (no user configuration; Backspace over everything, as defaults.vim sets it) in place of
# the line editor. vim writes the buffer to the line file whenever typing pauses 300 ms
# (CursorHoldI), so the text is there without a key to save; the window is then closed
# ("Close" in Ghostty's sheet). Raw bytes are teed as for ghostty. Underline keys that do
# not end a word are never committed here: use it with in-place typing.
ghostty_vim_cell() {
  cat <<'CELL'
# Runs in the Ghostty window opened by scripts/selftest/typing/run.sh (run_ghostty vim).
export LC_ALL=en_US.UTF-8
stty raw -echo </dev/tty
# vim sets the window title itself once it reads keys: the guard waits for that title, so
# no key reaches the terminal while it is still in line mode (which erases bytes, not
# characters).
/usr/bin/script -q /dev/null /usr/bin/vim -u NONE -N -n -i NONE --cmd "set encoding=utf-8" \
  -c "set backspace=indent,eol,start updatetime=300 title titlestring=${3// /\\ }" \
  -c "au CursorHoldI * silent write! ${(q)2}" -c startinsert < <(exec /usr/bin/tee "$1" </dev/tty)
CELL
}

# --shot: a picture of the focused window of process $1 to SAVE_DIR/$2.png, taken right
# after the keys (before a word end commits marked text), to see how marked text is drawn.
shot_window() { # process name
  (( SHOT )) || return 0
  local b
  b="$(osascript -e "tell application \"System Events\" to tell process \"$1\" to get {position, size} of (value of attribute \"AXFocusedWindow\")" 2>/dev/null)"
  b="${b//[[:space:]]/}"
  [[ "$b" =~ '^-?[0-9]+,-?[0-9]+,[0-9]+,[0-9]+$' ]] || { log_warn "$1: không đọc được khung cửa sổ, không chụp"; return 0; }
  /usr/sbin/screencapture -x -R"$b" "$SAVE_DIR/$2.png" || log_warn "$1: chụp cửa sổ không được"
}

# xterm: the terminal of Electron apps such as the Claude desktop app (xterm.js in a
# Chromium page), rebuilt as a local page in Chrome: xterm.js 5.5.0 from jsDelivr (needs
# the network) and, in place of a shell, a line editor in the page: DEL erases one
# character, other data is appended, as a shell prompt does. Read back with ⌘C, which the
# page answers with that line and, on a second line, every chunk xterm.js sent to the
# "shell" (onData), so what the input method's calls became is visible. The focus title
# is set only while xterm.js's own text area has the focus.
XTERM_PAGE="$WORK/dau-xterm.html"
cat > "$XTERM_PAGE" <<HTML
<!doctype html><meta charset="utf-8"><meta name="color-scheme" content="light dark"><title>$PAGE_TITLE</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@xterm/xterm@5.5.0/css/xterm.css">
<script src="https://cdn.jsdelivr.net/npm/@xterm/xterm@5.5.0/lib/xterm.js"></script>
<div id="t" style="width:96vw;height:90vh"></div>
<script>
var term = new Terminal({ fontSize: 18 });
term.open(document.getElementById("t"));
term.focus();
var line = [], chunks = [];
function show(s) {
  return s.replace(/[\x00-\x1f\x7f]/g, function (c) { return c === "\x7f" ? "⌫" : "<" + c.charCodeAt(0).toString(16).padStart(2, "0") + ">"; });
}
term.onData(function (d) {
  chunks.push(show(d));
  for (var c of d) {
    if (c === "\x7f") { if (line.length) { line.pop(); term.write("\b \b"); } }
    else if (c === "\r") { line.push("↩"); term.write("\r\n"); }
    else if (c >= " ") { line.push(c); term.write(c); }
  }
});
window.addEventListener("copy", function (e) {
  e.clipboardData.setData("text/plain", line.join("") + "\n" + chunks.join(" | "));
  e.preventDefault(); e.stopImmediatePropagation();
}, true);
function mark() {
  document.title = document.hasFocus() && document.activeElement === term.textarea ? "$FOCUS_TITLE" : "$PAGE_TITLE";
}
["focus", "blur"].forEach(function (e) { window.addEventListener(e, mark, true); });
setInterval(mark, 200);
mark();
</script>
HTML
# Prints the line; the onData chunks go to SAVE_DIR/xterm.data (with --save) and stderr.
run_xterm() {
  local got
  open -a "Google Chrome" "$XTERM_PAGE"
  wait_until -i 0.3 15 front_ok "Google Chrome" "$PAGE_TITLE"
  focus_test_field "Google Chrome"; select_dau; type_keys "Google Chrome" "$FOCUS_TITLE"
  shot_window "Google Chrome" xterm
  got="$(copy_all "Google Chrome" "$FOCUS_TITLE")"
  close_test_tab "Google Chrome"
  log_detail "xterm.js gửi cho shell: \"${got#*$'\n'}\"" >&2
  [[ -n "$SAVE_DIR" ]] && print -r -- "${got#*$'\n'}" > "$SAVE_DIR/xterm.data"
  print -r -- "${got%%$'\n'*}"
}

# tiptap: the message box of the Claude desktop app and of claude.ai (a TipTap/ProseMirror
# contenteditable, which handles beforeinput and composition itself), rebuilt as a local
# page in Chrome: TipTap 2.26.1 (core + starter-kit, pinned) from jsDelivr as ES modules
# (needs the network), in a div.tiptap.ProseMirror like the real one. Read back with ⌘C,
# which the page answers with the editor's text (editor.getText(), not the HTML; a no-break
# space, which a browser may put for a typed space, counts as a space) and, on a second
# line, the inputType of every beforeinput the editor received ("insertText",
# "insertReplacementText", "deleteContentBackward"…, with the data for the replacing
# ones), so what the input method's calls became is visible. The focus title is set only
# while the editor itself has the focus. Return is never typed (↩ is an error here).
TIPTAP_PAGE="$WORK/dau-tiptap.html"
cat > "$TIPTAP_PAGE" <<HTML
<!doctype html><meta charset="utf-8"><meta name="color-scheme" content="light dark"><title>$PAGE_TITLE</title>
<style>
  body { margin: 8px; font: 18px -apple-system, sans-serif; }
  #e { width: 96vw; height: 80vh; border: 1px solid #888; padding: 8px; overflow: auto; }
  .ProseMirror { outline: none; min-height: 100%; }
</style>
<div id="e"></div>
<script type="module">
import { Editor } from "https://cdn.jsdelivr.net/npm/@tiptap/core@2.26.1/+esm";
import StarterKit from "https://cdn.jsdelivr.net/npm/@tiptap/starter-kit@2.26.1/+esm";
var editor = new Editor({
  element: document.getElementById("e"),
  extensions: [StarterKit],
  content: "<p></p>",
  autofocus: "end",
  editorProps: { attributes: { spellcheck: "false", autocomplete: "off", autocorrect: "off" } }
});
var dom = editor.view.dom, events = [];
dom.addEventListener("beforeinput", function (e) {
  events.push(e.inputType + (e.data && e.inputType !== "insertText" ? "(" + e.data + ")" : ""));
}, true);
window.addEventListener("copy", function (e) {
  var text = editor.getText().replace(/\u00a0/g, " ");
  e.clipboardData.setData("text/plain", text + "\n" + events.join(" | "));
  e.preventDefault(); e.stopImmediatePropagation();
}, true);
function mark() {
  document.title = document.hasFocus() && dom.contains(document.activeElement) ? "$FOCUS_TITLE" : "$PAGE_TITLE";
}
["focus", "blur"].forEach(function (e) { window.addEventListener(e, mark, true); });
setInterval(mark, 200);
mark();
window.dauEditor = editor;
</script>
HTML
# Prints the editor's text; the beforeinput types go to SAVE_DIR/tiptap.events (with
# --save) and stderr.
run_tiptap() {
  local got
  open_test_page_of "$TIPTAP_PAGE" "Google Chrome" "Google Chrome"
  focus_test_field "Google Chrome"; select_dau; type_keys "Google Chrome" "$FOCUS_TITLE"
  got="$(copy_all "Google Chrome" "$FOCUS_TITLE")"
  close_test_tab "Google Chrome"
  log_detail "beforeinput của editor: \"${got#*$'\n'}\"" >&2
  [[ -n "$SAVE_DIR" ]] && print -r -- "${got#*$'\n'}" > "$SAVE_DIR/tiptap.events"
  print -r -- "${got%%$'\n'*}"
}

# --- run -------------------------------------------------------------------------------
trim_right() { sed -e 's/[[:space:]]*$//'; }
EXPECT_TRIMMED="$(printf '%s' "$EXPECT" | trim_right)"
FAILED=0
# Accessibility for the process running the script, checked before any app opens: without
# it System Events answers every window and focus query with an error, which the checks
# below drop with stderr, so they report a missing window instead (seen).
if ! osascript -e 'tell application "System Events" to count windows of (first process whose frontmost is true)' >/dev/null 2>&1; then
  log_error "Dừng: tiến trình chạy script chưa có quyền Trợ năng (System Events không trả lời câu hỏi về cửa sổ); chưa mở app nào, không gửi phím."
  exit 3
fi
log_step "Script sẽ mở: ${APPS[*]}"
log_detail "mỗi app một cửa sổ/tab mới, đóng lại sau khi đọc chữ; app nào chưa chạy thì vẫn để chạy"
if (( NO_ANSWER )); then
  log_detail "phím: \"$KEYS\"   mong đợi: không có đáp án (--keys không kèm --expect): chỉ in chữ đọc lại, không so   nghỉ giữa phím: ${DELAY_MS} ms"
else
  log_detail "phím: \"$KEYS\"   mong đợi: \"$EXPECT\"   nghỉ giữa phím: ${DELAY_MS} ms"
fi
DAU_RUN=1
[[ -z "$SOURCE_ID" ]] || DAU_RUN=0   # a run of another input method: Dấu's own logs say nothing about it
bundle_id() {
  case "$1" in
    safari) echo com.apple.Safari ;;
    chrome) echo com.google.Chrome ;; vscode) echo com.microsoft.VSCode ;;
    terminal) echo com.apple.Terminal ;;
    edge) echo com.microsoft.edgemac ;; firefox) echo org.mozilla.firefox ;;
    notes) echo com.apple.Notes ;; mail) echo com.apple.mail ;;
    cursor|cursoragents|cursorchat) echo com.todesktop.230313mzl4w4u92 ;;
    vscodefile) echo com.microsoft.VSCode ;;
    sublime) echo com.sublimetext.4 ;; ghostty|ghosttyvim) echo com.mitchellh.ghostty ;;
    zed) echo dev.zed.Zed ;; xcode) echo com.apple.dt.Xcode ;; antigravity) echo com.google.antigravity ;;
    obsidian) echo md.obsidian ;; notion) echo notion.id ;;
    xterm|tiptap|gdocs|wordweb) echo com.google.Chrome ;;
    gdocssafari) echo com.apple.Safari ;;
    vscodeterm|vscodeswitch) echo com.microsoft.VSCode ;;
    webstorm|webstormterm) echo com.jetbrains.WebStorm ;;
    telegram) echo ru.keepcoder.Telegram ;;
  esac
}
[[ $UNDERLINE == 1 ]] && log_detail "chế độ gạch chân (D13) ép bằng $FORCE_KEY cho từng app"
if [[ "$SENDER" == cgevent ]]; then log_detail "phím thử gửi bằng CGEvent"; else log_detail "phím thử gửi bằng System Events"; fi
(( JITTER_MS > 0 )) && log_detail "nghỉ giữa phím dao động ±${JITTER_MS} ms"
(( BUSY_MS > 0 )) && log_detail "trang thử chặn luồng chính ${BUSY_MS} ms mỗi ${BUSY_PERIOD} ms (--busy)"
PASS=0; WRONG=0; NO_RESULT=0; READ_ONLY=0
INVALID_UNDERLINE=()
# The app part of the perf-report's --app filter and of the activation count below.
perf_filter() { # app
  case "$1" in
    safari) echo Safari ;; chrome|xterm|tiptap) echo Chrome ;;
    vscode|vscodeterm|vscodeswitch) echo VSCode ;; terminal) echo Terminal ;;
    *) bundle_id "$1" ;;
  esac
}
# Why the per-key timings of a cell are there or not, in words, from what the log holds. The
# callers that need them (the load matrices) print it when they find none.
timing_state() { # app
  local f lines_all lines_app lines_t
  f="$(perf_filter "$1")"
  if (( ! DAU_RUN )); then print -r -- "không áp dụng (nguồn khác Dấu)"; return; fi
  if [[ "$IM_CONFIG" == Release ]]; then print -r -- "bộ gõ đã cài là bản Release: không ghi nhật ký từng phím (D8)"; return; fi
  if (( ! PERF_LOG_OK )); then print -r -- "bộ gõ đã cài là bản $IM_CONFIG, nhưng log show lỗi: không đọc được nhật ký"; return; fi
  lines_all="$(grep -c ' kind=' "$WORK/perf.log" || true)"
  if (( lines_all == 0 )); then
    print -r -- "bộ gõ đã cài là bản $IM_CONFIG, nhật ký không có dòng phím nào (log tới muộn, hoặc DauPerfLog chưa có hiệu lực)"; return
  fi
  lines_app="$(grep ' kind=' "$WORK/perf.log" | grep -ci "app=[^ ]*$f" || true)"
  if (( lines_app == 0 )); then
    print -r -- "bộ gõ đã cài là bản $IM_CONFIG, nhật ký có $lines_all dòng phím nhưng không dòng nào của app $f (lọc app không khớp; app trong nhật ký: $(grep -o 'app=[^ ]*' "$WORK/perf.log" | sort -u | sed 's/^app=//' | tr '\n' ' '))"; return
  fi
  lines_t="$(grep ' kind=' "$WORK/perf.log" | grep -i "app=[^ ]*$f" | grep -c 't_ns=' || true)"
  if (( lines_t == 0 )); then
    print -r -- "bộ gõ đã cài là bản $IM_CONFIG, có $lines_app dòng phím của app $f nhưng không dòng nào có t_ns (bản Debug cũ hơn thay đổi ghi t_ns)"; return
  fi
  print -r -- ok
}
# Everything of the cell that is read after it, to EVID, before any verdict or stop check: a
# cell that stopped leaves its evidence too. Sets PERF_LOG_OK to 0 when `log show` failed.
save_cell_evidence() { # app start text
  local app="$1" start="$2" raw_file=""
  print -r -- "$3" > "$EVID/$app.txt"
  case "$app" in
    ghostty*) raw_file="$GHOSTTY_RAW" ;;
    vscodeterm|vscodeswitch|webstormterm) raw_file="$VSCODE_RAW" ;;
  esac
  [[ -n "$raw_file" && -e "$raw_file" ]] && cp "$raw_file" "$EVID/$app.raw"
  [[ "$app" == vscodeswitch && -e "$VSCODE_EDITOR_TEXT" ]] && cp "$VSCODE_EDITOR_TEXT" "$EVID/$app.editor.txt"
  [[ ( "$app" == vscodeterm || "$app" == vscodeswitch || "$app" == webstormterm ) && -s "$VSCODE_PHASES" ]] \
    && cp "$VSCODE_PHASES" "$EVID/$app.phases"
  # Perf and diag whole; the settings category (underline-on) is read with the verdict.
  PERF_LOG_OK=1
  "$LOG" show --start "$start" --style compact \
    --predicate "subsystem == \"$IM_ID\" AND (category == \"perf\" OR category == \"diag\")" > "$WORK/perf.log" 2>/dev/null \
    || PERF_LOG_OK=0
  cp "$WORK/perf.log" "$EVID/$app.perf.log"
  CELL_TIMING="$(timing_state "$app")"
  if (( DAU_RUN )) && [[ "$IM_CONFIG" != Release ]]; then
    "$ROOT/scripts/perf/perf-report.sh" --input "$WORK/perf.log" --app "$(perf_filter "$app")" > "$EVID/$app.perf-report.txt" 2>&1
  fi
}
cell_status() { # app word [underline line]
  { print -r -- "$2"; [[ -z "${3:-}" ]] || print -r -- "$3"; print -r -- "timing: ${CELL_TIMING:-ok}"; } > "$EVID/$1.status"
}
for app in "${APPS[@]}"; do
  if stopped; then break; fi
  rm -f "$NO_RESULT_FILE"
  if [[ $UNDERLINE == 1 ]]; then
    defaults write -g "$FORCE_KEY" -array "$(bundle_id "$app")"
  fi
  start="$(date '+%Y-%m-%d %H:%M:%S')"
  got="$("run_$app")"
  # Fixed: the input method's perf lines reach the log store asynchronously, and how many
  # to expect is not known, so there is nothing to wait for.
  sleep 0.3
  save_cell_evidence "$app" "$start" "$got"
  if stopped; then
    # Another app came to the front, or Dấu could not be selected: no verdict for this app.
    log_error "Dừng $app: không có kết quả (xem thông báo dừng ở trên)."
    cell_status "$app" stopped
    NO_RESULT=$(( NO_RESULT + 1 ))
    break
  fi
  got_trimmed="$(printf '%s' "$got" | trim_right)"
  if [[ ! -e "$NO_RESULT_FILE" && -z "$got_trimmed" ]]; then
    no_result "chữ đọc lại rỗng (phím không tới ô gõ, hoặc app không trả chữ)"
  elif [[ ! -e "$NO_RESULT_FILE" && "$app" == vscodeswitch && ! -e "$VSCODE_EDITOR_TEXT" ]]; then
    no_result "không đọc được chữ của trình soạn thảo (phần soạn thảo không chạy tới)"
  fi
  if [[ -e "$NO_RESULT_FILE" ]]; then
    log_error "$app không có kết quả: $(<"$NO_RESULT_FILE")"
    cell_status "$app" none
    NO_RESULT=$(( NO_RESULT + 1 ))
    continue
  fi
  cell_wrong=0
  if [[ "$app" == terminal ]]; then
    ok=0; [[ "$got_trimmed" == *"$EXPECT_TRIMMED" ]] && ok=1
    # A long text wraps over several rows; if Terminal drops the space where a row
    # breaks, compare again without whitespace (said in the output).
    if [[ $ok == 0 && ${#EXPECT_TRIMMED} -ge 60 && "${got_trimmed//[[:space:]]/}" == *"${EXPECT_TRIMMED//[[:space:]]/}" ]]; then
      ok=1; log_detail "(khớp khi bỏ khoảng trắng: Terminal ngắt dòng dài, không tính lỗi)"
    fi
  else
    ok=0; [[ "$got_trimmed" == "$EXPECT_TRIMMED" ]] && ok=1
    # Notes, Pages… capitalize the first word of a new document by themselves
    # (macOS "Capitalize words automatically") when keys come slowly enough: not the
    # input method's doing.
    if [[ $ok == 0 ]]; then
      # (U) on the first character needs a UTF-8 locale, whatever the caller's is.
      () { local LC_ALL=en_US.UTF-8; capitalized="${(U)EXPECT_TRIMMED[1]}${EXPECT_TRIMMED[2,-1]}" }
      [[ "$got_trimmed" == "$capitalized" ]] && { ok=1; log_detail "(chữ đầu viết hoa do app tự viết hoa, không tính lỗi)"; }
    fi
  fi
  # A control source that did not take: the text is the keys as typed. Not a result.
  if (( ! NO_ANSWER )) && [[ -n "$SOURCE_ID" && "$got_trimmed" == "$(printf '%s' "$KEYS" | trim_right)" && "$KEYS" != "$EXPECT" ]]; then
    log_error "Ô không hợp lệ: $app ra nguyên chuỗi phím, $SOURCE_ID không có tác dụng trong ô gõ"
    stop_run source "$app ra nguyên chuỗi phím: $SOURCE_ID không có tác dụng trong ô gõ"
    cell_status "$app" stopped
    NO_RESULT=$(( NO_RESULT + 1 ))
    break
  fi
  if (( NO_ANSWER )); then log_detail "$app: không có đáp án, chữ đọc lại: \"$got_trimmed\""
  elif [[ $ok == 1 ]]; then log_ok "$app đạt: \"$got_trimmed\""; else log_error "$app sai: \"$got_trimmed\""; cell_wrong=1; fi
  # Ghostty and the VS Code and WebStorm terminals: the bytes the terminal sent, before the line editor
  # applied ⌫ (DEL).
  raw_file=""; raw_who=""
  case "$app" in
    ghostty*) raw_file="$GHOSTTY_RAW"; raw_who=Ghostty ;;
    vscodeterm|vscodeswitch) raw_file="$VSCODE_RAW"; raw_who=xterm.js ;;
    webstormterm) raw_file="$VSCODE_RAW"; raw_who="terminal của WebStorm" ;;
  esac
  if [[ -n "$raw_file" && -e "$raw_file" ]]; then
    log_detail "byte $raw_who gửi xuống terminal: \"$(visible_bytes "$raw_file")\""
  fi
  # The editor half of vscodeswitch: its own verdict (U+007F shown as ␡).
  if [[ "$app" == vscodeswitch ]]; then
    editor_text="$(<"$VSCODE_EDITOR_TEXT")"
    editor_trimmed="$(printf '%s' "$editor_text" | trim_right)"
    del=$'\x7f'
    del_only="${editor_text//[^$del]/}"
    editor_shown="${editor_trimmed//$del/␡}"
    log_detail "VS Code: số ký tự U+007F (␡) trong trình soạn thảo: ${#del_only}"
    if [[ -n "$SOURCE_ID" && "$editor_trimmed" == "$(printf '%s' "$KEYS2" | trim_right)" && "$KEYS2" != "$EXPECT2" ]] && (( EXPECT2_GIVEN )); then
      log_error "Ô không hợp lệ: trình soạn thảo ra nguyên chuỗi phím, $SOURCE_ID không có tác dụng trong ô gõ"
      stop_run source "trình soạn thảo ra nguyên chuỗi phím: $SOURCE_ID không có tác dụng trong ô gõ"
      cell_status "$app" stopped
      NO_RESULT=$(( NO_RESULT + 1 ))
      break
    fi
    if (( ! EXPECT2_GIVEN )); then
      log_detail "trình soạn thảo: không có đáp án (--keys2 không kèm --expect2), chữ đọc lại: \"$editor_shown\""
    elif [[ "$editor_trimmed" == "$(printf '%s' "$EXPECT2" | trim_right)" ]]; then
      log_ok "trình soạn thảo đạt: \"$editor_shown\""
    else
      log_error "trình soạn thảo sai: \"$editor_shown\""; cell_wrong=1
    fi
  fi
  # VS Code and WebStorm terminal cells: the time of each phase and the activations (a Debug build logs
  # `name=activate app=<bundle>` for each), to see whether the switch to the editor activated the input
  # method again.
  if [[ ( "$app" == vscodeterm || "$app" == vscodeswitch || "$app" == webstormterm ) && -s "$VSCODE_PHASES" ]]; then
    log_detail "$([[ $app == webstormterm ]] && echo WebStorm || echo VS Code), các pha: $(tr '\n' ';' < "$VSCODE_PHASES")"
    if (( DAU_RUN )) && [[ "$IM_CONFIG" != Release ]]; then
      if (( ! PERF_LOG_OK )); then
        log_detail "không có log perf: \`log show\` lỗi, không đếm được lần kích hoạt bộ gõ"
      elif [[ ! -s "$WORK/perf.log" ]]; then
        log_detail "không có log perf: nhật ký của bộ gõ rỗng, không đếm được lần kích hoạt bộ gõ (name=activate)"
      else
        activations="$(grep 'name=activate' "$WORK/perf.log" | grep -i "app=[^ ]*$(perf_filter "$app")" || true)"
        log_detail "kích hoạt bộ gõ (name=activate, app $(perf_filter "$app")): ${#${(f)activations}} lần: $(print -r -- "$activations" | awk '{print $2}' | tr '\n' ' ')"
      fi
    fi
  fi
  # Timings come from the per-key log of a Debug Dấu (D8): a Release build and another input
  # method write none, so say that in one line instead of reporting "no measurements".
  if (( ! DAU_RUN )); then
    :   # another input method: nothing of Dấu's to report
  elif [[ "$IM_CONFIG" == Release ]]; then
    log_detail "bộ gõ bản Release không ghi nhật ký từng phím (D8): không có số đo thời gian"
  else
    # The screen gets the main rows; the saved file has them all.
    grep -E 'count_|gap_|lag_us|handle_replace_us|selectedRange_us|insertText_us|attributedSubstring_us|event_' "$EVID/$app.perf-report.txt" || true
  fi
  settings_log="$("$LOG" show --start "$start" --style compact \
      --predicate "subsystem == \"$IM_ID\" AND category == \"settings\"" 2>/dev/null)"
  underline_line=""
  if [[ $UNDERLINE == 1 ]] && (( DAU_RUN )); then
    if [[ "$settings_log" == *"event=underline-on app=$(bundle_id "$app")"* ]]; then
      log_detail "underline-on"
    else
      underline_line="underline: missing"
      INVALID_UNDERLINE+=("$app")
      if [[ "$IM_CONFIG" == Release ]]; then
        log_warn "Không thấy underline-on: bộ gõ bản Release không đọc khoá $FORCE_KEY (chỉ bản Debug); ô $app không đo chế độ gạch chân"
      else
        log_warn "Không thấy underline-on trong nhật ký của bộ gõ (cấu hình bộ gõ: $IM_CONFIG); ô $app không đo chế độ gạch chân"
      fi
    fi
  elif [[ $UNDERLINE == 1 ]]; then
    log_warn "--underline chỉ có tác dụng với Dấu: $SOURCE_ID không đọc khoá $FORCE_KEY"
  fi
  if (( NO_ANSWER )); then cell_status "$app" read "$underline_line"; READ_ONLY=$(( READ_ONLY + 1 ))
  elif (( cell_wrong )); then cell_status "$app" wrong "$underline_line"; WRONG=$(( WRONG + 1 ))
  else cell_status "$app" ok "$underline_line"; PASS=$(( PASS + 1 )); fi
done
if stopped; then
  # Not overwritten by an earlier failure: the run did not finish.
  stop_why="$(cat "$STOP_REASON_FILE" 2>/dev/null)"
  if [[ "$(cat "$STOP_FILE")" == source ]]; then
    log_error "Đã dừng: ${stop_why:-nguồn đầu vào không được chọn, hoặc không có tác dụng trong ô gõ} (mã thoát 4)."; FAILED=4
  else
    log_error "Đã dừng: ${stop_why:-kiểm tra trước khi gõ không đạt (không có lý do ghi lại)} (mã thoát 3)."; FAILED=3
  fi
elif (( NO_RESULT )); then FAILED=5
elif (( WRONG )); then FAILED=1
fi
# The evidence stays: in DIR with --save, otherwise copied out of the work directory (removed at
# exit) when the run did not pass every cell.
if [[ -n "$SAVE_DIR" ]]; then
  evidence_path="$SAVE_DIR"
elif (( FAILED != 0 )); then
  case $FAILED in 1) why=sai ;; 5) why=khong-ket-qua ;; *) why=dung ;; esac
  evidence_path="$ROOT/build/typing/$(date +%Y%m%d-%H%M%S)-$why"
  if mkdir -p "$evidence_path" && cp -R "$EVID/." "$evidence_path/"; then
    log_detail "bằng chứng của lượt chạy: $evidence_path"
  else
    log_warn "Không chép được bằng chứng ra $evidence_path (còn ở $EVID tới khi script thoát)"
    evidence_path="không chép được ra build/typing/"
  fi
else
  evidence_path="không giữ (mọi ô đạt, không có --save)"
fi
log_facts "evidence: $evidence_path" "pass: $PASS" "wrong: $WRONG" "no_result: $NO_RESULT" \
  ${${(M)READ_ONLY:#[1-9]*}:+"no_answer: $READ_ONLY"} \
  ${INVALID_UNDERLINE:+"underline_missing: ${(j: :)INVALID_UNDERLINE}"} "exit: $FAILED"
if (( FAILED == 0 )) && (( NO_ANSWER )); then
  log_detail "Đã gõ xong; không có đáp án (--keys không kèm --expect), nên không có kết quả đạt hay sai."
  log_done "đã gõ, không có đáp án: $READ_ONLY ô"
elif (( FAILED == 0 )); then
  log_ok "Mọi app cho đúng chữ mong đợi"
  log_done "$PASS ô đạt"
elif (( FAILED == 1 )); then
  log_error "Có app cho chữ khác chữ mong đợi (mã thoát 1)"
  log_done "$PASS đạt, $WRONG sai, $NO_RESULT không có kết quả"
elif (( FAILED == 5 )); then
  log_error "Có ô không đọc lại được chữ, chưa đủ kết quả (mã thoát 5)"
  log_done "$PASS đạt, $WRONG sai, $NO_RESULT không có kết quả"
else
  log_error "Lượt chạy đã dừng, chưa đủ kết quả (mã thoát $FAILED)"
  log_done "$PASS đạt, $WRONG sai, $NO_RESULT không có kết quả"
fi
exit $FAILED
