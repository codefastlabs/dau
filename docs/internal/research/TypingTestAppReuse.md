# Mở lại cửa sổ cho từng ô hay gõ nhiều ca trong một cửa sổ

Trang này xét một câu hỏi về bộ hồi quy gõ trên app thật (`scripts/selftest/typing/regression.sh`). Mỗi ô hiện mở một cửa sổ, tab hay tài liệu mới rồi đóng nó. Câu hỏi là cách đó bắt được lỗi nào mà gõ nhiều ca vào một cửa sổ sống lâu không bắt được và ngược lại, cùng với giá bao nhiêu thời gian chiếm màn hình. Người phát triển Dấu đọc trang này trước khi đổi cách `regression.sh` và `run.sh` mở, gõ và đóng ô, hay trước khi chạy phép thử ở mục 4.

## Hiện trạng (18/12/2026)

- **Chưa có số đo trực tiếp.** Kết luận dưới đây rút từ mã của script, mã của Dấu và nhật ký. Mỗi ý ghi rõ đâu là dữ liệu đã đo, đâu là suy luận. Phép thử ở mục 4 trả lời câu hỏi trong khoảng 20 phút chiếm màn hình.
- **Thời gian.** Bộ `--all` hiện có 116 ô áp dụng, không phải 15 × 9 = 135, vì bốn ca chỉ chạy ở một số app. Phần gõ của 116 ô cộng lại khoảng 8 phút theo nhịp 80 ms một phím cộng 250 ms sau mỗi dấu cách (tính từ `regression-cases.tsv`, mục 1.3). Lượt `--all` ngày 13/12/2026 trên 9 app × 11 ca chạy từ 00:17 tới 00:37, khoảng 12 giây mỗi ô ([`LogM11.md`](../history/LogM11.md), mục 13/12). Lượt chỉ có Safari, Chrome và TipTap cùng đêm chạy khoảng 7 giây mỗi ô. Phần không phải gõ vì vậy chiếm khoảng 3 giây mỗi ô ở trình duyệt và khoảng 8 giây mỗi ô khi tính trung bình cả 9 app, tức 40–65% thời gian của lượt. Giờ trong nhật ký chỉ tới phút, nên các số này sai lệch khoảng ±1 phút mỗi lượt.
- **Mở lại mỗi ô không có nghĩa là mở lại app.** `run.sh` để app đã chạy tiếp tục chạy. Chỉ ô đầu tiên của mỗi app thấy lúc app khởi động, trừ Obsidian, nơi ô nào cũng thoát rồi mở lại app (mục 1.2). Tiến trình bộ gõ không khởi động lại ở cách chạy nào. Mỗi ô vì vậy chỉ tạo lại cửa sổ hay tài liệu và một lần kích hoạt. Ở Chrome, tab mới còn là một client IMK mới với controller mới của Dấu; ở app khác điều này chưa đo (mục 3.1).
- **Lỗi đã gặp theo trạng thái cần để thấy** (mục 2). Lỗi cần chỗ đầu tài liệu mới hay lần kích hoạt mới có thật, nhưng ở nhịp 80 ms của bộ hồi quy chúng ít khi lộ ra. Lỗi ở VS Code cần phím dồn 5–20 ms. Lỗi Safari đảo phím cần lúc app vừa khởi động, mà cả hai cách chạy đều chỉ có một lần cho mỗi app. Lỗi ở Google Docs và Word trên web nằm ngoài bộ hồi quy. Lỗi cần trạng thái tích lại trong một lần kích hoạt cũng có thật. Một lần đọc hỏng từng tắt D20 tới lần kích hoạt sau. Mở lại cửa sổ mỗi ô làm lỗi đó không bao giờ lộ ra. Mọi lỗi mà chính bộ hồi quy đã tìm ra đều thuộc loại không phụ thuộc cách mở, trừ lượt "Coffee" ở TextEdit và Notes, chưa rõ nguyên nhân. Nhật ký chưa có lỗi nào chỉ thấy được nhờ mở lại cửa sổ mỗi ô ở nhịp 80 ms. Đây là kết luận từ bản ghi, chưa phải phép đo.
- **Mỗi cách chạy tạo lại một phần trạng thái khác nhau** (mục 3). Mở lại cửa sổ mỗi ô cho mỗi ca chỗ đầu tài liệu và lịch sử hoàn tác mới. Gõ liền trong một cửa sổ cho phép trạng thái của một lần kích hoạt tích lại. Chèn ⌘A ⌫ giữa các ca (cách D, mục 3.2) trả lại chỗ đầu tài liệu mà không mở cửa sổ. Cách này cần sửa script nên chưa thử được.
- **Phép thử đề xuất** (mục 4). Ba cách chạy (A mỗi ô một cửa sổ, B một cửa sổ cho mọi ca, C như B có chuyển app giữa các ca) trên Chrome, VS Code và TextEdit. Có ba bản đột biến dựng lại lỗi đã sửa: M1 thuộc loại a (đầu tài liệu), M2 thuộc loại b (đọc hỏng tích lại) và M3 thuộc loại c (đối chứng dương). Phép thử chạy được bằng `run.sh` và `regression.sh` hiện có, không cần sửa script.

