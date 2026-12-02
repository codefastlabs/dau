#!/bin/zsh
# Which build of Dấu is installed and running, against the repo.
# Side effects: none
#
# Usage:
#   scripts/dev/dau-version.sh             in a terminal: one row per bundle, the process and the
#                                          signing certificate, the verdict in a box and what to do
#                                          under it (scripts/README.md, "Bảng các bước"); piped or
#                                          for an assistant: the table below, unchanged
#   scripts/dev/dau-version.sh --summary   for scripts/dev/install-app.sh: one "KIND|TEXT" line per
#                                          finding (KIND: ok, warn, info), no table; a Debug build
#                                          installed on purpose is info, not warn
#
# Prints the commit (Resources/BuildCommit.txt, scripts/build/stamp-build-commit.sh) of the
# installed input method, of the Dấu.app in /Applications (with its signature) and of the
# Debug Dấu.app, each installed bundle's build configuration
# (Debug when signed with get-task-allow, D8), the repo's HEAD, and whether the
# running input method process started after the installed bundle was written (if not,
# switch input source away from Dấu and back, so macOS starts the new one). Also prints
# whether each installed bundle's signature still verifies (a revoked "Apple Development"
# certificate, e.g. after the same Apple ID made a new one on another Mac, shows here as
# CSSMERR_TP_CERT_REVOKED) and the Apple Development identities in the keychain, and warns
# when the Dấu.app in /Applications and the installed input method differ (D37).
# It also answers "is the day-to-day build the latest?" (the installed input method
# against ref main, the commit `install-app.sh` builds on main): "mới nhất" only when the build
# inputs are unchanged between the two commits (the paths that do not count: see the block
# below), the same Xcode and SDK built it, and it is a Release without "+";
# otherwise "cần cài lại" or "không rõ" with the reason and the command. Details: the block
# after the Debug line; the test-only overrides are listed there too.
# Reads only; changes nothing.
set -uo pipefail
root=${0:A:h:h:h}
source "${0:A:h:h}/lib/log.sh"
source "${0:A:h:h}/lib/bundle-config.sh"
summary=0
case ${1-} in
  '') ;;
  --summary) summary=1 ;;
  -h|--help) log_usage "$0"; exit 0 ;;
  *) log_die 2 "Tham số không hợp lệ: $1 (dùng: dau-version.sh [--summary])" ;;
esac
im="$HOME/Library/Input Methods/DauInputMethod.app"
app="$root/build/DerivedData.noindex/Build/Products/Debug/Dau.app"
host="/Applications/Dau.app"

commit_of() { # bundle
  local f="$1/Contents/Resources/BuildCommit.txt"
  if [[ -f $f ]]; then print -r -- "$(<"$f")"; else print -r -- "(không có mã commit)"; fi
}

signature_of() { # bundle -> "hợp lệ, Team X" or the codesign error
  local out team
  team=$(codesign -dv "$1" 2>&1 | sed -n 's/^TeamIdentifier=//p')
  if out=$(codesign --verify --strict "$1" 2>&1); then
    print -r -- "hợp lệ, Team ${team:-?}"
  else
    out=${out%%$'\n'*}   # first line: "<path>: <reason>"
    print -r -- "KHÔNG hợp lệ, Team ${team:-?}: ${out##*: }"
  fi
}

# --- What is there --------------------------------------------------------------------------------
head=$(git -C "$root" rev-parse --short=7 HEAD 2>/dev/null)
[[ -n $(git -C "$root" status --porcelain --untracked-files=no 2>/dev/null) ]] && head+="+"
im_commit='' im_cfg='' im_signature='' host_commit='' host_cfg='' host_signature='' app_commit=''
if [[ -d $im ]]; then
  im_commit=$(commit_of "$im") im_cfg=$(bundle_config "$im") im_signature=$(signature_of "$im")
  im_written=$(stat -f %m "$im/Contents/MacOS/DauInputMethod")
fi
if [[ -d $host ]]; then
  host_commit=$(commit_of "$host") host_cfg=$(bundle_config "$host") host_signature=$(signature_of "$host")
fi
# The app replaces the installed input method with its own at launch (D37): differing
# commits mean the app has not been opened since it was installed.
differ=0
[[ -n $im_commit && -n $host_commit && $host_commit != $im_commit ]] && differ=1
# Whether the installed build is the latest of main: the block below, not HEAD (a branch or
# uncommitted changes are not the day-to-day build).
[[ -d $app ]] && app_commit=$(commit_of "$app")

