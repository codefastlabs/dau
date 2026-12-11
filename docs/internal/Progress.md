# Tiến độ

Người phát triển Dấu đọc file này đầu tiên để biết dự án đang ở đâu: mốc đang làm, việc chờ quyết định, việc tiếp theo và việc mở. Nhật ký nằm ở `docs/internal/history/LogM#.md`, các mốc ở [`Roadmap.md`](Roadmap.md).

## Trạng thái hiện tại

M7 (Phát hành) và M8 (Website) đóng ngày 01/12/2026; tóm tắt ở đầu [`LogM7.md`](history/LogM7.md) và [`LogM8.md`](history/LogM8.md). Bản đã phát hành mới nhất ghi ở [`Overview.md`](../Overview.md) mục "Đang ở đâu". M11 (Gõ đúng sau beta) đang làm từ 01/12/2026, theo [`Roadmap.md`](Roadmap.md) mục M11. Nhật ký của mốc nằm ở [`LogM11.md`](history/LogM11.md). Chuyển sang Developer ID đang làm theo [`Releasing.md`](Releasing.md) mục "Chuyển sang Developer ID": `v0.1.0-beta.4` là beta đầu tiên ký Developer ID và notarize, Sparkle cập nhật được nó từ bản ký Personal Team. Trang tải về không còn hướng dẫn Gatekeeper (bước 6 xong). Việc còn lại là câu hỏi mở về lần cài mới từ DMG (Roadmap, mục "Chuyển sang Developer ID").

## Việc tiếp theo

- Chuyển báo lỗi từ sheet sang cửa sổ riêng theo các artboard `ReportWindow*` đã duyệt. Hành vi và lý do ở [`ProblemReporting.md`](research/ProblemReporting.md) mục 11; khi xong, mô tả chuyển sang `UI.md`, và câu "sheet Báo lỗi" ở D37 đổi thành "cửa sổ Báo lỗi".
- Chờ người bảo trì: có báo lỗi hay góp bản sửa cho xterm.js không, để thay tại chỗ đúng trong terminal của VS Code, Cursor và app Claude ([`TerminalAndUnderline.md`](research/TerminalAndUnderline.md) mục 2.1, hướng 5 và 6). Các hướng sửa trong Dấu đều chạm một quyết định đã chốt.
- Tài liệu trong `docs/internal/research/` và `docs/internal/history/` chưa viết lại theo D44.

## Việc mở

API IMK giúp được từng việc: [`IMKCapabilities.md`](research/IMKCapabilities.md) mục 4. "LogM7 ngày 29/11" là mục "Trạng thái, việc mở và bảng mốc ngày 29/11/2026" của [`LogM7.md`](history/LogM7.md).

1. Google Docs (Chrome, Safari) thay tại chỗ sai vì trang luôn báo con trỏ ở `(1, 0)`. Đây là giới hạn đã biết ([`Compatibility.md`](Compatibility.md) mục 5.10; [`Decisions.md`](../Decisions.md) mục "Đã cân nhắc và loại bỏ").
2. M11: Cursor còn ca "đeeuf" chưa rõ cơ chế (không gặp lại trong 10 lượt trên 3.32.10) và thế hoà ở đầu văn bản; ca vùng thay còn chọn đã sửa ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7).
3. Gỡ cài đặt chưa xoá bộ đệm nguồn đầu vào của các app ([`InputMethodInstall.md`](research/InputMethodInstall.md) mục 10.7).
4. Script chưa chạy qua các nhánh lỗi của việc thay bộ gõ (LogM7 ngày 29/11).
5. Tên các nguồn tiếng Việt khác trong ghi chú của D14 chưa có artboard (LogM7 ngày 29/11).
6. Số ca khác theo lớp của bộ test ngoài ([`external-test-inputs/README.md`](research/external-test-inputs/README.md) mục 1) chỉ có bằng chứng trong `build/external-review/` của máy đã xếp lớp; máy M1 Pro không còn thư mục này. Cần lấy lại file đó hoặc xếp lớp lại, rồi đưa vào repo một file lớp không chứa đáp án của nguồn ngoài, để `compare.sh --set` dựng lại được số.
