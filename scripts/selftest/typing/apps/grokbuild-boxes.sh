# Part of typing/run.sh, sourced by it, never run alone: the other text boxes of Grok Build (a file with text, find, search, commit message, terminal).
# Side effects: as typing/run.sh, which sources it
# Return is sent only to a terminal this run opened: nothing goes to an agent, nothing is committed.
# Grok Build keeps the run's folder in its list of recent projects, and the agents window in its
# sidebar; the folder itself is deleted when the run ends.
# No cell asks for the accessibility tree of the page: Monaco would turn its screen reader mode on
# (editor.accessibilitySupport is "auto"), and the editor would answer from the document's start.

# The folder of each cell: a Git repository with one file of text, changed since its commit so that
# the Source Control view has a message box. Its name is in the title of every window opened on it.
GB_SEED=$'# Ghi chú\n\nHôm qua nhóm mình đã làm xong phần đầu.\n'
gb_project() { # [file name]
  GB_DIR="$WORK/$app/dau-selftest"; GB_FILE="$GB_DIR/${1:-ghi-chu.md}"
  mkdir -p "$GB_DIR" && print -rn -- "$GB_SEED" > "$GB_FILE" || return 1
  git -C "$GB_DIR" init -q && git -C "$GB_DIR" add "${GB_FILE:t}" \
    && git -C "$GB_DIR" -c user.name=dau -c user.email=dau@localhost -c commit.gpgsign=false \
      -c core.hooksPath=/dev/null commit -qm start || return 1
  print -r -- "" >> "$GB_FILE"
}
# An IDE window on that folder with the file open and the caret after its last line.
gb_open() {
  gb_project || { no_result "không tạo được dự án tạm $GB_DIR"; return 1; }
  "$(grokbuild_cli)" --classic --new-window --suppress-popups-on-startup --disable-workspace-trust \
    "$GB_DIR" --goto "$GB_FILE:5:1" >/dev/null 2>&1
  osascript -e 'tell application "System Events" to set frontmost of process "Cursor" to true' >/dev/null 2>&1
  if ! wait_until -i 0.5 25 gb_raise; then
    no_result "cửa sổ Grok Build trên dự án tạm không ra trước; không gõ gì"
    return 1
  fi
  sleep 3  # Fixed: the page loads after its window is in front and nothing readable says when
}
gb_raise() {
  osascript -e 'tell application "System Events" to tell process "Cursor" to perform action "AXRaise" of (first window whose name contains "dau-selftest")' >/dev/null 2>&1
  front_ok Cursor dau-selftest
}
# Saves the file, which is this run's own, so that closing asks nothing, and closes the window.
gb_close() {
  stopped || ! front_ok Cursor dau-selftest \
    || send_keys Cursor dau-selftest '{esc}{wait:200}{cmd+1}{wait:200}{cmd+s}' >/dev/null
  sleep 0.5
  osascript -e 'tell application "System Events" to tell process "Cursor" to click (first button of (first window whose name contains "dau-selftest") whose subrole is "AXCloseButton")' >/dev/null 2>&1
  sleep 0.5
  osascript -e 'tell application "System Events" to tell process "Cursor" to click button "Don'"'"'t Save" of sheet 1 of (first window whose name contains "dau-selftest")' >/dev/null 2>&1
}
# Types into the box that the keys $1 open, reads it back and empties it. Text that has the file's
# own lines in it means the keys went to the editor: no result for the box.
gb_box() { # keys-that-open-it
  local text
  gb_open || { gb_close; return 0; }
  send_keys Cursor dau-selftest "$1" >/dev/null || { gb_close; return 0; }
  sleep 1  # Fixed: time for the box to take the focus, which nothing readable tells
  select_dau; type_keys Cursor dau-selftest
  shot_window Cursor "$app"
  text="$(copy_all Cursor dau-selftest)"
  if [[ "$text" == *"Ghi chú"* ]]; then
    no_result "phím vào tệp đang mở, không vào ô cần đo ($1 không mở được ô)"
  else
    stopped || send_keys Cursor dau-selftest '{cmd+a}{wait:100}{delete}' >/dev/null
    print -r -- "$text"
  fi
  gb_close
}
run_grokbuildfind()   { gb_box '{cmd+f}'; }
run_grokbuildsearch() { gb_box '{cmd+shift+f}'; }
run_grokbuildopen()   { gb_box '{cmd+p}'; }
run_grokbuildcommit() { gb_box '{ctrl+shift+g}'; }