## 1. Một ô của bộ hồi quy tốn thời gian vào đâu

### 1.1 Các pha của một ô

`regression.sh` gọi `run.sh` một lần cho mỗi app, ca và lượt (hàm `run_cell`). Mỗi lần gọi chạy lại toàn bộ các pha dưới đây. Thời gian chờ ghi theo mã hiện tại. "Chờ có hạn" là vòng hỏi lại tới khi đạt, nên thời gian thật thường ngắn hơn hạn.

1. **Khởi động `run.sh`.** zsh nạp các tệp `scripts/lib/*.sh` và `apps/*.sh`. Script kiểm sáu công cụ Swift bằng `dau_swift_tool` (`scripts/lib/swift-tool.sh`), chỉ biên dịch lại khi mã nguồn mới hơn tệp chạy. Script đọc cách gõ của Dấu, hỏi TIS nguồn nào đang bật, lưu clipboard, ghi khoá `DauPerfLog` và gọi một lần `osascript` để kiểm quyền Trợ năng. Pha này không có lệnh chờ cố định. Thời gian của nó chưa đo.
2. **Mở cửa sổ, tab hay tài liệu** (theo app, mục 1.2).
3. **Đặt focus.** Ở trình duyệt, `focus_test_field` chờ tiêu đề "[focus]" tới 2 giây, hỏi lại mỗi 0,3 giây. Nếu chưa có thì script bấm chuột rồi chờ thêm tới 5 giây.
4. **Chọn Dấu** (`select_dau` trong `keys.sh`). Nếu Dấu chưa là nguồn hiện tại, script nhấn phím tắt chuyển nguồn của macOS qua `KeySender` (150 ms giữa các phím) và chờ nguồn đổi, tới 1 giây cho mỗi lần nhấn. Sau đó luôn có 0,3 giây chờ cố định, vì không có gì báo khi bộ gõ đã được kích hoạt.
5. **Gõ** (`type_keys`). Trước mỗi đoạn phím, một `osascript` kiểm app ở trước. Ở trình duyệt, script đặt lại focus một lần. Mỗi phím cách nhau 80 ± 30 ms, cộng 250 ms sau mỗi dấu cách. Mã `{source:…}` có thêm 0,3 giây chờ cố định sau mỗi lần chuyển nguồn.
6. **Chờ app áp chữ.** Sau phím cuối có 0,8 giây chờ cố định (`--settle`, mặc định 800 ms).
7. **Đọc lại.** `copy_all` gửi ⌘A, chờ 200 ms, rồi gửi ⌘C, mỗi phím cách nhau 150 ms. Sau đó script chờ clipboard có chữ, tới 3 giây. TextEdit đọc chữ qua AppleScript thay cho clipboard.
8. **Đóng.** Trình duyệt gửi ⌘W rồi chờ tab đóng, tới 3 giây. Các app khác đóng theo mục 1.2.
9. **Ghi bằng chứng.** Với bản Release, script chờ cố định 0,3 giây, rồi gọi `log show` hai lần: một lần lấy log perf của ô (`cell_window`), một lần tìm dòng cài đặt (`settings_log`). Comment ở `request_drain` ghi mỗi lần `log show` mất khoảng 0,7 giây. Với bản Debug, script còn xin xả log trước phím đầu (chờ tới 4 giây) và sau phím cuối (chờ tới 8 giây), rồi chạy `scripts/perf/perf-report.sh`.
10. **Dọn.** Script trả clipboard. Nếu nguồn lúc bắt đầu ô không phải Dấu thì script lại nhấn phím tắt để chuyển về nguồn đó. Khi lượt chạy bắt đầu với nguồn khác Dấu, mỗi ô vì vậy chuyển nguồn hai lần.

Cộng các lần chờ cố định không theo app (pha 4, 6, 7, 9), mỗi ô bản Release tốn khoảng 2 giây chờ cố định và khoảng 1,4 giây cho hai lần `log show`. Đây là suy luận từ mã, cần kiểm chứng bằng phép thử ở mục 4.

### 1.2 Phần mở và đóng theo app

