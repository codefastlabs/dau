---
paths:
  - "Apps/DauInputMethod/**"
  - "Packages/DauInputMethodCore/**"
---
# Bộ gõ

Trang này là luật cho agent và người góp mã khi sửa bộ gõ (`Apps/DauInputMethod`, dựng trên InputMethodKit) và logic của nó trong `Packages/DauInputMethodCore`. Cấu trúc, controller và trạng thái của client tả ở [`docs/internal/Architecture.md`](../../docs/internal/Architecture.md) mục "Bộ gõ (DauInputMethod)". Những API của IMK giúp được từng việc mở nằm ở [`IMKCapabilities.md`](../../docs/internal/research/IMKCapabilities.md).

- Số lời gọi vào app đích và cách lấy vị trí thay chữ theo N3 (Ít lời gọi vào ứng dụng đích) và D11 (Kiểm tra ngữ cảnh).
- Đầu vào từ IMK được phòng thủ theo D18 (Phòng thủ với IMK).
- Sửa cách `InPlaceComposer` đọc lại hay gõ lại một từ thì chạy thêm lượt quét từ tiếng Anh của gói này (lệnh ở đầu `InPlaceComposerEditSweepTests.swift`).
- Sửa đường cài hay đăng ký bộ gõ thì đọc D37 (Cài bộ gõ) và [`InputMethodInstall.md`](../../docs/internal/research/InputMethodInstall.md) trước.
- Tiến trình bộ gõ không có quyền mạng (N2 (Bộ gõ không có quyền mạng)); App Group theo D24 (Tên và định danh).
- Thay đổi ở đây thường cần thêm các ô gõ thật có chủ đích (tầng L2 trong [CONTRIBUTING.md](../../CONTRIBUTING.md) mục "Chọn test theo thay đổi"), vì kết quả phụ thuộc vào cách app đích trả lời bộ gõ.
- Hành vi của một app đọc từ mã nguồn và tài liệu của app đó trước, rồi đo trên app thật; không dựng mô hình bên trong của app trong test (`RealRuns.md`, ý "Tính offline trước").