# --- Is the day-to-day build the latest? -------------------------------------------------------
# The answer to "bản dùng hằng ngày đã mới nhất chưa": the installed input method against ref
# main (the commit `install-app.sh` builds when run on main, not HEAD). "Latest" needs all three:
#   1. the build inputs are the same between the installed commit and main;
#   2. the same toolchain built it (DTXcodeBuild, DTSDKBuild in its Info.plist);
#   3. it is a Release with no "+" (no uncommitted changes) on its commit.
# Anything that cannot be read (commit not in git, no input method, no Xcode) is "cần cài lại" or
# "không rõ", never "mới nhất" (N5).
# Paths that do NOT count as build inputs (the only list, here): documentation, the website,
# CI and agent settings, any Markdown, and the test folders: none of them goes into Dấu.app.
# scripts/ is NOT excluded: the build calls scripts (stamp-build-commit.sh, check steps), so
# installing once too often is better than once too few.
# Test-only overrides (env): DAU_VERSION_MAIN_REF replaces "main", DAU_VERSION_INSTALLED_COMMIT the
# installed commit, DAU_VERSION_INSTALLED_XCODE_BUILD the installed DTXcodeBuild.
non_inputs=(':(exclude)docs' ':(exclude)site' ':(exclude).github' ':(exclude).claude'
            ':(exclude,glob)**/*.md' ':(exclude,glob)Apps/*/Tests/**' ':(exclude,glob)Packages/*/Tests/**')
reinstall_cmd="trên main, cây sạch: git pull --ff-only rồi scripts/dev/install-app.sh"

