# Lộ trình

Tài liệu này cho người phát triển Dấu khi cần biết mốc nào đã xong, mốc nào tới và điều kiện xong của từng mốc. Nó liệt kê các mốc từ khung dự án tới bản phát hành, tiêu chí xong của từng mốc và những việc tồn đọng chưa gắn mốc. Trạng thái của mốc đang làm và các bước còn lại nằm ở [`docs/internal/Progress.md`](Progress.md). Nhật ký, kế hoạch đã xong và số đo của từng mốc nằm ở `docs/internal/history/LogM#.md`.

## Tiêu chí đóng mốc

Nhật ký của mốc ghi thẳng vào `docs/internal/history/LogM#.md` trong suốt mốc, nên đóng mốc không chuyển nhật ký. Một mốc đóng khi đủ các điều kiện sau:
- Mọi test đều xanh.
- Mốc đã qua lượt tự rà soát với [`docs/Decisions.md`](../Decisions.md).
- Kiểm toán của mốc ĐẠT.
- Đầu nhật ký của mốc có một bản tóm tắt ngắn ghi việc đã làm, số đo và các câu hỏi còn mở.
- `docs/internal/Progress.md` không còn dòng nào của mốc.

## Mốc đã đóng

| Mốc | Mục tiêu | Nhật ký |
|---|---|---|
| M0 Khung dự án | Dựng repo và `project.yml` với hai target app, hai package, build universal. | [`docs/internal/history/LogM0ToM4.md`](history/LogM0ToM4.md) |
| M1 Engine | Viết `VietEngine` cho Telex, VNI và Telex đơn giản, kèm bộ test và số đo cho mỗi phím. | [`docs/internal/history/LogM0ToM4.md`](history/LogM0ToM4.md) |
| M2 Bộ gõ tối thiểu | Làm bộ gõ IMK thay chữ tại chỗ và chốt cách lấy vị trí thay chữ. | [`docs/internal/history/LogM0ToM4.md`](history/LogM0ToM4.md), [`docs/internal/history/M2Testing.md`](history/M2Testing.md) |
| M3 Độ tin cậy | Làm phần reset khi lệch ngữ cảnh, phòng thủ IMK, gạch chân theo danh sách tương thích, quy tắc theo ứng dụng và ma trận tương thích. | [`docs/internal/history/LogM0ToM4.md`](history/LogM0ToM4.md) |
| M4 App Cài đặt | Làm cửa sổ Cài đặt theo `docs/internal/UI.md` và phần cài đặt dùng chung qua App Group. | [`docs/internal/history/LogM0ToM4.md`](history/LogM0ToM4.md) |
| M5 Onboarding, cài, gỡ | Làm onboarding, phần phát hiện bộ gõ cũ, cùng việc cài và gỡ bộ gõ. | [`docs/internal/history/LogM5.md`](history/LogM5.md) |
| M6 Hiệu năng dưới tải | Bảo đảm Dấu gõ đúng khi app bận và khi cả máy dưới tải (`scripts/selftest/load/heavy.sh`, ngưỡng D42), có đối chứng với Telex của Apple. | [`docs/internal/history/LogM6.md`](history/LogM6.md) |
| M7 Phát hành | Đưa beta đầu tiên tới người dùng qua DMG, Sparkle và Homebrew, ký Personal Team và không notarize (D6). | [`docs/internal/history/LogM7.md`](history/LogM7.md) |
| M8 Website | Dựng trang tải về song ngữ `dau.codefastlabs.com`: trang tĩnh, chỉ giao diện sáng, Lighthouse từ 95 trở lên (D45). | [`docs/internal/history/LogM8.md`](history/LogM8.md) |

Kế hoạch của các mốc này nằm ở [`docs/internal/history/Plans.md`](history/Plans.md). Phần nền của M9 (Đa ngôn ngữ) đã làm xong giữa M5 và M6; nhật ký của phần đó nằm ở [`docs/internal/history/LogBetweenM5AndM6.md`](history/LogBetweenM5AndM6.md).

## M9 — Đa ngôn ngữ (phần còn lại)

Mục đích của M9 là để người Việt có thể dùng Dấu rộng rãi và để người nước ngoài học tiếng Việt cũng muốn dùng nó. Quy tắc ngôn ngữ, khoá chuỗi, tên nguồn và cách đặt ngôn ngữ riêng cho Dấu theo D41 (Ngôn ngữ giao diện). Một ngôn ngữ khác chỉ được thêm khi có người nói thạo ngôn ngữ đó duyệt.

