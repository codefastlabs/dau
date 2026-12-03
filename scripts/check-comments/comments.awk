# Reads the comments of Swift, TypeScript and zsh files and reports what
# docs/internal/CodeComments.md can check by machine. Run by check.sh, which says what the
# variables are; output is tab-separated records:
#   F <file:line> <reason> <text>        blocking: the comment tells history or session context
#   B <file:line> <lines>                a comment block longer than 6 lines
#   D <locations> <sentence>             a comment sentence (8+ words) found in 2+ places
#   S <area> <non-blank lines> <comment lines>
#   R <added non-blank lines> <added comment lines>
#   N <files checked>

function area_of(path,   p, n) {
  n = split(path, p, "/")
  if ((p[1] == "Packages" || p[1] == "Apps") && n > 2) return p[1] "/" p[2]
  return p[1]
}

# First match of re in t that is not glued to word characters, by the classes badpre and
# badpost; sets BPOS and BLEN, returns 0 when there is none.
function bmatch(t, re, badpre, badpost,   off, rest, pre, post) {
  off = 0; rest = t
  while (match(rest, re)) {
    pre = (off + RSTART > 1) ? substr(t, off + RSTART - 1, 1) : ""
    post = substr(rest, RSTART + RLENGTH, 1)
    if (pre !~ badpre && post !~ badpost) { BPOS = off + RSTART; BLEN = RLENGTH; return 1 }
    off += RSTART + RLENGTH - 1
    rest = substr(rest, RSTART + RLENGTH)
  }
  return 0
}

function month_words() {
  return "(Jan(uary)?|Feb(ruary)?|Mar(ch)?|Apr(il)?|May|June?|July?|Aug(ust)?|Sep(t(ember)?)?|Oct(ober)?|Nov(ember)?|Dec(ember)?)"
}

function find_date(t,   d, m, s) {
  if (bmatch(t, "[0-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]", "[A-Za-z0-9_./-]", "[0-9]")) return substr(t, BPOS, BLEN)
  if (bmatch(t, "[0-3]?[0-9]/[01]?[0-9]/[0-9][0-9]([0-9][0-9])?", "[A-Za-z0-9_/.]", "[A-Za-z0-9_/]")) return substr(t, BPOS, BLEN)
  if (bmatch(t, month_words() "\\.? [0-9][0-9]?(st|nd|rd|th)?,? [0-9][0-9][0-9][0-9]", "[A-Za-z0-9_]", "[A-Za-z0-9_]")) return substr(t, BPOS, BLEN)
  if (bmatch(t, "[0-9][0-9]?(st|nd|rd|th)? (of )?" month_words() ",? [0-9][0-9][0-9][0-9]", "[A-Za-z0-9_]", "[A-Za-z0-9_]")) return substr(t, BPOS, BLEN)
  return ""
}