latest_verdict() { # prints "ok|<reason>", "reinstall|<reason>" or "unknown|<reason>"
  local main_ref=${DAU_VERSION_MAIN_REF:-main} built plist cfg
  if [[ ! -d $im ]]; then print -r -- "reinstall|chưa cài bộ gõ"; return; fi
  built=${DAU_VERSION_INSTALLED_COMMIT:-}
  if [[ -z $built ]]; then
    [[ -f $im/Contents/Resources/BuildCommit.txt ]] || { print -r -- "unknown|bộ gõ đã cài không ghi commit (BuildCommit.txt)"; return; }
    built=$(<"$im/Contents/Resources/BuildCommit.txt")
  fi
  [[ $built == *+ ]] && { print -r -- "reinstall|bộ gõ đã cài dựng từ cây có thay đổi chưa commit ($built)"; return; }
  [[ $built =~ '^[0-9a-f]{7,40}$' ]] || { print -r -- "unknown|không đọc được commit đã cài ('$built')"; return; }
  git -C "$root" cat-file -e "$built^{commit}" 2>/dev/null \
    || { print -r -- "reinstall|commit đã cài $built không có trong repo này"; return; }
  local main_sha
  main_sha=$(git -C "$root" rev-parse --verify --quiet --short=7 "$main_ref^{commit}") \
    || { print -r -- "unknown|không thấy ref $main_ref trong repo"; return; }
  cfg=$(bundle_config "$im")
  case $cfg in
    Release) ;;
    Debug) print -r -- "reinstall|bộ gõ đã cài là bản Debug (bản dùng hằng ngày là Release)"; return ;;
    *) print -r -- "unknown|không đọc được cấu hình của bộ gõ đã cài"; return ;;
  esac
  # Toolchain: installed DTXcodeBuild / DTSDKBuild against the Xcode and SDK of this Mac.
  local i_xc i_sdk n_xc n_sdk
  plist=$im/Contents/Info.plist
  i_xc=${DAU_VERSION_INSTALLED_XCODE_BUILD:-$(/usr/libexec/PlistBuddy -c "Print :DTXcodeBuild" "$plist" 2>/dev/null)}
  i_sdk=$(/usr/libexec/PlistBuddy -c "Print :DTSDKBuild" "$plist" 2>/dev/null)
  n_xc=$(xcodebuild -version 2>/dev/null | sed -n 's/^Build version //p')
  n_sdk=$(xcrun --sdk macosx --show-sdk-build-version 2>/dev/null | head -1)
  if [[ -z $i_xc || -z $i_sdk ]]; then print -r -- "unknown|bộ gõ đã cài không ghi DTXcodeBuild hoặc DTSDKBuild"; return; fi
  if [[ -z $n_xc || -z $n_sdk ]]; then print -r -- "unknown|không đọc được Xcode hoặc SDK hiện tại (xcodebuild -version, xcrun --show-sdk-build-version)"; return; fi
  if [[ $i_xc != $n_xc || $i_sdk != $n_sdk ]]; then
    print -r -- "reinstall|bộ công cụ dựng khác: đã cài Xcode $i_xc, SDK $i_sdk; hiện tại Xcode $n_xc, SDK $n_sdk"; return
  fi
  # Build inputs between the installed commit and main.
  local changed rc
  changed=$(git -C "$root" diff --name-only "$built" "$main_ref" -- . $non_inputs 2>/dev/null); rc=$?
  (( rc == 0 )) || { print -r -- "unknown|git diff $built $main_ref lỗi"; return; }
  if [[ -n $changed ]]; then
    local n first
    n=$(print -r -- "$changed" | wc -l | tr -d ' ')
    first=$(print -r -- "$changed" | head -5 | paste -sd ',' - | sed 's/,/, /g')
    print -r -- "reinstall|$n file đầu vào build đã đổi từ $built tới $main_ref ($main_sha): $first$( (( n > 5 )) && print -r -- ', …')"; return
  fi
  if [[ ${built} == ${main_sha}* || ${main_sha} == ${built}* ]]; then
    print -r -- "ok|bộ gõ đã cài là $main_ref ($main_sha); Release, cùng Xcode $n_xc, SDK $n_sdk"
  else
    print -r -- "ok|các commit sau ${built[1,7]} tới $main_ref ($main_sha) không đổi đầu vào build; cùng Xcode $n_xc, SDK $n_sdk"
  fi
}
verdict=$(latest_verdict)
verdict_kind=${verdict%%|*} verdict_text=${verdict#*|}

# Apple Development identities: valid, or why not (revoked, expired).
# find-identity prints "Matching identities" then "Valid identities only": keep the first list.
ids=$(security find-identity -p codesigning 2>/dev/null | sed '/Valid identities only/q' | grep -E '^ +[0-9]+\) .*"Apple Development' | sed -E 's/^ +[0-9]+\) [0-9A-F]+ //')

# The input method process: none, ok (started after the installed bundle was written), old or
# unknown (start time not readable: never claim an old build runs then).
pid=$(pgrep -f "Input Methods/DauInputMethod.app/Contents/MacOS/DauInputMethod" | head -1)
proc=none
if [[ -n $pid && -d $im ]]; then
  started=$(date -j -f "%a %b %d %T %Y" "$(ps -o lstart= -p $pid | sed 's/  */ /g; s/^ //; s/ $//')" +%s 2>/dev/null)
  if [[ -z $started ]]; then proc=unknown
  elif (( started >= im_written )); then proc=ok
  else proc=old; fi
fi

# --- --summary: one finding per line, for install-app.sh and doctor.sh ----------------------------
if (( summary )); then
  if [[ -z $im_commit ]]; then print -r -- "warn|Bộ gõ chưa cài trên tài khoản này"
  elif [[ $im_signature == hợp* ]]; then print -r -- "ok|Bộ gõ đã cài: $im_commit · $im_cfg, chữ ký $im_signature"
  else print -r -- "warn|Bộ gõ đã cài: $im_commit, chữ ký $im_signature"; fi
  (( differ )) && print -r -- "warn|Dấu.app ($host_commit) khác bộ gõ đã cài ($im_commit): mở Dấu.app một lần để nó thay bộ gõ"
  if [[ $verdict_kind == ok ]]; then print -r -- "ok|mới nhất: $verdict_text"
  # A Debug build is installed on purpose (a measurement, a day of trying it out).
  elif [[ $im_cfg == Debug ]]; then print -r -- "info|không phải bản dùng hằng ngày: $verdict_text"
  else print -r -- "warn|cần cài lại: $verdict_text"; fi
  case $proc in
    none) [[ -z $pid ]] && print -r -- "info|Tiến trình bộ gõ chưa chạy: macOS mở nó khi gõ phím với nguồn Dấu" ;;
    ok) print -r -- "ok|Tiến trình bộ gõ pid $pid chạy bản đã cài" ;;
    old) print -r -- "warn|Tiến trình bộ gõ pid $pid chạy bản CŨ: chuyển nguồn đầu vào ra rồi vào lại Dấu" ;;
    unknown) print -r -- "warn|Tiến trình bộ gõ pid $pid: không xác định bản nào (không đọc được giờ khởi động)" ;;
  esac
  exit 0
