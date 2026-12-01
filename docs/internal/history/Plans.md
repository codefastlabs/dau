# Kế hoạch của các mốc đã đóng

Kế hoạch ban đầu của từng mốc đã đóng: mốc đặt ra việc gì và theo thứ tự nào. Người cần so điều đã dự định với điều đã làm đọc ở đây; kết quả từng việc nằm ở nhật ký của mốc đó trong `docs/internal/history/`.

## M0 + M1
| Việc | Thứ tự |
|---|---|
| M0: git init, .gitignore, LICENSE, README, project.yml, khung 2 app + 2 package, build Debug universal | song song với phần nghiên cứu của M1 |
| M1a: clone OpenKey ra /tmp, viết `docs/internal/research/OpenKeyNotes.md` | song song với M0 |
| M1b: engine Telex + test (đối chiếu mâu thuẫn trước) | sau M1a |
| M1c: VNI, Telex đơn giản, gõ tắt phụ âm, test hiệu năng | sau M1b |
| Kiểm toán M0, M1 | cuối mỗi mốc |

## M3 (30/10/2026)
| # | Việc | Thứ tự |
|---|---|---|
| T1 | Chế độ gạch chân D13 (`setMarkedText`, chốt chữ khi kết thúc từ/reset), bật theo quy tắc của người dùng; đo thử ở Chrome, VS Code, Terminal với phím dồn (0/5/10 ms) | cùng T5 |
| T5 | Khung `docs/internal/Compatibility.md`: danh sách app cần thử (app phổ biến ở VN, app đã cài trên máy), cột kết quả, cách thử | cùng T1 |
| T2 | D20 "Thêm dấu cho từ đã gõ" ở bộ gõ (đọc chữ trước con trỏ bằng `attributedSubstring` khi bộ đệm rỗng, `seed`); reset khi đổi nguồn không qua `activateServer`; rà D18 | sau T1 (cùng file controller) |
| T3 | Danh sách tương thích có sẵn trong bản build (D7, D13): model ở DauShared, bộ gõ đọc, app hiện "Đề xuất"; nội dung theo kết quả T1 | sau T1 |
| T4 | Mở lại giao diện đã làm xong (lựa chọn gạch chân, công tắc D20), bỏ ô trống M3 tương ứng | sau T2, T3 |
| T6 | Chạy ma trận tương thích trên máy, ghi tự sửa chính tả (D4) | sau T4 |
| T7 | VoiceOver đọc tên nguồn (D17), biểu tượng V | bất kỳ lúc nào |
| T8 | Kiểm toán M3 | cuối |

## M5 (30/10/2026)
| # | Việc | Thứ tự |
|---|---|---|
| T1 | Trả lời câu hỏi mở: `TISRegisterInputSource`/`TISEnableInputSource` từ app chủ có cần người dùng xác nhận, có phải đăng xuất lần đầu không; app chủ có sandbox chép được bộ gõ vào `~/Library/Input Methods` không (temporary-exception); cách các bộ gõ mở cài/gỡ; danh sách bundle ID bộ gõ tiếng Việt cũ | cùng T2 |
| T2 | Giao diện onboarding 3 bước theo artboard (OnboardingConflict, OnboardingEnable, Onboarding), dịch vụ cài/bật/phát hiện để giao diện gọi qua protocol, hiện đúng phím tắt hệ thống | cùng T1 |
| T3 | Dịch vụ cài đặt thật: chép bộ gõ nhúng sẵn, đăng ký, bật (người dùng bấm, N4) có Hoàn tác, nâng cấp bản mới (dừng tiến trình cũ), gỡ cài đặt (D16, sheet xác nhận); nối giao diện | sau T1 |
| T4 | ~~Thử trên máy: gỡ bản Debug hiện tại rồi chạy onboarding từ đầu~~ — bỏ ngày 04/11/2026. Phần gỡ qua app rồi chạy onboarding từ đầu đã làm 04/11 với bản Release (nhật ký 04/11); không thử trên tài khoản macOS mới | — |
| T5 | Kiểm toán M5 | cuối |

