# Tiến độ

Người phát triển Dấu đọc file này đầu tiên để biết dự án đang ở đâu: mốc đang làm, việc chờ quyết định, việc tiếp theo và việc mở. Các mốc ở [`Roadmap.md`](Roadmap.md).

## Trạng thái hiện tại

M7 (Phát hành) và M8 (Website) đóng ngày 01/12/2026; tóm tắt ở [`Roadmap.md`](Roadmap.md) mục "Mốc đã đóng". Bản đã phát hành mới nhất ghi ở [`Overview.md`](../Overview.md) mục "Đang ở đâu". M11 (Gõ đúng sau beta) đang làm từ 01/12/2026, theo [`Roadmap.md`](Roadmap.md) mục M11. Chuyển sang Developer ID đóng ngày 12/12/2026 ([`Releasing.md`](Releasing.md) mục "Chuyển sang Developer ID"). M12 (Chuẩn bị bản chính thức) là mốc tiếp theo sau M11.

## Việc tiếp theo

- M11: bốn lỗi ở nhịp người gõ đã sửa và đo đúng trên app thật: Safari `arrow-edit` khi trang bận, WebStorm khôi phục ở Enter lần đầu, Zed Return và Sublime Tab ([`Compatibility.md`](Compatibility.md) mục 5.1, 5.9, 5.13). Ở Chrome, Dấu giữ chữ sau phím tắt ⌘ tới bản sao ⌘ nhả; lỗi còn lại của Chrome đều là mức 3. Việc mở 5 (Figma) là lỗi mức 1 của D13 và chờ quyết định có xếp vào D43 không; tiếp theo là các ca hiếm ở việc mở 1 và 4. Thứ tự các mốc sau M11 nằm ở [`Roadmap.md`](Roadmap.md) mục "Thứ tự các mốc còn lại".
- Lỗi gõ xếp mức theo D13 ý "Mức của lỗi gõ": M11 giữ lỗi mức 1 và 2; lỗi mức 3 (Chrome ở 1 và 10 ms, Chrome khi trang treo) nằm ở [`Compatibility.md`](Compatibility.md) mục 6.11. Nhịp 1 và 10 ms là phép thử phím dồn, không phải tốc độ gõ thật (người gõ tiếng Việt đã đo có p10 là 77 ms, mục 4 cùng file), nên lỗi ở đó không là lý do gắn nhãn gạch chân.
- Trang web (ngoài mốc): trang theo canvas mới đã triển khai, cả `/` và `/en` ([`Website.md`](Website.md)).

## Việc mở

API IMK giúp được từng việc: [`IMKCapabilities.md`](research/IMKCapabilities.md) mục 4.

