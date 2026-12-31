#!/bin/zsh
# Offline test of `scripts/selftest/typing/regression.sh --method`: it picks the cases of that typing
# method, sets it for the suite and gives the old one back. A copy runs beside stand-ins for run.sh, the
# installed app and the settings, so no app opens, no key is sent and no setting of this Mac is touched.
# Side effects: none
#
# Usage: scripts/tests/regression-method-tests.sh
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/test.sh"
[[ ${1:-} == (-h|--help) ]] && { log_usage "$0"; exit 0; }

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
FAKE=$WORK/scripts/selftest/typing
SUITE=$FAKE/regression.sh
mkdir -p "$WORK/home" "${FAKE:h}"
cp -R "$ROOT/scripts/lib" "$WORK/scripts/lib"
cp -R "$ROOT/scripts/selftest/typing" "$FAKE"
# A moved APP_BIN line would leave the real app, so check it.
sed "s|^APP_BIN=.*|APP_BIN=$WORK/app|" "$ROOT/scripts/selftest/typing/regression.sh" > "$SUITE"
[[ $(grep -c "^APP_BIN=$WORK/app\$" "$SUITE") == 1 ]] || log_die 1 "Không thay được APP_BIN trong bản sao"
print -r -- "typing_method() { cat '$WORK/method'; }" >> "$FAKE/typing-common.sh"
print -r -- 'bundle_config() { print -r -- Debug; }' >> "$WORK/scripts/lib/bundle-info.sh"
# --set-typing-method METHOD
print -r -- "#!/bin/zsh
print -r -- \"\$2\" > '$WORK/method'" > "$WORK/app"
# Writes down the method it runs under, then ends as the file "ending" says.
print -r -- "#!/bin/zsh
cat '$WORK/method' >> '$WORK/seen'
ending=\$(<'$WORK/ending')
[[ \$ending == term ]] && { kill -TERM \$PPID; exit 0; }
exit \$ending" > "$FAKE/run.sh"
chmod +x "$WORK/app" "$FAKE/run.sh"

suite() { # ending args...
  print -r -- simpleTelex > "$WORK/method"; print -r -- "$1" > "$WORK/ending"; rm -f "$WORK/seen"
  HOME=$WORK/home "$SUITE" --out "$WORK/out" "${@:2}" > "$WORK/log" 2>&1
}
seen() { [[ -e $WORK/seen ]] && sort -u "$WORK/seen"; print -r -- "rồi $(<$WORK/method)"; }

for pair in telex:word-edits simpleTelex:simple-w vni:vni-basic; do
  suite 0 --dry-run --apps textedit --method ${pair%:*}
  expect_eq "${pair%:*}: ca của cách gõ đó, --dry-run không đổi gì" "$(grep -c "${pair#*:}" "$WORK/log") $(seen)" "1 rồi simpleTelex"
done
suite 0 --method vni --apps textedit --cases vni-basic
expect_eq "đạt: gõ ở VNI, trả lại cách gõ cũ" "$? $(seen | paste -sd' ' -)" "0 vni rồi simpleTelex"
suite 1 --method vni --apps textedit --cases vni-basic
expect_eq "sai: vẫn trả lại" "$? $(seen | paste -sd' ' -)" "1 vni rồi simpleTelex"
suite term --method vni --apps textedit --cases vni-basic
expect_eq "bị dừng: vẫn trả lại" "$? $(seen | paste -sd' ' -)" "143 vni rồi simpleTelex"
suite 0 --method vni
expect_eq "không có đích: không đổi gì" "$? $(seen)" "2 rồi simpleTelex"
suite 0 --dry-run --apps textedit --method qwerty
expect_eq "cách gõ lạ là gọi sai" $? 2
suite 0 --dry-run --apps textedit --source apple --method vni
expect_eq "không đi cùng --source" $? 2
test_done
