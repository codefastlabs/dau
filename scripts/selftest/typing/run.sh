#!/bin/zsh
# Types a sentence into real apps with the Dấu input method and checks the text.
# Side effects: builds, takes the screen, changes input source, changes user settings, kills processes
# (webstorm, webstormterm: WebStorm records the run's temporary project and file in its settings;
# webstorm-cleanup.sh removes those entries, and only those, once WebStorm is not running. A
# WebStorm the script launched is quit at the end.)
# Needs the Accessibility permission for the process running the script and the Dấu input method
# installed (Debug for per-key timings: a Release build logs none per key, D8) and its source
# enabled (scripts/dev/install-app.sh; the first time, "Bật Dấu" in Dấu.app), and the apps. Terminal,
# Ghostty, Notes and TextEdit are driven through AppleScript too: the Automation permission for each.
#
# Usage:
#   scripts/selftest/typing/run.sh (--apps A,B | --all) [options]
#   Without --apps or --all the script opens nothing and exits 2; --dry-run checks the call and
#   prints what would run, also opening nothing.
#   --apps A,B        the apps to type into, comma-separated (once each), from:
#           safari (the AppKit/WebKit reference) | chrome | edge | firefox | vscode | terminal |
#           brave | vivaldi (Chromium) | zen (Gecko, like firefox) |
#           notes | textedit (a new document of this run) | mail | cursor | sublime | zed
#           | xcode (source editor, file opened with xed)
#           | xcodeswift (the same on a .swift file, where Xcode offers code completion)
#           | cursoragents (prompt box of Cursor's agents window) | cursorchat (agent prompt box
#           in a Cursor IDE window, ⌘L) | vscodefile (VS Code on a file, as cursor is)
#           | antigravity (message box of Antigravity 2.x; nothing is sent)
#           | obsidian (note in a temporary vault of this run; the vault list is put back after)
#           | notion (new private page of this run, moved to Trash after)
#           | ghostty | ghosttyvim (vim in insert mode in a Ghostty window)
#           | xterm (xterm.js in a Chrome page: the terminal of Electron apps)
#           | tiptap (TipTap/ProseMirror editor in a Chrome page: the message box of the Claude
#             desktop app and claude.ai)
#           | vscodeterm (integrated terminal of VS Code: xterm.js in Electron, a cell like
#             ghostty's) | vscodeswitch (vscodeterm, then the focus moves to an empty editor of
#             the same window and --keys2 is typed there)
#           | webstorm (editor, on an empty file of this run) | webstormterm (integrated
#             terminal, a cell like vscodeterm's)
#           | telegram (message box of "Saved Messages" in the native app; nothing is sent, the
#             box is emptied at the end)
#           | focused (the text box the caller focused in any app, for apps behind a login, such
#             as Facebook's post box in Chrome or Zalo's chat: the caller opens it and focuses
#             an empty box first; nothing is opened, navigated, sent or closed, the box is
#             emptied at the end; alone in a run, ↩ refused; see "Per app")
#           | pages (a blank Pages document of this run, closed without saving after)
#           | warp (a Warp window on a folder of this run, opened through warp://; closed after;
#             with ↩ the keys must be `echo … > out.txt↩`, read back from that file)
#           | gdocs, gdocssafari, wordweb (a new Google Docs document in Chrome or Safari, or a
#             new Word for the web document in Chrome; one per run, see below)
#   --all             the apps safari, chrome, vscode and terminal (not every app: some need a login or
#                     run alone). Not together with --apps.
#   --dry-run         check the call, print the apps, keys, expected text and the typing method, and
#                     exit 0 before anything is built, opened or typed.
#   --delay MS        pause between keys in ms (default 30, at least 1; 120 is close to normal
#                     typing). Keys posted with no pause are lost (docs/internal/Compatibility.md 4.2).
#   --keys "…"        keys to type (default: the sample sentence below). Marks that are not
#                     typed as characters: ⌫ Delete; ← left arrow; ⇱ ⇧⌥←, which selects the word
#                     before the caret (the next key overtypes it, N3 "Ngoại lệ gõ đè vùng
#                     chọn"); ↩ Return, only where it runs nothing: ghostty, xterm, vscodeterm,
#                     vscodeswitch and webstormterm (ghostty's line ends, the others record ↩ in
#                     the line and typing goes on) and the editor cells (a new line of the
#                     page, note, message body or file: safari, chrome, edge, firefox, brave,
#                     vivaldi, zen, vscode, vscodefile, cursor, notes, textedit, mail, sublime,
#                     zed, xcode, obsidian, tiptap, webstorm); an error elsewhere; ⇄ switches the input source to
#                     U.S. (com.apple.keylayout.US, must be enabled) and back to Dấu with
#                     TISSelectInputSource from this process. The field keeps its input method, so
#                     this checks only that the observer reacts to the notification
#                     (docs/internal/Architecture.md, "Đổi nguồn đầu vào không qua
#                     `activateServer`"). Example (D20): --keys "hoc ⌫j " --expect "học "
#                     {source:us} and {source:dau} (only in --keys) switch the way a user does:
#                     macOS's "Select next source in Input menu" shortcut pressed while the field
#                     has focus, so the field's own input method changes, unlike ⇄. The keys are
#                     split at the token; the front guard runs again before each part; {source:dau}
#                     means the source under test (--source replaces Dấu). The source right after
#                     the last key must still be the source under test. {source:us} needs U.S.
#                     enabled. Example: --keys "thichs {source:us}coffee {source:dau}vaf "
#                     ⇥ Tab (terminal, and the code editor cells webstorm, vscode, vscodefile,
#                     cursor, sublime and xcode, where it indents), and terminal only: ↑, →, ␗ ⌃W,
#                     ␕ ⌃U (keys a shell's line editor acts on; docs/internal/research/UnseenEdits.md).
#                     The {…} tokens of KeySender.swift ({cmd+a}, {esc}, {wait:MS}, {appswitch}) are
#                     accepted too; {return} counts as ↩.
#   --terminal-command CMD
#                     terminal only: the window runs CMD (Terminal's `do script`) instead of the
#                     default shell's prompt (scripts/research/terminal-unseen-keys/run.sh).
#                     CMD should `exec` that shell, so closing the window asks nothing.
#   --expect "…"      expected text (default: what the sample sentence must give). With --keys and
#                     no --expect the text read back is printed with no verdict.
#   --keys2 "…"       vscodeswitch only (required): keys typed in the editor after the focus moved;
#                     same marks as --keys except ↩.
#   --expect2 "…"     expected editor text for --keys2 (U+007F shown as ␡); without it, no
#                     verdict. --expect is then the terminal's line, as for vscodeterm.
#   --source ID       type with this enabled input source instead of Dấu (such as
#                     com.apple.inputmethod.VietnameseIM.VietnameseTelex), for
#                     scripts/research/compare-ims/run.sh. Dấu must still be installed. Text that
#                     comes back as the keys typed means the source did not take: an invalid cell
#                     (status 4). The wanted source is switched to, and back at the end, with
#                     macOS's own "Select next source in Input menu" shortcut, only when it is not
#                     the current one.
#   --input-method PATH
#                     the installed Dấu input method bundle to check and type with, instead of
#                     ~/Library/Input Methods/DauInputMethod.app: a copy moved elsewhere for a
#                     measurement (docs/internal/research/InputMethodInstall.md section 10.9).
#   --keep-source     leave the input source as it is at the end: for a caller that runs several
#                     calls with the same source and puts the first back itself (load/heavy.sh).
#   --word-pause MS   extra pause of MS ms after each space (people stop between words), on top of
#                     --delay and --jitter. Close to everyday typing: --delay 80 --jitter 30
#                     --word-pause 250
#   --no-perf-log     a Debug build with its per-key log off (DauPerfLog absent for the run, put back
#                     at exit): the D-off group of docs/internal/research/ChromeStaleAnswerPastEditLimit.md
#                     17.1. The key is read when a client session starts, so the input method process
#                     must start after it is off. No per-key timings and no diagnostics cut.
#   --settle MS       wait MS ms after the last key before reading back (default 800), for apps
#                     that apply text asynchronously.
#   --jitter MS       each pause is --delay plus a random whole number between -MS and +MS (never
#                     below 0), drawn per key.
#   --busy MS:PERIOD  browsers only (safari chrome edge firefox brave vivaldi zen): the test
#                     page blocks its main thread for MS ms every PERIOD ms (MS < PERIOD) from
#                     load until its tab closes; the app stays responsive to the window server,
#                     only the renderer that applies the text is late.
#   --doc-file FILE   gdocs, gdocssafari, wordweb: FILE holds the link of a document an earlier run
#                     created, typed into again. Missing or empty: the run creates a document and
#                     writes its link there. Without it every run creates one. The link is
#                     private: FILE belongs under build/ (git-ignored).
#   --log-stream FILE read the input method's log from FILE, which a `log stream` of the caller
#                     writes for the whole suite (regression.sh, typing_log_stream_start in
#                     typing-common.sh). Without it the run starts its own stream and stops it at exit.
#   --out DIR         also write, per app, to DIR: <app>.txt (text read back); <app>.perf.log (the
#                     input method's perf and diag log of that app's run, in the lines of `log show
#                     --style compact`, numbers and bundle IDs only, D8; in a Debug build also its
#                     activate, deactivate and commit-composition lines), for
#                     `scripts/perf/perf-report.sh --input`. A Debug build with DiagnosticLog: only
#                     the cell's records (CellLog.swift), empty unless the status says
#                     "diagnostics: ok", and <app>.perf-window.log holds every perf and diag line
#                     from the second the cell started. Other builds: from the second the
#                     app's run started, lines of other apps too if any typed meanwhile;
#                     <app>.sent (gap between two sent keys in ms, one per line; <app>.sent2 for
#                     --keys2); with --shot <app>.png. More per app:
#                     ghostty, ghosttyvim <app>.raw (raw bytes Ghostty sent to the terminal);
#                     xterm xterm.data (onData chunks); tiptap tiptap.events (beforeinput
#                     events); vscodeterm, vscodeswitch, webstormterm <app>.raw and <app>.phases
#                     (time of each phase, to read next to the perf log's activations);
#                     vscodeswitch <app>.editor.txt.
#   --underline       force underline mode (D13) for each app tested, without touching the user's
#                     Dấu settings. Debug input method only: the script writes the bundle ID to
#                     the global defaults key DauDebugForceUnderline (the only domain a shell can
#                     write and the sandboxed input method can read) before the app runs and
#                     deletes it at exit. The input method reads it at activation; the report
#                     shows `underline-on` when it took effect. By hand:
#                       defaults write -g DauDebugForceUnderline -array com.google.Chrome
#                       defaults delete -g DauDebugForceUnderline
#   --shot            with --out: a picture of the app's window right after the keys, before the
#                     last word is committed (ghostty, ghosttyvim, xterm, safari, chrome, edge,
#                     firefox, brave, vivaldi, zen, gdocs, gdocssafari, wordweb, notes, textedit,
#                     mail, pages, vscode, terminal, sublime, zed, xcode, xcodeswift, notion,
#                     antigravity, telegram, tiptap, webstorm), to DIR/<app>.png.
#   --probe           open each app's cell as for typing, but type nothing: at the point where the
#                     keys would go, write what the app shows (version, windows, the focused element
#                     and its ancestors; app-report.sh) to <app>.ax.txt and the output. Every cell
#                     ends without a result. A cell that stops or reads back nothing on a real run
#                     writes the same report. Before the cells, an app whose installed version is
#                     not the one it last passed with is named.
#
# For each app: opens a new, empty window, selects the Dấu input source (must be enabled already;
# nothing is enabled or disabled, N4), types, reads the text back, closes the window without
# saving, prints the text, a ✓/✗ verdict and the input method's counts and timings
# (scripts/perf/perf-report.sh; the script sets the global defaults key DauPerfLog for the run and
# puts back what was there at exit, D8). The input source selected before and the clipboard (read
# through ⌘C in browsers, editors, Notes, Mail; emptied before each ⌘C so a failed copy cannot
# pass) are restored. A text that differs from the expected one only where macOS changed words by
# itself (automatic spelling correction, capitalization at a sentence start; SystemCorrection.swift)
# counts as a pass, noted in the output and as `system_correction:` in <app>.status.
#
# Per app:
# Edge, Firefox, Brave, Vivaldi, Zen: the same local test page as Safari/Chrome, closed with ⌘W
#   (Zen: in a tab of its main window, see open_zen_tab).
# gdocs, gdocssafari, wordweb: the run types only into a document it created itself, in the account
#   signed in in that browser (a link of someone else's would ask for edit access): https://docs.new
#   or https://word.new in a new tab. It stays in that account's Drive or OneDrive and its link is
#   printed so the user can delete it. With --doc-file the front tab is used when it shows that
#   link already. One click into the page, the source selected, the keys typed; nothing is selected
#   before them (⌘A right before typing makes Word for the web drop the first marked-text
#   composition of an empty document). Read back with ⌘A ⌘C (empty: no result); the document is
#   then emptied (⌘A, Delete). A read-back longer than the keys, or not starting with their first
#   letter, means the document held other text: the run stops and deletes nothing. The tab stays
#   open (closing it right after an edit makes the page ask "Leave site?" while it saves).
# focused: the process in front and its focused window's title are recorded at the start and every
#   key is guarded on both. Refused (nothing typed, no result) when that process is Terminal or an
#   ancestor app of this script, or the focused element is not a text box: role AXTextArea (what
#   Chrome gives a contenteditable), AXTextField or AXComboBox unless AXEditable says false, or any
#   other role with AXEditable true; never a secure text field. The box must be empty (⌘A ⌘C finds
#   no text). Keys, read back with ⌘A ⌘C, then ⌘A and Delete; Return is never sent and nothing is
#   clicked. The recorded process's bundle ID filters the perf report. A window title that
#   changes during the run (a tab's notification count) stops it.
# Notes: a new note (⌘N) in the folder shown; emptied and deleted through Notes' AppleScript (to
#   Recently Deleted); it syncs while it exists.
# TextEdit: a new document made through TextEdit's AppleScript (`make new document`, Automation
#   permission once, like Notes), known by its window id from then on; the guard also needs that
#   window in front with no sheet. Read back with `text of document` (no clipboard), then emptied
#   and discarded with TextEdit's "Delete", which also removes the copy TextEdit autosaves in
#   iCloud Drive (release_textedit_doc), also after a stop or Ctrl-C. Documents that were open
#   before, or that macOS restores at launch, are never touched. A TextEdit the script launched
#   (`launch`: no Untitled, no Open panel) quits at the end, as every app the run launched
#   (record_apps, app-state.sh); one that was running stays running.
# Mail: a new message (⌘N), keys go to the body focused through Accessibility, the To field stays
#   empty, Send is never pressed; the body is emptied and the window closed with "Don't Save".
# Terminal: the keys go to the shell prompt of a new window. Return is never pressed; ⌃U clears the
#   line before the window closes. Keys must not contain a newline.
# Sublime Text: `subl -n` opens an empty file of this run in a new window; read with ⌘A ⌘C (nothing
#   is saved: an unregistered copy may ask to buy a license on save); before the close the buffer is
#   reverted to the empty file on disk (`subl --command revert`), so ⌘W closes without a prompt.
#   Other windows are not touched.
# Ghostty: a new window (Ghostty's AppleScript `new window`, Automation permission once) runs a line
#   editor of its own instead of a shell; ⌃D ends the line and the window closes by itself. Two
#   results: the line as zsh's line editor ends up with it (the verdict), and the raw bytes Ghostty
#   wrote to the terminal (printed with ⌫ for DEL, also in DIR/ghostty.raw with --out). Details at
#   run_ghostty. A Ghostty launched by the script opens no window of its own.
# VS Code terminal (vscodeterm, vscodeswitch): a new, empty VS Code window (`code --new-window` with
#   no file: empty windows are trusted by default), found as the one window whose frame was not there
#   before; no key is sent unless the focused window has exactly that frame, no sheet and no
#   "Restricted" in its title (not found or not unique: exit 3). Then ⌘N for an Untitled editor and
#   a new integrated terminal (⌃⇧`). The command that starts the cell is pasted with ⌘V from the
#   clipboard (restored at the end), so it never goes through the input method; it lands in the
#   user's zsh history. The cell takes the terminal like Ghostty's (raw bytes teed to a file, a zsh
#   line editor, ⌃D ends the line) and writes one file when it runs and another when its line editor
#   is about to read: both must exist within a bounded wait before any test key, or the run stops
#   (exit 3) with nothing typed. Nothing is saved: only this run's window is closed, by its frame,
#   also at exit after Ctrl-C or a stop (the cell is killed first). vscodeswitch then clicks in the
#   editor area (a real mouse click, so the input method gets no deactivation from this script),
#   then ⌘1 for a click that landed elsewhere; the editor's read-back shows where the keys went.
# WebStorm (webstorm, webstormterm; process "webstorm", bundle com.jetbrains.WebStorm, in
#   ~/Applications or /Applications): `webstorm --temp-project <file>` always opens a new window
#   titled with the file's name (dau-selftest-webstorm.txt, dau-selftest-webstormterm.txt), found by
#   that title only; no other window is touched. The IDE marks the project's folder trusted itself;
#   any other window that takes the focus fails the title check and the run stops (exit 3).
#   webstorm types the keys into the new empty file after a fixed wait for the editor to take the
#   focus, then ⌘A ⌘C read-back and the text is emptied before the close. webstormterm: ⌥F12
#   (the macOS keymap's Terminal shortcut) opens the terminal; the cell of vscodeterm is pasted with
#   ⌘V and Return; line, raw bytes, phases and, with --shot, pictures (webstormterm-1-before-paste,
#   webstormterm-2-after-paste, webstormterm) are recorded as for vscodeterm. The terminal engine in
#   use is read, read only, from the IDE's terminal.xml and printed with the IDE's version (with
#   --out also DIR/webstormterm.engine); nothing there means the default, REWORKED per the IDE's
#   source (branch 263). Both close this run's window by its close button (the cell stopped first).
#   A WebStorm that was not running is launched and quit normally at the end (never Force Quit); one
#   that was running is left running. The IDE writes the temporary project and the file it opened
#   into its settings folder (~/Library/Application Support/JetBrains/<dataDirectoryName>, from
#   product-info.json): Trusted Locations, Recent Projects, externally opened files, a workspace
#   file. Before opening anything the script lists both paths in build/webstorm-selftest/ledger.tsv;
#   when WebStorm is not running (at the start of a run, and at the end when the script launched
#   and quit it) scripts/selftest/typing/webstorm-cleanup.sh removes the entries of every listed
#   path that is gone, and nothing else. When WebStorm stays running the script says so: quit it,
#   then run webstorm-cleanup.sh --yes. The changed files of options/ are listed either way.
#
# Safety: keys and shortcuts (⌘A ⌘C ⌘W ⌃U ⌃D) are only sent while the app under test is frontmost
# (browsers: the test page in front and the focus in its text field; VS Code: an Untitled editor;
# Mail: the New Message window; Sublime Text, Ghostty: the window titled dau-selftest; WebStorm: the
# window titled with this run's file). If a check fails (another app in front, focus outside the
# test field, another window, a Cursor Agents box that is not empty, the typing command failing)
# the script stops sending keys and exits with status 3, also during the last app; the last message
# names the check. Every key and shortcut is a CGEvent posted by KeySender.swift, which checks the
# frontmost app again while it types; every click at a point is a CGEvent of Pointer.swift. System
# Events answers the checks and queries and performs Accessibility actions (set the focus, press a
# window's close button, move a window); it sends no key and no mouse event.
#
# After selecting the Dấu input source the script checks that Dấu is the current source (TIS is
# trusted for the current source only); if not, it stops with status 4. "Dấu is enabled" is
# cross-checked against com.apple.inputsources › AppleEnabledThirdPartyInputSources
# (InputSource.swift).
#
# Exit status, one meaning each:
#   0  every app gave the expected text (with --keys and no --expect: the run finished, no verdict);
#   1  the text was read back and an app gave other text (and no app is a 3, 4 or 5);
#   2  not run: a bad call (an unknown flag, a flag with no value or a value that does not fit, two
#      flags that do not go together, no --apps or --all), or a failed preparation (input method not installed, screen locked,
#      --source not enabled, a Swift tool that did not build, DauPerfLog of an unsupported type);
#   3  stopped on a failed front/focus/window check, or before the first app without the
#      Accessibility permission, or because the built-in sentence (no --keys, no --source) is
#      Telex and Dấu is set to another typing method;
#   4  stopped on the input source (not selected, not the current one right after the keys, or
#      without effect in the field);
#   5  no result: the text could not be read back (empty read-back, no window, a missing line
#      file). Not a wrong text. With apps of several kinds the order is 3 or 4, then 5, then 1.
#   6  something a cell made (a TextEdit document, a note, an app it launched) is still there after
#      cleanup: each is named ("Chưa dọn được", left: in the summary, left.txt with --out). It
#      outranks every other status, because the Mac is not back to how the run found it.
# Per app, <app>.status in the evidence folder holds ok, wrong, none (no result), stopped or read
# (no answer given), a line "timing: ok" or the reason the per-key timings are missing (Release
# build, the log stream stopped, diagnostics not usable, empty log, no line of the app, no t_ns), with a
# Debug build a line "diagnostics:" with CellLog.swift's verdict (ok, dropped: the ring dropped
# records, none: no complete record of the cell; neither says anything about the text typed), and
# "underline: missing" when --underline was asked and the input method did not report
# underline-on: that cell was typed in place, so it is invalid for the mode (a warning says so; the
# exit status is the text's). The
# summary block (--- tóm tắt) has the counts pass, wrong, no_result, and evidence: the folder with
# the text read back, the perf log and the perf-report output of every app. It is DIR with --out;
# without --out a run that did not pass every cell copies it to build/typing/<time>-<reason>/ (a
# run that passed everything keeps nothing). Per-key timings are reported only for Dấu, and only
# when the installed input method is a Debug build.
# The typing method Dấu is set to is read before any app opens, from the App Group settings the
# input method reads (typing-common.sh), and printed with the summary as typing_method:. The built-in
# sentence is Telex: with --keys the caller chose the keys for the method they set, so no check.
# Messages: Vietnamese, through scripts/lib/log.sh (the per-app text and verdict to stdout, stops
# and warnings to stderr).
set -uo pipefail