1. M11: Grok Build còn thế hoà ở đầu văn bản ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7), sai khi trang bị dừng từ một nửa thời gian và ghi đè ký tự hay phần đính kèm có sẵn trong ô chat khi gõ "ddi" nhanh ngay sau ⌘L ([`Compatibility.md`](Compatibility.md) mục 5.4). Chưa rõ app Chromium khác có dời focus sau phím tắt mà không báo như vậy không (mục 3 cùng file), ví dụ ⌘K ngay sau một từ. Ở Grok Build còn chưa đo ô sửa tin và chat phụ, trình sửa kế hoạch và rule, trang web trong app, gợi ý mờ của Tab ([`Compatibility.md`](Compatibility.md) mục 5.4, bảng "Các ô nhập").
2. M11: "goossens␣⌫⌫sx⌫␣" ra "gôsens". Sau phím gõ lại chữ vừa xoá (D20), "x" rồi ⌫ đặt mốc khôi phục về chữ đang hiện là "gôsens", theo D4 ý "Mốc khôi phục". Engine gõ thẳng "goossensx⌫␣" cũng ra "gôsens". Sửa lỗi này cần xem lại ý đó của D4 cho ⌫ trên một từ đang gõ lại.
3. M11: D13 coi gõ sai ở một app là lỗi phải sửa, nhưng D11 (Terminal hiện lại chữ đã xoá) vẫn ghi lỗi đó là hệ quả đã chấp nhận; ca này cần đo cách sửa ở app thật rồi sửa, hoặc ghi số đo cạnh hệ quả đó trong `Decisions.md`. Lỗi này là mức 1 của D13, vì chữ sai cả ở 120 ms ([`Compatibility.md`](Compatibility.md) mục 6.5); cũng cần đo gạch chân với ⌫ ở Terminal và lượt sai ở 30 ms (mục 5.5).
4. M11: lúc Dấu giữ chữ sau phím tắt, phím khác ký tự tới khi Dấu đang gọi vào app thì đi trước chữ đang giữ (nghi ngờ, chưa đo, suy ra từ mã; [`ChromeShortcutOrder.md`](research/ChromeShortcutOrder.md) mục 4). Cần đo để sửa hay xếp mức.
5. M11: ở vùng thiết kế của Figma, thay tại chỗ sai ở nhịp người gõ ("troiwf" ra "troiơiời"), còn gạch chân đúng nên Figma mang nhãn "Đề xuất" ([`Compatibility.md`](Compatibility.md) mục 5.15). Lỗi nằm ở phía Figma: vùng thiết kế bỏ qua vùng thay khi chữ mới dài hai ký tự, và ba cách gửi khác đều sai ([`FigmaInput.md`](research/FigmaInput.md)). Còn lại là báo lỗi cho Figma và quyết định có coi ô này là ô bỏ qua vùng thay của D43 không.
6. M11: một người dùng macOS 14 báo ngày 22/12/2026 rằng InDesign và Photoshop không gõ được tiếng Việt, còn Sublime Text và Word gõ bình thường. Lỗi chưa tái hiện và chưa rõ cơ chế, vì hai app này chưa có số đo. Việc này chờ người báo cho biết chữ hiện ra là gì, vì máy đo không có hai app đó.
7. M11: VS Code ở 10 ms, gõ mọi ca trong một cửa sổ (`select-word`), sai 2/6 lượt ("tuyeetj"); mở lại cửa sổ cho từng ô thì đúng 18/18. Cơ chế chưa rõ nên lỗi ở mức 2 ([`TypingTestAppReuse.md`](research/TypingTestAppReuse.md) mục 4.1).
8. M11 (nghi ngờ, chưa đo): ở app giữ Return như Zed, khi D20 tắt, "dd⌫⌫xin↩Sunrise↩←" gõ 20–45 ms một phím ra "xiínunrise" trên app giả, đúng ở 60 và 80 ms. Cần gõ chuỗi đó ở Zed.
9. M11: chữ cái ngoài bảng chữ như ß kết thúc từ (D40), nên "Straßes" ra "Straßé"; còn ở từ đọc từ app, D20 coi ß thuộc về từ. Đề xuất: coi mọi chữ cái như vậy thuộc về từ, để D4 giữ nguyên từ nước ngoài.
10. M11: ô Safari vừa mở có lượt sai ở 50 ms, và Telex của Apple cũng sai ở đó ([`Compatibility.md`](Compatibility.md) mục 5.1, đoạn "Safari vừa mở"). D42 đòi mọi ô đúng nhưng chưa nói lỗi mà Telex của Apple cũng có ở cùng ô có chặn phát hành không.
11. Chữ trái với điều app làm, chờ duyệt artboard: trang web nói báo lỗi chỉ rời máy khi người dùng gửi, còn nội dung tới GitHub ngay khi trang mở ([`UI.md`](UI.md)); hộp xác nhận gỡ cài đặt và câu hỏi thường gặp tả sai khi Dấu không có trong nguồn đầu vào (D16); màn chờ bật Dấu hứa tự sang bước tiếp theo; trang web dùng "bỏ dấu" trái với [`Glossary.md`](Glossary.md).
12. Nền của nhãn khi được chọn trong app dùng màu trắng có độ trong, trái với D9 và bước kiểm màu ở [`UIChecks.md`](UIChecks.md) (`Components.swift`).

Việc mở của các mốc sau và việc chưa gắn mốc nằm ở [`Roadmap.md`](Roadmap.md). Google Docs thay tại chỗ sai là giới hạn đã biết ([`Compatibility.md`](Compatibility.md) mục 5.10). Lỗi gõ mức 3 của D13 nằm ở [`Compatibility.md`](Compatibility.md) mục 6.11.