# The editor on a file that has text, where Tab suggestions may show while the keys come. What the
# keys gave is what follows the file's own text.
run_grokbuildfile() {
  local text
  gb_open || { gb_close; return 0; }
  send_keys Cursor dau-selftest '{cmd+1}{wait:200}{cmd+down}' >/dev/null || { gb_close; return 0; }
  select_dau; type_keys Cursor dau-selftest
  shot_window Cursor "$app"
  text="$(copy_all Cursor dau-selftest)"
  if [[ "$text" == "$GB_SEED"* ]]; then print -r -- "${text#"$GB_SEED"$'\n'}"
  else stopped || no_result "chữ đọc lại không bắt đầu bằng chữ có sẵn của tệp"; fi
  gb_close
}

# Types $1 into the prompt, then clicks in the editor, right of the agent pane: ⌘1 does not bring the
# focus back from the prompt.
gb_leave_in_chat() {
  local xy
  send_keys Cursor dau-selftest '{cmd+l}{wait:1500}' >/dev/null || return 1
  select_dau
  send_keys Cursor dau-selftest "$1" 80 >/dev/null || return 1
  xy="$(guarded Cursor dau-selftest 'tell application "System Events" to tell process "Cursor"
    set w to value of attribute "AXFocusedWindow"
    set {x, y} to position of w
    set {sw, sh} to size of w
    return ((x + sw * 0.7) as integer as text) & " " & ((y + sh * 0.5) as integer as text)
  end tell')" || return 1
  $POINTER click ${=xy}
  sleep 0.5  # Fixed: the focus change shows nowhere readable
}

# The prompt box of the agent pane (⌘L) right after typing in the editor of the same window: the
# editor counts positions from the start of the word, the prompt from the start of its text, and
# both answer through one client (docs/internal/research/MonacoInput.md 6.4). The words typed in
# the file come first, or Dấu has not met the editor's positions yet. EDITOR_KEYS replaces them: the
# empty prompt answers with the text left before the caret there (section 3), so ending on a word is
# another case than ending on a space. Nothing is read or selected before the keys, so the first one
# meets the prompt as ⌘L left it. --keys with its own {cmd+l} is typed whole from the editor on, so
# that --busy also holds the page at ⌘L; --expect is then the text of the prompt. Keys that stay in
# the editor go to this run's own file, and the text read back shows it.
# CHAT_KEYS are typed into the prompt before the editor, and stay there.
run_grokbuildeditorchat() {
  local text
  gb_open || { gb_close; return 0; }
  [[ -z "${CHAT_KEYS:-}" ]] || gb_leave_in_chat "$CHAT_KEYS" || { gb_close; return 0; }
  send_keys Cursor dau-selftest '{cmd+1}{wait:200}{cmd+down}' >/dev/null || { gb_close; return 0; }
  select_dau
  if [[ "$KEYS" != *'{cmd+l}'* ]]; then
    send_keys Cursor dau-selftest "${EDITOR_KEYS:-chieeuf nayf hocj baif }" 80 >/dev/null || { gb_close; return 0; }
    send_keys Cursor dau-selftest '{wait:500}{cmd+l}{wait:1500}' >/dev/null || { gb_close; return 0; }
  fi
  type_keys Cursor dau-selftest
  shot_window Cursor "$app"
  text="$(copy_all Cursor dau-selftest)"
  if [[ "$text" == *"Ghi chú"* ]]; then
    no_result "phím vào tệp đang mở, không vào ô chat"
  else
    stopped || send_keys Cursor dau-selftest '{cmd+a}{wait:100}{delete}' >/dev/null
    print -r -- "$text"
  fi
  gb_close
}

# The integrated terminal: the cell of vscodeterm (vscode_cell) in a new terminal of the window.
run_grokbuildterm() {
  gb_open || { gb_close; return 0; }
  rm -f "$VSCODE_RAW" "$VSCODE_LINE" "$VSCODE_STARTED" "$VSCODE_READY"
  vscode_cell > "$VSCODE_CELL"
  send_keys Cursor dau-selftest '{ctrl+shift+kc:50}' >/dev/null || { gb_close; return 0; }
  sleep 3  # Fixed: as in vscode_start_cell
  print -rn -- " /bin/zsh -f ${(qq)VSCODE_CELL} ${(qq)VSCODE_RAW} ${(qq)VSCODE_LINE} ${(qq)VSCODE_STARTED} ${(qq)VSCODE_READY}" | pbcopy
  send_keys Cursor dau-selftest '{cmd+v}{wait:300}{return}' >/dev/null
  if ! wait_until -i 0.3 20 test -e "$VSCODE_READY"; then
    stopped || no_result "lệnh dán không chạy trong terminal của Grok Build sau 20 giây"
  else
    select_dau; type_keys Cursor dau-selftest
    shot_window Cursor "$app"
    vscode_end_line Cursor dau-selftest
    if [[ -e "$VSCODE_LINE" ]]; then print -r -- "$(<"$VSCODE_LINE")"
    else stopped || no_result "cell của terminal không ghi tệp dòng (dòng chưa kết thúc sau ⌃D)"; fi
  fi
  vscode_stop_cell
  gb_close
}

