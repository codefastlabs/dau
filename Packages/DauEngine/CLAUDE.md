---
paths:
  - "Packages/DauEngine/**"
---
# Engine

Trang này là luật cho agent và người góp mã khi sửa `Packages/DauEngine`, nơi giữ mọi luật gõ (kiểu gõ, đặt dấu, chính tả, khôi phục từ, gõ tắt). API và đường nóng của engine tả ở [`docs/internal/Architecture.md`](../../docs/internal/Architecture.md) mục "DauEngine". Tầng test cần chạy theo [CONTRIBUTING.md](../../CONTRIBUTING.md) mục "Chọn test theo thay đổi": sửa engine cần cả bốn bộ `swift test` và bước đột biến.

- Engine là Swift package thuần, không import Foundation hay AppKit.
- Viết test trước (Swift Testing), rồi mới viết mã.
- Đáp án viết theo chính tả tiếng Việt và `docs/Decisions.md`, không theo OpenKey (D10 (Engine tự viết); [`OpenKeyNotes.md`](../../docs/internal/research/OpenKeyNotes.md)).
- Mỗi ca test mới đi kèm các ca lân cận: thêm một ⌫ và bớt một ⌫, các phím theo một thứ tự khác mà D28 (Đặt dấu tự do) cho phép, cùng thao tác đó trên một từ tiếng Anh. Các lỗi tới tay người dùng thường nằm cách một ca đã test đúng một bước.
- Với mỗi cặp tính năng cùng tác động lên một đầu vào, liệt kê các đầu vào cho kết quả trái nhau, ghi bên thắng vào `docs/Decisions.md` (bài học từ D4 (Từ nước ngoài)) và viết test riêng cho cặp đó, như `EnglishVietnameseTests`, `ShortcutTests` và các ca của D20 (Thêm dấu cho từ đã gõ).
- Mỗi phương án của một luật gõ chưa chốt được dựng thành bản thử trong cây làm việc, rồi chạy qua test của cả hai gói, ma trận TypistSim (`DAU_SIM=1 swift test --package-path Packages/DauEngine --filter TypistSimOptions`) và lượt quét từ điển ở cả hai phía, kể cả đường sửa bằng ⌫ (`DAU_DICT=1 swift test -c release --package-path Packages/DauEngine --filter DictionarySweep`; qua chính `InPlaceComposer`: `DAU_DICT=1 swift test -Xswiftc -O --package-path Packages/DauInputMethodCore --filter EditSweep`). Tiêu chí chọn giữa các bản thử ở `CLAUDE.md` gốc, ý "Hành vi gõ chọn theo ý người gõ".
  - Lượt quét ghi đè `build/dict-sweep/`, nên chép kết quả của bản gốc sang `build/dict-sweep-base/` trước khi quét bản sửa. `auditor` so hai thư mục đó.
  - Phương án được chọn ghi vào `docs/Decisions.md`. Commit message ghi số đầu ra đổi ở phía tiếng Việt và phía tiếng Anh, kèm vài ca tiêu biểu. Báo cáo nêu lựa chọn và cái giá đã đo.
- Giữ test hiệu năng trong `PerformanceTests` và ghi thời gian của `handle` cho mỗi phím khi đổi đường nóng.