fi

# --- Plain output: the table, read by assistants and /dogfood -------------------------------------
reinstall_cmd="trên main, cây sạch: git pull --ff-only rồi scripts/dev/install-app.sh"
if (( ! DAU_LOG_LIVE )); then
  print -r -- "Repo:              $head"
  if [[ -n $im_commit ]]; then
    print -r -- "Bộ gõ đã cài:      $im_commit · $im_cfg  (ghi lúc $(stat -f '%Sm' "$im/Contents/MacOS/DauInputMethod"))"
    print -r -- "  chữ ký:          $im_signature"
  else
    print -r -- "Bộ gõ đã cài:      chưa cài"
  fi
  if [[ -n $host_commit ]]; then
    print -r -- "Dấu.app (/Applications): $host_commit · $host_cfg"
    print -r -- "  chữ ký:          $host_signature"
    if (( differ )); then
      log_warn "Dấu.app ($host_commit) khác bộ gõ đã cài ($im_commit)"
      log_hint "mở Dấu.app một lần để nó thay bộ gõ đã cài"
    fi
  fi
  [[ -n $app_commit ]] && print -r -- "Dấu.app (Debug):   $app_commit"
  case $verdict_kind in
    ok) log_ok "mới nhất: $verdict_text" ;;
    reinstall) log_warn "cần cài lại: $verdict_text"; log_hint "$reinstall_cmd" ;;
    *) log_warn "không rõ bản dùng hằng ngày đã mới nhất chưa: $verdict_text"; log_hint "$reinstall_cmd" ;;
  esac
  if [[ -z $ids ]]; then
    print -r -- "Chứng chỉ ký:      không có \"Apple Development\" trong keychain"
  else
    print -r -- "Chứng chỉ ký:"
    print -r -- "$ids" | while IFS= read -r l; do
      if [[ $l == *CSSMERR* ]]; then print -r -- "  KHÔNG dùng được: $l"; else print -r -- "  dùng được:       $l"; fi
    done
  fi
  if [[ -z $pid ]]; then
    print -r -- "Tiến trình bộ gõ:  chưa chạy (macOS mở khi gõ phím với nguồn Dấu)"
  else
    case $proc in
      unknown) print -r -- "Tiến trình bộ gõ:  pid $pid, không xác định bản nào (không đọc được giờ khởi động)" ;;
      ok) print -r -- "Tiến trình bộ gõ:  pid $pid, chạy bản đã cài" ;;
      old)
        print -r -- "Tiến trình bộ gõ:  pid $pid, đang chạy bản CŨ"
        log_warn "Tiến trình bộ gõ đang chạy bản CŨ (khởi động trước lúc bản đã cài được ghi)"
        log_hint "chuyển nguồn đầu vào ra rồi vào lại Dấu"
        ;;
    esac
  fi
  exit 0
fi

# --- Live view ------------------------------------------------------------------------------------
when() { # epoch -> "09:49 hôm nay" or "01/12 09:49"
  if [[ $(strftime %F $1) == $(strftime %F $EPOCHSECONDS) ]]; then strftime '%H:%M hôm nay' $1
  else strftime '%d/%m %H:%M' $1; fi
}
signature_short() { # "hợp lệ, Team X" -> "hợp lệ · X"; an invalid one -> "KHÔNG hợp lệ"
  if [[ $1 == hợp* ]]; then print -r -- "hợp lệ · ${1#*Team }"; else print -r -- "KHÔNG hợp lệ"; fi
}
todo=()
open_app="Mở Dấu.app một lần để nó thay bộ gõ đã cài bằng bản của nó|open /Applications/Dau.app"
reinstall_todo="Cài bản dùng hằng ngày của main (cây sạch)|git pull --ff-only && scripts/dev/install-app.sh"

log_plan "Bộ gõ đã cài" Dấu.app "Bản Debug" "Tiến trình" "Chứng chỉ"
log_title "phiên bản" "repo $head · $(git -C "$root" branch --show-current 2>/dev/null)"

log_phase "Bộ gõ đã cài"
if [[ -z $im_commit ]]; then
  log_phase_warn "chưa cài trên tài khoản này" " "
  todo+=("Lần cài đầu do bạn bấm (N4): mở Dấu rồi bấm \"Bật Dấu\"|open /Applications/Dau.app")