| Ô | Mở | Đóng | Mở lại app mỗi ô? |
|---|---|---|---|
| `safari`, `chrome` | `open -a` trang thử, chờ tới 5 giây rồi 10 giây (hỏi lại mỗi 0,3 giây) | ⌘W, chờ tới 3 giây | không |
| `tiptap` | như `chrome`, trang nạp TipTap qua mạng | như `chrome` | không |
| `textedit` | AppleScript `make new document`, đưa cửa sổ lên trước, chờ tới 10 giây | xoá chữ rồi bỏ tài liệu bằng nút "Delete" (`discard-textedit-document.applescript`) | không: `regression.sh` mở TextEdit một lần (`te_start`) |
| `notes` | ⌘N, chờ ghi chú trống tới 5 giây | ⌘A ⌫, xoá ghi chú qua AppleScript | không |
| `vscodefile` | `code --new-window` trên tệp trống, đưa cửa sổ lên mỗi 0,5 giây, tới 40 lần | ⌘A ⌫ ⌘S, chờ 0,5 giây, bấm nút đóng, chờ 0,5 giây | không |
| `zed` | `cli -n` trên tệp trống, hỏi lại mỗi 0,5 giây, tới 60 lần | ⌘A ⌫ ⌘S, chờ 500 ms, ⌘W, chờ tới 3 rồi 10 giây | không |
| `webstorm` | `--temp-project` mở một cửa sổ dự án tạm, hỏi lại mỗi 0,5 giây, tới 240 lần; rồi chờ cố định 2 giây, Esc, 0,3 giây | đóng cửa sổ bằng nút đóng, hỏi lại mỗi 0,5 giây | không: `regression.sh` mở WebStorm một lần (`ws_start`, chờ cố định 8 giây) |
| `obsidian` | thoát Obsidian (chờ tới 10 giây), sửa `obsidian.json`, mở URL `obsidian://`, chờ tới 20 giây | thoát Obsidian lần nữa, trả `obsidian.json` (`obs_cleanup`) | **có** |

Nguồn: `scripts/selftest/typing/apps/browsers.sh`, `chrome-pages.sh`, `apple-apps.sh`, `vscode.sh`, `editors.sh`, `webstorm.sh` và `regression.sh`.

### 1.3 Số đo đã có

Repo không còn `cells.tsv` hay `run.log` của lượt nào, nên mọi số dưới đây lấy từ nhật ký.

| Lượt | Ô | Thời gian | Giây mỗi ô |
|---|---|---|---|
| `regression.sh`, 9 app × 11 ca, bản Release `5c52b8b`, 13/12/2026 | 99 | 00:17–00:37 | khoảng 12 |
| hai ca D20 thay thế × 9 app, cùng đêm | 18 | 00:38–00:41 | khoảng 10 |
| `--apps "safari chrome tiptap" --busy 300:1000`, cùng đêm | 33 | 00:47–00:51 | khoảng 7 |
| `run.sh`, Chrome, bản Debug, 10/11/2026 | 3 | — | 7–10 |

Nguồn: [`LogM11.md`](../history/LogM11.md) mục 13/12 cho ba dòng đầu, [`LogM6.md`](../history/LogM6.md) mục 10/11 cho dòng cuối. Con số "7–10 giây mỗi ô" trong [`LogM7.md`](../history/LogM7.md) việc mở số 5 lấy từ dòng cuối, đo trước khi có `regression.sh`.

Phần gõ ước từ chuỗi phím của `regression-cases.tsv`, tính mỗi mã `{…}` là một phím và chưa tính thời gian bên trong `{appswitch}` hay `{source:…}`. Mỗi ca gõ 2,7–7,8 giây, trung bình 4,3 giây mỗi ô trên 116 ô của `--all`, tổng 493 giây. Khi gõ với `--out`, tệp `<app>.sent` ghi khoảng cách giữa hai phím đã gửi. Phép thử ở mục 4 dùng tệp đó để tách phần gõ khỏi phần còn lại mà không cần ước.

## 2. Lỗi trên app thật theo trạng thái cần để thấy

Ba loại:

- **(a)** Lỗi chỉ lộ ra ở các phím đầu sau khi app, cửa sổ hay tài liệu vừa mở, hoặc ngay sau khi bộ gõ được kích hoạt hay đổi client.
- **(b)** Lỗi cần trạng thái tích lại trong một tài liệu hay một lần kích hoạt sống lâu.
- **(c)** Lỗi không phụ thuộc hai điều trên.

### 2.1 Loại a

