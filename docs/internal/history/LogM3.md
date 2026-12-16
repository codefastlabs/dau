# Nhật ký M3 (29–30/10/2026)

Bản ghi theo ngày về việc đã làm, số đo và quyết định kỹ thuật của M3 (Độ tin cậy). Người cần biết vì sao Dấu làm như hiện nay, hoặc số đo nào đứng sau một dòng trong tài liệu tra cứu, đọc ở đây.

> Các mã commit ghi trước 02/11/2026 là mã cũ (trước khi viết lại lịch sử); tra `docs/internal/history/CommitMap.md` để ra mã mới.

Mỗi dòng ghi: ngày — việc — kết quả — commit.

- 29/10/2026 — chốt D5: quy tắc/chế độ nhớ chỉ áp khi chuyển sang app khác, giữ chế độ trong cùng app, nhớ chế độ lúc rời app
- 30/10/2026 — bỏ chế độ "Dấu – Tiếng Anh" (D2). Thử TIS từ bộ gõ có sandbox: `TISSelectInputSource` đổi được nguồn nhưng bước báo app đang gõ bị chặn (`deny mach-lookup com.apple.tsm.portname`, temporary-exception không gỡ được) → theo phương án dự phòng: quy tắc theo app chỉ còn gạch chân, bỏ nhớ chế độ theo app, dùng tuỳ chọn macOS "Tự động chuyển sang nguồn đầu vào của tài liệu". Sửa D2, D5, D14, D17 và ghi chú canvas. M2Testing mục 4: 11 ĐẠT, 0 hỏng (tự gõ); Telegram tự gõ 30 ms đúng, selectedRange p50 240 / p99 1.670 µs, insertText p50 1.830 µs, mismatch 0; test IMK 34 xanh
- 30/10/2026 — chế độ gạch chân D13 (M3) (`MarkedComposer`, mỗi phím ≤ 1 lời gọi, không hỏi `selectedRange`) (285b873, 0d3f6f0); test IMK 37. Thử câu mẫu, thay tại chỗ / gạch chân ép (Debug `defaults -g DauDebugForceUnderline`): Chrome 0 ms FAIL / PASS, 5–30 ms PASS / PASS; VS Code 0 ms FAIL / PASS, 5 ms FAIL / PASS, 10–30 ms PASS / PASS; Terminal 0 ms FAIL / FAIL (chữ chốt đúng nhưng Terminal còn vẽ marked text cũ tới phím sau), 5–30 ms PASS / PASS; Safari gạch chân 0 và 30 ms PASS. Script chỉ gửi phím khi app thử đứng trước
- 30/10/2026 — khung ma trận `docs/internal/Compatibility.md` (M3), 42 app (26 có trên máy) (2d59abf)
- 30/10/2026 — D20 ở bộ gõ (M3), reset khi đổi nguồn không qua `activateServer` (nghe `kTISNotifySelectedKeyboardInputSourceChanged`), rà D18 (8ab965e, b1de6f0, c59f512); test IMK 64. Phạm vi D20 (không ở app gạch chân, ngưỡng 50 ms, chỉ chữ trước con trỏ). Phát hiện: Terminal không gửi ⌫ cho bộ gõ (D32 không giữ được ở đó), chưa đo
- 30/10/2026 — danh sách tương thích (M3) có sẵn (`Apps/Dau/Resources/CompatibilityList.json`, 12 app Electron/Chromium + VS Code, không Terminal), mục "Đề xuất" riêng với nút "Bật gạch chân" (đề xuất phải mang nghĩa nên gạch chân), mở lại lựa chọn gạch chân và công tắc D20 (e7da5e6, 83ebc48); test DauShared 32, IMK 64, snapshot 10; ma trận UI 12/12; artboard SettingsApps cập nhật
- 30/10/2026 — D17: bật VoiceOver, mỗi lần chuyển nguồn (⌃Space) hệ thống có đọc → Dấu không tự thông báo (đúng D17). Chưa xác nhận VoiceOver đọc đúng tên "Dấu – Tiếng Việt" (chưa nghe rõ) → kiểm ở M7
- 30/10/2026 — sửa ⌫ xoá hai lần ở Chromium/Electron (Chromium luôn chạy lệnh xoá của ⌫ khi không có marked text) (08f3281); test IMK 70, engine 77. Hồi quy khi máy rảnh: ⌫ ở 30 ms 18/18 PASS (6 app × 3 chuỗi), câu mẫu 30 ms 6/6 PASS, `vieetj⌫s` 120 ms 3/3 PASS. Firefox thêm vào danh sách đề xuất (94ada11); D17 VoiceOver có đọc khi chuyển nguồn
- 30/10/2026 — kiểm toán M3 lần 1 — CHƯA ĐẠT (tài liệu, một xung đột D4 × D20 chưa ghi); chốt D20 thắng (9b32e00), V → M7, ma trận → M6; dọn tài liệu (5d1cb50)
- 30/10/2026 — kiểm toán M3 lần 2 — CHƯA ĐẠT (2 việc nhỏ: ghi M7 cho UpdatesSupportView:56, đồng bộ canvas). Đã sửa: ghi nhớ M7, D11 nhắc ngoại lệ D20, M2Testing dòng 4, 5, 14, comment test; ghi chú canvas đồng bộ N3, D13 (Firefox), D20 (D4 × D20)
- 30/10/2026 — kiểm toán M3 lần 3 — ĐẠT. Đóng M3
- 30/10/2026 — biểu tượng nguồn nhập liệu (biểu tượng cũ không giống kiểu hệ thống, cỡ lệch với "A"): vẽ lại thành ô tô đặc 22 × 16 pt, chữ V khoét rỗng 9 × 8,5 pt, đo khớp ô "A" trên thanh menu Retina (36c2771, 8c45ac0). Chụp kiểm tra bằng quyền Ghi màn hình. Ảnh cũ trong bộ đệm của `TextInputMenuAgent` chỉ đổi sau khi khởi động lại tiến trình đó. Ô chỉ báo khi ⌃Space trống và màu sai ở màn hình phụ: xem dòng sau
- 30/10/2026 — ô chỉ báo ⌃Space trống + ô V đen ở thanh menu tối màn hình phụ: cùng một nguyên nhân, `TISIconIsTemplate` chỉ ở cấp bundle, cờ của input mode là false. Thêm cờ ở cấp mode (bcb1227; tìm bằng lldb: ô chỉ báo do `CursorUIViewService` vẽ, nhãn chữ chỉ có cho ID nguồn của Apple). Ảnh chụp kiểm: ô chỉ báo hiện ô V trắng; thanh menu xám trên nền sáng, trắng trên nền tối ở cả hai màn hình. Ghi chú: `CursorUIViewService` giữ ảnh cũ, cần đăng xuất hoặc `killall -9 CursorUIViewService` trên máy đã cài bản cũ
- 30/10/2026 — canvas: vẽ lại biểu tượng nguồn nhập liệu theo hình thật (ô 22 × 16 pt, V khoét rỗng) ở menu nguồn nhập liệu, thanh menu và ô chỉ báo dưới con trỏ (Main), chỉ báo "A" khi gõ tiếng Anh bằng ABC (TypingStates). Bỏ nội dung đã lỗi thời theo D2/D5: thẻ "Theo từng ứng dụng: Terminal luôn tiếng Anh…" trên trang tải về (nay là "Gạch chân khi cần") và dòng chế độ E ở TypingStates