else
  im_text="$im_commit · $im_cfg · ghi $(when $im_written)"
  if [[ $im_signature != hợp* ]]; then
    log_phase_fail "$im_text" "$(signature_short "$im_signature")"
    log_detail "${im_signature#*: }"
  elif [[ $verdict_kind == ok ]]; then log_phase_ok "$im_text" "$(signature_short "$im_signature")"
  elif [[ $im_cfg == Debug ]]; then log_phase_info "$im_text" "$(signature_short "$im_signature")"
  else log_phase_warn "$im_text" "$(signature_short "$im_signature")"; fi
fi

log_phase Dấu.app
if [[ -z $host_commit ]]; then
  log_phase_skip "chưa có trong /Applications"
else
  host_text="$host_commit · $host_cfg · /Applications"
  if [[ $host_signature != hợp* ]]; then
    log_phase_fail "$host_text" "$(signature_short "$host_signature")"
    log_detail "${host_signature#*: }"
  elif (( differ )); then
    log_phase_warn "$host_text" "$(signature_short "$host_signature")"
    log_warn "Dấu.app khác bộ gõ đã cài: app chưa được mở từ lúc cài"
    todo+=("$open_app")
  else
    log_phase_ok "$host_text" "$(signature_short "$host_signature")"
  fi
fi

log_phase "Bản Debug"
if [[ -n $app_commit ]]; then log_phase_skip "$app_commit · build/DerivedData.noindex · không cài"
else log_phase_skip "chưa build"; fi

log_phase "Tiến trình"
case $proc in
  ok) log_phase_ok "pid $pid chạy bản đã cài" " " ;;
  old)
    log_phase_warn "pid $pid chạy bản CŨ (khởi động trước lúc ghi bản đã cài)" " "
    todo+=("Bộ gõ đang chạy bản cũ: chuyển nguồn đầu vào ra rồi vào lại Dấu|menu nguồn đầu vào trên thanh menu")
    ;;
  unknown) log_phase_warn "pid $pid, không đọc được giờ khởi động" " " ;;
  none)
    if [[ -n $pid ]]; then log_phase_warn "pid $pid nhưng bộ gõ chưa cài" " "
    else log_phase_ok "chưa chạy · macOS mở khi gõ phím với nguồn Dấu" " "; fi
    ;;
esac

log_phase "Chứng chỉ"
# The name without the account e-mail: a screenshot of this view does not carry it.
certs=() revoked=0
for l in ${(f)ids}; do
  name=${${l#\"}%%\"*}
  [[ $name == *"("*")" ]] && name="Apple Development (${${name##*\(}%\)})"
  if [[ $l == *CSSMERR* ]]; then certs+=("$name bị thu hồi"); revoked=1; else certs+=("$name"); fi
done
cert_fix="Chứng chỉ không dùng được: xem cách xử lý|docs/internal/Troubleshooting.md, \"Chữ ký bị thu hồi khi dùng một Apple ID trên hai máy Mac\""
if (( ! ${#certs} )); then
  log_phase_warn "không có \"Apple Development\" trong keychain" " "
  todo+=("$cert_fix")
elif (( revoked )); then
  log_phase_fail "${(j: · :)certs}" " "
  todo+=("$cert_fix")
else
  log_phase_ok "${(j: · :)certs} · dùng được" " "
fi

# The verdict: "<what>; <toolchain>" or "<what>: <files>" split into two lines.
first=${verdict_text%%; *} rest=${verdict_text#*; }
[[ $rest == $verdict_text ]] && rest=''
if [[ $verdict_kind == ok ]]; then
  log_receipt "Mới nhất" "ok|${(C)first[1]}${first[2,-1]}" ${rest:+"info|$rest"}
elif [[ $im_cfg == Debug ]]; then
  log_receipt "Không phải bản dùng hằng ngày" "info|$verdict_text"
  todo+=("Khi xong lượt đo, trả về bản dùng hằng ngày|scripts/dev/install-app.sh --no-build")
else
  title="Cần cài lại"
  [[ $verdict_kind == unknown ]] && title="Không rõ đã mới nhất chưa"
  files=${verdict_text#*: }
  [[ $files == $verdict_text ]] && files=''
  log_receipt "$title" "warn|${verdict_text%%: *}" ${files:+"info|$files"}
  todo+=("$reinstall_todo")
fi
log_todo "Cần làm · ${#todo} việc" $todo