| Lỗi | Trạng thái cần | Ca hồi quy liên quan | Nguồn |
|---|---|---|---|
| VS Code, từ đầu tiên của tài liệu mới: "Chieeuf" ra "êhieuf" ở 2/9 lượt, 5–20 ms. Ở lần thay đầu, VS Code chưa áp phím nào của loạt phím dồn. Ở đầu văn bản không có chữ của app để chứng minh app chậm. Đã sửa (`dc7208c`, D11 ý "Ở đầu văn bản"). | đầu tài liệu mới, phím dồn | từ đầu của mọi ca, nhưng chỉ khi phím dồn; ở 80 ± 30 ms khoảng cách nhỏ nhất là 50 ms, bằng `InPlaceComposer.settleInterval`, nên gần như không có loạt phím dồn | [`LogM6.md`](../history/LogM6.md) mục 10/11 |
| Safari, tài liệu mới ở 5 ms: lần thay đầu nhận vị trí chậm 2 thao tác, "Chiều" ra "hieCeuf". Cùng luật với dòng trên. | đầu tài liệu mới, phím dồn | như trên | [`CompatibilityFixed.md`](../history/CompatibilityFixed.md) mục "Safari (mục cũ 5.1)" dưới "Safari và Chrome khi phím dồn hay trang bận" |
| Safari vừa mở đảo thứ tự hai phím đầu ("hCieeuf"). Telex của Apple cũng gặp. Dấu không sửa ca này. | app vừa khởi động | ô đầu tiên của `safari`; cả hai cách chạy chỉ có một lần cho mỗi lượt | [`Compatibility.md`](../Compatibility.md) mục 5.1 đoạn "Safari vừa mở"; [`LateAnswerFixes.md`](LateAnswerFixes.md) mục 5.5 |
| WebStorm: khi lần khôi phục ở Return là lần thay đầu tiên từ lúc kích hoạt, từ vẫn mất. Đây là hệ quả đã chấp nhận của D4. | lần kích hoạt mới | `restore-return` không chạy ở WebStorm | D4 ý "Ô chọn rồi gõ"; [`Compatibility.md`](../Compatibility.md) mục 5.9 |
| Sau khi cài lại bộ gõ, app đang có ô nhập không gửi `activateServer`. Đã sửa (`63503ae`). | cài lại bộ gõ khi ô đang có focus | không ca nào; `run.sh` đưa app ra trước nên app luôn gửi `activateServer` và lỗi không hiện | [`IMKCapabilities.md`](IMKCapabilities.md) mục 4.5 |
| Google Docs với bản tự gạch chân đã gỡ: mỗi tab mới sai hai từ đầu, còn các lượt sau trong cùng tab đúng cả câu (Chrome 2/2, Safari 2/2), vì controller của tab còn nhớ trạng thái. | tab mới | ngoài bộ hồi quy | [`CompatibilityFixed.md`](../history/CompatibilityFixed.md) mục "Tự gạch chân ở ô giấu chữ" |
| Word trên web bỏ lần soạn chữ đánh dấu đầu tiên của tài liệu trống (chế độ gạch chân). | tài liệu trống | ngoài bộ hồi quy | [`Compatibility.md`](../Compatibility.md) mục 5.10; [`LogM7.md`](../history/LogM7.md) mục 22/11 |

Dòng Google Docs là bằng chứng trực tiếp duy nhất rằng cách chạy đổi được kết quả: lỗi chỉ hiện ở tab mới và mất đi khi gõ lại trong cùng tab.

### 2.2 Loại b

| Lỗi | Trạng thái cần | Ca hồi quy liên quan | Nguồn |
|---|---|---|---|
| Một lần đọc không nhận được gì làm D20 tắt tới lần kích hoạt sau, nên "cao␣⌫s" ra "caos" ở app Claude. Lỗi do người dùng gặp. Lần đọc hỏng đầu tiên chưa bắt được ngoài đời. Đã sửa (`6fc7fd3`): nay hai lần hỏng liền nhau mới tắt. | trạng thái của một lần kích hoạt (`InPlaceComposer.failedReads`) | `add-mark-later`, `arrow-edit`; mở lại cửa sổ mỗi ô xoá bộ đếm này, nên cách A không bao giờ thấy lỗi này | D20 ý "Phạm vi"; [`DecisionsLog.md`](../history/DecisionsLog.md) mục D20 ngày 17/11; [`LogM7.md`](../history/LogM7.md) mục 17/11 |
| Chrome ở 1 ms trả một vị trí cũ suốt khoảng 190 phím. Ở phím thứ 271, các thao tác mà phép chứng minh cần đã rời bộ nhớ 256 thao tác (`FollowedText.editLimit`), nên Dấu thay nhầm chữ đầu câu. Lỗi còn mở. | hơn 256 thao tác từ lúc vị trí được theo dõi, trong loạt phím dồn | không ca nào: mỗi ca có 21–63 phím. Return, mọi phím tắt và phím di chuyển xoá bộ nhớ thao tác (`InPlaceComposer.reset`), nên cách B nối ca bằng ↩ cũng không cho thao tác tích quá một ca. Khi app rảnh, ở 10 ms Chrome chỉ có 0–3 phím thay chữ đi đường `late` ([`LogM11.md`](../history/LogM11.md) mục 13/12, thang nhịp). Ở 80 ms con số đó chưa đo, nhưng nhiều khả năng không lớn hơn (suy luận), nên lỗi khó lộ ra ở cách nào. | [`ChromeStaleAnswerPastEditLimit.md`](ChromeStaleAnswerPastEditLimit.md); [`Progress.md`](../Progress.md) việc mở 4 |
| Google Docs: lần gõ đầu vào tài liệu mới ra một kiểu sai, hai lần gõ sau vào chính tài liệu đó ra kiểu mất dấu. Nguyên nhân chưa rõ. Một giả thuyết còn mở là trạng thái của tài liệu sau nhiều lần xoá. | có thể là tài liệu dùng lâu (chưa rõ) | ngoài bộ hồi quy | [`Compatibility.md`](../Compatibility.md) mục 5.10 đoạn "Google Docs, thay tại chỗ" |