SELF="${0:A}"   # $0 inside a function is the function name in zsh
ROOT="${SELF:h:h:h:h}"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/wait.sh"
source "$ROOT/scripts/lib/bundle-config.sh"
source "$ROOT/scripts/lib/args.sh"
HERE="$ROOT/scripts/selftest/typing"
source "$ROOT/scripts/lib/swift-tool.sh"
source "$HERE/typing-common.sh"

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
IM_BUNDLE="$HOME/Library/Input Methods/DauInputMethod.app"
SAVE_DIR=""
KEEP_SOURCE=0
JITTER_MS=0
WORD_PAUSE_MS=0
SETTLE_MS=800
BUSY=""
DOC_FILE=""
TERMINAL_COMMAND=""
PERF_LOG_ON=1
LOG_STREAM=""
FORCE_KEY=DauDebugForceUnderline
APPS=()
ALL=0
PROBE=0
DRY_RUN=0
while (( $# )); do
  case $1 in
    --apps)       arg_list APPS "$@"; shift 2 ;;
    --all)        ALL=1; shift ;;
    --dry-run)    DRY_RUN=1; shift ;;
    --delay)      arg_int "$@"; DELAY_MS=$2; shift 2 ;;
    --keys)       arg_value "$@"; KEYS=$2; KEYS_GIVEN=1; shift 2 ;;
    --expect)     arg_value "$@"; EXPECT=$2; EXPECT_GIVEN=1; shift 2 ;;
    --keys2)      arg_value "$@"; KEYS2=$2; KEYS2_GIVEN=1; shift 2 ;;
    --expect2)    arg_value "$@"; EXPECT2=$2; EXPECT2_GIVEN=1; shift 2 ;;
    --underline)  UNDERLINE=1; shift ;;
    --shot)       SHOT=1; shift ;;
    --probe)      PROBE=1; shift ;;
    --source)     arg_value "$@"; SOURCE_ID=$2; shift 2 ;;
    --input-method) arg_value "$@"; IM_BUNDLE=${2:A}; shift 2 ;;
    --out)        arg_value "$@"; SAVE_DIR=$2; shift 2 ;;
    --keep-source) KEEP_SOURCE=1; shift ;;
    --no-perf-log) PERF_LOG_ON=0; shift ;;
    --jitter)     arg_int "$@"; JITTER_MS=$2; shift 2 ;;
    --word-pause) arg_int "$@"; WORD_PAUSE_MS=$2; shift 2 ;;
    --settle)     arg_int "$@"; SETTLE_MS=$2; shift 2 ;;
    --busy)       arg_value "$@"; BUSY=$2; shift 2 ;;
    --doc-file)   arg_value "$@"; DOC_FILE=$2; shift 2 ;;
    --log-stream) arg_value "$@"; LOG_STREAM=${2:A}; shift 2 ;;
    --terminal-command) arg_value "$@"; TERMINAL_COMMAND=$2; shift 2 ;;
    --sender)     log_die 2 "--sender không còn dùng: mọi phím đều gửi bằng CGEvent (KeySender.swift)" ;;
    --save)       log_die 2 "--save đã đổi thành --out (xem $SELF --help)" ;;
    -h|--help)    arg_help ;;
    all)          log_die 2 "'all' không còn là tham số vị trí: dùng --all (xem $SELF --help)" ;;
    *)
      if (( ${TYPING_APPS[(Ie)$1]} )); then
        log_die 2 "Tên app không còn là tham số vị trí: dùng --apps $1 (xem $SELF --help)"
      fi
      arg_unknown "$1" ;;
  esac