## M6 (09/11/2026)

Kế hoạch M6 như ghi khi đóng mốc (16/11/2026).

- Tự gửi phím 20 phím/giây vào trang thử trong Safari, Chrome và VS Code trong khi CPU đầy và `memory_pressure` đang chạy (`scripts/selftest/load/heavy.sh`).
  - Không gõ vào Telegram: script sẽ gõ vào một cuộc trò chuyện thật.
  - Không dùng TextEdit: nó tự lưu tài liệu thử lên iCloud Drive ([`docs/internal/Troubleshooting.md`](../Troubleshooting.md)).
  - Chrome và VS Code là hai app áp phím bất đồng bộ (D11 (Kiểm tra ngữ cảnh), ý "App trả lời chậm").
- Chỉ số và ngưỡng: D42 (Ngưỡng hiệu năng).
- Đối chứng là bộ gõ Telex có sẵn của macOS trong cùng điều kiện: chữ của nó dưới tải so với chữ của chính nó lúc rảnh.
  - Không so với bàn phím U.S.: nó ra nguyên chuỗi phím và không có log từng phím, nên không cho số nào để so.
  - Không so với OpenKey ở mốc này: phải cài phần mềm ngoài và cấp quyền Accessibility.
- Phần còn lại của ma trận tương thích (app chưa đo, bài click và mũi tên rồi gõ tiếp, tự sửa chính tả của macOS) chuyển sang sau bản thử đầu: người thử báo lỗi thay cho đo trước. Danh sách app chưa đo: [`docs/internal/Compatibility.md`](../Compatibility.md) mục 7.
- Xong khi:
  - `heavy.sh` chạy trọn một lượt, đạt ngưỡng D42 ở mọi ô, đối chứng hợp lệ: đạt 12/11/2026 (máy đang bận, một lượt; nhật ký [`docs/internal/history/LogM6.md`](LogM6.md) 12/11);
  - kiểm toán ĐẠT: 16/11/2026.

## M7 (17/11/2026)

Mục tiêu và tiêu chí xong của M7 như ghi ở `docs/internal/Roadmap.md` khi đóng mốc (01/12/2026).

Mục tiêu của M7 là đưa beta đầu tiên (tag `v0.1.0-beta.1`, D7 (Cập nhật và loại bản dựng)) tới tay người dùng qua DMG, Sparkle và Homebrew. Kế hoạch theo từng bước và việc của từng bên nằm ở [`docs/internal/history/LogM7.md`](LogM7.md), mục "Kế hoạch M7". Mọi bước của kế hoạch đó xong ngày 28/11/2026, nên danh sách dưới đây không đánh dấu từng dòng.

- Trước khi phát hành, bài đo của D42 chạy một lượt. Lượt đó cũng ghi bộ nhớ (RSS) của tiến trình bộ gõ bản Release cạnh số của bản Debug, vì D42 ghi chênh lệch này là chưa đo.
- Beta đầu tiên ký Personal Team, không notarize và đóng thành DMG (D6 (Phát hành)). Trang bản phát hành trên GitHub và trang tải về ghi cách mở qua Gatekeeper bằng đúng nhãn đã đo.
- Sparkle 2 dùng chữ ký EdDSA, appcast và loại bản theo D7. Có hai kênh, Beta và Chính thức:
  - Công tắc chọn kênh nằm ở trang Cập nhật & hỗ trợ. Artboard phải có trước.
  - Kênh mặc định theo giai đoạn lúc cài.
  - Mục beta trong appcast gắn kênh `beta`; quảng bá một bản là bỏ thẻ kênh của nó.
  - Cài bản mới xong, app gọi `SystemInputMethodInstaller.reconcile` để bộ gõ đã cài được thay bằng bản nhúng trong Dấu.app mới.
