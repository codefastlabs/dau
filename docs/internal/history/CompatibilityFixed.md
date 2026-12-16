# Tương thích: số đo đã thay thế và lỗi đã sửa

Trang này giữ các lỗi tương thích đã sửa, kèm chẩn đoán, và số đo của lần chạy ma trận M3, cho người truy một số đo hay một bản sửa trong [`docs/internal/Compatibility.md`](../Compatibility.md) về nguồn của nó. Nội dung chuyển từ `Compatibility.md` ngày 11/11/2026 (mục cũ 5.1, 6.4, 6.6, 6.7). Từ ngày 02/12/2026, khi mục 5 của `Compatibility.md` viết lại theo hiện trạng, các lượt đo đã có lượt mới hơn hay đo trước một bản sửa làm đổi kết quả cũng chuyển về đây, mỗi app một mục, nguyên văn. Hiện trạng tương thích đọc ở file đó.

## Lượt chạy ma trận ngày 30/10/2026 (mục cũ 5.1)

- Máy: macOS 27.2, Apple M1 Pro; bộ gõ Debug đã cài ở HEAD 96a3e41.
- Tự gõ bằng `scripts/selftest/typing/run.sh` (thêm `edge`, `firefox`, `notes`, `mail` trong lượt này).
- Phím chỉ gửi khi app thử đứng trước; không nhấn Return ở đâu; không gửi thư hay tin nhắn.
- Mỗi app:
  - Chữ đúng: câu mẫu ở 30 ms và 0 ms; app sai ở 0 ms (hoặc trong danh sách đề xuất) thử thêm 0 ms với `--underline`, 5 và 10 ms.
  - Backspace: `--keys "hoaf⌫ " --expect "hò "` (30 ms).
  - Thêm dấu cho từ đã gõ: `--delay 120 --keys "hoc ⌫j " --expect "học "`.
  - Tự sửa chính tả: `--keys "tooi yeeu tieengs Vieetj, Sunrise carr " --expect "tôi yêu tiếng Việt, Sunrise car "` (30 ms).
  - Số µs lấy từ báo cáo `perf-report.sh` mà script in cho lượt 30 ms (p50 / p99).
- Trình duyệt thử trên trang cục bộ có `spellcheck="false"`, nên phép thử tự sửa chính tả ở đây không nói gì về tự sửa của trình duyệt khi gõ trên web thật.
- Lần chạy chỉ tới bước kiểm chữ đúng ở 30 ms của Mail. Lần chạy này không có số của phần còn lại của Mail, Messages, Pages, Numbers, Zalo, Discord, Ghostty, Zed, Xcode và WebStorm. Phép kiểm lại việc Terminal không gửi ⌫ cho bộ gõ cũng chưa chạy.
- Dọn dẹp: tab thử đã đóng; ghi chú thử trong Notes đã xoá trắng và Notes bỏ ghi chú trống; thư nháp đóng bằng "Don’t Save"; Notes, Mail, Firefox đã thoát, Edge còn chạy không cửa sổ; script khôi phục nguồn nhập liệu và clipboard; khoá `DauDebugForceUnderline` đã xoá.

## Backspace thay chữ tại chỗ bị xoá hai lần trong Chromium/Electron (D32 (Backspace)), mục cũ 6.4

Ghi ngày 30/10/2026, đã sửa cùng ngày.

- Hiện tượng (bản cbb8179): ở Chrome, Edge, VS Code, gõ `hoaf` ("hoà") rồi ⌫ ra "h" thay vì "hò", ở cả 30 và 120 ms/phím. Không gặp ở Safari, Firefox, Notes; chế độ gạch chân (D13 (Gạch chân là đường lui cuối cùng)) ở Edge đúng.
- **Nguyên nhân (đã kiểm chứng):** ứng dụng Chromium tự chạy lệnh xoá của mình cho phím ⌫ dù bộ gõ đã nuốt phím. Không phải `selectedRange` cũ, không phải đường đọc D20 (Thêm dấu cho từ đã gõ).
  - Log `diag`/`perf` của lượt chạy ma trận (Debug, 120 ms/phím, chỉ số):
    - Phím ⌫ ở Chrome là `key kind=replace … read_ns=-1` và `replace kind=replace del=2 sel=3,0 expected=3 rep=1,2 ins_len=1 after=3,0 after_expected=2`; VS Code (30 ms) và Edge giống hệt.
    - Vị trí hỏi được đúng bằng dự đoán (`sel=3` = `expected=3`), vùng thay đúng (`rep=1,2` = "oà" → "ò"), không có lần đọc D20 (`read_ns=-1`, không có kind `seed*`).
    - Safari, Notes cùng dòng đó trừ `after=2,0` (ứng dụng áp ngay).
    - Firefox `after=3,0` (bất đồng bộ) mà vẫn ra "hò", nên bất đồng bộ không phải nguyên nhân.
    - Kết quả "h" = "hò" mất thêm đúng một chữ.
  - Mã Chromium (`content/app_shim_remote_cocoa/render_widget_host_view_cocoa.mm`, `keyEvent:`, nhánh chính lúc đó):
    - Sau `interpretKeyEvents:`, nếu không có marked text và chữ chờ chèn không quá 1 ký tự, Chromium luôn gửi phím gốc (RawKeyDown) cho trang bằng `ForwardKeyboardEventWithCommands`, không xét bộ gõ có nuốt phím hay không.
    - `insertText` có `replacementRange` thì được gửi ngay (`ImeCommitText`), tức là trước phím gốc.
    - Với chữ cái, RawKeyDown không làm gì; với ⌫, trang xoá một chữ.
    - Khi có marked text, Chromium gửi phím giả VKEY_PROCESSKEY thay cho phím gốc, nên gạch chân không bị.
- **Cách sửa (M3, `InPlaceComposer`):** ⌫ cần đặt lại dấu thì không nuốt phím ở mọi ứng dụng.
  - Lệnh xoá của chính ứng dụng bỏ chữ cuối, còn bộ gõ thay phần còn lại và trả chữ cuối về đúng chỗ để lệnh xoá đó lấy đi ("hoà": thay "oà" bằng "òà" → ứng dụng xoá "à" → "hò").
  - Vẫn một `selectedRange` và một `insertText` như trước (N3 (Ít lời gọi vào ứng dụng đích)); D32 giữ nguyên.
  - Cần thứ tự: chữ của bộ gõ được áp trước lệnh xoá. Ứng dụng AppKit áp `insertText` trước khi `handle` trả về; Chromium gửi `ImeCommitText` trước phím gốc. Nếu thứ tự ngược ở một ứng dụng nào đó, phím có thay chữ kế tiếp thấy lệch (D11 (Kiểm tra ngữ cảnh)) và reset.
- Kết quả sau khi sửa (Debug, 30/10/2026, 82d9ecc):
  - `hoaf⌫ ` → "hò" ở 120 ms: Safari, Chrome, VS Code, Edge PASS (replace 2, mismatch 0).
  - Chạy lại ở 30 ms: `hoaf⌫ ` → "hò", `vieetj⌫⌫ ` → "vị", `tieengs⌫⌫ ` → "tiế" PASS ở cả 5 app (Safari, Chrome, VS Code, Edge, Firefox); câu mẫu ở 30 ms PASS ở cả 5 app.
  - `vieetj⌫s ` → "việs" ở 120 ms PASS (Chrome, Firefox).
- Test: `InPlaceComposerTests` có client giả kiểu Chromium (`deletesConsumedBackspace`: luôn xoá sau `insertText`) và kiểu AppKit, chạy cùng các chuỗi ⌫; thêm ca ảnh chụp cũ (phím cách 10 ms, ứng dụng trễ 50 ms): D11 bắt lệch, chỉ mất dấu, không mất chữ.

## Biểu tượng nguồn nhập liệu trên máy nhiều màn hình (mục cũ 6.6)

Ghi ngày 30/10/2026, đã sửa cùng ngày.

- Triệu chứng: trên máy hai màn hình, thanh menu tối ở màn hình phụ (biểu tượng hệ thống màu trắng) vẫn hiện ô V của Dấu màu đen.
- Nguyên nhân giống mục dưới. `TISIconIsTemplate` chỉ khai ở cấp bundle, còn cờ của input mode là false. Lỗi không do giới hạn của macOS với ảnh template của bộ gõ bên ngoài.
- Kết quả: sau b4f2cbe (cờ ở cấp mode), chụp cả hai màn hình: ô V xám trên thanh menu sáng, trắng trên thanh menu tối, giống các biểu tượng hệ thống bên cạnh.

## Chỉ báo ⌃Space dưới con trỏ trống (mục cũ 6.7)

Ghi ngày 30/10/2026, đã sửa cùng ngày.

- Hiện tượng (đến 7a6f087): chuyển nguồn bằng ⌃Space, bong bóng xanh dưới con trỏ hiện "A" cho U.S. nhưng trống cho Dấu.
- Nguyên nhân (đọc bằng lldb và gọi thử lớp riêng `KLInputSourceIconManager` của `KeyboardLayouts.framework`, macOS 27.2):
  - Bong bóng do `CursorUIViewService` (TextInputUIMacHelper) vẽ, lấy ảnh từ `indicatorImageForInputSource:`.
  - Nhãn chữ ("A", "VI", "VI TX") lấy từ bảng `KLDynamicInputSourceIconTable` dựng sẵn trong framework, khoá theo ID nguồn của Apple (291 mục); `TISIconLabels` trong Info.plist không được đọc cho bộ gõ bên ngoài.
  - Nguồn không có trong bảng thì dùng ảnh TIS `TSMInputSourcePropertyIconImage` và cờ `TSMInputSourcePropertyIconShouldBeTemplate`.
  - Cờ này của input mode `….Dau.vi` là `false` dù `TISIconIsTemplate` đặt ở cấp bundle (nguồn cấp bundle thì `true`); với ảnh không phải template, bong bóng trống.
- Cách sửa: thêm `TISIconIsTemplate = true` vào từ điển của input mode.
  - Cờ TIS đổi ngay khi cài lại, không cần đăng xuất.
  - Bong bóng hiện ô V trắng khoét chữ (cùng ảnh thanh menu), không phải chữ trần như "A": hệ thống không cho bộ gõ bên ngoài nhãn chữ.
- Kiểm chứng (⌃Space Dấu → U.S. → Dấu, chụp 0,25 s sau phím):
  - Có khoá ở mode: hiện V. Bỏ khoá (đối chứng, cùng cách khởi động lại dịch vụ): trống. Thanh menu hai màn hình vẫn đúng.
  - `CursorUIViewService` giữ ảnh cũ trong bộ nhớ đệm và bỏ qua SIGTERM: máy đã cài bản cũ thấy V sau khi đăng xuất hoặc `killall -9 CursorUIViewService` (dịch vụ tự chạy lại).
- Không thử (không cần sau khi tìm ra nguyên nhân): ảnh PDF, `TISIconLabels` cấp bundle, nhãn bản địa hoá. Chuyển sang IMK extension (`.appex`) có lẽ cũng không cho nhãn chữ, vì bảng nhãn khoá theo ID của Apple (suy luận, chưa thử).

## Safari: ⌫ rồi phím dấu ngay sau khi trang bận (mục cũ 6.9)

Ghi ngày 22/11/2026, đã sửa cùng ngày.

- Triệu chứng: sau khi Dấu tự chèn mọi ký tự (N3), ở Safari khi trang bận, ⌫ (vẫn đi thẳng) có thể chờ trong hàng phím của WebKit và bị lời gọi kế của bộ gõ vượt, nên phím dấu gõ ngay sau ⌫ không được thêm cho từ trước (D20 không áp). Ví dụ: "Hoc ⌫j" ra "Hocj" (1/3 lượt ở nhịp người gõ nhanh), "khoong⌫g" ra "khôngg kó" hoặc "khôngg khó" (2/3 lượt ở trang bận 10 ms). Chữ không bị xáo.
- Nguyên nhân: mọi sự kiện phím vào hàng của WebKit, còn lời gọi của bộ gõ tới trang ngay (`docs/internal/research/LateAnswerFixes.md` mục 5.1).
- Kết quả: ngoại lệ "Ngoại lệ sau ⌫ chưa áp" của N3 (chờ ⌫ áp xong, hạn 20 ms, cho mọi app) đúng 3/3 ở cả hai ô; số đo ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.1.

