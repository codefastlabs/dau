# Part of typing/run.sh, sourced by it, never run alone: the page with one text field that the browser cells type into.
# Side effects: as typing/run.sh, which sources it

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