- GitHub Actions chạy test ở mỗi lần đẩy mã, build bản phát hành từ tag và chạy cả test hiệu năng của engine (`PerformanceTests`).
- Homebrew cask `dau` có `auto_updates true` và nằm trong tap riêng `codefastlabs/homebrew-tap` (D6 (Phát hành)).
- Báo lỗi dùng URL issue điền sẵn (D8 (Không telemetry)). Hàng "Ứng dụng gõ sai chữ" trong `UpdatesSupportView` làm theo artboard "Cập nhật & hỗ trợ".
- Loại bản dựng theo D7 và D25 (Nhận diện):
  - Một cờ build chọn biểu tượng chuẩn. Chỉ quy trình phát hành trên CI đặt cờ này. Bản build phát hành truyền `DAU_OFFICIAL=YES` cho `xcodebuild` (`project.yml`), rồi kiểm bản build: `CFBundleIconName` của Dấu.app và của bộ gõ phải là `AppIcon`, không phải `AppIconDev`.
  - Cũng bước kiểm đó xác nhận binary của Dấu.app và của bộ gõ đã lược ký hiệu cục bộ. Bước kiểm dùng `nm`; archive có lược, còn `xcodebuild build` thì không. dSYM của mỗi bản phát hành lưu lại để đọc được báo lỗi crash.
  - Số build tăng dần. Số hiển thị gồm ba số và không có chữ beta. Bản chính thức là tệp của beta cuối, không dựng lại.
- `.gitignore` và `project.yml` sửa như sau. `project.yml` ghim phiên bản Sparkle chính xác, vì `Package.resolved` bị git bỏ qua. `.gitignore` thêm `*.p8`, `*.pem`, `*.key`, `*.p12`, `*.xcarchive`.
- Biểu tượng thật dựng bằng Icon Composer để thay biểu tượng tạm ([`docs/internal/Brand.md`](../Brand.md), mục "Hiện trạng").
- Các file nhận diện mà beta đầu tiên cần xuất theo [`docs/internal/Brand.md`](../Brand.md) gồm biểu tượng app, biểu tượng bản phát triển, ảnh template thanh menu, ảnh xem trước GitHub và nền DMG. Favicon, ảnh Open Graph và thẻ meta đi cùng website (M8).
- M7 đo Gatekeeper, App Group và hộp thoại bật bộ gõ với bản phát hành ký Personal Team cài từ DMG mang quarantine. Hai câu hỏi mở về bản ký Developer ID chuyển sang [`docs/internal/Roadmap.md`](../Roadmap.md) mục "Chuyển sang Developer ID".
- Trước khi phát hành, một người phải kiểm các điều sau:
  - VoiceOver và Tab ("Điều hướng bàn phím") đi được qua cửa sổ Cài đặt.
  - Biểu tượng "V" trên thanh menu đơn sắc và đổi màu theo nền sáng hay tối.
  - Khi máy để tiếng Anh hẳn, menu app và tên "Dấu" trong Finder hiện đúng.
  - Các sheet hiện đúng ở chế độ tối.
  - Danh sách "+" của System Settings có Dấu; điều này kiểm bằng mắt.
- Đường chuyển sang Developer ID có thiết kế và test offline trước beta đầu tiên (D7, ý "Chuyển danh tính ký"): app chủ mang cài đặt sang App Group mới, bản chủ thay bộ gõ của danh tính trước mà không hiện banner (D37 (Cài bộ gõ)) và kết luận đọc tài liệu Sparkle về việc đổi danh tính ký.
- M7 xong khi bản `v0.1.0-beta.1` có trên GitHub Releases, cài được từ DMG và bằng `brew install --cask codefastlabs/tap/dau`, Sparkle cập nhật được giữa hai bản thử và chọn được kênh, `dau.codefastlabs.com` phát appcast và cho tải DMG, tài liệu, canvas và trang không còn hứa notarize, đồng thời kiểm toán ĐẠT.

## M8 (24/11/2026)