## Safari và Chrome khi phím dồn hay trang bận, trước khi Dấu tự chèn ký tự (mục cũ 5.1, 5.2)

Chuyển từ `docs/internal/Compatibility.md` ngày 22/11/2026. Các lỗi dưới đây hết khi Dấu tự chèn mọi ký tự engine để nguyên (N3, 22/11/2026); hiện trạng ở `docs/internal/Compatibility.md` mục 5.1, 5.2.

### Safari (mục cũ 5.1)

- Safari 27.2 (17/11/2026, bản Debug của `8d3e93a`, máy M1, chuyển nguồn bằng phím tắt hệ thống, có xác nhận trong ô): chuỗi `std` ở 5 ms đúng 2/3; Telex của Apple cùng điều kiện đúng (hợp lệ). Lượt sai hỏng đúng từ đầu ("Chiều" ra "hieCeuf"). Log: ở lần thay đầu của tài liệu mới, Safari trả vị trí chậm (`selectedRange` 2, Dấu theo dõi 4, `kind=late`). Cùng dấu hiệu với ý "Nguyên nhân" dưới đây (chữ C dời chỗ, Safari chậm 2 thao tác); chưa đo riêng. Mô hình test: `stalledStartTable`, `typedHere`.
- Safari 27.2 (18/11/2026, máy M3 Max, bản Debug của `f0a9102`, chuỗi `edit`, nhịp 5, 10, 20 ms, 3 lượt mỗi nhịp, hai bản có và không có ngưỡng 50 ms của D11): trang rảnh đúng 18/18; trang bận (`--busy 300:1000`) sai 9/9 với bản đang dùng, Telex của Apple cùng điều kiện ra đúng chữ của chính nó.
- Tốc độ cao nhất khi máy và trang rảnh, trước khi Dấu tự chèn ký tự (18/11/2026, máy M1 Pro, macOS 27.2.1, CPU rảnh khoảng 75%; bản Debug của `3aad4e2`; Safari 27.2, Chrome 157.0.8103.79, VS Code 1.146.0; 3 lượt mỗi ô, mỗi lượt gõ cả ba app). Khoảng cách thật giữa hai phím tới bộ gõ đọc từ `t_ns` trong log Debug:

  | Chuỗi, nhịp đặt | Khoảng cách thật p10 / p50 (ms) | Safari | Chrome | VS Code |
  |---|---|---|---|---|
  | `edit`, 20 ms | 25–26 / 29–32 | 3/3 | 3/3 | 3/3 |
  | `edit`, 10 ms | 8–14 / 17 | 3/3 | 3/3 | 3/3 |
  | `edit`, 5 ms | 6–7 / 9–10 | 3/3 | 3/3 | 3/3 |
  | `edit`, 0 ms (từng phím, không nghỉ; chuỗi có ⌫) | 6–7 / 8,5–8,7 | 3/3 | 3/3 | 3/3 |
  | `std`, 0 ms (cả chuỗi một lần) | Safari 0,06 / 0,11; Chrome, VS Code 0,9 / 1,4 | sai 3/3 | 3/3 | 3/3 |
  | `std`, 0 ms, gạch chân (`--underline`) | Safari 0,48 / 0,72 | chữ đúng 3/3, dấu cách dời chỗ 2/3 | — | — |

  - Gửi từng phím, System Events không nhanh hơn khoảng 8,5 ms một phím (p50), tức khoảng 118 phím mỗi giây, nhiều lần nhanh hơn người gõ nhanh nhất; ở mọi nhịp đó Dấu đúng ở cả ba app và không có lần `mismatch` nào.
  - Gửi cả chuỗi một lần (không là tiêu chí, D13): Safari đưa phím tới bộ gõ dồn cả loạt, dưới 0,2 ms một phím. Dấu sai nhiều từ mỗi lượt (`count_mismatch` 9, 9, 4). Telex của Apple cùng điều kiện ra đúng các chữ của chính nó ("mêting", D4) ở 3/3 lượt, lượt đầu mất một dấu cách ("uốngcà"), nên ô hợp lệ và lỗi là của Dấu. Chrome và VS Code đưa phím cách nhau khoảng 1,4 ms và Dấu đúng. Cùng kiểu dồn phím như lúc trang bận ở trên (dưới 2 ms, cùng dấu thời gian): ca này tái hiện được ở trang rảnh, không cần `--busy`.
  - Cùng ô ở chế độ gạch chân (bản Debug của `555ee2f`, 3 lượt, phím cách nhau khoảng 0,7 ms): mọi chữ đúng; 2/3 lượt có dấu cách dời sang sau chữ kế ("không,mình đi  uống"), cùng loại với dấu cách Telex của Apple làm mất. Dấu cách là phím duy nhất đi thẳng ở chế độ này; nguyên nhân ở ý "Nguyên nhân" dưới đây.
  - Lệnh: `typing/run.sh --delay 20|10|5|0 --keys "$(scripts/selftest/load/run.sh --text edit --print keys)" --expect "$(… --print expect)" safari chrome vscode`; dòng cuối với `--text std`, đối chứng thêm `--source com.apple.inputmethod.VietnameseIM.VietnameseTelex`.
  - Chẩn đoán (18/11/2026, 3 lượt 10 ms): khác Chrome. Safari dồn phím: mỗi lượt khoảng 59 phím tới bộ gõ cách nhau dưới 2 ms, cùng dấu thời gian, sau những quãng trang bị chặn. Chỉ 1 lần mỗi lượt Dấu tin vị trí cũ chậm từ 3 ký tự, nhưng mỗi lượt có 3–4 lần Safari báo vị trí **vượt** vị trí Dấu theo dõi, điều mà một app chỉ trả lời chậm không làm ra. Nguyên nhân ở ý dưới. Nhịp người gõ nhanh (cùng điều kiện như Chrome ở mục 5.2): sai 2/3, mỗi lượt vài từ.
  - Nguyên nhân của lỗi trước đây (18/11/2026, máy M1 Pro, macOS 27.2.1, Safari 27.2, bản Debug của `6e7d83d`, 16:32–16:35): Safari không áp các thao tác theo thứ tự phím. Theo mã WebKit (nhánh main, `WebViewImpl::keyDown/keyUp` và `WebPageProxy::handleKeyboardEvent`, đọc 18 và 22/11/2026; [`docs/internal/research/LateAnswerFixes.md`](../research/LateAnswerFixes.md) mục 5), mọi sự kiện phím (nhấn và nhả, bộ gõ đã xử lý hay chưa) vào một hàng đợi ở tiến trình giao diện; hàng này gửi trang mỗi lần một sự kiện và chỉ gửi sự kiện sau khi trang xử lý xong sự kiện trước. Chỉ phím bộ gõ trả `false` mới mang chữ tới trang. Còn `insertText`, `selectedRange` và lần đọc chữ của bộ gõ đi tới trang ngay, vượt các sự kiện đang chờ. Khi trang chưa nhận kịp (phím dồn hay trang bận), phím để đi thẳng phải chờ. Lần thay của Dấu tới trang trước các phím đó, nên chữ của chúng rơi ra sau chữ vừa thay. Mỗi lần thay sau lại đặt con trỏ ở cuối vùng thay, nên các chữ đó bị đẩy dần về cuối văn bản. Giả thuyết này giải thích mọi quan sát:
    - Chữ hỏng là chữ của phím đi thẳng bị dời chỗ, không thừa không mất: trang bận, "phải viết" ra "phảiết" và "vie" ở cuối văn bản; "meeting chiều" ra "meeting gchiều"; gửi cả chuỗi một lần, cuối văn bản là một dãy chữ cái của các từ đầu câu.
    - Log: mỗi từ hỏng ở trang bận đúng là chỗ một lần thay `late` (Safari chậm 4 thao tác, phép chứng minh của D11 qua) có vị trí đọc ngay sau khi thay (`after`, chỉ bản Debug hỏi) **vượt** vị trí Dấu theo dõi: 1 lần ở mỗi lượt có chữ dời, 0 lần ở lượt không có. Gửi cả chuỗi một lần: 13–16 lần mỗi lượt.
    - Chrome áp phím và lời gọi của bộ gõ theo cùng một hàng (theo mã Chromium, ghi ở `LateDocument` trong test). Cùng ô ở Chrome đúng.
    - Chế độ gạch chân: chữ cái nằm trong chữ gạch chân (lời gọi của bộ gõ, theo thứ tự) nên đúng; dấu cách đi thẳng nên dời chỗ. Telex của Apple cũng gạch chân và cũng có lúc mất dấu cách.
    - Hai giả thuyết bị loại: (a) Safari tự chèn thêm một phím: chữ không thừa và gạch chân đúng mọi chữ cái; (b) Safari áp vùng thay `late` lên chữ đã đổi: đúng là điều xảy ra, nhưng là hệ quả, vì chữ đổi do phím đi thẳng tới sau.

### Chrome (mục cũ 5.2)

- Phím dồn khi trang bận (18/11/2026, máy M3 Max, Chrome 157.0.8103.79, bản Debug của `f0a9102`, chuỗi `edit`, nhịp 5, 10, 20 ms, `--busy 300:1000`, 3 lượt mỗi nhịp): Chrome sai 9/9, chữ hỏng nhiều chỗ ("bạửigui", "projecả"); Telex của Apple cùng điều kiện ra đúng chữ của chính nó lúc trang rảnh ở cả 3 nhịp, nên trang không làm rơi phím. Cùng lượt, lúc trang rảnh: đúng 18/18. Edge, Firefox chưa đo.
  - Chẩn đoán (18/11/2026, bản Debug của `f0a9102`, 10 ms, 3 lượt trang bận và 1 lượt 100 ± 30 ms trang bận làm đối chứng): phím tới bộ gõ đều, khoảng 17 ms một phím (không dồn). Trang bận làm Chrome trả vị trí chậm tới 12 ký tự. Phép chứng minh app chậm của D11 nhận ra phần lớn các lần chậm (`late`). Lỗi nằm ở các lần phép chứng minh không qua, ở lần thay đầu của một từ, khi vị trí chậm từ 3 ký tự trở lên: quá `CursorTracker.lateLimit` (2) nên Dấu không đoán là app chậm, mà tin vị trí cũ và thay chữ lùi về đó (`kind=replace`, vị trí app báo nhỏ hơn vị trí Dấu theo dõi). Ví dụ "bạn gửi" ra "bạửigui": Dấu ở 26, Chrome báo 23, Dấu thay ở 21–23. Số lần như vậy đi cùng mức hỏng: 3, 4, 6 lần cho khoảng cách chỉnh sửa 11, 10, 21; lượt 100 ms không có lần nào và đúng. Sau mỗi lần thay sai, vị trí Dấu theo dõi lệch theo nên các lần sau cũng lệch. Nguyên nhân gốc (log Debug có các con số của phép chứng minh): độ chậm chấp nhận được là `lateLimit` cộng số phím dồn liền nhau, mà số đó về 0 ở mỗi chỗ ngắt từ (50–60 ms) trong khi Chrome vẫn chậm; hướng sửa đã thử ở [`docs/internal/research/LateAnswerFixes.md`](../research/LateAnswerFixes.md) mục 3.
  - Sửa ở commit `d171ab9` (18/11/2026): ở phím thay chữ trong từ, app được chậm mọi thao tác kể từ lần cuối nó trả lời đúng lúc. Chrome trang bận, nhịp người gõ nhanh: sai 2/6 lượt, tổng khoảng cách chỉnh sửa 7 (bản trước 4/6, 14); 10 ms: khoảng 1,7 mỗi lượt (bản trước khoảng 10); trang rảnh đúng. Số và các ca còn lại: [`docs/internal/research/LateAnswerFixes.md`](../research/LateAnswerFixes.md) mục 3.3.
  - Nhịp người gõ nhanh (18/11/2026, Dấu Release `0b1a42d`, `--delay 40 --jitter 20 --word-pause 150`, trang bận, 3 lượt): Chrome sai 2/3, mỗi lượt một từ ("ngùii", "mêting"); Telex của Apple cùng điều kiện ra cùng chữ ở Chrome và Safari.

