# Tiến độ

Người phát triển Dấu đọc file này đầu tiên để biết dự án đang ở đâu: mốc đang làm, việc chờ quyết định, việc tiếp theo và việc mở. Các mốc ở [`Roadmap.md`](Roadmap.md).

## Trạng thái hiện tại

M7 (Phát hành) và M8 (Website) đóng ngày 01/12/2026; tóm tắt ở [`Roadmap.md`](Roadmap.md) mục "Mốc đã đóng". Bản đã phát hành mới nhất ghi ở [`Overview.md`](../Overview.md) mục "Đang ở đâu". M11 (Gõ đúng sau beta) đang làm từ 01/12/2026, theo [`Roadmap.md`](Roadmap.md) mục M11. Chuyển sang Developer ID đóng ngày 12/12/2026 ([`Releasing.md`](Releasing.md) mục "Chuyển sang Developer ID"). M12 (Chuẩn bị bản chính thức) là mốc tiếp theo sau M11.

## Việc tiếp theo

- M11: bốn lỗi ở nhịp người gõ đã sửa và đo đúng trên app thật: Safari `arrow-edit` khi trang bận, WebStorm khôi phục ở Enter lần đầu, Zed Return và Sublime Tab ([`Compatibility.md`](Compatibility.md) mục 5.1, 5.9, 5.13). Tiếp theo là gõ thật bản giữ chữ tới bản sao ⌘ ở Chrome khi trang bận (việc mở 9). Thứ tự các mốc sau M11 nằm ở [`Roadmap.md`](Roadmap.md) mục "Thứ tự các mốc còn lại".
- Lỗi ở nhịp người gõ (từ khoảng 50 ms giữa hai phím; người gõ tiếng Việt đã đo có p10 là 77 ms, [`Compatibility.md`](Compatibility.md) mục 4) đứng trước lỗi chỉ gặp ở 1 và 10 ms (việc mở 3, 4, 8, 9). Nhịp 1 và 10 ms là phép thử phím dồn, không phải tốc độ gõ thật của D13, nên lỗi ở đó không là lý do gắn nhãn gạch chân.
- Trang web (ngoài mốc): trang theo canvas mới đã triển khai, cả `/` và `/en` ([`Website.md`](Website.md)).

## Việc mở

API IMK giúp được từng việc: [`IMKCapabilities.md`](research/IMKCapabilities.md) mục 4.

1. M11: ở Zed, khi mọi phím sau Return được chèn nguyên rồi từ kết thúc bằng mũi tên, click hay phím tắt thì không có lần đọc nào, nên từ trước Return giữ nguyên chữ đang hiện (suy luận từ mã, chưa đo). WebStorm đã sửa theo D4 ý "Ô chọn rồi gõ" ([`Compatibility.md`](Compatibility.md) mục 5.9, 5.13). Cursor còn ca "đeeuf" chưa rõ cơ chế (không gặp lại trong 10 lượt trên 3.32.10) và thế hoà ở đầu văn bản; ca vùng thay còn chọn đã sửa ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7).
2. M11: số ca khác theo lớp của bộ test ngoài cần dựng lại được từ repo ([`Roadmap.md`](Roadmap.md) mục M11).
3. M11: Chrome ở 1 ms có lượt thay nhầm chữ đầu câu khi câu trả lời cũ kéo dài quá 256 thao tác Dấu nhớ (bản Release sai 2/10). Chưa có lượt sai nào có log, nên giai đoạn 2 chưa chạy ([`ChromeStaleAnswerPastEditLimit.md`](research/ChromeStaleAnswerPastEditLimit.md) mục 17).
4. M11: ở VS Code 10 ms, cách gõ mọi ca trong một cửa sổ sai ca `select-word` 2/6 lượt, còn cách mở lại cửa sổ cho từng ô và Telex của Apple không sai; nguyên nhân chưa rõ ([`TypingTestAppReuse.md`](research/TypingTestAppReuse.md) mục 4.1). Bộ hồi quy giữ cách mở lại cửa sổ cho từng ô; trước khi phát hành nó chỉ gõ lại các ô có khoá đổi (`--changed`, [`CONTRIBUTING.md`](../../CONTRIBUTING.md) mục "Chọn test theo thay đổi").
5. M11: "goossens␣⌫⌫sx⌫␣" ra "gôsens". Sau phím gõ lại chữ vừa xoá (D20), "x" rồi ⌫ đặt mốc khôi phục về chữ đang hiện là "gôsens", theo D4 ý "Mốc khôi phục". Engine gõ thẳng "goossensx⌫␣" cũng ra "gôsens". Sửa lỗi này cần xem lại ý đó của D4 cho ⌫ trên một từ đang gõ lại.
6. M11: `DictionarySweepTests.englishEditSweep` chưa là cổng chặn: đường sửa tiếng Anh ra sai chỉ thấy khi đọc TSV. Cần `#expect` để mỗi đường sai phải là từ đã gõ hoặc nằm trong danh sách chấp nhận rõ trong test (gõ lại phím dấu k=2 theo hệ quả đã chấp nhận của D20), mất chữ hay đổi lớp thì đỏ; kiểm là đỏ trên mã `72877a2` (16 + 1 đường) và xanh trên HEAD.
7. M11: D13 coi gõ sai ở một app là lỗi phải sửa, nhưng D11 (Terminal hiện lại chữ đã xoá) vẫn ghi lỗi đó là hệ quả đã chấp nhận; ca này cần đo cách sửa ở app thật rồi sửa, hoặc ghi số đo cạnh hệ quả đó trong `Decisions.md`.
8. M11: Chrome 159 ở 10 ms sai `undo-redo` 6/6 lượt bản `9faad69` ("Hôm nay trời đẹpáqua"), chưa tái hiện sau 3 lượt bản Debug `3b5d408` (hai ở 10 ms, một ở 80 ± 30 ms). Gốc chung với việc mở 9: trang áp ⌘Z, ⌘⇧Z sau các chữ gõ tiếp, và sau Undo, Redo Chrome không báo vùng chọn mới cho tới sự kiện nhập kế tiếp ([`ChromeShortcutOrder.md`](research/ChromeShortcutOrder.md) mục 1.4); cách giữ chữ của việc mở 9 cũng áp cho ⌘Z, ⌘⇧Z.
9. M11: Chrome bận (`--busy 900:1000`) mất phần đầu từ khi gõ đè sau ⌘A (0/3 lượt bản `3b5d408`), vì trang chọn hết sau một, hai chữ gõ tiếp. Bộ gõ thấy mỗi sự kiện bổ trợ hai lần ở Chrome, và bản sao ⌘ nhả tới khi lệnh của phím tắt đã gửi cho trang. Dấu giữ chữ tới bản sao đó rồi chèn tại con trỏ, và bản sao không tới lần hỏi khi nhả ⌘ (nhánh `try/hold-until-copy`, D11 ý "Bản sao phím bổ trợ"); chờ gõ thật. Còn mở trên nhánh: phím khác ký tự tới khi Dấu đang gọi vào app lúc giữ chữ thì đi trước chữ đang giữ ([`ChromeShortcutOrder.md`](research/ChromeShortcutOrder.md) mục 4).

Việc mở của các mốc sau và việc chưa gắn mốc nằm ở [`Roadmap.md`](Roadmap.md). Google Docs thay tại chỗ sai là giới hạn đã biết ([`Compatibility.md`](Compatibility.md) mục 5.10). Chrome bận mất chữ đầu khi gõ đè sau ⌘A là việc mở 9.