done
(( ALL && ${#APPS} )) && arg_conflict --all --apps
(( ALL )) && APPS=("${TYPING_APPS_ALL[@]}")
(( ${#APPS} )) || arg_missing "Chưa chọn app: dùng --apps A,B hoặc --all"
for app in "${APPS[@]}"; do
  (( ${TYPING_APPS[(Ie)$app]} )) || arg_missing "App không có trong run.sh: $app"
  same=(${(M)APPS:#$app}); (( ${#same} == 1 )) || arg_missing "App $app có hai lần trong --apps"
done
(( SHOT == 0 )) || [[ -n "$SAVE_DIR" ]] || arg_missing "--shot cần --out DIR"
# Custom keys without --expect have no answer to compare with: the text is printed, no verdict.
NO_ANSWER=0
(( KEYS_GIVEN && ! EXPECT_GIVEN )) && NO_ANSWER=1
(( DELAY_MS >= 1 )) || arg_missing "--delay ít nhất là 1 ms: phím gửi không cách nhau bị mất trước khi tới app (docs/internal/Compatibility.md 4.2)"
BUSY_MS=0; BUSY_PERIOD=0
if [[ -n "$BUSY" ]]; then
  [[ "$BUSY" =~ ^[0-9]+:[0-9]+$ ]] || log_die 2 "--busy phải có dạng MS:PERIOD (số nguyên ms), ví dụ 300:1000"
  BUSY_MS=${BUSY%%:*}; BUSY_PERIOD=${BUSY##*:}
  (( BUSY_MS > 0 && BUSY_MS < BUSY_PERIOD )) || log_die 2 "--busy cần 0 < MS < PERIOD"
  for app in "${APPS[@]}"; do
    [[ $app == (safari|chrome|edge|firefox|brave|vivaldi|zen) ]] \
      || log_die 2 "--busy chỉ dùng với trình duyệt (safari chrome edge firefox brave vivaldi zen), không với $app"
  done
fi
# A locked screen (or one asleep behind the lock) keeps every app from coming to the front:
# refuse before opening anything.
if ioreg -n Root -d1 -a | grep -A1 CGSSessionScreenIsLocked | grep -q '<true/>'; then
  log_die 2 "Màn hình Mac đang khoá: không mở app, không gõ. Mở khoá rồi chạy lại."
fi
US_SOURCE=com.apple.keylayout.US
# Splits keys at their {source:us} and {source:dau} tokens: SEG_KEYS holds the parts, SEG_SOURCE[i]
# the token that precedes part i (empty before the first). Status 1 on an unknown or unclosed token.
split_source_tokens() { # keys
  local rest="$1" tok
  SEG_KEYS=(); SEG_SOURCE=("")
  while [[ "$rest" == *'{source:'* ]]; do
    SEG_KEYS+=("${rest%%'{source:'*}")
    rest="${rest#*'{source:'}"
    [[ "$rest" == *'}'* ]] || return 1
    tok="${rest%%\}*}"
    [[ "$tok" == (us|dau) ]] || return 1
    SEG_SOURCE+=("$tok")
    rest="${rest#*\}}"
  done
  SEG_KEYS+=("$rest")
}
split_source_tokens "$KEYS" || log_die 2 "--keys có {source:…} không hợp lệ: chỉ có {source:us} và {source:dau}, mỗi token đóng bằng }"
[[ "$KEYS2" != *'{source:'* ]] || log_die 2 "{source:…} chỉ dùng trong --keys, không dùng trong --keys2"
if [[ "$KEYS" == *$'\n'*|| "$KEYS" == *$'\r'* ]]; then
  log_die 2 "Phím gõ không được có xuống dòng (không bao giờ nhấn Return trong Terminal)."
fi
if [[ "$KEYS" == *(↩|\{return\}|kc:36\}|kc:76\})* ]]; then
  for app in "${APPS[@]}"; do
    # Warp: Return runs the line in a shell of this run's folder, and Warp sends a line it takes
    # for prose to its AI agent: only an echo into out.txt, which the cell reads back (run_warp).
    if [[ $app == warp ]]; then
      [[ "$KEYS" == "echo "*"> out.txt"* ]] || log_die 2 "↩ với warp: --keys phải có dạng \"echo … > out.txt↩\" (Return chạy dòng lệnh; dòng giống câu văn bị gửi cho AI của Warp; chữ đọc lại từ out.txt)"
      continue
    fi
    [[ $app == (ghostty|xterm|vscodeterm|vscodeswitch|webstormterm|safari|chrome|edge|firefox|brave|vivaldi|zen|vscode|vscodefile|cursor|notes|textedit|mail|sublime|zed|xcode|obsidian|tiptap|webstorm) ]] || log_die 2 "↩ (Return) không dùng với $app: ở ô này Return có thể gửi tin hay chạy lệnh"
  done
fi
if [[ "$KEYS" == *[↑→␗␕]* || -n "$TERMINAL_COMMAND" ]]; then
  [[ "${APPS[*]}" == terminal ]] || log_die 2 "↑ → ␗ ␕ và --terminal-command chỉ dùng với terminal (một mình), không với ${APPS[*]}"
fi
if [[ "$KEYS" == *⇥* ]]; then
  for app in "${APPS[@]}"; do
    [[ $app == (terminal|webstorm|vscode|vscodefile|cursor|sublime|xcode) ]] || log_die 2 "⇥ (Tab) chỉ dùng với terminal và các ô soạn mã webstorm, vscode, vscodefile, cursor, sublime, xcode, không với $app"
  done
fi
WEBDOC_APPS=(${(M)APPS:#(gdocs|gdocssafari|wordweb)})
if (( ${#WEBDOC_APPS} )); then
  (( ${#WEBDOC_APPS} == 1 )) || log_die 2 "Mỗi lần chạy chỉ một ô gdocs, gdocssafari hoặc wordweb (mỗi ô một tài liệu)."
elif [[ -n "$DOC_FILE" ]]; then
  log_die 2 "--doc-file chỉ dùng với gdocs, gdocssafari hoặc wordweb"
fi
if (( ${APPS[(Ie)focused]} )) && (( ${#APPS} > 1 )); then
  log_die 2 "focused chạy một mình: các ô khác mở cửa sổ và lấy focus khỏi ô đã chọn."
fi
if [[ "$KEYS2" == *$'\n'*|| "$KEYS2" == *$'\r'* || "$KEYS2" == *(↩|\{return\}|kc:36\}|kc:76\})* ]]; then
  log_die 2 "--keys2 không được có xuống dòng hay ↩ (không nhấn Return trong trình soạn thảo)."
fi
if (( ${APPS[(Ie)vscodeswitch]} )); then
  (( KEYS2_GIVEN )) || log_die 2 "vscodeswitch cần --keys2 (phím gõ trong trình soạn thảo)"
elif (( KEYS2_GIVEN || EXPECT2_GIVEN )); then
  log_die 2 "--keys2 và --expect2 chỉ dùng với vscodeswitch"
fi

# The typing method Dấu is set to, from the settings the input method reads. The built-in sentence
# is Telex: under another method every cell would read as wrong text, so the run stops before
# anything opens. With --keys the caller typed keys for the method they set; another input source
# (--source) is not Dấu's method at all.
TYPING_METHOD=""
if [[ -z "$SOURCE_ID" ]]; then
  TYPING_METHOD="$(typing_method)"
  log_detail "cách gõ của Dấu: $TYPING_METHOD (cài đặt ghi lúc $(typing_method_mtime))"
  if (( ! KEYS_GIVEN )) && [[ "$TYPING_METHOD" != telex ]]; then
    log_error "Dừng: câu thử có sẵn gõ theo Telex, mà Dấu đang đặt cách gõ $TYPING_METHOD; chưa mở app nào, không gõ."
    log_hint "Đổi về Telex trong cài đặt của Dấu, hoặc đưa phím của cách gõ đó bằng --keys và --expect."
    log_facts "typing_method: $TYPING_METHOD" "exit: 3"
    exit 3
  fi
fi
if (( DRY_RUN )); then
  log_step "Chỉ kiểm lời gọi (--dry-run), không mở app, không gõ"
  log_detail "app: ${APPS[*]}"
  log_detail "phím: \"$KEYS\"   mong đợi: \"$EXPECT\"   nghỉ giữa phím: ${DELAY_MS} ms"
  log_facts "typing_method: ${TYPING_METHOD:-không áp dụng (--source)}" "exit: 0"
  log_done "lời gọi hợp lệ"
  exit 0
fi
[[ -z "$SAVE_DIR" ]] || mkdir -p "$SAVE_DIR" || log_die 2 "Không tạo được thư mục $SAVE_DIR"

# --- helpers -------------------------------------------------------------------------
INPUT_SOURCE="$(dau_swift_tool input-source "$ROOT/scripts/lib/InputSource.swift")" || exit 2
CLIPBOARD="$(dau_swift_tool clipboard "$ROOT/scripts/lib/Clipboard.swift")" || exit 2
POINTER="$(dau_swift_tool pointer "$HERE/Pointer.swift")" || exit 2
KEY_SENDER="$(dau_swift_tool key-sender "$ROOT/scripts/lib/KeySender.swift")" || exit 2
UPTIME_NS="$(dau_swift_tool uptime-ns "$HERE/UptimeNs.swift")" || exit 2
CELL_LOG="$(dau_swift_tool cell-log "$HERE/CellLog.swift")" || exit 2
SYSTEM_CORRECTION="$(dau_swift_tool system-correction "$HERE/SystemCorrection.swift")" || exit 2

IM_PLIST="$IM_BUNDLE/Contents/Info.plist"
[[ -f "$IM_PLIST" ]] || log_die 2 "Không thấy bộ gõ ở $IM_BUNDLE. Chưa cài bộ gõ: chạy scripts/dev/install-app.sh, rồi mở Dấu trong /Applications và bấm \"Bật Dấu\"."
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
  (( ${${(f)"$("$INPUT_SOURCE" enabled "$SOURCE_ID")"}[(Ie)$SOURCE_ID]} )) \
    || log_die 2 "Nguồn $SOURCE_ID chưa được bật (script không tự bật, N4)."
  DAU_SOURCE="$SOURCE_ID"
fi
if [[ "$KEYS" == *("⇄"|'{source:us}')* ]] && (( ! ${${(f)"$("$INPUT_SOURCE" enabled "$US_SOURCE")"}[(Ie)$US_SOURCE]} )); then
  log_die 2 "⇄ và {source:us} cần nguồn $US_SOURCE đã bật (script không tự bật, N4)."
fi

WORK="$(mktemp -d)"
# Written when the run must stop: "front" (another app came to the front) or "source"
# (the input source did not become the one selected).
STOP_FILE="$WORK/stop"
# This run's VS Code window (its frame), for cleanup to close it after a stop or Ctrl-C: the
# cells run in a subshell, so the shell that cleans up reads it from here.
VSCODE_WINID_FILE="$WORK/vscode.winid"
STOP_REASON_FILE="$WORK/stop-reason"
stop_run() { # kind (front|source) reason
  [[ "$1" != front ]] || cell_app_report "$app"
  echo "$1" > "$STOP_FILE"
  [[ -e "$STOP_REASON_FILE" ]] || print -r -- "$2" > "$STOP_REASON_FILE"
}
# The text of the cell could not be read back: not a wrong text, no result (exit 5). Unlike
# stop_run the run goes on to the next app. A file, because the cell runs in a subshell.
NO_RESULT_FILE="$WORK/no-result"
no_result() { # reason
  cell_app_report "$app"
  [[ -e "$NO_RESULT_FILE" ]] || print -r -- "$1" > "$NO_RESULT_FILE"
  log_error "Không đọc được chữ: $1"
}
# What every cell leaves behind (text read back, perf log, perf-report output): --out DIR, else a
# work-directory folder that the end of the run copies to build/typing/ unless every cell passed.
EVID="${SAVE_DIR:-$WORK/evidence}"
mkdir -p "$EVID" || log_die 2 "Không tạo được thư mục $EVID"
# ⇄: U.S., then back to Dấu, from this (unsandboxed) process; the key sender runs it
# (--switch-cmd) between two keys. Each select waits (3 s at most) until TIS reports the new
# source as current; if it never does, "source" goes into the stop file and the keys stop.
# The 0.3 s after that stays fixed: the input method learns of the switch through a
# notification this script cannot observe.
SWITCH_CMD="$(printf 'sw() { %q select "$1" >/dev/null || exit 1; i=0; while [ "$(%q current)" != "$1" ]; do i=$((i+1)); if [ $i -ge 30 ]; then echo source > %q; exit 1; fi; sleep 0.1; done; sleep 0.3; }; sw %q; sw %q' \
  "$INPUT_SOURCE" "$INPUT_SOURCE" "$STOP_FILE" "$US_SOURCE" "$DAU_SOURCE")"
ORIGINAL_SOURCE="$("$INPUT_SOURCE" current)"
"$CLIPBOARD" save "$WORK/clipboard.plist" || exit 2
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
if (( PERF_LOG_ON )); then
  defaults write -g "$PERF_KEY" -bool true
else
  defaults delete -g "$PERF_KEY" >/dev/null 2>&1
fi
# What a cell made on the Mac and must undo (a document, an app it launched): one line each,
# "kind<TAB>id<TAB>what", added as soon as it exists. A file, because cells run in a subshell.
# `release kind id` undoes one with release_<kind> and strikes it off only when that succeeded;
# release_left does the same for whatever is still listed, newest first, also after a stop, an
# error or Ctrl-C. What stays listed is reported by name and makes the exit status 6.
LEDGER="$WORK/resources"; LEFT_REPORTED=0
ledger_add() { print -r -- "$1"$'\t'"$2"$'\t'"$3" >> "$LEDGER"; }
ledger_drop() { # kind id
  [[ -f "$LEDGER" ]] || return 0
  awk -F'\t' -v k="$1" -v i="$2" '!($1 == k && $2 == i)' "$LEDGER" > "$LEDGER.new" && mv "$LEDGER.new" "$LEDGER"
}
ledger_has() { [[ -f "$LEDGER" ]] && awk -F'\t' -v k="$1" -v i="$2" '$1 == k && $2 == i { f = 1 } END { exit !f }' "$LEDGER"; }
release() { ledger_has "$1" "$2" || return 0; "release_$1" "$2" >&2 && ledger_drop "$1" "$2"; }
release_left() {
  [[ -s "$LEDGER" ]] || return 0
  local kind id what
  tail -r "$LEDGER" | while IFS=$'\t' read -r kind id what; do release "$kind" "$id" || true; done
}
ledger_left() { [[ -s "$LEDGER" ]] && cut -f3 "$LEDGER"; }
report_left() {
  local what
  ledger_left | while IFS= read -r what; do log_error "Chưa dọn được: $what"; done
}
# A process this run started (key-sender): SIGTERM, which it answers by releasing every key it holds
# down. Never SIGKILL, which would leave keys down; one still running after 2 s stays listed.
process_gone() { ! kill -0 "$1" 2>/dev/null; }
release_process() { # pid
  process_gone "$1" && return 0
  kill -TERM "$1" 2>/dev/null
  wait_until -i 0.05 2 process_gone "$1"
}
cleanup() {
  release_left
  (( LEFT_REPORTED )) || report_left
  [[ -n "$SAVE_DIR" ]] && { ledger_left > "$SAVE_DIR/left.txt" || rm -f "$SAVE_DIR/left.txt"; }
  (( $+functions[vscode_cleanup] )) && vscode_cleanup
  (( $+functions[ws_cleanup] )) && ws_cleanup
  (( $+functions[obs_cleanup] )) && obs_cleanup
  (( $+functions[restore_apps] )) && restore_apps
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

# The input method's log for the whole run: the caller's stream (--log-stream), else one started
# here. A stream that stopped is a failed log read (PERF_LOG_OK 0).
LOG_STREAM_PID_FILE=""
if [[ -n "$LOG_STREAM" ]]; then
  [[ -r "$LOG_STREAM" ]] || log_die 2 "Không đọc được $LOG_STREAM (--log-stream)"
  [[ -r "$LOG_STREAM.pid" ]] && LOG_STREAM_PID_FILE="$LOG_STREAM.pid"
else
  LOG_STREAM="$WORK/im.log"
  typing_log_stream_start "$LOG_STREAM" "$IM_ID" || log_die 2 "Không mở được log stream của bộ gõ ($IM_ID)"
  print -r -- "$TYPING_LOG_STREAM_PID" > "$WORK/im.log.pid"
  LOG_STREAM_PID_FILE="$WORK/im.log.pid"
  ledger_add process "$TYPING_LOG_STREAM_PID" "log stream của bộ gõ (pid $TYPING_LOG_STREAM_PID)"
fi
log_stream_alive() { [[ -z "$LOG_STREAM_PID_FILE" ]] || kill -0 "$(<"$LOG_STREAM_PID_FILE")" 2>/dev/null; }
log_stream_size() { stat -f %z "$LOG_STREAM" 2>/dev/null || print 0; }

PAGE="$WORK/dau-selftest.html"
# The window title the guards look for; also the page's <title>.
PAGE_TITLE="Dấu self test"
# The title the page shows only while its text area has the keyboard focus. Keys and ⌘A ⌘C are
# sent only under it: a window title alone does not say where the focus is (keys sent while the
# address bar had it went into the address bar, and ⌘A ⌘C read the same text back from there).
FOCUS_TITLE="$PAGE_TITLE [focus]"
cat > "$PAGE" <<HTML
<!doctype html><meta charset="utf-8"><meta name="color-scheme" content="light dark"><title>$PAGE_TITLE</title>
<style>
html, body { height: 100%; margin: 0; }
body { display: flex; flex-direction: column; gap: 16px; box-sizing: border-box; padding: 24px 32px 32px;
  font: 15px/1.5 -apple-system, system-ui, sans-serif; background: Canvas; color: CanvasText; }
header h1 { margin: 0; font-size: 22px; font-weight: 600; }
header p { margin: 4px 0 0; opacity: .65; }
textarea { flex: 1; resize: none; box-sizing: border-box; padding: 16px 20px; font: 20px/1.6 -apple-system, system-ui, sans-serif;
  color: inherit; background: color-mix(in srgb, CanvasText 4%, Canvas);
  border: 1px solid color-mix(in srgb, CanvasText 18%, Canvas); border-radius: 12px; outline: none; }
textarea:focus { border-color: AccentColor; box-shadow: 0 0 0 3px color-mix(in srgb, AccentColor 25%, transparent); }
</style>
<header>
  <h1>Dấu đang gõ thử</h1>
  <p>Đừng chạm bàn phím hay chuột. Script gõ vào ô dưới, đọc lại chữ rồi tự đóng trang này.</p>
</header>
<textarea autofocus spellcheck="false" autocomplete="off"></textarea>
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
  cat >> "$PAGE" <<HTML
<script>
setInterval(function () {
  var end = performance.now() + $BUSY_MS;
  while (performance.now() < end) {}
}, $BUSY_PERIOD);
</script>
HTML
fi

source "$HERE/keys.sh" || exit 2
source "$HERE/apps/browsers.sh" || exit 2
source "$HERE/apps/apple-apps.sh" || exit 2
source "$HERE/apps/vscode.sh" || exit 2
source "$HERE/apps/webstorm.sh" || exit 2
source "$HERE/apps/agent-prompts.sh" || exit 2
source "$HERE/apps/telegram.sh" || exit 2
source "$HERE/apps/focused.sh" || exit 2
source "$HERE/apps/terminal.sh" || exit 2
source "$HERE/apps/editors.sh" || exit 2
source "$HERE/apps/ghostty.sh" || exit 2
source "$HERE/apps/warp.sh" || exit 2
source "$HERE/app-report.sh" || exit 2
source "$HERE/app-state.sh" || exit 2
source "$HERE/apps/chrome-pages.sh" || exit 2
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
if [[ "${APPS[*]}" == focused ]]; then
  log_step "Script gõ vào ô đang có focus (focused)"
  log_detail "không mở, không đóng, không gửi gì; ô được xoá trống sau khi đọc chữ"
else
  log_step "Script sẽ mở: ${APPS[*]}"
  log_detail "mỗi app một cửa sổ/tab mới, đóng lại sau khi đọc chữ; app lượt chạy mở thì thoát khi xong, app đã chạy sẵn thì giữ, app đang ở trước được đưa lại lên trước"
fi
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
    brave) echo com.brave.Browser ;; vivaldi) echo com.vivaldi.Vivaldi ;; zen) echo app.zen-browser.zen ;;
    notes) echo com.apple.Notes ;; textedit) echo com.apple.TextEdit ;; mail) echo com.apple.mail ;;
    cursor|cursoragents|cursorchat) echo com.todesktop.230313mzl4w4u92 ;;
    vscodefile) echo com.microsoft.VSCode ;;
    sublime) echo com.sublimetext.4 ;; ghostty|ghosttyvim) echo com.mitchellh.ghostty ;;
    zed) echo dev.zed.Zed ;; xcode|xcodeswift) echo com.apple.dt.Xcode ;; antigravity) echo com.google.antigravity ;;
    obsidian) echo md.obsidian ;; notion) echo notion.id ;;
    xterm|tiptap|gdocs|wordweb) echo com.google.Chrome ;;
    gdocssafari) echo com.apple.Safari ;;
    vscodeterm|vscodeswitch) echo com.microsoft.VSCode ;;
    webstorm|webstormterm) echo com.jetbrains.WebStorm ;;
    telegram) echo ru.keepcoder.Telegram ;;
    warp) echo dev.warp.Warp-Stable ;;
    pages) echo com.apple.Pages ;;
    focused) focused_bundle ;;
  esac
}
[[ $UNDERLINE == 1 ]] && log_detail "chế độ gạch chân (D13) ép bằng $FORCE_KEY cho từng app"
log_detail "phím và cú bấm chuột gửi bằng CGEvent (KeySender.swift, Pointer.swift)"
(( JITTER_MS > 0 )) && log_detail "nghỉ giữa phím dao động ±${JITTER_MS} ms"
(( BUSY_MS > 0 )) && log_detail "trang thử chặn luồng chính ${BUSY_MS} ms mỗi ${BUSY_PERIOD} ms (--busy)"
PASS=0; WRONG=0; NO_RESULT=0; READ_ONLY=0
INVALID_UNDERLINE=()
perf_filter() { # app
  case "$1" in
    safari) echo Safari ;; chrome|xterm|tiptap) echo Chrome ;;
    vscode|vscodeterm|vscodeswitch) echo VSCode ;; terminal) echo Terminal ;;
    *) bundle_id "$1" ;;
  esac
}
# Why the per-key timings of a cell are there or not, in words, from what the log holds; the
# load matrices print it when they find none.
timing_state() { # app
  local f lines_all lines_app lines_t
  f="$(perf_filter "$1")"
  if (( ! DAU_RUN )); then print -r -- "không áp dụng (nguồn khác Dấu)"; return; fi
  if [[ "$IM_CONFIG" == Release ]]; then print -r -- "bộ gõ đã cài là bản Release: không ghi nhật ký từng phím (D8)"; return; fi
  if (( ! PERF_LOG_OK )); then print -r -- "bộ gõ đã cài là bản $IM_CONFIG, nhưng log stream của bộ gõ đã dừng: không đọc được nhật ký"; return; fi
  if [[ -n "$CELL_DIAG" && "$CELL_DIAG" != ok* && "$CELL_DIAG" != "none bản Debug"* ]]; then
    print -r -- "nhật ký chẩn đoán của ô không dùng được ($CELL_DIAG)"; return
  fi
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
# A Debug Dấu's diagnostics log (DiagnosticLog) is cut per cell by record number between two
# drains the script asks for (CellLog.swift): one before the cell's first key, one after its last.
# `notifyutil -p` returns before the input method has drained, so each drain is waited for in
# the log stream. A Debug build without DiagnosticLog writes no `drain` line: the first cell that
# shows it sets DIAG_CUT to 0 and the run reads the log by time.
DIAG_CUT=$PERF_LOG_ON
CELL_DIAG=""
# The cell's lines of the given categories: those the stream wrote since the cell began
# (CELL_LOG_FROM, a byte offset) and stamped at its start second or later.
cell_log() { # start category...
  log_stream_alive || return 1
  typing_log_window "$LOG_STREAM" "${CELL_LOG_FROM:-0}" "$@"
}
cell_window() { # start
  cell_log "$1" perf diag > "$WORK/perf.window.log"
}
drain_seen() { # since cell-start
  cell_window "$2" || return 1
  "$CELL_LOG" drained "$1" < "$WORK/perf.window.log"
}
diag_cell() { (( DAU_RUN && DIAG_CUT )) && [[ "$IM_CONFIG" != Release ]]; }
# Asks for a drain and waits for its `drain` line, at most $2 s.
# Sets CELL_<START|END>_POST. Not seen in time: CellLog.swift says what is missing.
request_drain() { # start|end timeout
  local since="$("$UPTIME_NS")"
  [[ $1 == start ]] && CELL_START_POST="$since" || CELL_END_POST="$since"
  /usr/bin/notifyutil -p "$IM_ID.diagnosticDrain"
  wait_until -i 0.1 "$2" drain_seen "$since" "$start"
}
# Everything of the cell that is read after it, to EVID, before any verdict or stop check: a
# cell that stopped leaves its evidence too. Sets PERF_LOG_OK to 0 when the log stream stopped, and
# CELL_DIAG to CellLog.swift's verdict when the log is cut per cell.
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
  PERF_LOG_OK=1
  CELL_DIAG=""
  cell_window "$start" || PERF_LOG_OK=0
  if diag_cell && (( PERF_LOG_OK )); then
    cp "$WORK/perf.window.log" "$EVID/$app.perf-window.log"
    if [[ "$(grep -c ' kind=' "$WORK/perf.window.log")" != 0 && "$(grep -c ' drain trigger=' "$WORK/perf.window.log")" == 0 ]]; then
      DIAG_CUT=0
      CELL_DIAG="none bản Debug này không có DiagnosticLog (không có dòng drain): nhật ký cắt theo giờ"
      cp "$WORK/perf.window.log" "$WORK/perf.log"
    else
      "$CELL_LOG" cut "$CELL_START_POST" "$CELL_TYPED_FROM" "$CELL_END_POST" "$WORK/cell-diag" \
        < "$WORK/perf.window.log" > "$WORK/perf.log" \
        || print -r -- "none cell-log thoát $?, không cắt được nhật ký của ô" > "$WORK/cell-diag"
      CELL_DIAG="$(<"$WORK/cell-diag")"
      # Only a complete cell gives per-key numbers: a partial one would skew them.
      [[ "$CELL_DIAG" == ok* ]] || : > "$WORK/perf.log"
    fi
  else
    cp "$WORK/perf.window.log" "$WORK/perf.log" 2>/dev/null || : > "$WORK/perf.log"
  fi
  cp "$WORK/perf.log" "$EVID/$app.perf.log"
  CELL_TIMING="$(timing_state "$app")"
  if (( DAU_RUN )) && [[ "$IM_CONFIG" != Release ]]; then
    "$ROOT/scripts/perf/perf-report.sh" --input "$WORK/perf.log" --app "$(perf_filter "$app")" > "$EVID/$app.perf-report.txt" 2>&1
  fi
}
cell_status() { # app word [underline line]
  { print -r -- "$2"; [[ -z "${3:-}" ]] || print -r -- "$3"; print -r -- "timing: ${CELL_TIMING:-ok}"
    [[ -z "$CELL_DIAG" ]] || print -r -- "diagnostics: $CELL_DIAG"
    [[ -z "${CELL_SYSTEM_CORRECTION:-}" ]] || print -r -- "system_correction: $CELL_SYSTEM_CORRECTION"; } > "$EVID/$1.status"
}
# What the app showed when its cell could not type (or, with --probe, instead of typing): in
# <app>.ax.txt and in the output, so one failed run says what changed in the app. Read at the
# moment the cell stops, before it closes anything; once per cell.
cell_app_report() { # app
  local bid="$(bundle_id "$1")"
  [[ -n "$bid" && ! -e "$EVID/$1.ax.txt" ]] || return 0
  app_report "$bid" > "$EVID/$1.ax.txt"
  # To stderr, as every line here: a cell's stdout is the text read back.
  log_detail "$1, app lúc đó ($EVID/$1.ax.txt):" >&2
  sed 's/^/      /' "$EVID/$1.ax.txt" >&2
}
warn_untested_versions "${(@)APPS:#focused}"
record_apps "${(@)APPS:#focused}"
for app in "${APPS[@]}"; do
  if stopped; then break; fi
  rm -f "$NO_RESULT_FILE"
  CELL_SYSTEM_CORRECTION=""
  if [[ $UNDERLINE == 1 ]]; then
    defaults write -g "$FORCE_KEY" -array "$(bundle_id "$app")"
  fi
  CELL_LOG_FROM="$(log_stream_size)"
  start="$(date '+%Y-%m-%d %H:%M:%S')"
  if diag_cell; then
    # No start drain when the input method's log is not started yet (DauPerfLog takes effect in
    # text fields opened after it is set): CellLog.swift then bounds the cell by the log's start.
    request_drain start 4
    CELL_TYPED_FROM="$("$UPTIME_NS")"
  fi
  got="$("run_$app")"
  if diag_cell; then
    # After the typing and readback, whose keys pass `handle` too.
    request_drain end 8
  else
    # Fixed: a Release build or another input method writes no drain line to wait for.
    sleep 0.3
  fi
  save_cell_evidence "$app" "$start" "$got"
  if stopped; then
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
    # macOS changes words after the input method typed them (automatic spelling correction,
    # capitalization at a sentence start) at its own timing: such a cell passes, said in the
    # output and in the status file.
    if [[ $ok == 0 ]] && changes="$("$SYSTEM_CORRECTION" "$EXPECT_TRIMMED" "$got_trimmed")"; then
      ok=1; CELL_SYSTEM_CORRECTION="${changes//$'\n'/; }"
      log_detail "(macOS tự sửa chữ sau khi bộ gõ gõ xong, không tính lỗi: $CELL_SYSTEM_CORRECTION)"
    fi
  fi
  if (( ! NO_ANSWER )) && [[ -n "$SOURCE_ID" && "$got_trimmed" == "$(printf '%s' "$KEYS" | trim_right)" && "$KEYS" != "$EXPECT" ]]; then
    log_error "Ô không hợp lệ: $app ra nguyên chuỗi phím, $SOURCE_ID không có tác dụng trong ô gõ"
    stop_run source "$app ra nguyên chuỗi phím: $SOURCE_ID không có tác dụng trong ô gõ"
    cell_status "$app" stopped
    NO_RESULT=$(( NO_RESULT + 1 ))
    break
  fi
  if (( NO_ANSWER )); then log_detail "$app: không có đáp án, chữ đọc lại: \"$got_trimmed\""
  elif [[ $ok == 1 ]]; then log_ok "$app đạt: \"$got_trimmed\""; else log_error "$app sai: \"$got_trimmed\""; cell_wrong=1; fi
  raw_file=""; raw_who=""
  case "$app" in
    ghostty*) raw_file="$GHOSTTY_RAW"; raw_who=Ghostty ;;
    vscodeterm|vscodeswitch) raw_file="$VSCODE_RAW"; raw_who=xterm.js ;;
    webstormterm) raw_file="$VSCODE_RAW"; raw_who="terminal của WebStorm" ;;
  esac
  if [[ -n "$raw_file" && -e "$raw_file" ]]; then
    log_detail "byte $raw_who gửi xuống terminal: \"$(visible_bytes "$raw_file")\""
  fi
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
  # VS Code and WebStorm terminal cells: the time of each phase and the activations (a Debug build
  # logs `name=activate app=<bundle>` for each), to see whether the switch to the editor
  # activated the input method again.
  if [[ ( "$app" == vscodeterm || "$app" == vscodeswitch || "$app" == webstormterm ) && -s "$VSCODE_PHASES" ]]; then
    log_detail "$([[ $app == webstormterm ]] && echo WebStorm || echo VS Code), các pha: $(tr '\n' ';' < "$VSCODE_PHASES")"
    if (( DAU_RUN )) && [[ "$IM_CONFIG" != Release ]]; then
      if (( ! PERF_LOG_OK )); then
        log_detail "không có log perf: log stream của bộ gõ đã dừng, không đếm được lần kích hoạt bộ gõ"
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
    grep -E 'count_|gap_|lag_us|handle_replace_us|selectedRange_us|insertText_us|attributedSubstring_us|event_' "$EVID/$app.perf-report.txt" || true
  fi
  underline_line=""
  if [[ $UNDERLINE == 1 ]] && (( DAU_RUN )); then
    settings_log="$(cell_log "$start" settings)"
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
  stop_why="$(cat "$STOP_REASON_FILE" 2>/dev/null)"
  if [[ "$(cat "$STOP_FILE")" == source ]]; then
    log_error "Đã dừng: ${stop_why:-nguồn đầu vào không được chọn, hoặc không có tác dụng trong ô gõ} (mã thoát 4)."; FAILED=4
  else
    log_error "Đã dừng: ${stop_why:-kiểm tra trước khi gõ không đạt (không có lý do ghi lại)} (mã thoát 3)."; FAILED=3
  fi