## Safari (mục cũ 5.1, chuyển 02/12/2026)

Chuyển từ `docs/internal/Compatibility.md` ngày 02/12/2026, khi mục 5.1 viết lại theo hiện trạng. Mỗi lượt dưới đây đã có lượt mới hơn trả lời cùng câu hỏi, hoặc đo trước một bản sửa làm đổi kết quả; dòng "Thay bởi" nêu lượt nào. Số mục nhắc tới trong phần chép là số mục của `Compatibility.md`. Hiện trạng ở `docs/internal/Compatibility.md` mục 5.1.

- Safari cũng đúng khi gửi cả chuỗi một lần (0 ms), nhưng đó không là tiêu chí (D13). (Câu này thuộc lượt 29–30/10/2026.)
  - Thay bởi: ô gửi cả chuỗi `std` một lần, đo lại sau khi Dấu tự chèn ký tự trong lượt kiểm hồi quy ngày 23/11/2026 (`Compatibility.md` mục 5.2). Trước khi tự chèn, ô này sai 3/3 ngày 18/11/2026 (mục "Safari và Chrome khi phím dồn hay trang bận, trước khi Dấu tự chèn ký tự" ở trên).
- Sau khi Dấu tự chèn ký tự, trước khi có ngoại lệ chờ ⌫ chưa áp (N3; đo 22/11/2026, máy M3 Max, macOS 27.2.x, Safari 27.2, bản Debug của cây làm việc trên `1bfbcd3` kèm thay đổi tự chèn, cài bằng `scripts/dev/install-app.sh --debug`, 10:23–10:36): Dấu tự chèn bằng `insertText` mọi ký tự mà engine để nguyên, ở mọi app (không theo bundle ID), nên chữ không còn chờ trong hàng phím của Safari. ⌫, Return, Tab, Esc, mũi tên và phím có ⌘, ⌃, ⌥ vẫn đi thẳng. Ở chế độ gạch chân, ký tự chốt chữ đi cùng chữ chốt trong một `insertText`. Lệnh đo là `scripts/selftest/typing/run.sh` với chuỗi `edit` hoặc `std` lấy từ `scripts/selftest/load/run.sh --text edit|std --print keys|expect`; "trang bận, nhịp người gõ nhanh" là `--busy 300:1000 --delay 40 --jitter 20 --word-pause 150`.

  | Ô | Safari | Chrome |
  |---|---|---|
  | `std`, gửi cả chuỗi một lần (`--delay 0`) | đúng 3/3 (trước thay đổi sai 3/3) | đúng 1/1 |
  | `edit`, trang bận, nhịp người gõ nhanh | đúng 2/3; lượt sai chỉ "Hoc ⌫j" ra "Hocj" | đúng 3/3 |
  | mũi tên khi trang bận (`--delay 10 --keys "Hoom nay ← dduowcj" --expect "Hôm nay được "`) | đúng 3/3 | đúng 1/1 |
  | `edit`, 5 ms, trang rảnh | đúng 1/1 | đúng 1/1 |

  - Dòng gạch chân (`std`, gửi một lần, `--underline`) và dòng `hoaf⌫ ` (đo lại sau khi D32 đổi) của bảng này còn ở `Compatibility.md` mục 5.1.
  - Telex của Apple trong cùng điều kiện (trang bận, chuỗi `edit`) ra đúng chữ của chính nó ("mêting", "Hocj"), nên ô hợp lệ. Telex của Apple không có D20 (Thêm dấu cho từ đã gõ), nên "Hocj" là chữ nó luôn ra, kể cả khi trang rảnh. Vì vậy đối chứng này chỉ cho biết ô hợp lệ và không dùng để so với kết quả "Hocj" của Dấu.
  - Thay bởi: ô `edit` khi trang bận ở nhịp người gõ nhanh có lượt sau ngoại lệ chờ ⌫ chưa áp (22/11/2026, 11:14–11:45) và sau khi D32 đổi (30/11/2026), cả hai ở `Compatibility.md` mục 5.1. Ô gửi một lần, ô mũi tên khi trang bận và ô trang rảnh 5 ms có lượt kiểm hồi quy ngày 23/11/2026 (`Compatibility.md` mục 5.2); ô trang rảnh còn có các lượt gửi bằng CGEvent ngày 01/12 và 02/12/2026.
- Backspace và thêm dấu cho từ đã gõ (120 ms) đều đúng.
  - Thay bởi: D32 đổi luật ⌫ ngày 30/11/2026 (xoá chữ cùng mọi dấu trên chữ đó), nên đáp án của ô Backspace đổi; ô `hoaf⌫ ` theo luật mới đo ngày 30/11/2026 (`Compatibility.md` mục 5.1). Thêm dấu cho từ đã gõ ("Hoc ⌫j") có lượt mới hơn ngày 23/11/2026 (12:58–13:10) và câu `edit` ở 30, 50 và 100 ms ngày 02/12/2026.

## Chrome, Edge, Firefox (mục cũ 5.2, chuyển 02/12/2026)

Chuyển từ `docs/internal/Compatibility.md` ngày 02/12/2026, khi mục 5.2 viết lại theo hiện trạng. Mỗi lượt dưới đây đã có lượt mới hơn trả lời cùng câu hỏi, hoặc đo trước một bản sửa làm đổi kết quả; dòng "Thay bởi" nêu lượt nào. Số mục nhắc tới trong phần chép là số mục của `Compatibility.md`. Hiện trạng ở `docs/internal/Compatibility.md` mục 5.2.

- Backspace và thêm dấu cho từ đã gõ (120 ms) đúng ở cả ba (Backspace, 82d9ecc).
  - Thay bởi: D32 đổi luật ⌫ ngày 30/11/2026, nên đáp án của ô Backspace đổi; ô `hoaf⌫ ` theo luật mới đo ở Chrome ngày 30/11/2026 (`Compatibility.md` mục 5.1). Thêm dấu cho từ đã gõ ("Hoc ⌫j") có lượt mới hơn ở Chrome, Edge và Firefox ngày 23/11/2026 (12:58–13:10).
- Về tốc độ cao nhất khi trang rảnh (18/11/2026, máy M1 Pro, Chrome 157.0.8103.79), Dấu đúng 15/15 lượt, ở mọi nhịp từ 20 ms tới khoảng 8,5 ms một phím và khi gửi cả chuỗi một lần (khoảng 1,4 ms một phím). Lượt này chạy trước khi Dấu tự chèn ký tự; số và điều kiện nằm ở [`docs/internal/history/CompatibilityFixed.md`](CompatibilityFixed.md).
  - Thay bởi: các lượt gửi đều bằng CGEvent ở 5 và 10 ms (01/12/2026) và ở 5, 2 và 1 ms sau bản sửa của D11 (02/12/2026, 12:17–12:18), ở `Compatibility.md` mục 5.2.
- Sau khi Dấu tự chèn ký tự (22/11/2026, máy M3 Max, Chrome 157, chuỗi `edit`, trang bận `--busy 300:1000`, nhịp người gõ nhanh `--delay 40 --jitter 20 --word-pause 150`), Dấu đúng 3/3 (trên `main` sau `d171ab9` thì sai 2/6). Chuỗi `std` gửi một lần và ô mũi tên khi trang bận đều đúng 1/1. Bảng đầy đủ nằm ở mục 5.1.
  - Thay bởi: Chrome trang bận ở nhịp người gõ nhanh có các lượt sau những bản sửa phép chứng minh app chậm (23/11/2026) và sau khi D32 đổi (30/11/2026); ô gửi một lần và ô mũi tên có lượt kiểm hồi quy ngày 23/11/2026. Bảng của mục 5.1 nhắc tới ở đây nằm ở mục "Safari (mục cũ 5.1, chuyển 02/12/2026)" ở trên.
- Sau khi có ngoại lệ chờ ⌫ chưa áp (N3; 22/11/2026, 11:14–11:45, máy M3 Max, bản Debug của cây làm việc trên `28901f8`; đối chứng là bản Release của `28901f8`, không chờ), khi trang bận ở nhịp người gõ nhanh Dấu đúng 5/6. Lượt sai ra "đụơc", là lỗi "được" đã biết. Lượt đó không chờ; có 3 lần chờ, đều hết hạn sau 21–22 ms. Đối chứng đúng 3/3. Khi trang bận ở 10 ms (`--busy 300:1000 --delay 10`), Dấu vẫn sai: bản có chờ sai 2/2 ("kếạhoach", "ếocj tieng", "hướég dânx nhe."). Đối chứng không chờ sai 3/3 cùng kiểu chữ ("hướég dânx nhe.", "êược luyenj", "nay.ếHocj tieng"). Vì vậy lỗi này có từ trước, không do phần chờ. Số đo nằm ở mục 5.1.
  - Thay bởi: lỗi "được" và lỗi ở 10 ms đã sửa trong bản sửa phép chứng minh app chậm của D11 (22/11/2026, 23:16–23:29, ý dưới); các ô này có lượt mới hơn ngày 23/11/2026. Thời gian hết hạn của lần chờ ở Chrome còn ở `Compatibility.md` mục 5.1.
- Bản sửa phép chứng minh app chậm của D11 đo ngày 22/11/2026, 23:16–23:29, trên máy M3 Max, macOS 27.2.1, Chrome 158.0.8127.37, Safari 27.2 và VS Code 1.147.0. Bộ gõ là bản Debug của cây làm việc trên `8ce5924`, cài bằng `scripts/dev/install-app.sh --debug`. Lệnh và chuỗi `edit` như mục 5.1. Cơ chế của hai lỗi và của bản sửa nằm ở [`docs/internal/research/LateAnswerFixes.md`](../research/LateAnswerFixes.md) mục 3.3.
  - Lượt 1 (23:16–23:20) chỉ có phần sửa lỗi "được": khi trang bận, ở nhịp người gõ nhanh Dấu đúng 6/6, ở 10 ms đúng 2/3. Lượt sai ra "Hếcj tieng" thay vì "Học tiếng". Telex của Apple trong cùng điều kiện ra đúng chữ của nó ("mêting", "Hocj") ở cả 10 ms lẫn nhịp người gõ nhanh (2/2), nên ô hợp lệ.
  - Lượt 2 (23:24–23:29) có cả hai phần sửa. Khi trang bận, Chrome đúng 9/9 ở 10 ms và 3/3 ở nhịp người gõ nhanh. Ở 10 ms, Safari đúng 2/2. Khi trang rảnh, ở 5 ms, Chrome, Safari và VS Code đúng 1/1 mỗi app. Firefox 160.0.1 (23:31) khi trang bận đúng 1/1 ở 10 ms và 1/1 ở nhịp người gõ nhanh. Trong cả 9 lượt Chrome 10 ms của lượt 2, lần đọc của D20 ở "Hoc ⌫j" đều gieo được từ, nên tình huống của lượt sai ở lượt 1 không lặp lại. Phần sửa cho tình huống đó chỉ kiểm bằng mô hình dựng lại từ log của lượt sai (`LateAnswerTests`, test "busy page, 10 ms: a D20 read in a burst far behind…").
  - Gộp hai lượt, khi trang bận Chrome đúng 9/9 ở nhịp người gõ nhanh. Trước bản sửa, ô này đúng 5/6 với bản có chờ ⌫, còn ở 10 ms Dấu sai 5/5 (bản có chờ và đối chứng không chờ).
  - Thay bởi: lượt kiểm hồi quy (23/11/2026, 00:30–00:54) tìm ra lỗi "mọot" ở nhịp người gõ nhanh; bản sửa lỗi đó (23/11/2026, 06:14–06:20), bản sửa lần đọc của D20 sau ⌫ (23/11/2026, 12:13–12:22) và lượt kiểm lại "Hoc ⌫j" (23/11/2026, 12:58–13:10) đo lại các ô của Chrome, Safari và Firefox khi trang bận. Các lượt đó ở `Compatibility.md` mục 5.2.
