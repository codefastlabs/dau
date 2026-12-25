#!/bin/zsh
# Offline test of scripts/lib/underline-rule.sh and of how a typing run changes a rule and puts it back, on a stand-in for Dấu.app, never the user's settings.
# Side effects: none
#
# Usage: scripts/tests/underline-rule-tests.sh
#
# Cases: a copy of Dấu.app without the command is told apart from one with it, in the program or in
# the dylib next to it; a rule is stored and read back; what the app refuses, or says it stored while
# the next process reads another rule, is a failure; a cell is typed in the mode asked for whatever
# the user's rule, and the user's rule is back after it; a rule that gives the mode already is not
# written; a rule that could not be put back stays named as left.
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

WORK=$(mktemp -d)
trap 'rm -rf $WORK' EXIT
mkdir -p $WORK/app $WORK/old $WORK/debug $WORK/empty $WORK/rules

# Answers as `Dau --underline-rule`, one file per bundle ID, and counts what it stores.
cat > $WORK/app/Dau <<'FAKE'
#!/bin/zsh
[[ $1 == --underline-rule ]] || exit 64
rules=${0:A:h:h}/rules
[[ -e $rules/refuse ]] && { print "underline-rule: failed: no App Group"; exit 1; }
if (( $# == 3 )); then
  print -n . >> $rules/writes
  [[ -e $rules/forget ]] && { print -r -- "underline-rule: $3"; exit 0; }
  if [[ $3 == none ]]; then rm -f $rules/$2; else print -r -- $3 > $rules/$2; fi
fi
print -r -- "underline-rule: $(cat $rules/$2 2>/dev/null || print none)"
FAKE
chmod +x $WORK/app/Dau
print 'a program without the command' > $WORK/old/Dau
print 'a stub' > $WORK/debug/Dau
print -n $'code\0--underline-rule\0code' > $WORK/debug/Dau.debug.dylib

DAU_PROGRAM=$WORK/app/Dau
source $ROOT/scripts/lib/underline-rule.sh
source $ROOT/scripts/selftest/typing/run-resources.sh
APP=com.example.editor
rule_is() { if [[ $1 == none ]]; then rm -f $WORK/rules/$APP; else print -r -- $1 > $WORK/rules/$APP; fi; }
writes() { cat $WORK/rules/writes 2>/dev/null | wc -c | tr -d ' '; }

known_in() { DAU_PROGRAM=$WORK/$1/Dau underline_rule_known; }
expect_status "bản có lệnh" 0 known_in app
expect_status "bản Debug giữ mã trong dylib" 0 known_in debug
expect_status "bản cũ không có lệnh" 1 known_in old
expect_status "không có Dấu.app" 1 known_in empty

for rule in on off none; do
  expect_status "đặt $rule" 0 underline_rule_store $APP $rule
  expect_eq "đọc lại $rule" "$(underline_rule $APP)" $rule
done

for user in on off none; do
  for mode in on off; do
    rule_is $user
    CELL_RULE=""
    before=$(writes)
    type_in_mode $APP $mode
    typed="$(underline_rule $APP)"
    [[ $typed == none ]] && typed=off
    expect_eq "quy tắc $user, cần $mode: gõ đúng chế độ" $typed $mode
    [[ -z $CELL_RULE ]] || release underline_rule $CELL_RULE
    expect_eq "quy tắc $user, cần $mode: trả lại quy tắc của người dùng" "$(underline_rule $APP)" $user
    expect_eq "quy tắc $user, cần $mode: không còn gì phải dọn" "$(ledger_left)" ""
    if [[ $user == $mode || "$user $mode" == "none off" ]]; then
      expect_eq "quy tắc $user, cần $mode: không ghi gì" $(writes) $before
    fi
  done
done

rule_is off
: > $WORK/rules/forget
expect_status "tiến trình sau không đọc được quy tắc vừa đặt là lỗi" 1 underline_rule_store $APP on
rm $WORK/rules/forget

rule_is none
CELL_RULE=""
type_in_mode $APP on
: > $WORK/rules/refuse
expect_status "Dấu.app từ chối thì đọc là lỗi" 1 underline_rule $APP
expect_eq "lỗi kèm câu của Dấu.app" "$(underline_rule $APP 2>&1)" "underline-rule: failed: no App Group"
expect_status "đặt chế độ khi Dấu.app từ chối là lỗi" 1 type_in_mode $APP off
release_left 2>/dev/null
expect_eq "chưa trả lại được thì còn tên trong sổ" "$(ledger_left)" "quy tắc gạch chân của $APP (của người dùng: none)"
rm $WORK/rules/refuse
release_left
expect_eq "lần dọn sau trả lại được" "$(underline_rule $APP) $(ledger_left)" "none "

test_done
