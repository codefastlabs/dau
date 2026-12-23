# Tiến độ

Người phát triển Dấu đọc file này đầu tiên để biết dự án đang ở đâu: mốc đang làm, việc chờ quyết định, việc tiếp theo và việc mở. Các mốc ở [`Roadmap.md`](Roadmap.md).

## Trạng thái hiện tại

M7 (Phát hành) và M8 (Website) đóng ngày 01/12/2026; tóm tắt ở [`Roadmap.md`](Roadmap.md) mục "Mốc đã đóng". Bản đã phát hành mới nhất ghi ở [`Overview.md`](../Overview.md) mục "Đang ở đâu". M11 (Gõ đúng sau beta) đang làm từ 01/12/2026, theo [`Roadmap.md`](Roadmap.md) mục M11. Chuyển sang Developer ID đóng ngày 12/12/2026 ([`Releasing.md`](Releasing.md) mục "Chuyển sang Developer ID"). M12 (Chuẩn bị bản chính thức) là mốc tiếp theo sau M11.

## Việc tiếp theo

- M11: bốn lỗi ở nhịp người gõ đã sửa và đo đúng trên app thật: Safari `arrow-edit` khi trang bận, WebStorm khôi phục ở Enter lần đầu, Zed Return và Sublime Tab ([`Compatibility.md`](Compatibility.md) mục 5.1, 5.9, 5.13). Ở Chrome, Dấu giữ chữ sau phím tắt ⌘ tới bản sao ⌘ nhả; lỗi còn lại của Chrome đều là mức 3. Tiếp theo là đo việc mở 1 và 5 để sửa hay xếp mức. Thứ tự các mốc sau M11 nằm ở [`Roadmap.md`](Roadmap.md) mục "Thứ tự các mốc còn lại".
- Lỗi gõ xếp mức theo D13 ý "Mức của lỗi gõ": M11 giữ lỗi mức 1 và 2; lỗi mức 3 (Chrome ở 1 và 10 ms, Chrome khi trang treo) nằm ở [`Compatibility.md`](Compatibility.md) mục 6.11. Nhịp 1 và 10 ms là phép thử phím dồn, không phải tốc độ gõ thật (người gõ tiếng Việt đã đo có p10 là 77 ms, mục 4 cùng file), nên lỗi ở đó không là lý do gắn nhãn gạch chân.
- Trang web (ngoài mốc): trang theo canvas mới đã triển khai, cả `/` và `/en` ([`Website.md`](Website.md)).

## Việc mở

API IMK giúp được từng việc: [`IMKCapabilities.md`](research/IMKCapabilities.md) mục 4.

1. M11: Grok Build còn thế hoà ở đầu văn bản ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7). Từ đầu tiên gõ ở ô chat trống ngay sau ⌘L từ trình soạn thảo sai khi trang chậm ([`Compatibility.md`](Compatibility.md) mục 5.4); bản sửa mới kiểm bằng mô phỏng, cần đo lại bằng ô `grokbuildeditorchat`. Bản sửa chỉ chạy khi Dấu đã nhận ra trình soạn thảo, nên gõ đúng một từ trong tệp mới rồi ⌘L "sangs" vẫn ra "áng" (mô phỏng). Chưa rõ app Chromium khác có dời focus sau phím tắt mà không báo như vậy không (mục 3 cùng file), ví dụ ⌘K ngay sau một từ. Ở Grok Build còn chưa đo ô sửa tin và chat phụ, trình sửa kế hoạch và rule, trang web trong app, gợi ý mờ của Tab ([`Compatibility.md`](Compatibility.md) mục 5.4, bảng "Các ô nhập").
2. M11: "goossens␣⌫⌫sx⌫␣" ra "gôsens". Sau phím gõ lại chữ vừa xoá (D20), "x" rồi ⌫ đặt mốc khôi phục về chữ đang hiện là "gôsens", theo D4 ý "Mốc khôi phục". Engine gõ thẳng "goossensx⌫␣" cũng ra "gôsens". Sửa lỗi này cần xem lại ý đó của D4 cho ⌫ trên một từ đang gõ lại.
3. M11: `DictionarySweepTests.englishEditSweep` chưa là cổng chặn: đường sửa tiếng Anh ra sai chỉ thấy khi đọc TSV. Cần `#expect` để mỗi đường sai phải là từ đã gõ hoặc nằm trong danh sách chấp nhận rõ trong test (gõ lại phím dấu k=2 theo hệ quả đã chấp nhận của D20), mất chữ hay đổi lớp thì đỏ; kiểm là đỏ trên mã `72877a2` (16 + 1 đường) và xanh trên HEAD.
4. M11: D13 coi gõ sai ở một app là lỗi phải sửa, nhưng D11 (Terminal hiện lại chữ đã xoá) vẫn ghi lỗi đó là hệ quả đã chấp nhận; ca này cần đo cách sửa ở app thật rồi sửa, hoặc ghi số đo cạnh hệ quả đó trong `Decisions.md`.
5. M11: lúc Dấu giữ chữ sau phím tắt, phím khác ký tự tới khi Dấu đang gọi vào app thì đi trước chữ đang giữ (suy luận từ mã, chưa đo; [`ChromeShortcutOrder.md`](research/ChromeShortcutOrder.md) mục 4). Cần đo để sửa hay xếp mức.
6. M11: một người dùng macOS 14 báo ngày 22/12/2026 rằng InDesign và Photoshop không gõ được tiếng Việt, còn Sublime Text và Word gõ bình thường. Lỗi chưa tái hiện và chưa rõ cơ chế, vì hai app này chưa có số đo. Cần biết chữ hiện ra là gì, rồi đo thay tại chỗ và gạch chân ở cả hai app để sửa và xếp mức.

Việc mở của các mốc sau và việc chưa gắn mốc nằm ở [`Roadmap.md`](Roadmap.md). Google Docs thay tại chỗ sai là giới hạn đã biết ([`Compatibility.md`](Compatibility.md) mục 5.10). Lỗi gõ mức 3 của D13 nằm ở [`Compatibility.md`](Compatibility.md) mục 6.11.