- Thang nhịp như ở mục 5.1 (02/12/2026, 10:56–10:58, máy M1 Pro, Chrome 158.0.8127.107, trang thử `textarea`, tải trung bình 1 phút 4,4–9,4): Dấu đúng 3/3 ở 5 ms, 2/3 ở 2 ms và 0/3 ở 1 ms. Telex của Apple ra đúng chữ của nó ở 30, 5, 2 và 1 ms, một lượt mỗi nhịp. Lượt sai nào cũng hỏng một từ ở đầu văn bản ("Sáng" ra "éáng", "ưénng" hay "Sánưénnay"; một lượt ra "ngéời"), và ba trong bốn lượt để nguyên các từ cuối ("huog danx nhe."). Mỗi lượt sai có 0–2 lần `mismatch` và 116 lần thay ở `followed.caret` (kind `late`). Chữ sai do chính lời gọi của Dấu, không phải do script đọc chữ sớm. Ở cuối câu, app trả `selectedRange` là 5 hay 16 trong khi Dấu theo dõi con trỏ ở 181–215, tức trang chậm hơn 170 ký tự. Dấu thay được ở vị trí theo dõi một thời gian (kind `late`), rồi mất vị trí đó, tin câu trả lời của app ở đầu từ (kind `replace`, `expected=-1` trong dòng `diag`) và thay ở gần đầu văn bản. Mọi lời gọi đó xảy ra trước khi script đọc chữ (⌘A) khoảng 0,7 giây. Dấu mất vị trí theo dõi khi app chậm hơn 256 thao tác, là số thao tác gần nhất mà `CursorTracker` nhớ (`FollowedText.editLimit`). Quá số đó, phép chứng minh app chậm của D11 không còn đủ thao tác để dựng lại chữ của app. Ở 1 ms, cả ở Chrome và VS Code, lần thay đầu không chứng minh được rơi đúng vào phím có `edits=256`. Câu `std` (223 thao tác) ở 1 ms đúng 6/6 ở hai app, dù app cũng trả vị trí cũ 1–2 suốt loạt phím (02/12/2026, 11:10–11:11, cùng máy và bản).
  - Thay bởi: bản sửa của D11 (ý "App trả lời chậm": trong loạt phím dồn, câu trả lời từ trước mọi thao tác Dấu còn nhớ là chữ cũ), đo ngày 02/12/2026, 12:17–12:18: Chrome đúng ở cả ba nhịp (`Compatibility.md` mục 5.2). Cơ chế của bản sửa ở [`docs/internal/research/LateAnswerFixes.md`](../research/LateAnswerFixes.md) mục 3.3.

## VS Code (mục cũ 5.3)

Các ý dưới đây là lượt đo VS Code trước khi Dấu tự chèn ký tự (N3, 22/11/2026) và thang nhịp trước bản sửa của D11 (Kiểm tra ngữ cảnh) ngày 02/12/2026. Lượt mới hơn trả lời cùng câu hỏi nằm ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.3. Phần chép nguyên văn từ bản ở commit `0e1edb5`.

- Thay tại chỗ đúng ở 5–20 ms (phím dồn, máy M1): 14/15 lượt ngày 10/11/2026 (VS Code 1.145.2) và 2/2 lượt ngày 17/11/2026 (VS Code 1.146.0, ô `vscode`, `std` ở 5 ms, bản Debug của `8d3e93a`, mỗi lượt chạy ngay sau một ô Telex của Apple, chuyển nguồn bằng phím tắt hệ thống; không mất phím đầu nào). Telex của Apple trong cùng điều kiện hợp lệ 2/2 (ra "mêting"). Lượt mất vài phím đầu ngày 10/11 chạy sau ô Apple chọn bằng API và không tái hiện khi chuyển bằng phím tắt. Gạch chân đúng ở 0 ms.
- Khi phím dồn với chuỗi `edit` (18/11/2026, máy M3 Max, VS Code 1.146.0, bản Debug của `f0a9102`, nhịp 5, 10, 20 ms, 3 lượt mỗi nhịp, hai bản có và không có ngưỡng 50 ms của D11), Dấu đúng 18/18.
- Về tốc độ cao nhất (18/11/2026, máy M1 Pro, VS Code 1.146.0), Dấu đúng 15/15 lượt, ở mọi nhịp từ 20 ms tới khoảng 8,5 ms một phím và khi gửi cả chuỗi một lần (khoảng 1,4 ms một phím). Lượt này chạy trước khi Dấu tự chèn ký tự; số và điều kiện nằm ở trang này.
- Thang nhịp như ở mục 5.1 (02/12/2026, 10:58–11:01, máy M1 Pro, VS Code 1.148.0, tải trung bình 1 phút 5,3–6,2): Dấu đúng 2/3 ở 5 ms, 0/3 ở 2 ms và 0/3 ở 1 ms. Telex của Apple ra đúng chữ của nó ở 30, 5, 2 và 1 ms, một lượt mỗi nhịp. Bảy lượt sai cho gần như cùng một chữ: "Sáng" ra "éáng" và cụm cuối "hướng dẫn nhé." ra "huong danx nhe.". Mỗi lượt sai có 4 lần `mismatch`, đều ở cuối câu. Trong cả loạt phím cuối câu, app trả con trỏ ở vị trí 1 (`sel=1,0`). Dấu thay được ở vị trí theo dõi một thời gian (kind `late`), rồi mất vị trí đó, tin câu trả lời của app (kind `replace`, `expected=-1`) và thay chữ đầu văn bản, giống ca Chrome và cùng gốc như ở mục 5.2: app chậm hơn 256 thao tác mà Dấu nhớ.

## Cursor (mục cũ 5.4)

Các ý dưới đây là lượt đo trình soạn thảo Cursor trước bản sửa cho ô chỉ giữ từ trước con trỏ (D11, 23/11/2026), gồm cả bản sửa `CursorTracker.wordFromWordStart` đã bỏ, và phần câu `edit` 5 ms trước khi D11 nhận câu trả lời là chữ ô giữ một đơn vị. Số của khung agent và ô nhập Agents trong bảng ngày 17/11/2026 và phần còn hiệu lực của ý 15:35–15:55 ngày 23/11/2026 vẫn ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.4. Cơ chế nằm ở [`docs/internal/research/MonacoInput.md`](../research/MonacoInput.md). Phần chép nguyên văn từ bản ở commit `0e1edb5`.

**Hiện trạng (3.30.14, đo 17/11/2026, máy M1, macOS 27.2):** khung agent (`cursorchat`) và ô nhập Agents (`cursoragents`) thay tại chỗ đúng ở mọi chuỗi đã đo. Trình soạn thảo (`cursor`) trả vị trí theo hai kiểu: tính từ đầu văn bản (các lượt buổi sáng, chữ đúng) hoặc tính từ đầu từ (7/7 lượt buổi chiều, cùng bản Cursor). Theo mã nguồn, trình soạn thảo Cursor nhận chữ qua một ô textarea ẩn; khi chế độ trình đọc màn hình của Monaco tắt, ô chỉ chứa từ trước con trỏ nên vị trí tính từ đầu từ, khi chế độ đó bật thì ô chứa nhiều dòng ([`docs/internal/research/MonacoInput.md`](../research/MonacoInput.md); cái gì bật chế độ đó trên máy đo chưa kiểm chứng). Ở kiểu sau, chuỗi `edit` gõ cách nhau 5 ms sai 0–7 từ mỗi lượt. Nguồn chuyển bằng phím tắt hệ thống, có xác nhận bộ gõ trong ô.

| Chuỗi | Nhịp | `cursorchat` | `cursoragents` | `cursor` |
|---|---|---|---|---|
| câu mẫu mặc định | 5 ms | đúng | đúng | đúng |
| `std` | 5 ms | đúng 1/1 | đúng 1/1 | đúng 3/3 (vị trí từ đầu văn bản) |
| `std` | 20 ms | — | — | đúng 1/1 (vị trí từ đầu văn bản) |
| "anh ddi " từ tài liệu mới | 20 ms | — | — | đúng 2/2 (vị trí từ đầu văn bản) |
| `edit` | 100 ± 30 ms | đúng 1/1 | đúng 1/1 | đúng 1/1 (vị trí từ đầu văn bản) |
| `edit` | 5 ms | đúng 1/1 | đúng 1/1 | đúng 1/4, ba lượt kia sai 5, 3 và 2 từ (vị trí từ đầu từ) |

