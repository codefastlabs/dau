# Nhật ký M4 (29–30/10/2026)

Bản ghi theo ngày về việc đã làm, số đo và quyết định kỹ thuật của M4 (App Cài đặt). Người cần biết vì sao Dấu làm như hiện nay, hoặc số đo nào đứng sau một dòng trong tài liệu tra cứu, đọc ở đây.

> Các mã commit ghi trước 02/11/2026 là mã cũ (trước khi viết lại lịch sử); tra `docs/internal/history/CommitMap.md` để ra mã mới.

Mỗi dòng ghi: ngày — việc — kết quả — commit.

- 29/10/2026 — M4 model cài đặt chung + cửa sổ Cài đặt 4 mục — build universal, 25 test DauShared xanh, không quyền mạng (2d6206e, c731c61). APP_GROUP_ID đổi thành `.shared` (trùng bundle ID app chủ thì UserDefaults từ chối) (3ffaee1). Quyết định kỹ thuật: giữ `en.lproj` (D24) và ép ngôn ngữ app = vi bằng registration domain
- 29/10/2026 — M4: sidebar đủ chữ, cửa sổ tối thiểu 820×520 (0cbef3c); app chủ ép bản địa hoá vi qua argument domain, tôn trọng `-AppleLanguages` dòng lệnh, `--print-localizations` ra ["vi"]/["en"] (0c8e44b); chế độ tối đúng (lỗi do bộ chụp). Chưa xem menu/Finder trên máy tiếng Anh; DauShared chưa nối vào bộ gõ
- 29/10/2026 — bộ gõ đọc DauShared, đổi options kèm reset, menu Kiểu gõ ghi store, D5 chế độ theo app bằng `selectInputMode:` (IMK), nhớ chế độ lưu trong defaults của bộ gõ — 30 test IMK, build universal, không quyền mạng (0aa4872). Mở: D20 seed (M3), D13 marked text (M3), D17, mục "Cài đặt Dấu…" trong menu; App Group ad-hoc có thể hỏng im lặng / hiện hộp thoại
- 29/10/2026 — icon app tạm + phiên bản 0.1.0 — build universal trong worktree sạch, Assets.car đủ cỡ (1426f85). Hai dấu chưa theo hình học artboard AppIcon (stroke tròn, không dùng dấu của font); giao diện Cài đặt chưa giống mockup
- 29/10/2026 — icon app khớp artboard AppIcon (dấu vẽ nét tròn theo toạ độ mockup, lệch 0,54% pixel trong tấm) (b447b5d). M7: Icon Composer từ `Resources/Brand/AppIcon.svg`; script `scripts/make-app-icon.sh`
- 29/10/2026 — dựng lại Cài đặt theo HTML artboard (a89ef37) + bộ chụp `scripts/snapshot-settings` (1bc88c8) — build xanh; trong sandbox: input source enabled, phím tắt đọc được (⌃ Space, entitlement shared-preference.read-only cho com.apple.symbolichotkeys/HIToolbox — báo M7 khi notarize); đã so ảnh với artboard. Sửa gợi ý Bỏ dấu tự do thành "…sau nguyên âm" cho đúng D28 (N5). Chưa xem app thật (tiêu đề toolbar, Tab/VoiceOver, Delete); `SettingsExamples` thừa trong DauShared chưa gỡ
- 29/10/2026 — sửa nhảy bố cục (toolbar đổi theo mục → header cố định trong nội dung) + màu theo HIG (Form grouped, màu ngữ nghĩa, accent hệ thống) (693271d, 72ead82); đo khung 4 mục lệch 0 pt. Chọn giữ `.secondary` cho chữ gợi ý như Cài đặt hệ thống/HIG (3.9:1 ở chế độ sáng; người cần hơn dùng Tăng độ tương phản của hệ thống)
- 29/10/2026 — Cài đặt bỏ Form, tự dựng card bằng màu ngữ nghĩa (underPage/controlBackground/separator), toolbar trở lại có đèn giao thông, tiêu đề mục là ToolbarItem, SegmentedPicker bọc NSSegmentedControl trải ngang, nút capsule large, cửa sổ 820×600 (d6aa417, ddb38c8); bộ chụp dựng artboard bằng WKWebView + ghép mockup|app. Chưa xong: màu segmented khi cửa sổ active, sidebar vibrancy thật
- 29/10/2026 — icon sidebar vẽ lại đúng path + mã màu mockup, hàng sidebar tự dựng (ô 22, khe 9), segmented phần chọn trung tính (`controlColor`) (a5045dc, fab8b95). Chưa xem trạng thái active
- 29/10/2026 — control segmented của macOS 27 có hình khác hình viên thuốc của mockup; Cài đặt vẫn dùng control hệ thống (D9).
- 29/10/2026 — tách ô tìm và nút + ở header Ứng dụng (ToolbarSpacer), bỏ mọi phần tự vẽ theo D9 (0cdcffa, 439e0b1)
- 29/10/2026 — nút + ở header Ứng dụng méo (bezel 36 cao, label hẹp) → nới label, đo lại bezel tròn
- 29/10/2026 — header che nội dung cuộn (scrollEdgeEffectStyle .hard) + thanh cuộn nằm trong cửa sổ (trước nằm ngoài vì ScrollView macOS 26 trải dưới sidebar), chừa cột scroller khi luôn hiện để không nhảy (da3ae8d)
- 29/10/2026 — bỏ khoảng chừa 17 pt (gây dải hở phải); scroll view tới mép cửa sổ; ma trận cửa sổ thật `scripts/check-settings-window/run.sh` + `docs/internal/UIChecks.md` (62a07f5, 9e0dbf3). Chốt: thanh cuộn legacy làm mục có cuộn hẹp 17 pt như macOS chuẩn (x/y không đổi)
- 29/10/2026 — kiểm toán M4 lần 1 — CHƯA ĐẠT; ma trận UI mã 0, test 25/76/30/9 xanh. Việc sau kiểm toán: sửa N5, mã chết và Architecture; thêm "Cài đặt Dấu…" ở bộ gõ sau chẩn đoán VS Code/Terminal; cần quyết D9/D25 (ngoại lệ màu, banner cam, nút Nâng cao)
- 29/10/2026 — sửa kiểm toán M4: N5 (gạch chân, D20 tạm tắt kèm ô trống), màu hệ thống cho icon sidebar, banner cam hệ thống, gỡ SettingsExamples, Architecture (d922a70, 373db68, 073bc75); ma trận UI mã 0
- 29/10/2026 — App Group ad-hoc bị từ chối, nên Team ID lấy từ Personal Team miễn phí
- 30/10/2026 — Team ID `M58DANM3ZP` (Personal Team) vào project.yml, ký tự động; `scripts/selftest-app-group.sh` PASS (cả khi bộ gõ vừa khởi động). Sửa script: chờ `settings-loaded` thay cho `sleep 1` (bộ gõ mới chạy mất ~7 s mới nạp cài đặt), `synchronize=failed` chỉ ghi chú, thêm kiểm tra tiến trình app mới đọc lại giá trị. M4-TESTING bước 1 (store=appGroup, không hộp thoại) và bước 2 (app đặt VNI, gõ `Vie65t` ra "Việt") ĐẠT
- 30/10/2026 — M4 bước 5, 6, 8 ĐẠT, bước 7 không áp dụng; M2 dòng 9–10 ĐẠT với ⌃Space (tự gõ). Sửa popup gạch chân của quy tắc vẫn chọn được "Có gạch chân" (`.disabled` trên mục Picker kiểu menu không có tác dụng trên macOS; binding giờ từ chối). Câu mẫu `selftest-typing` đổi thành "windows carr tooi yeeu tieengs Vieetj, Sunrise " (3/3 ĐẠT) để né tự sửa chính tả. Ma trận UI 12/12 ĐẠT trên bản mới. M3 thêm: reset khi đổi nguồn mà không có `activateServer`
- 30/10/2026 — kiểm toán lần 3 M2 + M4 — ĐẠT cả hai; ma trận UI 12/12, test 76/21/25/10 xanh. Đóng M2, M4

## Ghi chú mốc M4

- M4:
  - DauShared và cửa sổ 4 mục (2d6206e, c731c61); bộ gõ đọc cài đặt chung (0aa4872);
  - App Group chạy với Team ID M58DANM3ZP (958a5a8);
  - bỏ chế độ Anh, quy tắc theo app chỉ còn gạch chân (9680c68, ea676ae, b23b266);
  - M4-TESTING ĐẠT trừ việc hoãn sang M7 (máy tiếng Anh hẳn, sheet tối, VoiceOver/Tab);
  - ma trận giao diện 12/12;
  - test DauShared 21, IMK 25, snapshot-settings 10.
