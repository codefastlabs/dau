---
paths:
  - "Packages/DauEngine/**"
---
# Engine

Trang này là luật cho agent và người góp mã khi sửa `Packages/DauEngine`, nơi giữ mọi luật gõ (kiểu gõ, đặt dấu, chính tả, khôi phục từ, gõ tắt). API và đường nóng của engine tả ở [`docs/internal/Architecture.md`](../../docs/internal/Architecture.md) mục "DauEngine". Tầng test cần chạy theo [CONTRIBUTING.md](../../CONTRIBUTING.md) mục "Chọn test theo thay đổi": sửa engine cần cả bốn bộ `swift test` và bước đột biến.

- Viết test trước (Swift Testing), rồi mới viết mã.
- Đáp án viết theo chính tả tiếng Việt và `docs/Decisions.md`, không theo OpenKey (D10 (Engine tự viết); [`OpenKeyNotes.md`](../../docs/internal/research/OpenKeyNotes.md)).
- Mỗi ca test mới đi kèm các ca lân cận: thêm một ⌫ và bớt một ⌫, các phím theo một thứ tự khác mà D28 (Đặt dấu tự do) cho phép, cùng thao tác đó trên một từ tiếng Anh. Các lỗi tới tay người dùng thường nằm cách một ca đã test đúng một bước.
- Mỗi cặp tính năng cùng tác động lên một đầu vào có test riêng, như `EnglishVietnameseTests`, `ShortcutTests` và các ca của D20 (Thêm dấu cho từ đã gõ).
- Luật gõ chưa chốt được dựng thành bản thử trong cây làm việc, rồi chạy qua test của cả hai gói, ma trận TypistSim (`DAU_SIM=1 swift test --package-path Packages/DauEngine --filter TypistSimOptions`) và lượt quét từ điển ở cả hai phía, kể cả đường sửa (`DAU_DICT=1 swift test -c release --package-path Packages/DauEngine --filter DictionarySweep`). Cách chọn giữa các bản thử theo `CLAUDE.md` gốc, ý "Hành vi gõ chọn theo ý người gõ".
- Giữ test hiệu năng trong `PerformanceTests` và ghi thời gian của `handle` cho mỗi phím khi đổi đường nóng.