- Các ô `std`, câu mẫu, "anh ddi " và `edit` 100 ms đo bằng bản Debug fa5ce8f+; các ô `edit` 5 ms đo bằng bản Debug của mã hiện tại.
- Khi vị trí tính từ đầu văn bản (dòng `diag replace`), `selectedRange` bằng vị trí Dấu theo dõi hoặc chậm 1–4 thao tác kiểu bộ đệm Chromium (`kind=late`, chữ vẫn đúng). Ba lượt `std` 5 ms ở trình soạn thảo có 41, 39 và 41 lần thay; trong đó 37, 39 và 35 lần đúng vị trí, còn lại trễ mà vẫn đúng chữ. Khung agent và ô nhập Agents luôn trả vị trí theo kiểu này.
- Khi vị trí tính từ đầu từ, `selectedRange` không quá 6 trong cả câu dài, như log Cursor 3.29.15. Các từ sai giống nhóm lỗi đã thấy ở bản đó, tức là câu trả lời cũ khi gõ qua ranh giới từ ("ộot", "trươcs", "duwowjc", "kóo"). Mã trước khi bỏ chờ ở D20 cũng sai như vậy trong cùng trạng thái của Cursor (3/3 lượt sai 7, 3 và 2 từ, kể cả "Hocj"), nên lỗi không do D20.
- Sau khi Dấu tự chèn ký tự (22/11/2026, máy M3 Max, bản Debug của cây làm việc trên `1bfbcd3` kèm thay đổi tự chèn, chuỗi `edit` 5 ms, trang rảnh), `cursoragents` đúng 1/1. Trình soạn thảo (`cursor`) sai 1 từ, ra "ke" thay vì "kế", cùng nhóm lỗi vị trí từ đầu từ ở ý trên (trước đó 3/4 lượt sai 2–5 từ).
- Log trình soạn thảo Cursor 3.29.15 (đo 10/11/2026) cho thấy app tính `selectedRange` và vùng thay từ đầu từ đang gõ. Trình soạn thảo của 3.30.14 có lúc cũng như vậy (ý trên). Cơ chế gốc là ô chỉ giữ từ trước con trỏ, nằm ở [`docs/internal/research/MonacoInput.md`](../research/MonacoInput.md).
- Trình soạn thảo (`cursor`, Cursor 3.31.15), câu `edit` 10 ms (23/11/2026, 12:58–13:10, máy M1 Pro, macOS 27.2.1, bản Release của bản sửa "Hocj"; câu `edit` có "Hoc ⌫j"): sai 4/4 (1 lượt Release, 3 lượt Debug), lượt nào cũng ra "Hocj"; lượt Release còn ra "meting". Cursor trả vị trí tính từ đầu từ (`selectedRange` 1–3 khi Dấu theo dõi 14), nên phép chứng minh app chậm không so được (`typed_read_reject=limit`) và Dấu không gieo từ. Đây là kiểu vị trí đã ghi ở trên, có từ trước bản sửa.
- Sau bản sửa cho app tính vị trí từ đầu từ (23/11/2026, 13:29–13:47, máy M1 Pro, Cursor 3.31.15, trình soạn thảo, câu `edit` 10 ms, bản Debug của cây làm việc): "Hoc ⌫j" ra "Học" 8/10 lượt (lượt đầu của vòng thứ hai Cursor trả vị trí từ đầu văn bản). Bảy lượt trả vị trí 3, đọc được "Hoc" và được gieo (`typed_read_word_start=1`). Hai lượt còn "Hocj": một lượt trả vị trí 4, đọc được 4 đơn vị không khớp chữ đã gõ, trước khi bản sửa nhận câu trả lời thiếu ⌫ (mô hình cho thấy đó là "Hoc␣" chưa áp ⌫; ca này chưa gặp lại trên app thật sau khi sửa); một lượt trả vị trí 1, đọc được 1 đơn vị không khớp chữ đã gõ. Đối chứng là bản Release trước bản sửa: "Hocj" 1/1. 4/10 lượt của bản sửa vẫn sai 1–2 từ khác ("keế", "àyay", "dđược", "nguoiwf", "moột"): câu trả lời cũ qua ranh giới từ, như ý trên. Cùng bản sửa, Chrome trang bận 10 ms đúng 3/3, Edge, Firefox, Safari trang bận 10 ms và VS Code 5 ms đúng mọi lượt.
- Sau bản sửa cho ô chỉ giữ từ trước con trỏ (D11; 23/11/2026, 15:35–15:55, máy M1 Pro, Cursor 3.31.15, bản Debug của bản sửa). Cài đặt `off`: câu `edit` 10 ms đúng 5/5, 100 ms đúng 1/1, câu `std` 5 ms đúng 3/3; câu `edit` 5 ms chỉ đúng 1/5, bốn lượt sai ở 1–3 từ đầu văn bản ("mọot", "mot", "nguoiwf ạnn", "nườii"), trước khi Dấu nhận ra loại ô; "Hoc ⌫j" ra "Học" ở mọi lượt. Đối chứng Telex của Apple ở `edit` 10 ms ra "Sasng", "mêting" (D20, D4 Telex của Apple không có). Cài đặt máy (`auto`) đúng 2/2; `on` và EditContext đúng 2/2 mỗi cài đặt, log không đổi hệ. Đổi chế độ giữa câu ở 100 ms: `off` sang `on` đúng 2/2; `on` sang `off` đúng 1/2, lượt kia thiếu dấu một từ ("phai") ở lúc đổi. Khung agent, ô Agents đúng 1/1. Phím "j" chờ ⌫ khi câu trả lời là " " mất 26 ms (1 lần, 5 ms). Cùng bản: Chrome trang bận 10 ms 3/3, trang rảnh 5 ms 1/1, Edge, Firefox trang bận 1/1, Safari trang bận 2/2, VS Code 5 ms 2/2, Notes, Terminal (`std` 30 ms), TipTap 1/1, log không đổi hệ ở app nào.

## Terminal (mục cũ 5.5)

