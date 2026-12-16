# Nhật ký M1 (29/10/2026)

Bản ghi theo ngày về việc đã làm, số đo và quyết định kỹ thuật của M1 (Engine). Người cần biết vì sao Dấu làm như hiện nay, hoặc số đo nào đứng sau một dòng trong tài liệu tra cứu, đọc ở đây.

> Các mã commit ghi trước 02/11/2026 là mã cũ (trước khi viết lại lịch sử); tra `docs/internal/history/CommitMap.md` để ra mã mới.

Mỗi dòng ghi: ngày — việc — kết quả — commit.

- 29/10/2026 — duyệt đề xuất khởi động: ranh giới từ (D4, D21), D26 gõ đúp phím dấu, D27 bỏ `[` `]`, ô trống cho nhãn web editor (UI.md, N5), đưa D18 về đúng thứ tự (6e4f17a)
- 29/10/2026 — OpenKeyNotes của M1 (b0739c7)
- 29/10/2026 — duyệt 13 điểm engine từ OpenKeyNotes mục 7: D28 bỏ dấu tự do, D29 Telex đơn giản, D30 chính tả luôn chạy, D31 âm tiết hợp lệ, D32 Backspace, D33 độ dài từ; sửa D4 (ranh giới: mọi ký tự in ra khôi phục; mũi tên/Esc/chuột/⌘ chỉ reset), D20, D21, D22, D23, D26; Quick Telex và tạm tắt ⌃/⌘ vào mục loại bỏ
- 29/10/2026 — engine Telex và Telex đơn giản (M1): 50 test xanh debug/release, 0,148 µs/phím, 0 cấp phát (cf5c2bb, ebfce9a). Phát hiện: D26 + mốc khôi phục làm từ Anh có ss/ff/rr mất một chữ — chưa quyết. Engine giữ cách đang làm, câu chữ Decisions không đổi: tắt bỏ dấu tự do vẫn tự dời dấu; "uow" đứng riêng → "uơ", gõ tiếp → ươ
- 29/10/2026 — engine VNI (M1): 68 test xanh debug/release, 0,142 µs/phím (8bddba8, ecd81b3)
- 29/10/2026 — chọn giữ cách A: chữ cái lặp trùng phím dấu gõ 3 lần (passsword); ghi vào D26
- 29/10/2026 — sửa engine theo D20/D33 mới, 70 test xanh, Telex 0,151 / VNI 0,141 µs/phím release (a59c44f, ba6a2b8); làm rõ câu chữ D20 cho khớp ví dụ "viet" + j → "vietj" đã duyệt
- 29/10/2026 — kiểm toán M1 lần 1 — CHƯA ĐẠT (Architecture DauEngine lệch mã; OpenKeyNotes `uow` + 3 chỗ cũ); tài liệu sửa theo
- 29/10/2026 — siết D31 (iê/yê, c + oa/uy) + test VNI hoa, hofa kiểu cũ, ⌫ hết từ — 72 test xanh, Telex 0,152 / VNI 0,144 µs/phím (19fd8f1, 48c839c)
- 29/10/2026 — D31 nới địa danh: đo 3 phương án (đầy đủ hỏng 19 từ Anh; d hỏng 6; a hỏng 3) — chọn d
- 29/10/2026 — D31 phương án d vào mã + test địa danh — 75 test xanh, Telex 0,156 / VNI 0,147 µs/phím (31a04b3)
- 29/10/2026 — kiểm toán M1 lần 2 — **ĐẠT** (75 test, 512 từ Việt: chỉ "ăk" + phím biến đổi sau k; 16.960 âm tiết: 0 khôi phục nhầm từ chuẩn; fuzz 800k không crash; 0 cấp phát). Đóng M1. Giữ: "lakws" không biến đổi, gõ "lawks" (ghi vào D31)

## Số đo (M1, 29/10/2026)

Bảng này là nguồn duy nhất của các số đo M1; tài liệu khác dẫn tới bảng hay tới từng dòng của nó. Số đo của mốc đã đóng ở lại `docs/internal/history/` (`CLAUDE.md` mục "Nguồn chuẩn"); số mới đo lại ghi ở nhật ký của mốc đang làm (`docs/internal/history/LogM#.md`), không sửa bảng.

| Ngày | Số đo | Giá trị | Cách đo |
|---|---|---|---|
| 29/10/2026 | `VietEngine.handle` Telex, release | 0,148 µs/phím (8,9 ms / 60.325 phím, best of 5) | `swift test -c release`, `PerformanceTests` (văn bản Việt/Anh trộn, có Backspace), Mac arm64 |
| 29/10/2026 | `VietEngine.handle` Telex, debug | 3,0–3,4 µs/phím | như trên, debug |
| 29/10/2026 | `VietEngine.handle` VNI, release | 0,142 µs/phím (8,5 ms / 60.071 phím, best of 5) | `PerformanceTests`, đoạn VNI dài; Telex đo lại cùng lần 0,154 µs/phím |
| 29/10/2026 | Cấp phát trong `handle` VNI | 0 lần / 37.200 phím | như đo Telex |
| 29/10/2026 | Cấp phát bộ nhớ trong `handle` | 0 lần / 41.600 phím | chương trình ngoài repo móc `malloc_logger`, có đối chứng dương; chưa có trong CI |

## Ghi chú mốc M1

- M1:
  - Telex, Telex đơn giản, VNI; 75 test;
  - release ~0,15 µs/phím;
  - 0 từ sai / 474 từ; 0 khôi phục nhầm / 15.796 âm tiết;
  - fuzz 800k thao tác không crash.
