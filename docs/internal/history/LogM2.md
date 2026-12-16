# Nhật ký M2 (29–30/10/2026)

Bản ghi theo ngày về việc đã làm, số đo và quyết định kỹ thuật của M2 (Bộ gõ tối thiểu). Người cần biết vì sao Dấu làm như hiện nay, hoặc số đo nào đứng sau một dòng trong tài liệu tra cứu, đọc ở đây.

> Các mã commit ghi trước 02/11/2026 là mã cũ (trước khi viết lại lịch sử); tra `docs/internal/history/CommitMap.md` để ra mã mới.

Mỗi dòng ghi: ngày — việc — kết quả — commit.

- 29/10/2026 — M2 mã bộ gõ (cách A, chỉ hỏi selectedRange khi deleteCount > 0; dự đoán con trỏ trong từ, lệch thì reset), menu Kiểu gõ, icon V/E tạm (TIFF), script cài Debug + perf-report, checklist 6 app — build universal, 14 test IMK + 72 test engine xanh, không quyền mạng, log perf không chứa chữ gõ (9999122, 0420967, 49936c2, a775289, d5f0123). Mở: khe hở click trước lần thay đầu tiên của từ (D11), D17 để sau khi thử VoiceOver, App Group dời sang M4, icon PDF vs TIFF (M7), gạch chân D13 chưa làm
- 29/10/2026 — gõ thử Safari: câu mẫu ra đúng, không gạch chân, không nhảy chữ → tiêu chí "Safari không gạch chân" của M2 đạt
- 29/10/2026 — gõ thử Chrome: câu mẫu ra đúng, không gạch chân, không nhảy chữ; selectedRange trả vị trí hợp lệ → Chrome không cần quyền Trợ năng/gạch chân
- 29/10/2026 — gõ thử bằng System Events (đã cấp quyền Trợ năng): VS Code và Terminal SAI (lệch dự đoán con trỏ → reset). Slack không cài. Chưa chẩn đoán
- 29/10/2026 — chẩn đoán VS Code/Terminal — không phải lỗi dự đoán: app áp phím bất đồng bộ (Chromium/Electron, Terminal chờ shell echo) nên `selectedRange` là ảnh chụp cũ khi phím đến dồn (< ~10 ms; VS Code < ~20 ms); ảnh chụp không cập nhật trong lúc `handle` chạy (hỏi lại 10 × 2 ms vẫn y nguyên). Đã thử và bỏ: hỏi lại chờ app; so chữ trước con trỏ bằng `attributedSubstring` (Safari trả chữ cũ → hỏng cả Safari; VS Code textarea chỉ là cửa sổ nhỏ nên so khớp vô nghĩa). Từ 20 ms/phím cả 5 app đúng
- 30/10/2026 — kiểm toán M2 lần 1 — CHƯA ĐẠT chỉ vì tài liệu (mã khớp N1–N5, D4, D5, D8, D13, D24). Chốt: D11 theo cách A, sửa tỉ lệ selectedRange theo số đo từng app, trả lời câu Accessibility (không cần), D4 thêm các sự kiện chỉ reset; thay Slack bằng Telegram. Đã sửa Decisions, Roadmap, M2Testing, ghi chú canvas
- 30/10/2026 — kiểm toán lại M2+M4 — CHƯA ĐẠT (tài liệu, bằng chứng); sửa README, Roadmap, OpenKeyNotes, điền M2/M4-TESTING (9162fd8)

## Ghi nhớ cho M2 (từ kiểm toán M1)
- ~~Phím xoá gọi `backspace()`; `handle` coi 0x7F là reset.~~ Đã xử lý: `KeyRouter` (route `.backspace`, 0x7F không vào `handle`), `InPlaceComposer`, `MarkedComposer`.
- ~~Enter bàn phím số (0x03), Return, Tab: dùng `endWord()` nếu để app tự xử lý phím.~~ Đã xử lý: `KeyRouter` (route `.endWord`), `InPlaceComposer`, `MarkedComposer`.
- ~~Từ seed dạng NFD: `deleteCount` phải đổi sang UTF-16 theo chuỗi đã seed.~~ Đã xử lý: `InPlaceComposer` thay theo độ dài UTF-16 của chuỗi đã seed; test `decomposed()` trong `InPlaceComposerTests` (kiểm 03/11/2026).

## Số đo (M2, 29–30/10/2026)

