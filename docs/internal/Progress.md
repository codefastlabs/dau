# Tiến độ

Người phát triển Dấu đọc file này đầu tiên để biết dự án đang ở đâu: mốc đang làm, việc chờ quyết định, việc tiếp theo và việc mở. Các mốc ở [`Roadmap.md`](Roadmap.md).

## Trạng thái hiện tại

M7 (Phát hành) và M8 (Website) đóng ngày 01/12/2026; tóm tắt ở [`Roadmap.md`](Roadmap.md) mục "Mốc đã đóng". Bản đã phát hành mới nhất ghi ở [`Overview.md`](../Overview.md) mục "Đang ở đâu". M11 (Gõ đúng sau beta) đang làm từ 01/12/2026, theo [`Roadmap.md`](Roadmap.md) mục M11. Chuyển sang Developer ID đóng ngày 12/12/2026 ([`Releasing.md`](Releasing.md) mục "Chuyển sang Developer ID"). M12 (Chuẩn bị bản chính thức) là mốc tiếp theo sau M11.

## Việc tiếp theo

- M11: Zed xử lý Return và Tab bằng phím tắt trước khi tới bộ gõ, và Dấu nhận ra ranh giới đó qua chữ đọc được (D4, ý "Ranh giới từ không tới bộ gõ"); tiếp theo là đo ca `restore-return` trên Zed, rồi đọc cơ chế Tab ở Sublime và sửa ([`Compatibility.md`](Compatibility.md) mục 5.13). Thứ tự các mốc sau M11 nằm ở [`Roadmap.md`](Roadmap.md) mục "Thứ tự các mốc còn lại".
- Lỗi ở nhịp người gõ (từ khoảng 50 ms giữa hai phím; người gõ tiếng Việt đã đo có p10 là 77 ms, [`Compatibility.md`](Compatibility.md) mục 4) đứng trước lỗi chỉ gặp ở 1 và 10 ms (việc mở 4, 5, 9, 10). Nhịp 1 và 10 ms là phép thử phím dồn, không phải tốc độ gõ thật của D13, nên lỗi ở đó không là lý do gắn nhãn gạch chân.
- Trang web (ngoài mốc): trang theo canvas mới đã triển khai, cả `/` và `/en` ([`Website.md`](Website.md)).

## Việc mở

API IMK giúp được từng việc: [`IMKCapabilities.md`](research/IMKCapabilities.md) mục 4.