function find_hash(t,   off, rest, tok, pre, post) {
  off = 0; rest = t
  while (match(rest, /[0-9a-f]+/)) {
    tok = substr(rest, RSTART, RLENGTH)
    pre = (off + RSTART > 1) ? substr(t, off + RSTART - 1, 1) : ""
    post = substr(rest, RSTART + RLENGTH, 1)
    if (length(tok) >= 7 && length(tok) <= 40 && tok ~ /[0-9]/ && tok ~ /[a-f]/ && tok !~ /^(a1b2c3d|abc1234|abcd123|abcdef0|1234abc)/ \
        && pre !~ /[A-Za-z0-9_.#%-]/ && post !~ /[A-Za-z0-9_-]/) return tok
    off += RSTART + RLENGTH - 1
    rest = substr(rest, RSTART + RLENGTH)
  }
  return ""
}

# Apple chips are written M1, M3 Max: not a milestone.
function find_milestone(t,   off, tail, head) {
  off = 0
  while (bmatch(substr(t, off + 1), "M[0-9]+", "[A-Za-z0-9_./-]", "[A-Za-z0-9_/-]")) {
    tail = substr(t, off + BPOS + BLEN); head = substr(t, 1, off + BPOS - 1)
    if (tail !~ /^ [0-9]/ && tail !~ /^ (Max|Pro|Ultra|chip|Mac|MacBook|machine|CPU|GPU)/ && head !~ /Apple $/) return substr(t, off + BPOS, BLEN)
    off += BPOS + BLEN - 1
  }
  return ""
}

function find_phrase(lt,   p, rest, off, pre, post, i, k) {
  for (i = 1; i <= nphrase; i++) {
    p = phrase[i]; off = 0; rest = lt
    while ((k = index(rest, p)) > 0) {
      pre = (off + k > 1) ? substr(lt, off + k - 1, 1) : ""
      post = substr(rest, k + length(p), 1)
      if (pre !~ /[a-z0-9_]/ && post !~ /[a-z0-9_]/) return p
      off += k + length(p) - 1
      rest = substr(rest, k + length(p))
    }
  }
  return ""
}

function check_text(loc, t, header,   hit) {
  if ((hit = find_date(t)) != "") fail(loc, "ngày tháng", hit, t)
  if ((hit = find_hash(t)) != "") fail(loc, "mã commit", hit, t)
  # Only a path of one run (a timestamp segment) is session context; build/ or build/logs/ is not.
  if (match(t, /(^|[^A-Za-z0-9_\/])build\/[A-Za-z0-9_.\/-]*[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][-_T]?[0-9][0-9][0-9][0-9]/)) fail(loc, "đường dẫn của một lượt chạy trong build/", "build/…", t)
  if ((hit = find_milestone(t)) != "") fail(loc, "mốc hoặc bước kế hoạch", hit, t)
  if ((hit = find_phrase(tolower(t))) != "") fail(loc, "cụm từ kể lịch sử", hit, t)
}

function fail(loc, why, hit, t) {
  if (length(t) > 110) t = substr(t, 1, 107) "..."
  printf "F\t%s\t%s (%s)\t%s\n", loc, why, hit, t
}

function add_sentences(text, loc, addflag,   parts, n, i, norm, w, k) {
  gsub(/[ \t]+/, " ", text)
  n = split(text, parts, /[.!?]( |$)/)
  for (i = 1; i <= n; i++) {
    norm = tolower(parts[i]); gsub(/[^a-z0-9 ]/, " ", norm); gsub(/ +/, " ", norm)
    sub(/^ /, "", norm); sub(/ $/, "", norm)
    if (split(norm, w, " ") < 8) continue
    if (index(occ[norm], "|" loc "|") == 0) { occ[norm] = occ[norm] "|" loc "|"; cnt[norm]++ }
    if (addflag) addany[norm] = 1
    if (!(norm in orig)) { k = parts[i]; sub(/^ +/, "", k); orig[norm] = (length(k) > 90) ? substr(k, 1, 87) "..." : k }
  }
}

function close_block() {
  if (blen > 0) {
    if (chg && blen > 6 && (allmode || badd)) printf "B\t%s:%d\t%d\n", cur, bstart, blen
    add_sentences(btext, cur ":" bstart, chg && badd)
  }
  blen = 0
}

function trim(s) { sub(/^[ \t*!\/]+/, "", s); sub(/[ \t]+$/, "", s); return s }

# Splits one line into code and comment; sets sc_code (1 when any code), sc_has (1 when any
# comment) and sc_text. Strings and block comments carry over lines in c-like files.
function scan_c(s,   i, n, c, d, j, h, q) {
  n = length(s); sc_code = 0; sc_has = 0; sc_text = ""; i = 1
  while (i <= n) {
    c = substr(s, i, 1)
    if (inblock) {
      sc_has = 1
      j = index(substr(s, i), "*/")
      if (j == 0) { sc_text = sc_text " " substr(s, i); i = n + 1 }
      else { sc_text = sc_text " " substr(s, i, j - 1); inblock = 0; i += j + 1 }
      continue
    }
    if (strq != "") {
      sc_code = 1
      if (strq == "\"\"\"") {
        if (c == "\\") { i += 2; continue }
        if (substr(s, i, 3) == "\"\"\"") { strq = ""; i += 3; continue }
      } else {
        if (c == "\\" && strh == 0) { i += 2; continue }
        if (c == strq && (strh == 0 || substr(s, i + 1, strh) == substr("##########", 1, strh))) { i += 1 + strh; strq = ""; continue }
      }
      i++; continue
    }
    d = substr(s, i, 2)
    if (d == "//") { sc_has = 1; sc_text = sc_text " " substr(s, i + 2); i = n + 1; continue }
    if (d == "/*") { inblock = 1; sc_has = 1; i += 2; continue }
    if (c == "\"") {
      sc_code = 1
      h = 0; while (i - h - 1 >= 1 && substr(s, i - h - 1, 1) == "#") h++
      strh = h
      if (lang == "swift" && substr(s, i, 3) == "\"\"\"") { strq = "\"\"\""; i += 3 } else { strq = "\""; i++ }
      continue
    }
    if ((c == "'" && lang == "ts") || c == "`") { sc_code = 1; strq = c; strh = 0; i++; continue }
    if (c != " " && c != "\t") sc_code = 1
    i++
  }
  if (strq == "\"" || strq == "'") strq = ""
  sc_text = trim(sc_text)
}

function scan_sh(s,   i, n, c, q, rest) {
  n = length(s); sc_code = 0; sc_has = 0; sc_text = ""; q = ""; i = 1
  while (i <= n) {
    c = substr(s, i, 1)
    if (q == "'") { sc_code = 1; if (c == "'") q = ""; i++; continue }
    if (q == "\"") { sc_code = 1; if (c == "\\") { i += 2; continue } if (c == "\"") q = ""; i++; continue }
    if (c == "\\") { sc_code = 1; i += 2; continue }
    if (c == "'" || c == "\"") { sc_code = 1; q = c; i++; continue }
    if (c == "#" && (i == 1 || substr(s, i - 1, 1) ~ /[ \t]/)) { sc_has = 1; sc_text = trim(substr(s, i + 1)); return }
    if (c != " " && c != "\t") sc_code = 1
    i++
  }
}

function start_file() {
  cur = FILENAME
  if (pre != "" && index(cur, pre) == 1) { cur = substr(cur, length(pre) + 1); chg = 1 } else chg = allmode
  if (cur ~ /\.sh$/) lang = "sh"; else if (cur ~ /\.swift$/) lang = "swift"; else lang = "ts"
  inblock = 0; strq = ""; strh = 0; blen = 0; heredoc = ""; hdr_open = (lang == "sh")
  if (chg) nfiles++
  area = area_of(cur)
}

function end_file() { close_block() }

FILENAME == phrasefile { if ($0 !~ /^(#|$)/) phrase[++nphrase] = $0; next }
FILENAME == mapfile {
  split($0, m, "\t")
  for (k = m[2]; k < m[2] + m[3]; k++) added[m[1], k] = 1
  next
}

FNR == 1 { if (cur != "") end_file(); start_file() }

{
  line = $0
  shebang = (FNR == 1 && lang == "sh" && line ~ /^#!/)
  nonblank = (line !~ /^[ \t]*$/)
  ishdr = 0; sc_code = 1; sc_has = 0; sc_text = ""
  if (shebang) { sc_has = 0 }
  else if (lang == "sh") {
    if (heredoc != "") {
      t = line; if (heredocdash) sub(/^\t+/, "", t)
      if (t == heredoc) heredoc = ""
    } else {
      scan_sh(line)
      if (!sc_has && index(line, "<<") && match(line, /<<-?[ \t]*(\\?[A-Z_][A-Z0-9_]*|["'][A-Za-z_][A-Za-z0-9_]*["'])/)) {
        h = substr(line, RSTART, RLENGTH); heredocdash = (h ~ /^<<-/)
        sub(/^<<-?[ \t]*\\?["']?/, "", h); sub(/["']$/, "", h); heredoc = h
      }
    }
    if (hdr_open) { if (sc_has && !sc_code && !shebang) ishdr = 1; else hdr_open = 0 }
  } else scan_c(line)
  if (shebang) hdr_open = 1

  isadd = chg && (allmode || ((cur, FNR) in added))
  pure = sc_has && !sc_code
  if (chg && !shebang && nonblank && !ishdr) {
    tot_nb[area]++
    if (sc_has) tot_cm[area]++
    if (isadd) { add_nb++; if (sc_has) add_cm++ }
  }
  if (isadd && sc_has) check_text(cur ":" FNR, sc_text, ishdr)

  if (ishdr) close_block()
  else if (pure) {
    if (blen == 0) { bstart = FNR; btext = ""; badd = 0 }
    blen++; btext = btext " " sc_text
    if (isadd) badd = 1
  } else {
    close_block()
    if (sc_has && sc_text != "") add_sentences(sc_text, cur ":" FNR, isadd)
  }
}

END {
  if (cur != "") end_file()
  for (a in tot_nb) printf "S\t%s\t%d\t%d\n", a, tot_nb[a], tot_cm[a]
  printf "R\t%d\t%d\n", add_nb, add_cm
  printf "N\t%d\n", nfiles
  for (k in cnt) if (cnt[k] >= 2 && (allmode || (k in addany))) {
    locs = occ[k]; gsub(/\|\|/, " ", locs); gsub(/\|/, "", locs)
    printf "D\t%s\t%s\n", locs, orig[k]
  }
}
