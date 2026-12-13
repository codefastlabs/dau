# Cuts one cell's lines out of a Debug Dấu's diagnostics log (DiagnosticLog), by record
# sequence number rather than by time: `log show --start` takes whole seconds, so a window can
# hold the lines of the cell before. Read by typing/run.sh (save_cell_evidence) and checked by
# typing/check-cell-log.sh.
#
# Input: `log show --style compact` lines of the input method's subsystem. Every record line
# (key, replace, event, handle_tail) carries ` seq=`, numbered per process; key and replace lines
# of one key share it. A `drain trigger=` line closes each drain, with the process's counters:
# `created` (records numbered so far, kept or dropped), `dropped`, `pending` (not yet written).
#
# The cell is bounded by two drains the script asks for with `notifyutil -p`, found by `at_ns`
# (CLOCK_UPTIME_RAW when the drain began, uptime-ns in the script):
#   start drain  the first `trigger=request` drain begun at or after start_post and done
#                (at_ns + drain_ns) before typed_from, that is, before the first key of the cell;
#   end drain    the first `trigger=request` drain begun at or after end_post, asked for after the
#                last key.
# The cell's records are the end drain's process's records with start.created < seq <=
# end.created. With no start drain, a log the process started during the cell (its drain 1 begun
# at or after start_post) bounds it at seq 0; anything else has no lower bound.
#
# Variables: mode, start_post, typed_from, end_post, status_file.
#   mode=start  exit 0 when a request drain begun at or after start_post is in the input.
#   mode=end    exit 0 when the end drain is in the input.
#   mode=cut    prints the cell's lines (records once each, then the drains after the start drain
#               up to the end drain) and writes one line to status_file:
#                 ok records=N drains=K duplicates=D
#                 dropped records=N dropped=D drains=K duplicates=D   (the ring dropped D records)
#                 none <reason>                                       (prints no line)

function field(text, name,   m) {
  if (match(text, "(^| )" name "=[^ ]*")) {
    m = substr(text, RSTART, RLENGTH); sub(/^ /, "", m); sub(/^[^=]*=/, "", m); return m
  }
  return ""
}

{
  if (!match($0, /\] \[[^]]*\] /)) next
  msg = substr($0, RSTART + RLENGTH)
  if (!match($4, /\[[0-9]+:/)) next
  pid = substr($4, RSTART + 1, RLENGTH - 2)
  if (msg ~ /^drain trigger=/) {
    n_drain++
    d_at[n_drain] = field(msg, "at_ns") + 0; d_end[n_drain] = d_at[n_drain] + field(msg, "drain_ns")
    d_pid[n_drain] = pid; d_text[n_drain] = $0
    d_trigger[n_drain] = field(msg, "trigger"); d_index[n_drain] = field(msg, "drain_index") + 0
    d_created[n_drain] = field(msg, "created") + 0; d_dropped[n_drain] = field(msg, "dropped") + 0
    d_pending[n_drain] = field(msg, "pending") + 0
    next
  }
  seq = field(msg, "seq")
  if (seq == "") next
  kind = msg; sub(/ .*/, "", kind)
  line_key = pid ":" kind ":" seq
  if (line_key in seen_line) { duplicates[line_key] = 1; next }
  seen_line[line_key] = 1
  n_rec++
  r_pid[n_rec] = pid; r_seq[n_rec] = seq + 0; r_text[n_rec] = $0
}

function first_request(since, until, want_pid,   i) {
  for (i = 1; i <= n_drain; i++) {
    if (d_trigger[i] != "request" || d_at[i] < since + 0) continue
    if (until != "" && d_end[i] >= until + 0) continue
    if (want_pid != "" && d_pid[i] != want_pid) continue
    return i
  }
  return 0
}

function verdict(text) {
  print text > status_file
  close(status_file)
}

END {
  if (mode == "start") exit(first_request(start_post, "", "") ? 0 : 1)
  if (mode == "end") exit(first_request(end_post, "", "") ? 0 : 1)

  e = first_request(end_post, "", "")
  if (!e) { verdict("none không thấy dòng drain trigger=request sau yêu cầu xả cuối ô"); exit 0 }
  pid = d_pid[e]
  if (d_pending[e] > 0) { verdict("none lần xả cuối ô còn " d_pending[e] " bản ghi chưa ghi"); exit 0 }
  other = first_request(start_post, typed_from, "")
  s = first_request(start_post, typed_from, pid)
  if (other && !s) { verdict("none bộ gõ đổi tiến trình trong ô (pid " d_pid[other] " rồi " pid ")"); exit 0 }
  if (s) {
    lo = d_created[s]; lo_dropped = d_dropped[s]; lo_index = d_index[s]
  } else {
    fresh = 0
    for (i = 1; i <= n_drain; i++)
      if (d_pid[i] == pid && d_index[i] == 1 && d_at[i] >= start_post + 0) fresh = 1
    if (!fresh) { verdict("none không có mốc đầu ô (không thấy lần xả theo yêu cầu đầu ô)"); exit 0 }
    lo = 0; lo_dropped = 0; lo_index = 0
  }
  hi = d_created[e]
  for (i = 1; i <= n_rec; i++) {
    if (r_pid[i] != pid || r_seq[i] <= lo || r_seq[i] > hi) continue
    if (!(r_seq[i] in found_seq)) { found_seq[r_seq[i]] = 1; found++ }
  }
  expected = hi - lo
  dropped = d_dropped[e] - lo_dropped
  missing = expected - dropped - found
  if (missing != 0) {
    verdict("none log " (missing > 0 ? "thiếu " missing : "thừa " (-missing)) " bản ghi (cần " expected ", bị bỏ " dropped ", thấy " found ")")
    exit 0
  }
  dup = 0
  for (k in duplicates) { split(k, part, ":"); if (part[1] == pid && part[3] + 0 > lo && part[3] + 0 <= hi) dup++ }
  for (i = 1; i <= n_rec; i++)
    if (r_pid[i] == pid && r_seq[i] > lo && r_seq[i] <= hi) print r_text[i]
  drains = 0
  for (i = 1; i <= n_drain; i++)
    if (d_pid[i] == pid && d_index[i] > lo_index && d_index[i] <= d_index[e]) { print d_text[i]; drains++ }
  if (dropped > 0) verdict("dropped records=" found " dropped=" dropped " drains=" drains " duplicates=" dup)
  else verdict("ok records=" found " drains=" drains " duplicates=" dup)
}