# The file opened inside the agents window: a .txt file, since that window shows a Markdown file as a
# preview, and a click in its text, since the focus stays in the prompt. ⌘P takes the pasted name; Return would go to the prompt,
# and so to an agent, if ⌘P had not opened, so the file is opened by the command line instead.
# --keys with its own {cmd+l} goes on in the prompt, which is then read back, as in grokbuildeditorchat.
run_grokbuildagentsfile() {
  local text agents before xy
  before="$(osascript -e 'tell application "System Events" to count windows of process "Cursor"' 2>/dev/null)"
  gb_project ghi-chu.txt || { no_result "không tạo được dự án tạm $GB_DIR"; return 0; }
  "$(grokbuild_cli)" --glass --suppress-popups-on-startup --disable-workspace-trust \
    "$GB_DIR" --goto "$GB_FILE:5:1" >/dev/null 2>&1
  osascript -e 'tell application "System Events" to set frontmost of process "Cursor" to true' >/dev/null 2>&1
  wait_until -i 0.5 25 front_ok Cursor
  sleep 4  # Fixed: as in gb_open
  agents="$(front_window_name Cursor)"
  xy="$(guarded Cursor "$agents" 'tell application "System Events" to tell process "Cursor"
    set w to value of attribute "AXFocusedWindow"
    set {x, y} to position of w
    set {sw, sh} to size of w
    return ((x + sw * 0.7) as integer as text) & " " & ((y + sh * 0.5) as integer as text)
  end tell')" || return 0
  $POINTER click ${=xy}
  sleep 0.5  # Fixed: the focus change shows nowhere readable
  shot_window Cursor "$app-1-open"
  # Nothing is typed until the copy proves that the focus is in the file.
  text="$(COPY_ALLOW_EMPTY=1 copy_all Cursor "$agents")"
  if [[ "$text" != "# Ghi chú"* ]]; then
    stopped || no_result "cửa sổ Agents (\"$agents\") không mở tệp ở khung bên; không gõ gì"
    gb_close_agents "$agents" "$before"
    return 0
  fi
  send_keys Cursor "$agents" '{cmd+down}' >/dev/null || return 0
  select_dau; type_keys Cursor "$agents"
  shot_window Cursor "$app"
  text="$(copy_all Cursor "$agents")"
  if [[ "$KEYS" == *'{cmd+l}'* ]]; then
    if [[ "$text" == *"Ghi chú"* ]]; then no_result "phím vào tệp đang mở, không vào ô chat"
    else
      stopped || send_keys Cursor "$agents" '{cmd+a}{wait:100}{delete}' >/dev/null
      print -r -- "$text"
    fi
  elif [[ "$text" == "$GB_SEED"* ]]; then print -r -- "${text#"$GB_SEED"$'\n'}"
  else stopped || no_result "chữ đọc lại không bắt đầu bằng chữ có sẵn của tệp"; fi
  stopped || send_keys Cursor "$agents" '{cmd+s}' >/dev/null
  gb_close_agents "$agents" "$before"
}
# Closes the agents window $1 when Grok Build had no window before the cell ($2): else it is the user's.
gb_close_agents() { # title windows-before
  [[ "${2:-0}" == 0 && -n "$1" ]] || return 0
  sleep 0.5
  osascript - "$1" >/dev/null 2>&1 <<'OSA'
on run argv
  tell application "System Events" to tell process "Cursor" to click (first button of (first window whose name is (item 1 of argv)) whose subrole is "AXCloseButton")
end run
OSA
}

# --busy for the Grok Build cells: while the keys are typed, the processes that draw its pages are
# paused for BUSY_MS of every BUSY_PERIOD ms, as a page busy with other work answers late. Only when
# Grok Build had no window as the run started: pausing them would freeze the user's own windows.
gb_renderers() { ps -Ao pid=,command= | awk '/\/Grok Build\.app\// && /--type=renderer/ { print $1 }'; }
gb_pause_loop() {
  local -a held=()
  trap 'kill -CONT $held 2>/dev/null; exit 0' TERM INT EXIT
  while :; do
    held=(${(f)"$(gb_renderers)"})
    (( ${#held} )) && kill -STOP $held 2>/dev/null
    sleep $(( BUSY_MS / 1000.0 ))
    (( ${#held} )) && kill -CONT $held 2>/dev/null
    sleep $(( (BUSY_PERIOD - BUSY_MS) / 1000.0 ))
  done
}