1. M11: ở Zed, cách nhận ra ranh giới từ không tới bộ gõ chưa đo trên app thật, và khi mọi phím sau ranh giới được chèn nguyên rồi từ kết thúc bằng mũi tên, click hay phím tắt thì không có lần đọc nào, nên từ trước ranh giới giữ nguyên chữ đang hiện. Tab sau từ khôi phục sai ở Sublime; WebStorm đã sửa theo D4 ý "Ô chọn rồi gõ" ([`Compatibility.md`](Compatibility.md) mục 5.9, 5.13). Cursor còn ca "đeeuf" chưa rõ cơ chế (không gặp lại trong 10 lượt trên 3.32.10) và thế hoà ở đầu văn bản; ca vùng thay còn chọn đã sửa ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7).
2. M11: số ca khác theo lớp của bộ test ngoài cần dựng lại được từ repo ([`Roadmap.md`](Roadmap.md) mục M11).
3. M11: Safari khi trang bận sai ca mũi tên rồi thêm dấu (`arrow-edit`, cả bản Release), vì sau nhiều phím di chuyển liền nhau Dấu không còn vị trí để chờ ([`Compatibility.md`](Compatibility.md) mục 5.1).
4. M11: Chrome ở 1 ms có lượt thay nhầm chữ đầu câu khi câu trả lời cũ kéo dài quá 256 thao tác Dấu nhớ (bản Release sai 2/10). Chưa có lượt sai nào có log, nên giai đoạn 2 chưa chạy ([`ChromeStaleAnswerPastEditLimit.md`](research/ChromeStaleAnswerPastEditLimit.md) mục 17).
5. M11: ở VS Code 10 ms, cách gõ mọi ca trong một cửa sổ sai ca `select-word` 2/6 lượt, còn cách mở lại cửa sổ cho từng ô và Telex của Apple không sai; nguyên nhân chưa rõ ([`TypingTestAppReuse.md`](research/TypingTestAppReuse.md) mục 4.1). Bộ hồi quy giữ cách mở lại cửa sổ cho từng ô; trước khi phát hành nó chỉ gõ lại các ô có khoá đổi (`--changed`, [`CONTRIBUTING.md`](../../CONTRIBUTING.md) mục "Chọn test theo thay đổi").
6. M11: "goossens␣⌫⌫sx⌫␣" ra "gôsens". Sau phím gõ lại chữ vừa xoá (D20), "x" rồi ⌫ đặt mốc khôi phục về chữ đang hiện là "gôsens", theo D4 ý "Mốc khôi phục". Engine gõ thẳng "goossensx⌫␣" cũng ra "gôsens". Sửa lỗi này cần xem lại ý đó của D4 cho ⌫ trên một từ đang gõ lại.
7. M11: `DictionarySweepTests.englishEditSweep` chưa là cổng chặn: đường sửa tiếng Anh ra sai chỉ thấy khi đọc TSV. Cần `#expect` để mỗi đường sai phải là từ đã gõ hoặc nằm trong danh sách chấp nhận rõ trong test (gõ lại phím dấu k=2 theo hệ quả đã chấp nhận của D20), mất chữ hay đổi lớp thì đỏ; kiểm là đỏ trên mã `72877a2` (16 + 1 đường) và xanh trên HEAD.
8. M11: D13 coi gõ sai ở một app là lỗi phải sửa, nhưng D4 (ý "Ô chọn rồi gõ": Enter khôi phục ở lần thay đầu vẫn xoá từ) và D11 (Terminal hiện lại chữ đã xoá) vẫn ghi các lỗi đó là hệ quả đã chấp nhận; mỗi ca cần đo cách sửa ở app thật rồi sửa, hoặc ghi số đo cạnh hệ quả đó trong `Decisions.md`.
9. M11: Chrome 159 ở 10 ms sai `undo-redo` ("Hôm nay trời đẹpáqua" hay "Hôm nay trời đ áua", 6/6 lượt bản `9faad69`); `select-all` đúng 3/3 ở mỗi bản `9faad69`, `4abeb93` và `d80f240` từ bản sửa của D11 ý "Sau phím tắt". Ở "s", Chrome trả lời từ bản chụp có trước dấu cách, nên câu trả lời không cho biết trang đã áp ⌘Z, ⌘⇧Z chưa. Hai cách sửa đã đo không đạt; hướng còn lại là chỉ coi vị trí neo là tạm sau phím tắt có thể đổi chữ (⌘Z, ⌘⇧Z, ⌘A, ⌘X, ⌘V) và tới hết từ, đo cả ca ⌘S, Esc và từ có hai phím thay chữ ([`Compatibility.md`](Compatibility.md) đoạn "⌘A giữa từ và ⌘ không tới bộ gõ").
10. M11: ở Chrome, lần hỏi khi ⌘ nhả ra (D11, ý "Sau phím tắt") vẫn chạy sau phím tắt mà bộ gõ đã thấy, vì Chrome đưa lại chuỗi sự kiện bổ trợ của phím tắt sau các phím gõ tiếp. Bản Debug `d80f240` hỏi 6 lần ở 5/9 ô ở 10 ms; đó là một `selectedRange` thừa so với N3, và có lần reset từ. Chuỗi lặp mang mốc thời gian mới, nên bỏ qua theo mốc thời gian không đạt và đã gỡ. Bước tiếp là ghi trong log Debug các trường nguồn của mỗi `flagsChanged` (như `kCGEventSourceUnixProcessID`) để xem chuỗi lặp có tách được khỏi sự kiện thật không ([`Compatibility.md`](Compatibility.md) đoạn "⌘A giữa từ và ⌘ không tới bộ gõ").

Việc mở của các mốc sau và việc chưa gắn mốc nằm ở [`Roadmap.md`](Roadmap.md). Google Docs thay tại chỗ sai là giới hạn đã biết ([`Compatibility.md`](Compatibility.md) mục 5.10). Chrome bận có lượt mất chữ đầu khi gõ đè sau ⌘A vì Chrome áp ⌘A sau vài chữ gõ sau nó; Dấu viết lại phần đầu của từ đang gõ khi app còn ít nhất hai đơn vị của từ, nhưng khi trang bận nặng (`--busy 900:1000`) phần đầu từ vẫn mất 3/3 lượt, vì lần ⌘ nhả mà Chrome đưa lại sau vài chữ làm Dấu reset trước khi cách viết lại chạy ([`Compatibility.md`](Compatibility.md) mục 5.2).