### 2.3 Loại c

Mọi lỗi mà chính bộ hồi quy đã tìm ra thuộc loại này. Ở Notes, ⌘⇧Z không trả lại từ (mục 5.8). Ở TextEdit, tự sửa chính tả của macOS đổi chữ (mục 6.1). Ở Chrome khi trang bận có hai ca: ⌘Z ⌘⇧Z rồi gõ tiếp (đã sửa, `4e1d660`) và ⌘A rồi gõ đè. Ở Safari khi trang bận, ca `arrow-edit` sai, còn ca `undo-type` có lượt mà ⌘Z của Safari xoá cả từ. Ở WebStorm, ⌘Z có lúc hoàn tác cả lượt gõ. Các mục này nằm ở [`Compatibility.md`](../Compatibility.md) đầu mục 5, mục 5.1, 5.2, 5.8, 5.9 và [`LogM11.md`](../history/LogM11.md) mục 13/12. Các lỗi đã sửa còn lại cũng thuộc loại c: ⌫ chưa áp (`622c2b2`), phím di chuyển chưa áp (`2be79e0`), vùng thay còn chọn ở Blink (`f03fd92`), ô chỉ giữ từ trước con trỏ (`9e020c1`), D20 khi phím dồn (`0b1a42d`), Return ở Zed và Tab ở Sublime Text ([`Compatibility.md`](../Compatibility.md) mục 5.13).

Một lỗi chưa xếp loại được. Ở TextEdit và Notes, có lượt ra "Coffee" sau `{source:us}`. Dấu gặp 3/13 lượt, còn Telex của Apple gặp 0/8 lượt. Nguyên nhân chưa rõ ([`Compatibility.md`](../Compatibility.md) đầu mục 5). Ca `source-switch` tự chuyển nguồn ngay giữa ô, nên lỗi này có thể gắn với lần kích hoạt lại trong ô. Điều này chưa kiểm.

### 2.4 Lỗi của chính bộ khung thử khi mở cửa sổ

Mở cửa sổ mỗi ô cũng là nguồn của các ô không có kết quả. Bảng Open của TextEdit từng lấy focus giữa lúc gõ khi app vừa mở. Antigravity vừa mở không cho đọc `AXFocusedUIElement` trong ít nhất 49 giây. Safari có lúc mở trang với focus ở thanh địa chỉ. Zen mở trang từ app khác trong một cửa sổ riêng. Nguồn: [`LogM11.md`](../history/LogM11.md) mục 12/12 và 13/12, `focus_test_field` và `open_zen_tab` trong `apps/browsers.sh`. Các lỗi này không phải lỗi của Dấu, nhưng mỗi lần mở là thêm một lần chúng có thể xảy ra.

## 3. Mỗi cách chạy tạo lại trạng thái nào

### 3.1 Trạng thái của Dấu và của app

Trạng thái của Dấu nằm ở bốn tầng, đọc từ `DauInputController` và `InPlaceComposer`:

- **Theo từ.** `InPlaceComposer.reset` xoá từ đang gõ và vị trí con trỏ đang theo dõi (`CursorTracker.invalidate`, gồm danh sách thao tác của `FollowedText`). Mọi phím tắt và phím di chuyển gọi nó (`KeyRoute.ignore`, `KeyRoute.move`). Return và Tab cũng gọi nó sau khi kết thúc từ (`handleEndWord`), vì Dấu không biết app làm gì với phím đó. Mọi lần kích hoạt, `deactivateServer` và `commitComposition` cũng vậy. Dấu cách và dấu câu do Dấu tự chèn thì không gọi nó, nên vị trí theo dõi và danh sách thao tác đi tiếp qua chỗ ngắt từ (`CursorTracker.endWord`).
- **Theo lần kích hoạt.** `InPlaceComposer.activate` đặt lại bộ đếm lần đọc hỏng (`failedReads`), giờ của phím trước, loại ô "chọn rồi gõ" (`FieldReplacement`) và cờ sau phím tắt. Hàm này chạy ở `activateServer` và khi client đổi (`noteClient`).
- **Theo controller.** IMK tạo một controller cho mỗi phiên nhập mà app client tạo [Apple, `IMKInputController`]. Controller giữ `ClientActivation`, các bộ nghe cài đặt, nguồn đầu vào và yêu cầu thoát. Ở Chrome, mỗi tab là một client riêng với một controller riêng. Tab mới có client mới ([`LogM7.md`](../history/LogM7.md) mục 25/11; [`WebEditorInput.md`](WebEditorInput.md) ý "Đơn vị nhớ"). App khác tạo phiên nhập mới khi nào thì chưa đo (suy luận, cần kiểm chứng).
- **Theo tiến trình.** Tiến trình bộ gõ chỉ khởi động lại khi cài bản mới. Không cách chạy nào dưới đây chạm tới tầng này.