## Số đo (M3, 30/10/2026)

Bảng này là nguồn duy nhất của các số đo M3; tài liệu khác dẫn tới bảng hay tới từng dòng của nó. Số đo của mốc đã đóng ở lại `docs/internal/history/` (`CLAUDE.md` mục "Nguồn chuẩn"); số mới đo lại ghi ở nhật ký của mốc đang làm (`docs/internal/history/LogM#.md`), không sửa bảng.

| Ngày | Số đo | Giá trị | Cách đo |
|---|---|---|---|
| 30/10/2026 | D20 chi phí thêm mỗi phím có đọc (Debug, tự gõ 120 ms/phím, n=6 mỗi app) | `selectedRange` trung vị µs: Safari 625, Chrome 327, VS Code 347; `attributedSubstring` trung vị (min–max) µs: Safari 3.683 (2.702–12.788), Chrome 765 (484–1.216), VS Code 680 (512–2.537). Chỉ ở phím dấu ngay sau reset/⌫; câu mẫu không đọc lần nào | `run.sh --delay 120 --keys "hoc ⌫j tooi ⌫s carr ⌫s hoc ⌫f viet ⌫j xin chao ⌫f "`, log perf kind `seed`/`seed_pass`, trường `read_ns`; 3 app PASS, Terminal ra "hocj…" (⌫ không tới bộ gõ) |
| 30/10/2026 | D20 không chờ (thử, `settleInterval` = 0) | 0/10/30 ms: Safari, Chrome đúng; VS Code 0 ms không áp dụng (ảnh chụp cũ, không thấy từ), 10/30 ms đúng; không ca nào hỏng chữ. Chốt chờ 50 ms; 30 ms/phím ra "hocj tôis" ở Safari, Chrome (PASS) | `run.sh --delay N` (N = 0, 10, 30) `--keys "hoc ⌫j tooi ⌫s carr ⌫s hoc ⌫f "` |
| 30/10/2026 | Reset khi đổi nguồn không qua `activateServer` | `to⇄cj␣` (⇄ = U.S. rồi Dấu bằng `TISSelectInputSource` từ tiến trình script): có bộ nghe `kTISNotifySelectedKeyboardInputSourceChanged` → "tocj" (Safari PASS); tắt bộ nghe (đối chứng) → "tọc" | `run.sh --keys "to⇄cj " --expect "tocj " <app>` |

## Ghi chú mốc M3

- M3:
  - gạch chân (D13) theo quy tắc, mặc định tắt; danh sách đề xuất 13 app (VS Code, Electron/Chromium, Firefox);
  - D20 (Thêm dấu cho từ đã gõ) ở bộ gõ: đọc lại 1–4 ms, chỉ ở phím dấu đầu khi bộ đệm trống;
  - reset khi đổi nguồn không báo;
  - sửa ⌫ xoá hai lần ở Chromium;
  - ma trận `Compatibility.md`: 11 app đã đo;
  - D17 (Trợ năng): hệ thống tự đọc khi chuyển nguồn;
  - test engine 77, IMK 70, DauShared 32.