- Câu hỏi mở "Bộ gõ trong mục ngôn ngữ riêng từng ứng dụng" (`docs/Decisions.md`) cần trả lời bằng phép đo: bộ gõ có đặt được ngôn ngữ riêng hay không.
- Mục "Open Dấu Settings…" của hệ thống, mục cuối của menu nhập liệu, chỉ có khi bộ gõ khai báo được trang cài đặt riêng. Phần này cần một lượt nghiên cứu riêng trước khi làm.
- Canvas cần bản tiếng Anh cho các màn chính.
- Bộ kiểm cửa sổ thật (`scripts/selftest/settings-window/run.sh`) cần chạy theo từng ngôn ngữ, vì độ dài chữ làm đổi bố cục. Hiện nay mọi lần mở đều ép tiếng Việt (`-AppleLanguages (vi)`).
- M9 xong khi một máy để tiếng Anh hẳn thấy toàn bộ app, bộ gõ, onboarding và hộp thoại bằng tiếng Anh, `run.sh` đạt ở cả hai ngôn ngữ và kiểm toán ĐẠT.

## M10 — Học cách gõ

Mục đích của M10 là để người dùng biết và học được cách gõ, đồng thời biết các bộ gõ khác nhau thế nào về cách gõ.

- Phần trong app gồm các việc sau:
  - Một ô gõ thử giải thích từng bước, ví dụ `vieetj` → vi → viê → việt và phím nào làm gì.
  - Một bảng tra cho Telex, Telex đơn giản và VNI.
  - Phần này theo D9 (Giao diện), tức là gọn như System Settings.
  - Phần này không lưu gì về chữ đã gõ (D8 (Không telemetry)).
- Phần trên trang web là trang "Dấu khác các bộ gõ khác thế nào":
  - Trang chỉ ghi những khác biệt đã đo được (N5).
  - Nguồn là [`docs/internal/research/CompetitorComparison.md`](research/CompetitorComparison.md), [`docs/internal/research/OpenKeyNotes.md`](research/OpenKeyNotes.md) và bộ dữ liệu kiểm thử (đặt dấu kiểu mới hay kiểu cũ, đặt dấu tự do, khôi phục từ nước ngoài, uơ và ươ…).
  - Trang dẫn tới mục "Đã biết nhưng không làm" của `docs/Decisions.md`.
- Nội dung có bản tiếng Việt và tiếng Anh nếu M9 đã xong.
- M10 xong khi nội dung trên canvas đã duyệt, mọi ví dụ trong phần học có test engine tương ứng và kiểm toán ĐẠT.

## M11 — Gõ đúng sau beta

Mục đích của M11 là đóng các lỗi gõ sai đã đo và các việc mở về độ đúng khi gõ còn lại sau M7 và M8. Mốc mở ngày 01/12/2026. Nhật ký của mốc nằm ở [`docs/internal/history/LogM11.md`](history/LogM11.md).

- Trình soạn thảo Cursor còn ca "đeeuf" chưa rõ cơ chế và ca thế hoà ở đầu văn bản ([`docs/internal/research/MonacoInput.md`](research/MonacoInput.md) mục 6.7).
- Ca Return ngay sau một từ cần khôi phục trong trình soạn thảo WebStorm chưa đo ([`docs/internal/research/JetBrainsInput.md`](research/JetBrainsInput.md) mục 5).
- Bản chụp canvas trong `docs/canvas/` phải khớp số đo mới của WebStorm ([`docs/internal/Compatibility.md`](Compatibility.md) mục 5.9). Danh sách tương thích, trang web và file nguồn artboard đã khớp.
- M11 xong khi đủ tiêu chí đóng mốc chung ở đầu file này cùng ba điều sau. Mỗi việc trên hoặc đã sửa và đo lại trên app thật, hoặc ghi "chưa rõ" kèm các giả thuyết đã loại. `heavy.sh` đạt D42 trên bản cuối của mốc. Danh sách tương thích, trang web và canvas khớp `docs/internal/Compatibility.md`.

## Chuyển sang Developer ID