Mục tiêu và tiêu chí xong của M8 như ghi ở `docs/internal/Roadmap.md` khi đóng mốc (01/12/2026). Kế hoạch theo từng bước nằm ở [`docs/internal/history/LogM8.md`](LogM8.md) mục "Kế hoạch M8".

- Công nghệ, chỗ đặt và ngôn ngữ của trang theo D45 (Trang web). Cấu hình, cấu trúc thư mục và nguồn dữ liệu nằm ở [`docs/internal/research/WebsiteStack.md`](../research/WebsiteStack.md).
- Trang tải về dựng theo [`docs/internal/Website.md`](../Website.md) (mục "Trang tải về (M8)") và [`docs/internal/Brand.md`](../Brand.md), có bản tiếng Việt và tiếng Anh. Trang là trang tĩnh, responsive, có thẻ meta, ảnh Open Graph và favicon.
- Các ô số liệu và lời hứa chỉ được điền từ kết quả đã đo (N5 (Chỉ hứa điều đã kiểm chứng)).
- M8 xong khi kiểm toán ĐẠT và Lighthouse đạt từ 95 trở lên ở cả bốn hạng mục trên điện thoại. Lighthouse đo cả `/` lẫn `/en`.

## Lần thử cài Dấu thật trên máy sạch (kế hoạch 03/11/2026, bỏ 04/11/2026)

Kế hoạch lấy từ mục 7.2–7.5 của `docs/internal/research/InputMethodInstall.md`. Lần thử không chạy; số mục dẫn trong phần dưới là số mục của file đó.

### 7.2 Chuẩn bị (một lần)
1. Tạo tài khoản macOS mới (chưa từng cài Dấu hay biến thể nào), đăng nhập, chờ khoảng một phút cho phiên ổn định. Lý do: chỉ dịch vụ nguồn nhập liệu ghi được `com.apple.inputsources`, nên muốn máy sạch thật thì dùng tài khoản mới (mục 2.6). Không cài gì vào `~/Library/Input Methods` trước.
2. Chạy `scripts/dev/clean-dau.sh` (không tham số, chỉ liệt kê) làm mốc "không có Dấu".
3. Mở Terminal thứ hai chạy nhật ký liên tục, ghi vào file có giờ:
   `/usr/bin/log stream --info --debug --style compact --predicate 'process IN {"imklaunchagent","TextInputMenuAgent","TextInputSwitcher","keyboardservicesd","CursorUIViewService","cfprefsd","KeyboardSettings"} OR eventMessage CONTAINS[c] "inputsource" OR eventMessage CONTAINS[c] "codefastlabs.dau"' > ~/dau-t4-log.txt`
   - Tên tiến trình và bộ lọc [Suy luận, cần kiểm chứng]: chỉnh khi chạy; dữ liệu `<private>` bị che nếu không cài hồ sơ ghi nhật ký.
   - `KeyboardSettings` thêm vào để bắt dòng "Invalid value on inputSourceToBeEnabled", mục 2.2.
   - Tên file `~/dau-t4-log.txt` giữ nguyên như kế hoạch gốc ("t4" là tên cũ của lần thử trên máy sạch này).
4. Ghi giờ đồng hồ vào một file ghi chú mỗi khi bắt đầu một bước, để đối chiếu với nhật ký.

### 7.3 Các bước thử
Mục 7 có hai bước (đối chứng bằng Dấu thật và đăng xuất); các bước của vòng thử bằng bản thử có bảng riêng ở mục 8.2.
Mỗi bước: cài, làm đúng chuỗi, chờ 10 giây, rồi chạy bảng kiểm 7.4. Đặt kết quả là `HIỆN` (xuất hiện trong menu/"+"/danh sách bên trái) hoặc `KHÔNG`.