Lượt đo dưới đây chuyển từ [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.5. Lượt này dùng bản Dấu trước khi Dấu tự chèn ký tự (N3, 22/11/2026), và kết quả ở 5, 10 và 20 ms đã đổi sau N3. Số đo hiện hành ở 5, 10 và 20 ms là lượt ngày 22/11/2026, còn ở 30 ms là lượt ngày 02/12/2026, cả hai ở mục 5.5.

- Với thay tại chỗ, chuỗi `std` (17/11/2026, Terminal 2.15, máy M1, bản Debug của `8d3e93a`, chuyển nguồn bằng phím tắt hệ thống, có xác nhận trong ô), kết quả là 5 ms đúng 0/2, 10 ms 1/2, 20 ms 1/2, 30 ms 1/1. Các lượt sai ở 10 và 20 ms sai một từ ("về" ra "veêf"), còn ở 5 ms sai nhiều từ. Telex của Apple trong cùng điều kiện sai ở 5, 10 và 20 ms, nhiều từ hơn Dấu (ô đối chứng hợp lệ). Thay tại chỗ sai khi phím dồn dưới 30 ms và sai ở 0 ms.

## Ghostty (mục cũ 5.6)

Ý dưới đây chuyển từ [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.6. Cách gửi ký tự xoá đã bỏ cùng D43 cũ ngày 12/11/2026, nên số đo của nó không còn tả Dấu hiện nay. Số đo từng cách nằm ở [`ResearchLog.md`](ResearchLog.md) mục 4; cơ chế nằm ở [`docs/internal/research/GhosttyInput.md`](../research/GhosttyInput.md) mục 2.

- Cách gửi ký tự xoá (D43 cũ, đã bỏ ngày 12/11/2026) chỉ đúng từ từ thứ hai, thứ ba sau mỗi lần chuyển vào Ghostty, kể cả trong shell thật của người dùng (oh-my-zsh, powerlevel10k, zsh-autosuggestions; `scripts/research/terminal-underline/real-shell.sh`). Lệnh thật thường ngắn, nên cách đó gần như luôn sai. Số đo nằm ở [`docs/internal/research/GhosttyInput.md`](../research/GhosttyInput.md) mục 2.

## WebStorm (mục cũ 5.9)

Ý dưới đây chuyển từ [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.9. Đây là kết quả trình soạn thảo của lượt đo ngày 17/11/2026, trên bản Dấu trước khi Dấu tự chèn ký tự (N3). Lượt đo lại ngày 01/12/2026 ở mục 5.9 thay thế nó: lỗi khôi phục D4 đã hết. Điều kiện của lượt 17/11, kết quả ở terminal và gạch chân vẫn nằm ở mục 5.9; chẩn đoán reset nằm ở [`docs/internal/research/JetBrainsInput.md`](../research/JetBrainsInput.md) mục 4.2.

- Ở trình soạn thảo, thay tại chỗ ra "ưindows car tôi yêu tiếng Việt, Sủnise". Từ tiếng Việt đúng, nhưng hai từ tiếng Anh không được khôi phục (D4). Sau mỗi phím mà Dấu để đi thẳng, Dấu bị reset. Số đo này có trước khi Dấu tự chèn ký tự theo N3. Nay chỉ ⌫, Return, Tab, Esc, mũi tên và phím có ⌘, ⌃, ⌥ đi thẳng. Vì bị reset, phím kế tiếp đi qua lần đọc của D20 (`seed`, `seed_pass`, `seed_none`). Mốc khôi phục của D4 dời tới chữ đang hiện.

## Google Docs, Word trên web (mục cũ 5.10)

Chuyển từ `docs/internal/Compatibility.md` mục 5.10 ngày 02/12/2026. Phần này giữ số đo của bản tự gạch chân ở ô giấu chữ đã gỡ, lượt đo Word trên web đã có lượt mới hơn và hai lỗi gõ đè vùng chọn đã sửa theo N3. Hiện trạng và số đo còn hiệu lực nằm ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10.

### Tự gạch chân ở ô giấu chữ (bản đã gỡ ngày 26/11/2026)

Lý do gỡ nằm ở `docs/Decisions.md` mục "Đã cân nhắc và loại bỏ".

- **Tự gạch chân ở ô giấu chữ: đã đo rồi gỡ ngày 26/11/2026, vì Dấu đổi cách gõ mà người dùng không chọn** (`docs/Decisions.md` mục "Đã cân nhắc và loại bỏ"). Hiện Google Docs vẫn sai khi thay tại chỗ, như các đoạn dưới. Số đo của bản đã gỡ giữ lại ở đây để không phải đo lại. Đo ngày 26/11/2026 (14:25–15:20, máy M1 Pro, macOS 27.2.1, Chrome 157.0.8103.79, Safari 27.2, Cursor 3.31.15, VS Code 1.148.0, bản Debug có tự gạch chân) dùng `typing/run.sh --delay 80 --jitter 30 --word-pause 250` với câu không có ⌫ "Hoom nay minhf hojc tieengs Vieetj voiws banj, buooir hojc online raats vui. ". Ở Google Docs, mỗi lượt mở tài liệu trong một tab mới, nên Dấu phải tự nhận ra lại từ đầu. Có ba bản dựng nối nhau trong lượt đo: bản đầu, bản sửa đường lệch (giữ lần hỏi ở cuối từ) và bản cuối (hỏi để tự về ngay trước khi chốt thay vì sau khi chốt). Hai lần sửa không đổi điều kiện của một lần thấy.
  - Google Docs trên Safari, bản cuối: mỗi tab mới sai đúng một từ ("minhf"), rồi đúng hết câu. Kết quả này đúng ở 3/3 lượt lúc máy rảnh và 3/3 lượt khi cả máy chịu tải CPU và bộ nhớ (cách tạo tải của `scripts/selftest/load/heavy.sh`). Một lượt khác không hợp lệ vì tài liệu chưa nạp xong sau 60 giây.
  - Google Docs trên Chrome: mỗi tab mới sai hai từ đầu ("Hom nay minh"), rồi đúng hết câu, ở 3/3 lượt của bản cuối lúc rảnh, và ở 4/4 lượt của bản đầu (1 lúc rảnh, 3 khi chịu tải). Ở tài liệu mới, Chrome trả lời đầu tiên là vị trí 0 rồi mới tới `(1, 0)`, nên câu trả lời ở "Hôm" giống hệt một app chậm một phím ở đầu văn bản. D11 coi đó là app chậm, và luật nhận ra cố ý không tính lần đó, vì Cursor ở 5 ms trả lời đúng như vậy. Lần thấy đầu tiên rơi vào "minhf", và chữ của từ đó đã gửi trước khi đủ hai lần thấy.
  - Trong cùng tab, các lượt sau đúng cả câu (Chrome 2/2, Safari 2/2), vì controller của tab còn nhớ trạng thái.
  - Không bị nhận nhầm (bản đầu; Cursor ở 5 ms chạy lại 3 lượt với bản cuối): Cursor ở 80 ms (3/3) và 5 ms (6/6), Chrome trang bận `--busy 300:1000` ở 80 ms và 10 ms (6/6), Word trên web trong Chrome (3/3) và trình soạn thảo VS Code sau khi gõ ở terminal (3/3) đều đúng chữ, thay tại chỗ, không có lời gọi thêm nào. `heavy.sh` (D42, bản đầu) đạt ở mọi ô, cũng không có lời gọi thêm nào.
  - Lời gọi thêm ở Google Docs, bản cuối: hai lần thấy, rồi 9 lần hỏi `selectedRange` ngay trước khi chốt từ (một lần lúc nhận ra, 8 lần kiểm để tự về). Lần hỏi tốn 0,3 ms ở Chrome và 0,4–0,6 ms ở Safari (p50); chậm nhất 2,2 ms. Khi bản trước hỏi ngay sau khi chốt, lần hỏi ở Safari tốn khoảng 10 ms, có lần tới 25 ms khi máy chịu tải, nên lần hỏi chuyển lên trước khi chốt. Phím chậm nhất ở Google Docs trên Safari (tới 23 ms) là lần hỏi đầu tiên của tài liệu và các lần `setMarkedText`, `insertText` mà Safari tự xử lý chậm, không phải lời gọi thêm của Dấu.

### Word trên web trước khi Dấu tự chèn ký tự (17/11/2026)

Điều kiện đo là lượt ngày 17/11/2026 ghi ở `docs/internal/Compatibility.md` mục 5.10 (`typed-word-docs.sh`, máy M3 Max, Chrome 157.0.8103.79, bộ gõ Release `0b1a42d`). Lượt ngày 22/11/2026 ở cùng mục đo lại cùng câu và nhịp sau khi Dấu tự chèn ký tự (N3).

- Ở Word trên web, Dấu đúng 6/6 lượt (hai lượt chạy, mỗi lượt 3), ở cả bốn chỗ D20. Telex của Apple ra "Homo nay mình hocj tiengé Vietẹ với bạn, buổi học online rất vui." (Apple không có D20).

### Google Docs trên Safari mất ký tự đầu khi gõ đè lên vùng chọn (22/11/2026, đã sửa 26/11/2026)

Lỗi này sửa theo N3, ý "Ngoại lệ gõ đè vùng chọn". Số đo sau bản sửa nằm ở `docs/internal/Compatibility.md` mục 5.10. "Cùng máy và Safari" ở dưới là máy M3 Max và Safari 27.2 của lượt dò Google Docs cùng ngày (cùng mục; `docs/internal/history/LogM7.md` ngày 22/11).

- Google Docs trên Safari mất ký tự đầu tiên khi gõ đè lên vùng chọn (22/11/2026, cùng máy và Safari; 4/4 lượt của Dấu, cả khi tắt mã dò). Script chọn toàn bộ tài liệu trống (⌘A ⌘C) rồi gõ chuỗi đánh dấu "qkpb ", và tài liệu ra "kpb ". Log cho thấy Dấu chèn "q" thay vùng chọn, rồi ở phím sau Safari báo vùng chọn `(0, 1)`, tức chữ "q" vẫn đang được chọn, và phím "k" thay mất nó. Telex của Apple ra đúng chuỗi đánh dấu (1/1) khi tài liệu không hiện các nút gợi ý của tài liệu trống ("Ghi chú cuộc họp", "Thư nháp"…). Khi các nút đó hiện, Telex của Apple cũng mất "q" (1/1).
  - Chẩn đoán (22/11/2026, cùng máy và Safari, ô `gdocssafari` với `--keys "vui "`, đã ẩn các nút gợi ý, 3 lượt mỗi ô, các ô xen kẽ nhau). Bản Release `5637bdf` mất "q" 3/3, trong khi Telex của Apple đúng 3/3. Trên một trang có ô soạn thảo thường trong Safari, gõ đè lên chữ đã chọn thì đúng 3/3, nên lỗi chỉ có ở Google Docs. Các ô còn lại dùng bản Debug thử, không giữ lại trong repo. Bản không đổi gì mất 3/3. Bản không hỏi vị trí trước khi chèn (tắt D20) vẫn mất 3/3, nên lần hỏi đó không phải nguyên nhân. Bản cho ký tự đi thẳng như trước khi Dấu tự chèn ký tự (N3) đúng 3/3.
  - **Nguyên nhân:** Google Docs trên Safari áp sai lần `insertText(…, NSNotFound)` của bộ gõ khi đang có vùng chọn: ký tự vào tài liệu nhưng vẫn ở trạng thái được chọn.
  - Hai cách sửa đã thử trên bản Debug. Chèn với vùng thay là chính vùng chọn vẫn mất 3/3. Cho riêng phím gõ đè lên vùng chọn (vùng chọn đã biết từ lần hỏi của D20) đi thẳng thì đúng 3/3.

### Safari trang bận: phím ngay sau ⇧⌥← chưa áp (26/11/2026, đã sửa 01/12/2026)

Lượt dưới đây đo cùng lượt kiểm bản sửa gõ đè vùng chọn ngày 26/11/2026; điều kiện và lệnh ở `docs/internal/Compatibility.md` mục 5.10. Lỗi này sửa theo N3, ý "Ngoại lệ sau phím di chuyển chưa áp"; số đo sau bản sửa ở cùng mục.

- Safari trang bận (`safari --busy 300:1000 --delay 10`, câu "Xem⇱Xin chaof banj, hoom nay raats vui " ra "Xin chào bạn, hôm nay rất vui "): ở 3/6 lượt, câu trả lời của D20 có vùng chọn và chữ đúng 3/3; ở lượt 1 phím kế tiếp chờ 2,9 ms tới khi Safari áp phím đi thẳng. Ở 3/6 lượt còn lại, câu trả lời của D20 là `(3, 0)`, tức trang chưa áp ⇧⌥←, và chữ ra "XemXin chào bạn, hôm nay rất vui". Đường đó không có vùng chọn nên mã không đổi. Cùng câu ở nhịp người gõ (`--delay 80 --jitter 30 --word-pause 250`) với bản Release `2a71ffe` cũng ra "XemXin…" 1/3 lượt (16:33). Trang rảnh, nhịp 10 ms: đúng 1/1.

## Tải nặng (đoạn cũ của mục Hiện trạng)

Dưới tải nặng (`scripts/selftest/load/heavy.sh`, 22/11/2026, sau khi Dấu tự chèn ký tự, một lượt, máy M3 Max), chữ đúng ở mọi ô của Dấu ở Safari, Chrome và VS Code. Thời gian mỗi phím cùng bộ nhớ đều đạt ngưỡng D42 (Ngưỡng hiệu năng). Số chi tiết nằm ở nhật ký [`docs/internal/history/LogM7.md`](LogM7.md) ngày 22/11. Lượt ngày 01/12/2026 (13:09–13:17, máy M1 Pro, macOS 27.2.1, bản Debug có chờ sau phím di chuyển, tải trung bình 1 phút lúc bắt đầu 4,83) cũng đạt: chữ đúng ở mọi ô, p50 thời gian thay 0,73–1,80 ms, p99 4,3–15,2 ms, bộ nhớ cao nhất 62 MB. Telex của Apple dưới tải cũng ra chữ giống lúc rảnh. Câu của bài này không có ⌫ hay phím di chuyển, nên không phím nào phải chờ. Lượt `heavy.sh` ngày 02/12/2026 (máy M1 Pro, bản Debug có bản sửa của D11 ở ý "App trả lời chậm", tải trung bình 1 phút 4,6–25,9) cũng đúng ở mọi ô và đạt ngưỡng D42: p50 thời gian thay cao nhất 2,2 ms, p99 cao nhất 10,5 ms, bộ nhớ cao nhất 63 MB.

## Cách gửi phím cũ và các lượt đã có lượt mới hơn (chuyển 15/12/2026)

Các ý dưới đây chuyển nguyên văn từ [`docs/internal/Compatibility.md`](../Compatibility.md) ngày 15/12/2026. Phần lớn đo bằng cách gửi phím trước ngày 12/12/2026, nên không so thẳng với số đo từ ngày đó (`Compatibility.md` mục 4.2). Các lượt còn lại đo trước một bản sửa làm đổi kết quả, hay đã có lượt mới hơn ở cùng ô. Trong các ý này, "mục 4.2" chỉ ba ý đầu của mục con "Cách gửi phím trước ngày 12/12/2026"; các mục số khác là mục của `Compatibility.md`.

### Cách gửi phím trước ngày 12/12/2026 (mục cũ 4.2)

- Ngày 12/12/2026 là một lần đổi phương pháp đo. Trước 02/12/2026, mọi phím đi qua System Events. Từ 02/12 tới 12/12/2026, phím chữ đi bằng CGEvent nhưng chỉ mang cờ phím bổ trợ, còn ô có `⇄`, ô `--delay 0`, phím tắt và các bước dựng cảnh vẫn đi qua System Events. Ghi lại trên máy M3 Max, macOS 27.2.1, System Events gửi phím bổ trợ thành sự kiện `flagsChanged` mang mã phím 0, không mang cờ của phím bổ trợ trái hay phải, nhả phím chỉ 0,05 ms sau khi nhấn và gửi các phím của một lệnh liền nhau, cách nhau khoảng 0,7 ms. Các số đo cũ giữ nguyên ở các mục dưới với ngày của chúng. Số đo từ 12/12/2026 chỉ so với nhau, không so thẳng với số trước ngày đó. Lệnh ghi cạnh số đo cũ có `--sender` hay `--cgevent` thì nay script báo lỗi; bỏ cờ đó đi là lệnh chạy theo cách gửi hiện tại.
- Từ bản sửa của `KeySender` ngày 02/12/2026, mỗi phím CGEvent mang mốc giờ lúc gửi (`KeySender.swift`), như bàn phím ghi giờ của phím. Trước đó, phím không mang mốc giờ được gán giờ muộn hơn trên đường tới app, nên Dấu có lúc thấy quãng nghỉ 55–65 ms giữa hai phím gửi cách nhau không quá 18 ms. Các số đo CGEvent ngày 01/12 và 02/12/2026 trước bản sửa đó có thể chứa những quãng nghỉ giả như vậy. Phím đầu tiên vẫn đi chậm khoảng 75–90 ms sau khi gửi, vì lần gửi đầu của `KeySender` chậm.
- Mọi ô gửi qua System Events, tức mọi số đo trước ngày 02/12/2026, có nhịp thật chậm hơn nhịp ghi. System Events gửi mỗi phím bằng một lệnh và cộng thêm khoảng 20 ms vào mỗi khoảng nghỉ. Ở Safari, nhịp 30, 50 và 100 ms cho khoảng cách thật trung bình 50,0, 70,5 và 120,9 ms (mục 5.1). Ở nhịp 1 và 5 ms, phím tới bộ gõ cách nhau trung bình khoảng 23 ms và không xuống dưới khoảng 10 ms (mục 5.5).

### Safari (mục cũ 5.1)

- Gửi đều bằng `--cgevent` (01/12/2026, 22:16–22:19, máy M3 Max, macOS 27.2.1, bản Debug của `40f050b`, câu `edit`, trang rảnh, nhịp 5 và 10 ms, ba lượt mỗi nhịp xen kẽ, tải trung bình 1 phút 1,82–3,34), Safari 27.2 đúng 6/6 và không có `mismatch` hay `resync`. Khoảng cách lúc gửi ghi ở `<app>.sent` có p50 5,00 và 10,01 ms. Phím vẫn tới bộ gõ thành cụm. Ở 5 ms, 188–193 trong khoảng 281 khoảng cách lúc tới bộ gõ ngắn hơn 2 ms, và phần lớn số còn lại từ 10 ms trở lên. Ở 10 ms vẫn còn 107–109 khoảng ngắn hơn 2 ms. Mỗi lượt vì vậy có phím tới dồn dưới 2 ms, và Dấu vẫn đúng. Lệnh: `scripts/selftest/typing/run.sh --cgevent --delay 5|10 --keys "$(scripts/selftest/load/run.sh --text edit --print keys)" --expect "$(scripts/selftest/load/run.sh --text edit --print expect)" --out DIR --apps safari`.
- Nhịp thật của hai cách gửi đo ngày 02/12/2026, 06:37–06:40, cùng máy và bản, câu `edit`, một lượt mỗi ô. Dấu đúng ở cả 6 ô và không có `mismatch`. Qua System Events, nhịp 30, 50 và 100 ms cho khoảng cách trung bình giữa hai mốc giờ của event (`ev_ns`) là 50,0, 70,5 và 120,9 ms. Bằng CGEvent, khoảng cách lúc gửi trung bình là 30,1, 50,0 và 100,0 ms, còn khoảng cách theo `ev_ns` là 34,4, 54,3 và 103,8 ms. Lệnh: `scripts/selftest/typing/run.sh --sender system-events|cgevent --delay 30|50|100 --keys … --expect … --out DIR --apps safari`, với câu `edit` như ý trên.
- Thang nhịp bằng `--cgevent` đo ngày 02/12/2026, 10:53–10:56, máy M1 Pro, macOS 27.2.1, Safari 27.2, bản Debug của `fd084c5`, câu `edit`, trang rảnh, ba lượt mỗi nhịp xen kẽ, tải trung bình 1 phút 6,1–7,3. Dấu đúng 9/9 ở 5, 2 và 1 ms. Khoảng cách lúc gửi ghi ở `<app>.sent` có p50 2,00 và 1,00 ms ở hai nhịp nhanh nhất. Telex của Apple, một lượt mỗi nhịp, ra đúng chữ của nó ở 30, 5 và 2 ms; ở 1 ms nó đặt sai một dấu cách ("hỏivề␣␣"). Lệnh: `scripts/selftest/typing/run.sh --cgevent --delay 5|2|1 [--source com.apple.inputmethod.VietnameseIM.VietnameseTelex] --keys "$(scripts/selftest/load/run.sh --text edit --print keys)" --expect "$(scripts/selftest/load/run.sh --text edit --print expect)" --out DIR --apps safari`; Chrome và VS Code ở mục 5.2 và 5.3 dùng cùng lệnh.
- Safari ở 1 ms, câu `edit`, xen kẽ bản Release `9aa2bff` với bản có sửa của D11 (02/12/2026, 12:06–12:10, máy M1 Pro): có lượt chữ đọc lại thiếu phím ở cuối câu (bản Release 1/3 lượt, bản có sửa 2/4 lượt). Khi phím thử mang mốc giờ lúc gửi (13:00–13:01, mục 4.2), 2/3 lượt đúng cả câu và lượt còn lại chỉ thiếu dấu cách cuối cùng. Sáng cùng ngày, bản Debug của `fd084c5` đúng 3/3. Không lượt nào có chữ sai dấu hay sai chỗ; chữ chỉ thiếu ở cuối. Phím cuối chưa tới bộ gõ hay Safari chưa áp xong lúc script đọc chữ (script chờ cố định 0,8 giây sau phím cuối) thì chưa phân biệt được. Đo thêm 13:21–13:23 (bản Debug của cây làm việc trên `1d9b30d`), xen kẽ chờ 800 và 3000 ms trước khi đọc chữ (`--settle`): đúng 8/8, nên chưa tái hiện sau 8 lượt và chưa phân biệt được nguyên nhân.

### Chrome, Edge, Firefox (mục cũ 5.2)

- Khi phím dồn (10/11/2026, nhịp danh nghĩa 5, 10, 20 ms, app rảnh), Chrome và Firefox đúng 7/7 lượt mỗi app (máy M3 Max), Edge đúng 9/9 (máy M1 Pro).
- Khi trang bận (chuỗi `edit`, 100 ± 30 ms, 3 lượt mỗi app), Chrome đúng 3/3 (10/11/2026, 06:13, máy M3 Max), Edge 3/3 và Firefox 3/3 (10/11/2026, máy M1 Pro). Với Chrome 157 và mã `5564963` (17/11/2026, máy M1 Pro), thay tại chỗ lại đúng 3/3. Edge 157.0.4341.60 và Firefox 160.0 (17/11/2026, máy M1 Pro, bản Debug của `8d3e93a`, chuỗi `edit`, 100 ± 30 ms, trang bận `--busy 300:1000`) đúng 1/1 mỗi app. Ở chế độ gạch chân, "Hoc ⌫ j" ra "Hocj" 3/3, vì gạch chân không thêm dấu cho từ đã chốt (mục 6.8).
- Trong trình soạn thảo TipTap/ProseMirror trên Chrome (12/11/2026, Dấu Release 4ae3646, `typing/run.sh --apps tiptap`, câu mẫu 41 phím, 5/10/20 ms có jitter, 3 lượt mỗi mức), Dấu đúng 9/9 lượt. Telex của Apple trong cùng điều kiện ra cùng một chữ ở cả 9 lượt và chỉ khác Dấu ở từ tiếng Anh (D4), nên phép đo hợp lệ. Lỗi mất dấu khi gõ nhanh trong trình soạn thảo web không tái hiện được.
- Khi phím dồn với chuỗi `std` ở 5 ms (17/11/2026, máy M1 Pro, bản Debug của `8d3e93a`, chuyển nguồn bằng phím tắt hệ thống, có xác nhận trong ô), Edge đúng 2/2 và Firefox đúng 2/2. Telex của Apple trong cùng điều kiện hợp lệ ở cả hai (ra "mêting"; ở Edge thêm "Ciều").
- Lượt kiểm hồi quy sau bản sửa (23/11/2026, 00:30–00:54, máy M3 Max, Chrome 158.0.8127.37, Safari 27.2, Firefox 160.0.1, VS Code 1.147.0; bản Debug của `bcfea73`). Khi trang bận, Chrome đúng 3/3 ở 10 ms và 2/3 ở nhịp người gõ nhanh. Lượt sai ra "mọot" thay vì "một", ở từ thứ ba của văn bản. Log khớp dạng bộ đệm Chromium: trang bị chặn sau "Sáng nay ", nên ở "o" thứ hai app chậm 3 thao tác. Vì app chưa trả lời đúng lúc lần nào từ đầu văn bản, giới hạn chỉ là 2 thao tác. Mô hình trang bận của mã trước bản sửa đã ghi đúng ca này là lỗi đã biết ("Sáng nay moj"), nên lỗi có từ trước. Ở ô thay tại chỗ trang rảnh 5 ms, gửi một lần, `hoaf⌫` và mũi tên khi trang bận, Chrome, Safari, Firefox và VS Code đều đúng. Gạch chân ở Chrome và Safari cũng đúng. Safari, Firefox khi trang bận đều đúng (Safari 3/3 ở 10 ms, 3/3 ở nhịp người gõ nhanh; Firefox 1/1 mỗi ô). Terminal và ô Agents của Cursor đúng 1/1. Lỗi "mọot" đã sửa ở ý dưới; ô `hoaf⌫` của lượt này đo theo luật D32 trước ngày 30/11/2026.
- Gửi đều bằng `--cgevent` như ở mục 5.1 (01/12/2026, 22:17–22:18, Chrome 158.0.8127.89), Chrome đúng 6/6 và không có `mismatch` hay `resync`. Ở 5 ms, 128–136 khoảng cách lúc tới bộ gõ ngắn hơn 2 ms. Ở 10 ms còn 1–25 khoảng như vậy.
- Sau bản sửa của D11 (ý "App trả lời chậm": trong loạt phím dồn, câu trả lời từ trước mọi thao tác Dấu còn nhớ là chữ cũ), đo ngày 02/12/2026, 12:17–12:18, máy M1 Pro, bản Debug của cây làm việc trên `ef870fc`, cùng lệnh như mục 5.1: Chrome đúng 9/9 ở 5, 2 và 1 ms và không có `mismatch`. Các phím thay chữ sau khi app tụt quá lịch sử ghi kind `late_burst`, các phím có câu trả lời lặp lại ghi kind `late_same`. Số đo và chẩn đoán của cùng ô trước bản sửa nằm ở mục "Chrome, Edge, Firefox (mục cũ 5.2, chuyển 02/12/2026)".

### VS Code (mục cũ 5.3)

- Gửi đều bằng `--cgevent` như ở mục 5.1 (01/12/2026, 22:18–22:19, VS Code 1.148.0), VS Code đúng 6/6 và không có `mismatch` hay `resync`. Ở 5 ms, 121–188 khoảng cách lúc tới bộ gõ ngắn hơn 2 ms. Ở 10 ms còn 79–106 khoảng như vậy.
- Khi phím gửi cách nhau 1–2 ms, VS Code chậm hơn mọi thao tác Dấu nhớ. Thang nhịp như ở mục 5.1 (02/12/2026, 10:58–11:01, máy M1 Pro, VS Code 1.148.0, tải trung bình 1 phút 5,3–6,2) cho thấy app trả con trỏ ở vị trí 1 (`sel=1,0`) trong cả loạt phím cuối câu, tức chậm hơn 256 thao tác mà Dấu nhớ, cùng gốc như ở mục 5.2. Telex của Apple ra đúng chữ của nó ở 30, 5, 2 và 1 ms, một lượt mỗi nhịp. Chữ Dấu ra ở lượt đó, trước bản sửa của D11, nằm ở mục "VS Code (mục cũ 5.3)" của trang này.
- Sau bản sửa của D11, như ở mục 5.2 (02/12/2026, 12:18–12:19), VS Code đúng 8/9 ở 5, 2 và 1 ms. Ở lượt sai (2 ms), theo `NSEvent.timestamp` một phím đến 55 ms sau phím trước, khi app còn chậm khoảng 220 thao tác, nên Dấu coi đó là một quãng nghỉ và xử lý như trước bản sửa. Quãng nghỉ đó do phím thử tạo ra, không do người gõ (mục 4.2). Khi phím thử mang mốc giờ lúc gửi, VS Code đúng 3/3 ở 5 ms (02/12/2026, 12:57–12:58, bản Debug của cây làm việc trên `1d9b30d`). Ngày 01/12/2026, trên máy M3 Max và cùng bản VS Code, ô 5 ms đúng 3/3 (ý trên).

### Cursor (mục cũ 5.4)

- Sau bản sửa cho ô chỉ giữ từ trước con trỏ (D11; 23/11/2026, 15:35–15:55, máy M1 Pro, Cursor 3.31.15, bản Debug của bản sửa). Cài đặt `off`: câu `edit` 10 ms đúng 5/5, 100 ms đúng 1/1, câu `std` 5 ms đúng 3/3; "Hoc ⌫j" ra "Học" ở mọi lượt. Đối chứng Telex của Apple ở `edit` 10 ms ra "Sasng", "mêting" (D20, D4 Telex của Apple không có). Phím "j" chờ ⌫ khi câu trả lời là " " mất 26 ms (1 lần, 5 ms). Cùng bản: Chrome trang bận 10 ms 3/3, trang rảnh 5 ms 1/1, Edge, Firefox trang bận 1/1, Safari trang bận 2/2, VS Code 5 ms 2/2, Notes, Terminal (`std` 30 ms), TipTap 1/1, log không đổi hệ ở app nào. Câu `edit` 5 ms của cùng bản đo lại sau bản sửa ở ý dưới.
- Sau khi D11 nhận cả câu trả lời là chữ ô giữ một đơn vị (23/11/2026, 16:29–17:20, máy M1 Pro, Cursor 3.31.15, cài đặt `off`, câu `edit`, bản Debug; `settings.json` trả nguyên bản sau lượt đo). Trước bản sửa, câu trả lời ở "j" của "moj" là (2, "␣o") ở 5/8 lượt, (1, "m") ở 1/8 và (2, "mo") ở 2/8. Hai câu đầu là dạng bộ đệm của trạng thái sau dấu cách và trạng thái sau "m", nên Dấu không nhận ra loại ô và từ đó hay từ sau sai ("mọot", "nguoiwf", "ọoot"). Bản `main` lúc đó đúng 13/20 ở 5 ms. Nếu chỉ đòi câu trả lời dài ít nhất hai đơn vị thì đúng 5/7. Với luật hiện hành, Cursor đúng 9/10 ở 5 ms và 3/3 ở 10 ms, và Dấu nhận ra loại ô ở "moj" trong mọi lượt trừ lượt sai. Lượt sai ra "mot", là thế hoà ở đầu văn bản ([`docs/internal/research/MonacoInput.md`](../research/MonacoInput.md) mục 6.7); trong cả 49 lượt 5 ms ngày hôm đó, ca này gặp 2 lần. Hai lỗi khác mỗi lỗi gặp một lần, cơ chế chưa rõ (cùng mục): "trươcs" khi câu trả lời là vùng thay vừa gửi, và "đeeuf". Phím ngay sau ⌫ ("g" của "khoong⌫g") hết hạn chờ ⌫ 3 lần trong 21 lượt đã xem log, mỗi lần phím đó mất 22–24 ms, và chữ vẫn đúng. Cùng luật, Chrome trang bận 10 ms 5/5, Chrome trang rảnh 5 ms, Edge, Firefox, Safari trang bận 10 ms, VS Code 5 ms, Notes, TipTap và Terminal (`std` 30 ms) đều đúng, và log không đổi hệ ở app nào.
- Đường nhập của trình soạn thảo theo cài đặt Cursor (cơ chế ở [`docs/internal/research/MonacoInput.md`](../research/MonacoInput.md)). Lượt này dùng bản Debug ở `a8015af`, trước bản sửa cho ô chỉ giữ từ trước con trỏ, nên chữ ở dòng `off` là chữ trước bản sửa đó; chữ hiện nay ở các ý trên.

  Đo ngày 23/11/2026, 14:36–14:42, máy M1 Pro, Cursor 3.31.15, ô `cursor`, câu `edit` 10 ms, bản Debug của Dấu ở `a8015af` có log `selectedRange`. Cài đặt của Cursor trên máy lúc đầu không đặt `editor.accessibilitySupport` (tức `auto`) và không bật EditContext; VoiceOver không chạy. Mỗi cài đặt ghi vào `settings.json` của Cursor, Cursor thoát bình thường để nạp lại, và sau phép đo file cài đặt trả về nguyên bản. Mỗi cài đặt có hai lượt gõ.

  | Cài đặt | `selectedRange` lớn nhất trong 60–61 lần thay | Chữ |
  |---|---|---|
  | `"editor.accessibilitySupport": "off"` | 6 (tính từ đầu từ) | sai 2/2: "dđược", "àyay"; "pảai", "vêetjs" |
  | `"editor.accessibilitySupport": "on"` | 219 (tính từ đầu văn bản) | đúng 2/2, cả "Học" |
  | `"off"` kèm `"editor.experimentalEditContextEnabled": true` | 219 (câu thử một dòng, nên đầu dòng trùng đầu văn bản) | đúng 2/2, cả "Học" |

- Với bản sửa cho ô chỉ giữ từ trước con trỏ (23/11/2026, 15:35–15:55, máy M1 Pro, Cursor 3.31.15, bản Debug của bản sửa), cài đặt máy (`auto`) đúng 2/2; `on` và EditContext đúng 2/2 mỗi cài đặt, log không đổi hệ. Đổi chế độ giữa câu ở 100 ms: `off` sang `on` đúng 2/2; `on` sang `off` đúng 1/2, lượt kia thiếu dấu một từ ("phai") ở lúc đổi.
- Cursor 3.32.24, trình soạn thảo, câu `edit` (02/12/2026, máy M1 Pro, cài đặt `accessibilitySupport` mặc định `auto`). Gửi bằng CGEvent ở 5 ms, bản Release `9aa2bff` sai 3/3 lượt (32 từ mỗi lượt) và bản có sửa của D11 sai 4/4 (13–32 từ), chữ ra hầu hết thiếu dấu ("mot nguoi ban gui"). Cùng bản có sửa, gửi qua System Events ở "5 ms" (nhịp thật khoảng 23 ms, mục 4.2) đúng 2/2, gửi bằng CGEvent ở 30 và 20 ms đúng 1/1 mỗi nhịp, ở 10 ms sai 1 từ. Lỗi vì thế đi theo nhịp thật, không do bản Cursor mới. Log diag: ở 5 ms, Dấu không lần nào nhận ra ô chỉ giữ từ trước con trỏ (mọi dòng `held=0`), còn ở 10–30 ms Dấu nhận ra ngay từ đầu (`held=1`). Khi phím dồn từ đầu văn bản, bộ đệm của Chromium đứng ở trạng thái của từ đầu tiên (câu trả lời `sel=1` suốt loạt phím). Câu trả lời đó vừa khớp một ô chỉ giữ từ trước con trỏ, vừa khớp một app tính từ đầu văn bản đang chậm, nên phép chứng minh app chậm qua và Dấu giữ hệ vị trí tính từ đầu văn bản. Monaco bỏ các vùng thay rơi ra ngoài chữ ô đang giữ. Khi phím thử mang mốc giờ lúc gửi (12:58–12:59), ở 5 ms Cursor vẫn sai 3/3 lượt, 32 từ mỗi lượt. Ca này cần 200 phím mỗi giây đều đặn từ đầu một văn bản trống. Người gõ thật không tạo ra nhịp đó (phân bố đo ở `docs/internal/history/LogM11.md` ngày 02/12), còn công cụ gõ tắt thường gửi chuỗi ký tự kèm trong event, vốn không đi qua bộ gõ. Vì vậy ca này không ghi là giới hạn của Dấu và Cursor không có nhãn.

### Terminal (mục cũ 5.5)

- Sau khi Dấu tự chèn ký tự (N3; 22/11/2026, 13:56–13:58, máy M3 Max, bản Debug của cây làm việc trên `b28f57b`, chuỗi `std`, `scripts/selftest/typing/run.sh --delay 5|10|20 --apps terminal`), kết quả là 5 ms đúng 2/2, 10 ms 4/5, 20 ms 2/2. Lượt sai ở 10 ms sai một từ ("Sunrise" ra "Suủnise"). Telex của Apple ở 5 ms ra đúng chữ của chính nó ("ưindows", "Sủnise"), nên ô hợp lệ. Thay tại chỗ vẫn còn sai khi phím dồn, nên nhãn giữ nguyên.
- Nhịp thật và ngưỡng khi gửi đều đo ngày 01/12/2026, 22:09–22:11, trên máy M3 Max, macOS 27.2.1, Terminal 2.15, bản Debug của `40f050b`, chuỗi `std`, tải trung bình 1 phút 1,05–3,88. Gửi qua System Events ở nhịp 1 và 5 ms, Dấu đúng 1/1 mỗi nhịp. Trong 226 khoảng cách của mỗi lượt, 0–2 khoảng dưới 10 ms, 158–162 khoảng từ 10 tới 20 ms, số còn lại từ 20 ms trở lên, và trung bình là 22,7 và 22,9 ms.
- Gửi đều bằng `--cgevent` cùng ngày, cùng máy và cùng bản, ba lượt mỗi nhịp xen kẽ, Dấu sai 0/3 ở 10 ms và đúng 2/3 ở 20 ms. Khoảng cách lúc gửi ghi ở `<app>.sent` có p50 10,02 và 20,00 ms. Mỗi lượt sai ở 10 ms có 4–10 lần `mismatch` và sai nhiều từ ("raảnh", "naày"). Lượt sai ở 20 ms có 2 lần `mismatch` và chỉ sai từ đầu tiên ("Chieêuf"). Ở 10 ms, 66–77 phím tới bộ gõ cách phím trước dưới 2 ms dù gửi cách nhau 10 ms; ở 20 ms chỉ còn 0–1 phím như vậy. Có lẽ phím xếp hàng trong Terminal trước khi tới bộ gõ (suy luận, chưa đo thời gian xử lý của Terminal). Telex của Apple gửi cùng cách sai nhiều từ ở 10 ms và sai một từ ("saus") ở 20 ms, ngoài "mêting" là chữ của chính nó; ô đối chứng hợp lệ vì chữ ra không phải nguyên chuỗi phím. Vậy với cách gửi phím ngày đó, cả hai bộ gõ sai nhiều ở 10 ms và vẫn còn sai ở 20 ms, Dấu ở 1/3 lượt và Telex của Apple ở một từ (ba lượt mỗi nhịp, một máy). Với cách gửi hiện nay, Telex của Apple đúng ở 20 ms (13/12/2026, đoạn đầu mục này). Lệnh: `scripts/selftest/typing/run.sh [--cgevent] [--source com.apple.inputmethod.VietnameseIM.VietnameseTelex] --delay N --keys "$(scripts/selftest/load/run.sh --text std --print keys)" --expect "$(scripts/selftest/load/run.sh --text std --print expect)" --out DIR --apps terminal`.
- Thang nhịp bằng `--cgevent` (02/12/2026, 11:01–11:03, máy M1 Pro, Terminal 2.15, bản Debug của `fd084c5`, chuỗi `std`, ba lượt mỗi nhịp xen kẽ): Dấu sai 9/9 ở 5, 2 và 1 ms, mỗi lượt 13–15 từ, sai ngay từ đầu ("Chiêuf"). Telex của Apple ở 5, 2 và 1 ms ra nguyên chuỗi phím, nên ba ô đối chứng đó không hợp lệ; ở 30 ms nó ra đúng chữ của nó.
- Sau bản sửa của D11, xen kẽ với bản Release `9aa2bff` (02/12/2026, 12:20–12:22, máy M1 Pro, chuỗi `std`): ở 2 ms bản Release sai 16 và 13 từ, bản có sửa sai 14 và 12 từ, và không có phím nào ghi kind `late_burst`; ở 30 ms cả hai bản đúng 2/2.
- Đo lại ngày 03/12/2026, 13:35–13:38, máy M1 Pro, macOS 27.2.1, Terminal 2.15, Dấu bản Release `495145b` (phần bộ gõ khớp `main`). Câu `std` gửi bằng `--cgevent`: 30 ms đúng 2/2, 20 ms đúng 2/3, 10 ms đúng 0/3 (20 và 10 ms xen kẽ). Lượt sai ở 20 ms sai một từ ("tôối"), các lượt ở 10 ms sai 3–6 từ ("Chieêuf", "uôống", "mêeeting"). Telex của Apple cùng cách gửi cũng sai ở 20 ms ("minhf") và ở 10 ms ("Chieeù", "ranhr", "uôngs", "laf").

### Ghostty (mục cũ 5.6)

- Ngày 02/12/2026 (06:43–06:49, máy M3 Max, macOS 27.2.1, bản Debug của `40f050b`, câu mẫu mặc định của `typing/run.sh`), gạch chân đúng 1/1 với mỗi cách gửi, CGEvent và System Events. Thay tại chỗ sai với cả hai cách, nhưng chữ sai đổi theo nhịp thật. CGEvent ở 30 ms ra chữ lặp ("toôi yeêu"), với 10 lần `late` trong log. System Events ở 30 ms (nhịp thật khoảng 50 ms, mục 4.2) ra nguyên phím từ từ thứ hai ("caảar tooi yeeu") ở 3/3 lượt, mỗi lượt 8 lần `mismatch`. CGEvent ở 50 ms cũng ra nguyên phím ("carr tooi yeeu") ở 3/3 lượt, mỗi lượt 9–10 lần `mismatch`. Vậy kiểu chữ sai đi theo nhịp thật chứ không theo cách gửi. Từ đầu tiên vẫn khác nhau giữa hai cách gửi ở cùng nhịp thật, chưa rõ vì sao.

### WebStorm trước khi nhận ra ô chọn rồi gõ (mục cũ 5.9)

- Return ngay sau một từ khôi phục, đo ngày 12/12/2026 (máy M3 Max, macOS 27.2.1, WebStorm 2026.3.1 bản WS-263.8311.213, 80 ± 30 ms, ba lượt mỗi câu). Với Telex đơn giản, "windows" không đổi khi gõ nên Return đi thẳng, và câu "windows↩carr " ra đúng "windows↩car " (3/3 với bản Release `66a34e2`, 3/3 với bản Debug của cây làm việc trên `6a74bf7`). Câu "Sunrise↩carr " thì ra "S↩car " (3/3, bản Debug): log ghi phím Return là `replace`, tức Dấu thay "Sunrise" rồi để Return đi tiếp, và từ khôi phục mất gần hết như dự đoán ở [`JetBrainsInput.md`](../research/JetBrainsInput.md) mục 3.3. Lệnh: `scripts/selftest/typing/run.sh --delay 80 --jitter 30 --keys 'Sunrise↩carr ' --expect $'Sunrise\ncar ' --apps webstorm`.
- Bản Release `66a34e2`, Telex: "Sunrise⇥carr " ra "    Scarr " (3/3). Tab thụt lề dòng, giữ vùng chọn, và chữ gõ tiếp đè lên vùng đó.