Phía app có ba thứ đổi theo cách chạy: chỗ đầu tài liệu (chữ trước con trỏ), lịch sử hoàn tác và độ dài văn bản.

Apple chỉ tả `activateServer(_:)` là "Activates the input method server" và `deactivateServer(_:)` là "Deactivates the input method server" [Apple]. Tài liệu không nói app gọi chúng khi nào. Việc mở cửa sổ mới hay ⌘⇥ đi rồi quay lại có làm app gọi `activateServer` hay không vì vậy là suy luận, cần kiểm chứng. Nhật ký chưa có lượt nào đếm dòng `name=activate` theo cách chuyển app; ô đếm đó ghi ở [`LogM7.md`](../history/LogM7.md) là chưa đo.

### 3.2 Bốn cách chạy

| | A: mỗi ô một cửa sổ (hiện nay) | B: một cửa sổ, các ca nối nhau bằng ↩ | C: như B, thêm `{appswitch}` giữa các ca | D: một cửa sổ, ⌘A ⌫ giữa các ca, đọc lại sau mỗi ca |
|---|---|---|---|---|
| Đầu tài liệu | mỗi ca | chỉ ca đầu | chỉ ca đầu | mỗi ca |
| Lần kích hoạt mới | mỗi ca (suy luận) | chỉ ở ca `app-switch` và `source-switch` | mỗi ca (suy luận, cần kiểm chứng) | không |
| Controller mới | mỗi ca ở trình duyệt; app khác chưa rõ | không | không | không |
| Lịch sử hoàn tác | mới mỗi ca | dài dần | dài dần | dài dần |
| Ca hỏng làm hỏng ca sau | không | có thể, vì chữ sai nằm lại trong văn bản | có thể | không |
| Chạy được bằng script hiện có | có (`regression.sh`) | có: một lần `run.sh` với chuỗi phím nối | có, như B | không: `run.sh` chỉ đọc lại một lần ở cuối |

Ca `undo-type` và `undo-type-run` có đáp án là chữ mà lần hoàn tác của app để lại trong tài liệu mới. Ở cách B, C và D, lịch sử hoàn tác dài hơn có thể đổi chữ đó, nên hai ca này chỉ chạy ở cách A. Ca `undo-redo` hoàn tác rồi làm lại, nên chữ cuối không phụ thuộc lịch sử hoàn tác nếu app làm lại đúng phần vừa hoàn tác (suy luận). Ca `select-all` xoá mọi chữ trước nó nên đứng đầu chuỗi. Ca `arrow-edit` để con trỏ giữa dòng nên đứng cuối chuỗi.

## 4. Phép thử đề xuất

### 4.1 Câu hỏi và kết quả sẽ đổi việc gì

| Câu hỏi | Kết quả | Việc tiếp theo |
|---|---|---|
| B và C tiết kiệm bao nhiêu thời gian mỗi app? | giây mỗi ca ở A, B, C; phần gõ lấy từ `<app>.sent` | B tiết kiệm từ một nửa trở lên thì đề xuất thêm vào `regression.sh` chế độ một cửa sổ cho mỗi app |
| M1 (loại a) bị bắt ở A mà không ở B? | số lượt sai trên số chỗ đầu tài liệu | Nếu đúng thì chế độ mới phải giữ chỗ đầu tài liệu cho mỗi ca, tức cách D, không phải B. |
| M2 (loại b) bị bắt ở B mà không ở A? | có hay không lượt sai | Nếu có thì giữ thêm một lượt B dài cho mỗi app. Nếu cả B cũng không bắt được thì các ca hiện có không tạo ra lần đọc hỏng. Loại b này khi đó cần ca riêng. |
| M3 (loại c) bị bắt ở mọi cách? | có hay không lượt sai | Đây là đối chứng dương. Cách nào không bắt được M3 thì cách đó không dùng được. |
| B có ô sai trên bản `main` mà A không có? | chữ đọc lại, so từng dòng | Nếu có thì chạy lại đúng chuỗi đó với Telex của Apple (`--source com.apple.inputmethod.VietnameseIM.VietnameseTelex`) cùng cách chạy để biết đó là cách app làm hay lỗi của Dấu. |

