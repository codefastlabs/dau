# Part of typing/run.sh, sourced by it, never run alone: the prompt boxes of Grok Build's agents window, Antigravity and Grok Build's agent panel.
# Side effects: as typing/run.sh, which sources it
# Return is never sent to any of these boxes: nothing goes to an agent.

# The prompt box of the agents window of Grok Build (one app and process, two kinds of
# window: this one and the IDE windows, see run_grokbuildchat). ⌘N starts a new agent with an empty
# prompt; a prompt that is not empty (the user's draft) stops the run before anything is typed.
# The prompt is emptied at the end. The app was named Cursor up to 3.32; from 3.34 it titles that
# window "Grok Build <version>".
run_grokbuildagents() {
  open -b "$GROKBUILD_ID"
  local agents
  agents="$(osascript -e 'tell application "System Events" to tell process "Cursor"
    set frontmost to true
    set w to first window whose name is "Cursor Agents" or name starts with "Grok Build "
    perform action "AXRaise" of w
    return name of w
  end tell' 2>/dev/null)"
  agents="${agents:-Cursor Agents}"
  wait_until -i 0.3 15 front_ok Cursor "$agents"
  send_keys Cursor "$agents" '{cmd+n}' \
    >/dev/null || return 0
  sleep 0.5  # Fixed: time for Grok Build to open the new draft; read back next
  local draft
  draft="$(COPY_ALLOW_EMPTY=1 copy_all Cursor "$agents")"
  if [[ -n "$draft" ]]; then
    log_error "Dừng: ô nhập Agents của Grok Build không trống — không gõ gì"
    stop_run front "ô nhập Agents của Grok Build không trống"
    return 0
  fi
  select_dau; type_keys Cursor "$agents"
  copy_all Cursor "$agents"
  send_keys Cursor "$agents" '{cmd+a}{wait:100}{delete}' >/dev/null
}

# The message box of Antigravity 2.x (an Electron agent app: one window, no editor of its own).
# Seen in 2.33.0: ⌘N starts a new conversation and moves the focus into the box, AXTextArea
# "Message input". A box that is not empty (a draft) stops the run before anything is typed.
# The box is emptied at the end. The tree of the window's web content is asked for once
# (AXManualAccessibility), before ⌘N: asked again on every check, a freshly started app (2.42.0)
# never reported the box, and asked once it did within seconds.
ag_focus() {
  [[ "$(osascript -e 'tell application "System Events" to tell process "Antigravity" to get {role, description} of (value of attribute "AXFocusedUIElement")' 2>/dev/null)" == "AXTextArea, Message input" ]]
}
run_antigravity() {
  open -a Antigravity
  osascript -e 'tell application "System Events" to tell process "Antigravity"
    set frontmost to true
    perform action "AXRaise" of (first window whose name is "Antigravity")
  end tell' >/dev/null 2>&1
  wait_until -i 0.3 15 front_ok Antigravity Antigravity
  osascript -e 'tell application "System Events" to tell process "Antigravity" to set value of attribute "AXManualAccessibility" to true' >/dev/null 2>&1
  send_keys Antigravity Antigravity '{cmd+n}' \
    >/dev/null || return 0
  if ! wait_until -i 0.5 15 ag_focus; then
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
  shot_window Antigravity antigravity
  copy_all Antigravity Antigravity
  send_keys Antigravity Antigravity '{cmd+a}{wait:100}{delete}' >/dev/null
}

# The same prompt box in an IDE window of Grok Build: ⌘L opens a "New Agent" tab on the left of the
# window, with the same prompt box, and the editor moves to the right; that is where IDE users
# write to the agent. Steps: the IDE window on an empty file of this run (raised, as Grok Build may
# keep the agents window focused); ⌘L through the guard, so the key only goes to that window; the
# focus must be in the prompt box before anything is typed (Accessibility: AXTextArea
# "Prompt"); a box that is not empty stops the run. At the end the box is emptied, the agent
# tab closed with ⌘W and the window closed without saving (the file is this run's own and
# empty). Seen in 3.30.14: ⌘L moves the focus into the box by itself; the placeholder is
# not exposed through any accessibility attribute. Status 0 when the focused element of Grok Build
# is the agent prompt box.
grokbuild_chat_focus() {
  local out
  # Electron builds its accessibility tree only when asked: without AXManualAccessibility
  # the process has no focused element at all (seen). Setting it lasts for this
  # process only.
  osascript -e 'tell application "System Events" to tell process "Cursor" to set value of attribute "AXManualAccessibility" to true' >/dev/null 2>&1
  out="$(osascript -e 'tell application "System Events" to tell process "Cursor" to get {role, description} of (value of attribute "AXFocusedUIElement")' 2>/dev/null)"
  [[ "$out" == "AXTextArea, Prompt" ]]
}
run_grokbuildchat() {
  local file="$WORK/dau-selftest.txt" draft
  open_editor_window Cursor "$(grokbuild_cli)" "$file"
  osascript -e 'tell application "System Events" to tell process "Cursor" to set value of attribute "AXManualAccessibility" to true' >/dev/null 2>&1
  # Fixed: the window loads for a moment after it is in front, where a ⌘L is lost, and nothing
  # readable says when it takes one.
  sleep 3
  send_keys Cursor dau-selftest '{cmd+l}' \
    >/dev/null || { grokbuildchat_close; return 0; }
  if ! wait_until -i 0.3 10 grokbuild_chat_focus; then
    log_error "Dừng: focus của Grok Build không nằm trong ô nhập của agent (phần tử focus không phải ô \"Prompt\") — không gõ gì"
    stop_run front "focus không nằm trong ô nhập agent của cửa sổ IDE Grok Build, hoặc ô không trống"
    grokbuildchat_close
    return 0
  fi
  draft="$(COPY_ALLOW_EMPTY=1 copy_all Cursor dau-selftest)"
  if [[ -n "$draft" ]]; then
    log_error "Dừng: ô nhập agent của Grok Build không trống — không gõ gì"
    stop_run front "ô nhập agent của cửa sổ IDE Grok Build không trống"
    grokbuildchat_close
    return 0
  fi
  select_dau; type_keys Cursor dau-selftest
  copy_all Cursor dau-selftest
  grokbuildchat_close
}
# Empties the box, closes the agent tab, then the window without saving. The keys go
# through the guard; if the guard refuses (the window is not the front one), nothing is
# sent and the window is left for the user to close.
grokbuildchat_close() {
  # Off again: left on, it keeps Grok Build in screen reader mode, also in windows the user opens later.
  osascript -e 'tell application "System Events" to tell process "Cursor" to set value of attribute "AXManualAccessibility" to false' >/dev/null 2>&1
  # Fixed: time for the agent tab to close before the window does; nothing readable shows the tab.
  send_keys Cursor dau-selftest '{cmd+a}{wait:100}{delete}{wait:200}{cmd+w}' && sleep 0.5
  osascript -e 'tell application "System Events" to tell process "Cursor" to click (first button of (first window whose name contains "dau-selftest") whose subrole is "AXCloseButton")' >/dev/null 2>&1
}