Bảng này là nguồn duy nhất của các số đo M2; tài liệu khác dẫn tới bảng hay tới từng dòng của nó. Số đo của mốc đã đóng ở lại `docs/internal/history/` (`CLAUDE.md` mục "Nguồn chuẩn"); số mới đo lại ghi ở nhật ký của mốc đang làm (`docs/internal/history/LogM#.md`), không sửa bảng.

| Ngày | Số đo | Giá trị | Cách đo |
|---|---|---|---|
| 29/10/2026 | IMK cách A, Sublime Text 4 (Debug, sơ bộ) | `selectedRange` p50 334 / p99 3.718 µs; `insertText` p50 1.466 / p99 7.787 µs; cả phím có thay p50 2.002 / p99 8.087 µs (n=35) | `scripts/perf/perf-report.sh`, gõ tay |
| 29/10/2026 | IMK cách A, Safari (Debug, sơ bộ) | `selectedRange` p50 333 / p99 1.639 µs; `insertText` p50 4.298 / p99 13.696 µs; cả phím có thay p50 4.790 / p99 14.242 µs (n=11) | `scripts/perf/perf-report.sh`, gõ tay |
| 29/10/2026 | IMK cách A, Chrome (Debug, sơ bộ) | `selectedRange` p50 380 / p99 3.976 µs; `insertText` p50 4.581 / p99 11.309 µs; cả phím có thay p50 5.013 / p99 14.964 µs (n=11); không có `event_client-not-text-input` | `scripts/perf/perf-report.sh --last 5m --app Chrome` |
| 29/10/2026 | IMK cách A, VS Code (Debug, tự gõ bằng System Events) | `selectedRange` p50 224 / p99 732 µs; `insertText` p50 346 µs; **4 lần lệch dự đoán con trỏ** → kết quả sai: "arroi yeu tiengs Vietj, ?indows Suni c" | `scripts/perf/perf-report.sh --app Code` |
| 29/10/2026 | IMK cách A, Terminal (Debug, tự gõ) | `selectedRange` p50 179 / p99 314 µs; `insertText` p50 243 µs; **3 lần lệch** → "tôi yêu tiêngs Viêtj, windows Sủnise car" (sai từ thứ 3) | `--app Terminal` |
| 29/10/2026 | Cách A theo tốc độ gõ (Debug), câu mẫu `tooi yeeu tieengs Vieetj, windows Sunrise carr ` | 0 ms/phím (System Events gõ cả chuỗi, ~1–2 ms): Safari đúng; Chrome, VS Code, Terminal SAI (mismatch 3–4, thay nhầm vùng ở lần thay đầu của từ). 5 và 10 ms: Chrome, Terminal đúng; VS Code sai từ đầu ("ôoi"). 20, 30, 60, 120 ms: cả 4 app đúng | `scripts/selftest/typing/run.sh --delay N all`, log `diag` |
| 29/10/2026 | Cách A, 30 ms/phím, phím có thay (n=12 mỗi app) | `selectedRange` p50/p99 µs: Safari 622/1.057, Chrome 415/694, VS Code 230/885, Terminal 408/637; cả phím có thay p50/p99 µs: 1.494/4.731, 1.081/5.296, 617/1.236, 1.165/1.669; mismatch 0 | như trên |
| 30/10/2026 | IMK cách A, Telegram (Debug, tự gõ 30 ms/phím) | `selectedRange` p50 240 / p99 1.670 µs; `insertText` p50 1.830 / p99 3.491 µs; cả phím có thay p50 2.171 / p99 5.313 µs; replace 12, pass 34; mismatch 0, unsupported 0; câu mẫu đúng, không gạch chân, không nhảy chữ | `scripts/perf/perf-report.sh --app Telegram`; tự gõ qua System Events trong Saved Messages (`ru.keepcoder.Telegram`), chỉ gõ, không gửi |

## Ghi chú mốc M2

- M2:
  - thay chữ tại chỗ, hỏi vị trí ở mỗi phím có thay chữ (cách A, theo `docs/Decisions.md`, mục "Vị trí thay chữ");
  - tự gõ 30 ms/phím đúng ở Safari, Chrome, VS Code, Terminal, Telegram (thay Slack); Sublime gõ tay;
  - `selectedRange` p50 0,2–0,6 ms (Debug);
  - M2Testing mục 4 ĐẠT trừ việc hoãn (VoiceOver, biểu tượng V → M3; Telegram Return bỏ qua);
  - test engine 76, IMK 25.