### 4.2 Ba bản đột biến

Mỗi bản đột biến là một commit tạm trên nhánh riêng, không đẩy lên và xoá sau phép thử. Bản đó dựng lại hành vi trước một bản sửa bằng thay đổi nhỏ nhất. Trước khi cài, chạy `swift test --package-path Packages/DauInputMethodCore` trên bản đó. Ít nhất một test phải sai, để chắc bản đột biến có tác dụng. Nếu không test nào sai thì đó là chỗ test đơn vị chưa phủ. Phép thử ghi lại điều này.

| Bản | Loại | Thay đổi | Bản sửa gốc | App, nhịp | Cách nào nên bắt |
|---|---|---|---|---|---|
| M1 | a | Trong `CursorTracker.typedHere`, nhánh `fromStart, count == 0` trả `false`, tức bỏ luật "Ở đầu văn bản" của D11. | `dc7208c` | `vscodefile`, `--delay 10 --jitter 0 --word-pause 0`, nơi lỗi từng thấy ở 2/9 lượt | A (mỗi ca có chỗ đầu tài liệu); B và C chỉ ở ca đầu |
| M2 | b | `InPlaceComposer.failedReadLimit = 1`: một lần đọc hỏng tắt D20 tới lần kích hoạt sau. | `6fc7fd3` | `chrome`, `vscodefile`, `textedit`, 80 ± 30 ms | B nếu có lần đọc hỏng trước `add-mark-later`; A không bao giờ; C chỉ khi lần đọc hỏng và lần đọc của D20 nằm trong cùng một ca |
| M3 | c | Thêm `settled` vào điều kiện đọc của D20 ở `InPlaceComposer.handleCharacter`, tức D20 chỉ đọc khi phím trước cách từ 50 ms trở lên. | `0b1a42d` | `chrome`, `vscodefile`, `textedit`, `--delay 30 --jitter 0` | mọi cách, ở `add-mark-later` ("Hoc ⌫j" ra "Hocj") và `arrow-edit` |

Ba bản sửa gốc đều chạm tới các ca của bộ hồi quy. Không bản sửa loại a nào có lỗi lộ ra ở nhịp 80 ms của bộ hồi quy, nên M1 chạy ở nhịp phím dồn.

Với M1, nhật ký có 2 lượt sai trên 9 lượt trước bản sửa, nên mỗi chỗ đầu tài liệu sai với xác suất khoảng 0,22. Con số này thô, vì chỉ có 9 lượt. Ba lượt của sáu ca cho A 18 chỗ đầu tài liệu, nên A bắt được ít nhất một lần với xác suất khoảng 99%. B chỉ có 3 chỗ, nên xác suất đó còn khoảng 53%.

Với M2, mã cho thấy trước: cách A đặt lại bộ đếm mỗi ô, nên không thể bắt được. Câu hỏi thật là các ca hiện có có tạo ra lần đọc hỏng nào không. Log perf của Dấu không ghi riêng lần đọc hỏng (`DiagnosticFormat` chỉ có `typed_read=none` khi không đọc, vì bất kỳ lý do nào), nên chỉ bản đột biến trả lời được câu này. Ca `app-switch` nằm giữa chuỗi B và có thể làm app gọi lại `activateServer`, nên `add-mark-later` đứng trước nó.

### 4.3 Chuỗi phím của cách B và C

Đoạn zsh dưới đây chạy ở gốc repo và dựng chuỗi phím cùng đáp án từ `regression-cases.tsv`. Cách B dùng dấu nối `↩`, cách C dùng `↩{appswitch}`.

```zsh
# join_cases SEP CASE...   →  KEYS, EXPECT
join_cases() {
  local sep=$1 id apps keys expect what c; shift
  local -A K E
  while IFS=$'\t' read -r id apps keys expect what; do
    [[ -z $id || $id == '#'* ]] && continue
    K[$id]=$keys; E[$id]=${expect//\\n/$'\n'}
  done < scripts/selftest/typing/regression-cases.tsv
  KEYS=""; EXPECT=""
  for c in "$@"; do
    [[ -n $KEYS ]] && { KEYS+=$sep; EXPECT+=$'\n'; }
    KEYS+=${K[$c]}; EXPECT+=${E[$c]}
  done
}
SEQ=(select-all continuous change-mark delete return undo-redo add-mark-later select-word app-switch source-switch restore-space restore-return arrow-edit)
M1=(continuous change-mark delete return add-mark-later select-word)
M3=(add-mark-later arrow-edit)
```

Với `SEQ`, đáp án có 15 dòng, vì ca `return` và `restore-return` mỗi ca có một lần xuống dòng. Khi ô sai, so `EXPECT` với `<out>/<app>.txt` từng dòng (`diff`). Dòng sai đầu tiên chỉ ra ca sai. Các dòng sau đó có thể sai theo.