Việc này làm sau beta đầu tiên và phải xong trước bản chính thức đầu tiên (D6):
- Người bảo trì đăng ký Apple Developer Program dưới dạng cá nhân (D6), tạo chứng chỉ Developer ID Application và khoá App Store Connect API cho notarize, rồi nạp vào secret của GitHub ([`docs/internal/Releasing.md`](Releasing.md), mục "Việc của người phát hành").
- Trước khi notarize, entitlement của bộ gõ cần rà lại, trong đó giữ `temporary-exception.mach-register.global-name`. Lần rà gần nhất là ngày 10/12/2026 và không cần đổi entitlement nào ([`docs/internal/research/ReleaseSigning.md`](research/ReleaseSigning.md) mục 5). Lý do giữ ngoại lệ ở [`docs/internal/research/IMKAPINotes.md`](research/IMKAPINotes.md), mục "Kết nối của IMKServer và sandbox".
- Một beta Personal Team cuối cùng khai `NSUpdateSecurityPolicy` cho Team ID mới, trước beta chuyển đổi, để app chủ của team mới được thay bộ gõ của team cũ nếu bảo vệ App Management áp vào bộ gõ ([`docs/internal/Releasing.md`](Releasing.md) mục "Chuyển sang Developer ID", bước 2).
- Beta đầu tiên ký Developer ID phải cập nhật được qua Sparkle từ một bản ký Personal Team trên máy thật, giữ cài đặt và không hiện banner "Cài lại". Lượt đó cũng đo việc app chủ của team mới thay bộ gõ của team cũ có bị bảo vệ App Management chặn không ([`docs/internal/research/ReleaseSigning.md`](research/ReleaseSigning.md)).
- Lượt chuyển trả lời ba câu hỏi mở của [`docs/Decisions.md`](../Decisions.md): hộp thoại App Group với bản ký Developer ID, hộp thoại và việc đăng xuất khi bật bộ gõ với bản ký Developer ID mang quarantine và trạng thái bật của bộ gõ khi chữ ký đổi Team ID.
- Trang tải về và trang bản phát hành bỏ hướng dẫn Gatekeeper cho bản mới khi bản đó đã notarize.

## Sau beta đầu tiên

Các việc dưới đây chưa gắn mốc và làm khi đã có người dùng:
- Dấu cần một quy trình sửa gấp bản chính thức từ một nhánh khi `main` đã có việc dở. Trong quy trình đó, `check-release-gate.sh` và workflow Test nhận nhánh phát hành, còn script phát hành từ chối số build đã phát ([`docs/internal/Releasing.md`](Releasing.md), mục "Kịch bản phát hành"). Việc này cần xong trước bản chính thức đầu tiên.
- Cần kiểm `generate_appcast` có ghi `sparkle:minimumSystemVersion` không và thêm nếu thiếu. Việc này cần xong trước lần nâng bản macOS tối thiểu.
- Dấu sẽ có phát hành theo đợt (D7) và quay về bản trước (D19 (Quay về bản trước)).
- CI sẽ có artifact attestation và phép đếm cấp phát (`malloc_logger`).
- Dấu cần một lượt cài, bật và gõ thử trên macOS 14 và macOS 26. Theo D1 (Nền tảng), tới lúc đó Dấu chỉ nói đã kiểm trên macOS 27 với máy Apple silicon và macOS 15 với máy Intel. Câu hỏi mở "Hộp thoại và đăng xuất khi bật bộ gõ" trên hai bản macOS đó cũng cần lượt thử này.
- Cask sẽ được gửi vào `homebrew/cask` khi repo đạt ngưỡng (D6).

## Tồn đọng chưa gắn mốc

- Làm phần ghi nhận người ủng hộ theo D39 (Ủng hộ dự án): file danh sách tên trong repo, mục "Người ủng hộ" ở trang Cập nhật & hỗ trợ (`docs/internal/UI.md`) và dòng cảm ơn trong ghi chú phát hành (thêm vào `docs/internal/Releasing.md` khi làm). Phần trên trang web thuộc M8 (`docs/internal/Website.md`, mục Góp sức).
- Phần ma trận tương thích còn lại ([`docs/internal/Compatibility.md`](Compatibility.md), mục 7: các app chưa đo, bài click hay bấm mũi tên rồi gõ tiếp và tự sửa chính tả của macOS) làm sau beta đầu tiên. Người thử báo lỗi thay vì đo trước.
