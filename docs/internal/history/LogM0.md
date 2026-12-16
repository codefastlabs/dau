# Nhật ký M0 (29–30/10/2026)

Bản ghi theo ngày về việc đã làm và quyết định kỹ thuật của M0 (Khung dự án). Người cần biết vì sao Dấu làm như hiện nay, hoặc số đo nào đứng sau một dòng trong tài liệu tra cứu, đọc ở đây.

> Các mã commit ghi trước 02/11/2026 là mã cũ (trước khi viết lại lịch sử); tra `docs/internal/history/CommitMap.md` để ra mã mới.

Mỗi dòng ghi: ngày — việc — kết quả — commit.

- 29/10/2026 — khung M0 và tên hiển thị en (D24) (b2a331d, 06f0dcb, 6fe660b, 0b188dd); kiểm toán M0 ĐẠT
- 30/10/2026 — **[Đọc nhầm miền: chỗ "báo enabled trong khi `AppleEnabledInputSources` không có" đã đối chiếu sai miền, xem `docs/research/M5-INSTALL.md` mục 2.6; phần bộ đệm TIS còn giữ ID bundle cũ vẫn đứng]** đổi Bundle ID sang com.codefastlabs.dau (3b8864b): cài đè cùng đường dẫn `~/Library/Input Methods/DauInputMethod.app` với ID khác làm bộ đệm TIS lệch (ID nguồn mới nhưng `kTISPropertyBundleID` vẫn là ID cũ, báo enabled trong khi `AppleEnabledInputSources` không có) → thêm nguồn không kích hoạt được. Cách sửa: đăng xuất/đăng nhập. Ghi cho M5 (cài/gỡ, cập nhật): không đổi ID bộ gõ giữa các bản; nếu phải đổi thì hướng dẫn đăng xuất

## Ghi chú mốc M0

- M0: build Debug universal cần `-destination generic/platform=macOS`.
