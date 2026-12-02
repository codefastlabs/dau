# Tiến độ

Người phát triển Dấu đọc file này đầu tiên để biết dự án đang ở đâu: mốc đang làm, việc chờ quyết định, việc tiếp theo và việc mở. Nhật ký nằm ở `docs/internal/history/LogM#.md`, các mốc ở [`Roadmap.md`](Roadmap.md).

## Trạng thái hiện tại

M7 (Phát hành) và M8 (Website) đóng ngày 01/12/2026; tóm tắt ở đầu [`LogM7.md`](history/LogM7.md) và [`LogM8.md`](history/LogM8.md). Bản mới nhất là `v0.1.0-beta.2` (build 8290). M11 (Gõ đúng sau beta) đang làm từ 01/12/2026, theo [`Roadmap.md`](Roadmap.md) mục M11. Nhật ký của mốc nằm ở [`LogM11.md`](history/LogM11.md). Developer ID chưa gắn mốc ([`Roadmap.md`](Roadmap.md) mục "Chuyển sang Developer ID").

## Việc tiếp theo

- Ở tag beta kế tiếp, đọc log CI của `scripts/release/build-release.sh`. Chế độ ký (Personal Team, Developer ID) lần đầu chạy theo các bước của `log.sh` ở đó; bản không ký đã chạy đạt (commit `33b5605`).
- Bốn ô chữ trong app để sang bản beta sau: câu gợi ý của D20, câu thay cho "[Phím tắt hệ thống]", nhãn trợ năng của sidebar và onboarding, "Enter" hay "Return".
- Tài liệu trong `docs/internal/research/` và `docs/internal/history/` chưa viết lại theo D44.
- M11: file nguồn của các artboard "Đo được", "Vì sao có Dấu" và "Hỏi đáp" trong `docs/canvas/src/` đã ghi WebStorm gõ đúng. Ảnh chụp và `docs/canvas/canvas.json` chưa cập nhật, vì `scripts/design/render-canvas.sh` treo ở `Page.captureScreenshot` (9/10 lượt ngày 01/12/2026). Script chỉ chạy lại sau khi đã thêm log cho từng artboard để biết nó treo ở đâu.

## Việc mở

API IMK giúp được từng việc: [`IMKCapabilities.md`](research/IMKCapabilities.md) mục 4. "LogM7 ngày 29/11" là mục "Trạng thái, việc mở và bảng mốc ngày 29/11/2026" của [`LogM7.md`](history/LogM7.md).

1. Google Docs (Chrome, Safari) thay tại chỗ sai vì trang luôn báo con trỏ ở `(1, 0)`. Đây là giới hạn đã biết ([`Compatibility.md`](Compatibility.md) mục 5.10; [`Decisions.md`](../Decisions.md) mục "Đã cân nhắc và loại bỏ").
2. M11: Cursor còn ca "đeeuf" chưa rõ cơ chế (không gặp lại trong 10 lượt trên 3.32.10) và thế hoà ở đầu văn bản; ca vùng thay còn chọn đã sửa ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7).
3. M11: Cursor ở 5 ms gửi bằng CGEvent (nhịp thật) sai khi phím dồn từ đầu văn bản: bộ đệm của Chromium đứng ở từ đầu tiên, nên câu trả lời không phân biệt được ô chỉ giữ từ với app chậm; hướng sửa chờ chọn. Safari ở 1 ms có lượt sai một hai từ cuối với cả bản cũ, chưa rõ cơ chế ([`Compatibility.md`](Compatibility.md) mục 5.4, 5.1).
4. Gỡ cài đặt chưa xoá bộ đệm nguồn đầu vào của các app ([`InputMethodInstall.md`](research/InputMethodInstall.md) mục 10.7).
5. Script chưa chạy qua các nhánh lỗi của việc thay bộ gõ (LogM7 ngày 29/11).
6. Tên các nguồn tiếng Việt khác trong ghi chú của D14 chưa có artboard (LogM7 ngày 29/11).