elif (( NO_RESULT )); then FAILED=5
elif (( WRONG )); then FAILED=1
fi
release_left
LEFT_REPORTED=1
if [[ -s "$LEDGER" ]]; then report_left; FAILED=6; fi
LEFT_FACTS=(); [[ -s "$LEDGER" ]] && LEFT_FACTS=("${(@f)$(ledger_left)}")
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
  evidence_path="không giữ (mọi ô đạt, không có --out)"
fi
log_facts "typing_method: ${TYPING_METHOD:-không áp dụng (--source)}" "evidence: $evidence_path" "pass: $PASS" "wrong: $WRONG" "no_result: $NO_RESULT" \
  ${${(M)READ_ONLY:#[1-9]*}:+"no_answer: $READ_ONLY"} \
  ${INVALID_UNDERLINE:+"underline_missing: ${(j: :)INVALID_UNDERLINE}"} \
  "${LEFT_FACTS[@]/#/left: }" "exit: $FAILED"
if (( FAILED == 6 )); then
  log_error "Lượt chạy chưa dọn xong thứ nó đã tạo (mã thoát 6): xem các dòng \"Chưa dọn được\" ở trên"
  log_done "$PASS đạt, $WRONG sai, $NO_RESULT không có kết quả; chưa dọn xong"
elif (( FAILED == 0 )) && (( NO_ANSWER )); then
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