| Bước | ID | Chuỗi gọi | Mục đích | Mức xâm lấn |
|---|---|---|---|---|
| Đối chứng | **Dấu thật** | **Đối chứng**: đúng luồng "Bật Dấu" của app hiện tại (chép bằng đổi tên nguyên khối, `Register`, đợi 1 s, bật cha, đọc lại cùng tiến trình). **Nhìn "+" bằng mắt**, cả menu, danh sách trái, ⌃Space. Chụp `defaults export com.apple.inputsources -` trước và sau lệnh bật | Tái hiện lần thử cài đầu 02/11 (mục 9.5) trên máy sạch; trả lời câu hỏi mở về đăng xuất (mục 10.1) cho Dấu | Không |
| Đăng xuất | (tất cả) | **Đăng xuất, đăng nhập lại (lần duy nhất).** Chạy `scripts/dev/clean-dau.sh` (không tham số) ngay khi vào, rồi nhìn giao diện | Xác nhận đối chứng: ID nào hiện sau đăng nhập, ID nào đã được bật sẵn | Không |

### 7.4 Bảng kiểm sau mỗi bước
1. Cài đặt › Bàn phím › Nguồn nhập liệu › Sửa…: danh sách bên trái và hộp thoại "+" (tìm "Dấu" ở nhóm tiếng Việt và ô tìm kiếm) (chụp ảnh). **Nhìn bằng mắt.**
2. Menu nhập liệu trên thanh menu và công tắc ⌃Space (hoặc phím chuyển nguồn): có "Dấu" không (chụp ảnh).
3. Có hộp thoại "Cho phép … bật …?" của hệ thống hiện không; Cài đặt có tự mở không; hiện ở đâu; bấm gì (ghi lại cả khi không hiện).
4. `scripts/dev/clean-dau.sh` (không tham số): mục Dấu trong `com.apple.inputsources`, tiến trình, bundle, đăng ký LaunchServices. Ghi thêm `AppleInputSourceUpdateTime` từ `defaults export com.apple.inputsources -`.
5. Nhật ký `/usr/bin/log stream` trong khoảng giờ của bước: các dòng của `imklaunchagent`, `TextInputMenuAgent`, `cfprefsd`, `KeyboardSettings` (nhất là "Invalid value on inputSourceToBeEnabled") và nhật ký `com.codefastlabs.dau` của app (`event=register`, `event=enable`).

Mẫu ghi một dòng cho mỗi bước: `bước | mã trả về Register/Enable | "+" | menu | ⌃Space | hộp thoại / Cài đặt tự mở | tuỳ chọn có (Y/N) | ghi chú`.

### 7.5 Cách đọc kết quả
- **Đối chứng đã HIỆN ngay (không đăng xuất):** câu trả lời cho Dấu là "không cần" trên bản macOS đó; ghi bản macOS.
- **Chỉ bước đăng xuất làm hiện:** xác nhận kết luận của Apple DTS cho Dấu; đề xuất làm hướng dựng lại ảnh chụp và hướng "đã bật, chờ đăng xuất" (mục 7.1, chờ quyết) và đóng việc này.
- **Đối chứng hiện trong "+" nhưng nguồn vẫn không bật được** (bật từ app trả 0, mục cha còn `enabled=0`, hoặc người dùng thêm bằng "+" rồi vẫn không dùng được): đây là hành vi của Enable ở mục 2.2, không phải câu trả lời cho câu hỏi về đăng xuất.
  - Ghi riêng hai kết quả ("có hiện trong '+'" và "bật được"). Nút "Bật Dấu" vẫn không được hứa bật được (mục 6.1 điểm 1).
- **Máy vẫn còn mục Dấu cũ** (`scripts/dev/clean-dau.sh` không tham số báo `AppleEnabledThirdPartyInputSources` còn mục Dấu, hoặc Dấu "tự có sẵn" ngay sau đăng nhập): kết quả không dùng được để trả lời câu hỏi về đăng xuất, vì chỉ tài khoản macOS mới là sạch thật (mục 7.2, 2.6); làm lại trên tài khoản mới.