### 4.4 Thứ tự, lệnh và thời gian

Chạy bản đột biến trước, bản `main` sau cùng, để sau phép thử bộ gõ đã cài là bản Release của `main` mà không cần cài thêm. Trước lần cài đầu, ghi bản đang cài bằng `scripts/dev/dau-version.sh`. Lượt chạy bắt đầu khi nguồn hiện tại là Dấu, để mỗi ô không phải chuyển nguồn hai lần (mục 1.1, pha 10). Trong mỗi pha, chạy trọn một app rồi mới sang app khác, xen kẽ các cách chạy qua các lượt và ghi giờ chạy từng app ([`scripts/CLAUDE.md`](../../../scripts/CLAUDE.md) mục "Đo độ đúng khi gõ").

Mỗi bản cài bằng `scripts/dev/install-app.sh --ref <SHA của commit đột biến>`, còn bản cuối cài bằng `scripts/dev/install-app.sh --main`. Cách A dùng `scripts/selftest/typing/regression.sh --apps <app> --cases <ca,…> [--runs N] [--delay … --jitter … --word-pause …] --out build/reuse/<pha>-A-<app>`. Tệp `cells.tsv` trong đó ghi giờ bắt đầu từng ô tới giây. Cách B và C dùng `scripts/selftest/typing/run.sh --apps <app> --delay 80 --jitter 30 --word-pause 250 --keys "$KEYS" --expect "$EXPECT" --out build/reuse/<pha>-<B|C>-<app>`. Pha 1 và 2 thay nhịp bằng nhịp ghi trong bảng dưới, ở cả cách A lẫn B. Ghi `date +%s` trước và sau mỗi lần gọi.

| Pha | Bản | Ô | Ước tính chiếm màn hình |
|---|---|---|---|
| 1 | M3 | 3 app × (A: 2 ca; B: 1 lần gọi với `M3`), 30 ms | khoảng 1 phút |
| 2 | M1 | `vscodefile` × 3 lượt × (A: 6 ca; B: 1 lần gọi với `M1`), 10 ms | khoảng 2 phút |
| 3 | M2 | 3 app × B với `SEQ`, 80 ms; nếu có ô sai thì thêm A và C ở app đó | khoảng 3,5 phút, thêm khoảng 6 phút nếu B bắt được |
| 4 | `main` | 3 app × (A: 13 ca của `SEQ`; B; C), 80 ms; cộng ô đối chứng của pha 1 và 2 trên `main` | khoảng 13–16 phút |

Tổng khoảng 20 phút, tới khoảng 26 phút nếu M2 bị bắt. Bốn lần cài không chiếm màn hình nhưng thoát tiến trình bộ gõ. Ước tính cho pha 4 lấy 4–8 giây phần không phải gõ mỗi ô ở A (mục 1.3), 55 giây gõ cho 13 ca và khoảng 1 giây cho mỗi lần `{appswitch}` ở C (suy luận). Kết quả đo của pha 4 thay cho các ước tính này.

Ô đối chứng của pha 1 và 2 là chính Dấu bản `main` ở cùng app, cùng nhịp, cùng cách chạy. Đó là đối chứng của [`scripts/CLAUDE.md`](../../../scripts/CLAUDE.md) cho tính năng Telex của Apple không có (D20, D11). Đối chứng Telex của Apple cho các ca hồi quy ở nhịp 80 ms đã có ở [`LogM11.md`](../history/LogM11.md) mục 13/12 và dùng lại. Telex của Apple chỉ chạy thêm khi cách B có ô sai trên `main` (mục 4.1).

Kiểm thêm tiền đề của cách C bằng một ô Debug, nếu cần: gõ `{appswitch}` một lần ở `vscodefile` với bản Debug rồi đếm dòng `name=activate` trong `<out>/vscodefile.perf.log`. Nếu không có dòng `activate` mới, cách C không kích hoạt lại. Khi đó kết quả của C chỉ là B có thêm lần chuyển app.

## Nguồn

- `activateServer(_:)`, Apple Developer Documentation, IMKStateSetting: https://developer.apple.com/documentation/inputmethodkit/imkstatesetting/activateserver(_:) (tóm tắt: "Activates the input method server."; trang không có phần thảo luận).
- `deactivateServer(_:)`: https://developer.apple.com/documentation/inputmethodkit/imkstatesetting/deactivateserver(_:) (tóm tắt: "Deactivates the input method server.").
- `IMKInputController`: https://developer.apple.com/documentation/inputmethodkit/imkinputcontroller ("creates an input controller object for each input session created by a client application").
- Header `InputMethodKit.framework/Headers/IMKInputController.h` của SDK macOS trên máy phát triển: `activateServer:` ghi "Activates the input method.", không nói khi nào được gọi.
