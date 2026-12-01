# Tiến độ

File này ghi trạng thái hiện tại của dự án: mốc đang làm, việc đang chờ, việc tiếp theo và việc mở. Người phát triển Dấu đọc nó đầu tiên để biết dự án đang ở đâu. Nhật ký của mỗi mốc nằm ở `docs/internal/history/LogM#.md`; các mốc và tiêu chí ở [`docs/internal/Roadmap.md`](Roadmap.md).

## Trạng thái hiện tại

M7 (Phát hành) đóng ngày 01/12/2026, kiểm toán ĐẠT; tóm tắt ở đầu [`LogM7.md`](history/LogM7.md). Bản mới nhất là `v0.1.0-beta.2` (build 8290); trang, appcast và cask trỏ vào bản này. Developer ID chưa gắn mốc ([`docs/internal/Roadmap.md`](Roadmap.md) mục "Chuyển sang Developer ID"). M8 (Website) làm từ 24/11/2026; trang đã lên `dau.codefastlabs.com` cùng beta. Phần nền của M9 (D41) và câu chữ tiếng Anh xong 06–09/11/2026.

## Việc tiếp theo

- Đóng M8: kiểm toán ngày 01/12 CHƯA ĐẠT, còn hai mục chặn ở mục "Vì sao có Dấu" (chữ "16,7 ms" thiếu tương phản ở chế độ tối; dải "Ứng dụng nhận được" ghi Dấu thay "ê" thay vì "êt"). Sửa canvas trước rồi mới sửa mã, kèm các mục nên sửa ([`LogM8.md`](history/LogM8.md) ngày 01/12).
- Bốn ô chữ trong app để sang bản beta sau: câu gợi ý của D20, câu thay cho "[Phím tắt hệ thống]", nhãn trợ năng của sidebar và onboarding, "Enter" hay "Return".
- Tài liệu trong `docs/internal/research/` và `docs/internal/history/` chưa viết lại theo D44.
- Chẩn đoán việc mở 2–4 (WebStorm, Cursor, Safari trang bận): phần tính được offline làm bằng test đơn vị, phần còn lại đo trên app thật trong một lần chạy chiếm màn hình.

## Việc mở

API của IMK có thể giúp từng việc ghi ở [`IMKCapabilities.md`](research/IMKCapabilities.md) mục "Hiện trạng" và mục 4. "LogM7 ngày 29/11" là mục "Trạng thái, việc mở và bảng mốc ngày 29/11/2026" của [`LogM7.md`](history/LogM7.md).

1. Google Docs (Chrome, Safari) thay tại chỗ sai vì trang luôn báo con trỏ ở `(1, 0)`. Đây là giới hạn đã biết ([`Compatibility.md`](Compatibility.md) mục 5.10; [`Decisions.md`](../Decisions.md) mục "Đã cân nhắc và loại bỏ").
2. WebStorm mất khôi phục D4 vì Dấu bị reset sau mỗi phím; số đo có trước N3, cần đo lại ([`JetBrainsInput.md`](research/JetBrainsInput.md) mục 5).
3. Cursor 3.31.15 còn ba ca sai khi phím dồn, hai ca chưa rõ cơ chế ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7; bước kế ở LogM7 ngày 29/11).
4. Safari trang bận gõ tiếp sau chữ khi phím đến ngay sau ⇧⌥← mà trang chưa áp ([`Compatibility.md`](Compatibility.md) mục 5.10).
5. Test còn dựa trên mô hình app (`LateDocument`) cần gỡ dần (LogM7 ngày 29/11).
6. Sau khi cài lại bộ gõ, app đang có ô nhập không gửi `activateServer`, nên D5 không áp tới lần kích hoạt sau ([`IMKCapabilities.md`](research/IMKCapabilities.md) mục 4.5).
7. Gỡ cài đặt chưa xoá bộ đệm nguồn đầu vào của các app ([`InputMethodInstall.md`](research/InputMethodInstall.md) mục 10.7).
8. Script chưa chạy qua các nhánh lỗi của việc thay bộ gõ (LogM7 ngày 29/11).
9. Tên các nguồn tiếng Việt khác trong ghi chú của D14 chưa có artboard (LogM7 ngày 29/11).
10. Ma trận tương thích còn lại làm sau beta ([`Compatibility.md`](Compatibility.md) mục 7).
11. `scripts/selftest/load/heavy.sh` thoát 0 và in "Xong" khi mọi nhóm dừng ngay (màn hình khoá), bảng tóm tắt rỗng (LogM7 ngày 01/12).
