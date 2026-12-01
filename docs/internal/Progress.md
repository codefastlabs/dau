# Tiến độ

Người phát triển Dấu đọc file này đầu tiên để biết dự án đang ở đâu: mốc đang làm, việc chờ quyết định, việc tiếp theo và việc mở. Nhật ký nằm ở `docs/internal/history/LogM#.md`, các mốc ở [`Roadmap.md`](Roadmap.md).

## Trạng thái hiện tại

M7 (Phát hành) và M8 (Website) đóng ngày 01/12/2026; tóm tắt ở đầu [`LogM7.md`](history/LogM7.md) và [`LogM8.md`](history/LogM8.md). Bản mới nhất là `v0.1.0-beta.2` (build 8290). M11 (Gõ đúng sau beta) đang làm từ 01/12/2026, theo [`Roadmap.md`](Roadmap.md) mục M11. Nhật ký của mốc nằm ở [`LogM11.md`](history/LogM11.md). Developer ID chưa gắn mốc ([`Roadmap.md`](Roadmap.md) mục "Chuyển sang Developer ID").

## Việc tiếp theo

- Bốn ô chữ trong app để sang bản beta sau: câu gợi ý của D20, câu thay cho "[Phím tắt hệ thống]", nhãn trợ năng của sidebar và onboarding, "Enter" hay "Return".
- Tài liệu trong `docs/internal/research/` và `docs/internal/history/` chưa viết lại theo D44.
- M11: canvas đã ghi WebStorm gõ đúng ở các artboard "Đo được", "Vì sao có Dấu" và "Hỏi đáp", nhưng bản chụp trong `docs/canvas/` chưa cập nhật vì `scripts/design/render-canvas.sh` treo ở `Page.captureScreenshot` (9/10 lượt ngày 01/12/2026). Khi script chạy được, lưu lại canvas rồi chạy script đó.

## Việc mở

API IMK giúp được từng việc: [`IMKCapabilities.md`](research/IMKCapabilities.md) mục 4. "LogM7 ngày 29/11" là mục "Trạng thái, việc mở và bảng mốc ngày 29/11/2026" của [`LogM7.md`](history/LogM7.md).

1. Google Docs (Chrome, Safari) thay tại chỗ sai vì trang luôn báo con trỏ ở `(1, 0)`. Đây là giới hạn đã biết ([`Compatibility.md`](Compatibility.md) mục 5.10; [`Decisions.md`](../Decisions.md) mục "Đã cân nhắc và loại bỏ").
2. M11: Cursor còn ca "đeeuf" chưa rõ cơ chế (không gặp lại trong 10 lượt trên 3.32.10) và thế hoà ở đầu văn bản; ca vùng thay còn chọn đã sửa ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7).
3. M11: test còn dựa trên mô hình app (`LateDocument`) cần gỡ dần (LogM7 ngày 29/11).
4. M11: sau khi cài lại bộ gõ, app đang có ô nhập không gửi `activateServer`, nên D5 không áp tới lần kích hoạt sau ([`IMKCapabilities.md`](research/IMKCapabilities.md) mục 4.5).
5. Gỡ cài đặt chưa xoá bộ đệm nguồn đầu vào của các app ([`InputMethodInstall.md`](research/InputMethodInstall.md) mục 10.7).
6. Script chưa chạy qua các nhánh lỗi của việc thay bộ gõ (LogM7 ngày 29/11).
7. Tên các nguồn tiếng Việt khác trong ghi chú của D14 chưa có artboard (LogM7 ngày 29/11).
8. M11: `scripts/selftest/load/heavy.sh` thoát 0 và in "Xong" khi mọi nhóm dừng ngay (màn hình khoá), bảng tóm tắt rỗng (LogM7 ngày 01/12).
