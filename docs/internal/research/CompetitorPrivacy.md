# Bộ gõ khác làm gì với dữ liệu người dùng

Trang này ghi các bộ gõ tiếng Việt khác trên macOS gửi gì ra mạng, ghi gì trên máy và để chương trình khác điều khiển chúng thế nào. Mọi điều ở đây đọc từ mã nguồn của các bộ gõ đó, để so với D8 (Không telemetry) và N2 (Bộ gõ không có quyền mạng). Người bảo trì đọc khi viết trang so sánh; người góp mã đọc khi xét một tính năng chạm tới mạng hay nhật ký.

Cách ghi: mỗi khẳng định ghi nguồn. "Đọc mã" là điều đọc thấy trong mã nguồn của dự án đó, tả bằng lời của file này (không chép mã, D10 (Engine tự viết)). "Tác giả ghi" là điều tài liệu hay chú thích của dự án nói, chưa ai kiểm lại. "Suy luận, cần kiểm chứng" là ý của file này. Không cài, không chạy và không tải bản phát hành của bộ gõ nào.

## Hiện trạng (29/11/2026)

| Bộ gõ | Gửi ra mạng | Ghi theo từng phím ở bản phát hành | Chương trình khác bật được ghi vết | Mục |
|---|---|---|---|---|
| VieLotus (Sen Việt) | chỉ hỏi GitHub Releases khi người dùng mở cài đặt hay bấm kiểm tra; không có thư viện thống kê | không, trừ khi một phiên ghi vết đang bật | có: mọi tiến trình của người dùng bật được, không cần quyền, giao diện không báo | 1 |
| OpenKey | tải `version.json` từ GitHub khi khởi động; công cụ cập nhật đóng kèm không có mã nguồn | không thấy | không thấy | 2 |
| EVKey | không kiểm được: bản macOS không có mã nguồn | | | 3 |
| Gõ Nhanh | hỏi GitHub Releases khi khởi động rồi mỗi giờ, tự tải bản mới; không tắt được | có, khi file `/tmp/gonhanh_debug.log` tồn tại: mã phím và chữ gửi đi | có: tạo file đó là bật | 4 |
| PHTV | Sparkle tự kiểm tra và tự cài; Klipy (GIF có quảng cáo) nhận UUID của bản cài và từ khoá tìm khi mở khu GIF | không thấy (chưa rà hết) | không thấy | 5 |
| goxkey | không thấy | không | không thấy | 6 |
| DauKey | không thấy | không | không thấy | 7 |
| VnKey | không thấy | không | không thấy | 8 |
| VietTelex | chỉ khi người dùng kiểm tra cập nhật hay tự bật kiểm tra hằng tuần; iCloud (mặc định tắt) chỉ đồng bộ cài đặt và gõ tắt | không; lưu bảng đếm từ đã gõ trên máy (mặc định bật) | không | 9 |
| XKey (XKey.app, XKeyIM) | Sparkle tự kiểm tra mỗi ngày; khi bật dịch, gửi chữ đang chọn hay cả ô nhập cho Google, Tencent, Volcano | có, khi bật chế độ gỡ lỗi (mặc định tắt): ghi phím và từ ra `~/XKey_Debug.log` | không thấy kênh riêng | 10 |
| Phím Việt | không thấy | không; log chỉ có sự kiện, bundle id và số đếm | không | 11 |
| UVie (UVieMac, UVieIM) | Sparkle tự tải và tự cài; thêm một lần hỏi GitHub mỗi ngày | có, ở Spotlight: nội dung ô vào unified log mức info; ra file khi bật ghi vết | không thấy | 12 |
| Vikey | Sparkle tự tải và tự cài từ vikey.app; gửi báo cáo crash khi người dùng đồng ý | có, khi bật "Ghi nhật ký gõ" (mặc định tắt) | không thấy kênh riêng | 13 |
| Ngó Sen | không có bản macOS | | | 14 |
| fcitx5-macos | chỉ khi người dùng kiểm tra cập nhật hay cài plugin; tải không kiểm chữ ký | bundle id mỗi lần đổi ô, vào `/tmp/Fcitx5.log` | cổng điều khiển `/tmp/fcitx5.sock` không xác thực, không đọc được chữ | 15 |
| KeyIn | không thấy | không; lưu từ tiếng Trung đã chọn (mặc định bật) | không thấy | 16 |
| VietIME | không thấy | bản V1.0: mọi phím vào `/tmp/vietime.log`; bản sau: không | không thấy | 17 |
| InputKey | không thấy | không | không thấy | 18 |
| GoTV (GoTiengViet của isthaison) | hỏi GitHub khi khởi động rồi mỗi ngày và tự thay từ điển; không tắt được | không; lưu từ đã chọn từ gợi ý | không | 19 |
| ViKey | hỏi GitHub mỗi lần khởi động | không | không thấy | 20 |
| rustype | không thấy | không | không thấy | 21 |

### Kết luận

- **Chương trình khác bật được ghi phím mà không cần quyền:** VieLotus (thông báo phân tán hay file trong `/tmp`, mục 1) và Gõ Nhanh (file trong `/tmp`, mục 4). VietIME bản V1.0 ghi mọi phím vào `/tmp` không cần bật gì (mục 17). Cả ba trông như công cụ gỡ lỗi để lại, nhưng hệ quả là chương trình bất kỳ đọc được chữ người dùng gõ mà macOS không hỏi quyền Theo dõi đầu vào. D8 cấm đúng điều này cho Dấu.
- **Gửi chữ người dùng ra ngoài:** chỉ XKey, khi người dùng bật dịch (mục 10).
- **Định danh theo bản cài:** chỉ PHTV, gửi cho dịch vụ GIF có quảng cáo (mục 5).
- **Lời hứa trái với mã:** Gõ Nhanh ("Offline 100%"), XKey ("chạy hoàn toàn cục bộ"), Vikey (không nhắc báo cáo crash), GoTV (README gọi từ điển là offline) và VieLotus (ghi vết "do người dùng bắt đầu").
- **Gọi mạng ngay trong tiến trình bộ gõ:** VieLotus, VietTelex, fcitx5-macos và GoTV. Dấu không làm vậy (N2).
- **Không gọi mạng và không ghi việc gõ:** Phím Việt, goxkey, DauKey, VnKey, KeyIn, InputKey, rustype, và VietIME từ sau bản V1.0.
- **Bản phát hành không gắn được với mã nguồn** (tải lên tay hay build trên máy riêng): OpenKey, EVKey, goxkey, VietTelex, XKey, Phím Việt, Vikey, VietIME và KeyIn.

## 1. VieLotus (Sen Việt)

- Mã nguồn: https://github.com/stevedat/VieLotus-IM (MIT), đọc ở commit `0d87d6e` (26/11/2026). Cách bộ gõ này gõ vào các app: [`WebEditorInput.md`](WebEditorInput.md) mục 12.
- **Bản phát hành (đọc qua API GitHub):** bản v2.0.11 do GitHub Actions đăng. Workflow `release.yml` build gói `.pkg` từ mã nguồn ở commit `1adb2e8` của tag, rồi ký và notarize. Commit `1adb2e8` chỉ khác `0d87d6e` ở một file test của bản WASM. Script build (`scripts/build_imk.sh`, `scripts/build_pkg.sh`) không tải tệp nhị phân nào, và `Package.swift` không có thư viện ngoài.
- **Mạng (đọc mã):**
  - Chỉ `UpdateManager` gọi mạng. Nó hỏi API GitHub Releases khi người dùng mở cửa sổ cài đặt hoặc bấm kiểm tra cập nhật, và chỉ tải gói cài khi người dùng bấm cập nhật. Yêu cầu mang phiên bản đang dùng trong User-Agent, không mang gì khác.
  - Updater chạy trong chính tiến trình bộ gõ (target `VieLotusIM`), tức tiến trình nhận phím. Dấu để mọi kết nối ở app chủ (N2).
  - Mã không có thư viện thống kê hay báo lỗi nào (đã grep Firebase, Sentry, Crashlytics, Mixpanel, Amplitude, PostHog, AppCenter, Bugsnag, Datadog, "telemetry", "analytics").
  - Phần góp ý trong app không gửi gì ngầm. Người dùng tự điền chữ vào ô, rồi app mở GitHub, email hay Zalo với nội dung đó và chép nó vào clipboard.
  - Trang góp ý trên web lưu báo cáo, kể cả email nếu người dùng điền, vào Cloudflare D1. Tác giả ghi trong `PRIVACY.md` rằng repo không quy định thời hạn giữ và cách xoá.
- **Quyền và truy cập khác (đọc mã):** bộ gõ không dùng API Accessibility, event tap hay chụp màn hình. Clipboard chỉ đọc khi người dùng bấm chuyển mã clipboard hoặc chép báo cáo góp ý. Script cài của gói `.pkg` không cài LaunchAgent và không gọi mạng.
- **Nhật ký (đọc mã):** `DiagnosticLogger` chỉ ghi ở bản Debug.
- **Kênh ghi vết "Lab trace" (đọc mã `Sources/VieLotusIM/VieLotusIMController.swift`, `Sources/VieLotusTrace/LabTraceSpool.swift`):**
  - Bộ gõ bắt đầu ghi khi nhận thông báo `org.vielotus.inputmethod.vielotuslab.trace.start` qua `DistributedNotificationCenter`. Bộ gõ cũng bắt đầu ghi khi đọc thấy `active-session.json` trong thư mục `/private/tmp/org.vielotus.inputmethod.lab-traces-<uid>/` lúc khởi động hay lúc được kích hoạt.
  - Mỗi bản ghi có phím vừa gõ, chuỗi phím thô của từ, từ đang soạn và bundle id của app. Đích `*` ghi ở mọi app.
  - Thông báo phân tán không cho biết ai gửi, và thư mục trên do chính người dùng sở hữu. Vì vậy mọi chương trình chạy dưới tài khoản người dùng bật được kênh này mà không cần quyền Theo dõi đầu vào hay Accessibility của macOS. Giao diện không báo khi đang ghi.
  - Kênh này có vài giới hạn. Nó không ghi khi Secure Input bật và không ghi ở các trình quản lý mật khẩu có trong danh sách của nó (1Password, Bitwarden, KeePassXC…). Mỗi phiên tự hết sau 30 phút. File ghi có quyền 0600. Bộ gõ chỉ ghi vào file JSONL đã có sẵn, và công cụ "VieLotus Lab" tạo file đó không có trong repo.
  - `PRIVACY.md` của VieLotus ghi rằng ghi vết cần một phiên do người dùng bắt đầu. Theo mã, tiến trình khác cũng bắt đầu được phiên đó.
  - Kênh này trông như công cụ gỡ lỗi của tác giả, không phải công cụ theo dõi (suy luận, cần kiểm chứng). Dấu không có kênh tương đương, vì bản Release không ghi gì theo từng phím (D8).
- **Chưa kiểm:** bản iOS và Android không có mã nguồn trong repo. Bản Windows và Linux viết bằng C++ chưa đọc.

## 2. OpenKey

- Mã nguồn: https://github.com/tuyenvm/OpenKey, đọc ở commit `89c2fd3` (15/06/2026). OpenKey chặn phím bằng event tap kiểu sửa được ở mức session, cần quyền Accessibility. Tap bắt cả phím lẫn chuột.
- **Mạng (đọc mã):** khi khởi động, nếu người dùng chưa tắt kiểm tra bản mới (mặc định bật), app tải `version.json` từ raw.githubusercontent.com. Nút kiểm tra bản mới cũng làm vậy. Yêu cầu không mang định danh hay chữ đã gõ. Khi người dùng đồng ý cập nhật, app chạy `OpenKeyUpdate.app` đóng gói kèm. Repo không có mã macOS của công cụ này, nên không biết nó tải gì và từ đâu.
- **Ghi việc gõ (đọc mã):** không thấy chỗ ghi phím hay chữ. UserDefaults chỉ giữ cài đặt, macro và kiểu gõ theo từng bundle id, không có giờ.
- **Chương trình khác điều khiển (đọc mã):** không thấy thông báo phân tán, URL scheme, XPC hay file trong `/tmp`.
- **Bản phát hành:** bản 2.0.5 (19/03/2022) do tác giả tải lên tay, còn CI chỉ build bản Windows. Vì vậy không gắn được bản nhị phân với mã nguồn.

## 3. EVKey

- Repo https://github.com/lamquangminh/EVKey không có mã nguồn macOS. Bản Mac (`EVKeyMac.zip`) do tác giả tải lên tay, nên không kiểm được.
- Trang `privacy.html` của dự án ghi rằng app không thu thập, không lưu và không gửi chữ người dùng gõ, còn trang web dùng AdSense và có thể dùng Google Analytics (tác giả ghi).

## 4. Gõ Nhanh

- Mã nguồn: https://github.com/khaphanspace/gonhanh.org, đọc ở commit `ef65b30` (29/11/2026). Các điểm dưới đây cũng có ở tag v1.0.165. Gõ Nhanh chặn phím bằng event tap kiểu sửa được, cần quyền Accessibility. Khi chèn chữ qua Accessibility (Spotlight, Arc), app đọc `AXValue` của ô đang gõ.
- **Mạng (đọc mã `platforms/macos/UpdateManager.swift`):**
  - App hỏi API GitHub Releases ngay khi khởi động rồi mỗi giờ một lần. Không có tuỳ chọn tắt. Yêu cầu không mang chữ đã gõ.
  - Có bản mới thì app tự tải DMG vào thư mục Caches. App chỉ cài khi người dùng bấm khởi động lại: một script mount DMG với cờ `-noverify` rồi chép đè app, không kiểm chữ ký code (không thấy `codesign` hay `SecStaticCode`).
  - README ghi "Offline 100%" và "Không thu thập dữ liệu". Câu đầu trái với mã.
- **Ghi việc gõ (đọc mã `platforms/macos/RustBridge.swift`):** khi file `/tmp/gonhanh_debug.log` tồn tại, bản phát hành ghi vào đó từng phím: mã phím và chữ gửi đi, kèm giờ tới mili giây. Đoạn này không nằm trong điều kiện `DEBUG`. App kiểm lại file khi người dùng chuyển app. Công tắc ghi log trong cài đặt nâng cao tạo hoặc xoá file này.
- **Chương trình khác điều khiển:**
  - Mọi tiến trình của người dùng tạo được file đó để bật ghi, rồi đọc file (đọc mã). Ngoài công tắc trong cài đặt nâng cao, giao diện không báo gì.
  - `/tmp` dùng chung cho mọi tài khoản trên máy, và app chỉ mở file có sẵn để ghi chứ không tự tạo file. Vậy một tài khoản khác tạo trước file với quyền đọc cho mọi người là đọc được phím của người dùng này (suy luận, cần kiểm chứng).
  - Đây trông như công cụ gỡ lỗi để lại trong bản phát hành, nhưng hệ quả giống một keylogger mà chương trình khác bật được (suy luận).
- **Bản phát hành:** v1.0.165 do GitHub Actions build từ commit của tag, có ký và notarize.

## 5. PHTV

- Mã nguồn: https://github.com/phamhungtien/PHTV, đọc ở commit `5edf465` (21/11/2026). PHTV chặn phím bằng event tap kiểu sửa được, cần quyền Accessibility.
- **Mạng (đọc mã):**
  - App dùng Sparkle 2.8.1. `Info.plist` bật tự kiểm tra mỗi ngày và tự cài bản mới, tắt gửi hồ sơ hệ thống. Appcast nằm ở phamhungtien.github.io và có chữ ký EdDSA.
  - Khu GIF/Sticker dùng dịch vụ Klipy, có quảng cáo. Khi người dùng mở khu này hay tìm kiếm, app gửi một UUID tạo một lần cho mỗi bản cài (`customer_id`, lưu trong UserDefaults), tên miền và từ khoá tìm. App báo lượt hiển thị và lượt bấm quảng cáo về URL đo lường mà Klipy trả về.
  - Báo lỗi mở trang issue trên GitHub. Log và thông tin hệ thống chỉ đính kèm khi người dùng chọn.
  - `docs/PRIVACY.md` của PHTV khai đúng các luồng trên, kể cả UUID và quảng cáo (tác giả ghi). Tài liệu đó không nói rõ mặc định là tự tải và tự cài bản mới.
- **Ghi việc gõ (đọc mã):** log của bản phát hành (`~/Library/Application Support/PHTV/Logs/phtv_debug.log`) ghi cấu hình và sự kiện. Log theo từng phím nằm trong `#if DEBUG` ở các file đã đọc; chưa rà hết mọi lời gọi log. Lịch sử clipboard lưu ra đĩa nhưng mặc định tắt.
- **Quyền khác (đọc mã):** chức năng tự sửa quyền chạy `tccutil reset` với quyền quản trị, có hỏi mật khẩu.
- **Chương trình khác điều khiển (đọc mã):** không thấy. Các thông báo phân tán app nghe đều của Apple.
- **Bản phát hành:** v3.7.7 do GitHub Actions build từ commit của tag, kèm `SHA256SUMS`.

## 6. goxkey

- Mã nguồn: https://github.com/huytd/goxkey, đọc ở commit `b197c57` (23/09/2026). goxkey viết bằng Rust, chặn phím bằng event tap kiểu sửa được, cần quyền Accessibility.
- **Mạng (đọc mã):** không thấy (đã grep reqwest, ureq, hyper, TcpStream, curl, NSURL, `openURL`). App không kiểm tra bản mới.
- **Ghi việc gõ (đọc mã):** log gỡ lỗi có chữ đã gõ, nhưng chỉ in ra stderr khi biến môi trường `RUST_LOG` có đặt, và app không tự đặt biến này. File `~/.goxkey` lưu danh sách app dùng tiếng Việt hay tiếng Anh.
- **Chương trình khác điều khiển (đọc mã):** không thấy.
- **Bản phát hành:** v0.3.1 do tác giả tải lên tay, ký và notarize trên máy riêng; CI chỉ dựng bản nightly. Vì vậy không gắn được bản stable với mã nguồn. Thư viện giao diện `druid` lấy từ fork git của tác giả.

## 7. DauKey

- Mã nguồn: https://github.com/emizuki/daukey, đọc ở commit `e7700f3` (06/11/2026). DauKey chặn phím bằng một event tap kiểu sửa được, cộng một tap chỉ nghe để nhận ra app đích; cần quyền Accessibility. App đọc `AXValue` và vùng chọn của ô đang gõ để lấy ngữ cảnh và bỏ qua ô mật khẩu.
- **Mạng (đọc mã):** không thấy. README ghi app không mở kết nối mạng nào, khớp với mã.
- **Ghi việc gõ (đọc mã):** `os_log` chỉ ghi trạng thái tap, quyền và lỗi. App không ghi file.
- **Chương trình khác điều khiển (đọc mã):** không thấy.
- **Bản phát hành:** v0.2.0 do GitHub Actions build từ commit của tag, có ký và notarize.

## 8. VnKey

- Mã nguồn: https://github.com/marixdev/vnkey, đọc ở commit `b75cdc0` (03/04/2026) và tag v1.0.3 (`5eca505`). Bản phát hành v1.0.3 là bộ gõ IMK. Mã mới nhất đã chuyển sang event tap và chưa phát hành.
- **Mạng (đọc mã):** không thấy ở cả hai bản. App chỉ mở System Settings.
- **Ghi việc gõ (đọc mã):** `NSLog` chỉ ghi lúc khởi động và lỗi. App không ghi file.
- **Bản phát hành:** v1.0.3 do GitHub Actions build từ commit của tag. Job macOS không có bước ký hay notarize.

## 9. VietTelex

- Mã nguồn: https://github.com/ptrinh/VietTelex, đọc ở commit `ef8f161` (28/11/2026). Một tiến trình vừa là bộ gõ IMK vừa là cửa sổ cài đặt. Khi có quyền Accessibility, tiến trình đó thêm event tap kiểu sửa được cho terminal và vài app ([`WebEditorInput.md`](WebEditorInput.md) mục 1).
- **Mạng (đọc mã `Updater.swift`, `ICloudSync.swift`):**
  - Kiểm tra cập nhật hằng tuần mặc định tắt. Khi bật, bộ gõ hỏi `viettelex.com/stable.json` lúc được kích hoạt, nhiều nhất bảy ngày một lần, rồi hỏi API GitHub Releases. Nút kiểm tra thủ công cũng hỏi GitHub. Yêu cầu chỉ mang phiên bản trong User-Agent.
  - Bộ gõ chỉ tải bản mới khi người dùng bấm cập nhật, và kiểm chữ ký code bằng `codesign --verify` trước khi thay bundle.
  - Đồng bộ iCloud mặc định tắt và chỉ đồng bộ cài đặt cùng gõ tắt.
  - Các lời gọi mạng này nằm trong chính tiến trình bộ gõ.
- **Ghi việc gõ (đọc mã):**
  - Bộ đệm gỡ lỗi nằm trong RAM và mặc định tắt. Các lời gọi ghi vào đó không chứa chữ gõ, chỉ có độ dài, mã phím ranh giới và bundle id.
  - Bản phát hành luôn ghi vài dòng unified log mức notice kèm bundle id khi có sự kiện (app treo, phát hiện gõ bằng máy, Secure Input), không theo từng phím. Theo tài liệu Apple, mức notice được lưu xuống đĩa.
  - Tính năng học từ đã gõ mặc định bật nhưng chỉ chạy khi macOS bật gợi ý chữ trong dòng. Nó lưu bảng đếm cụm một, hai, ba từ vào `~/Library/Application Support/<bundle id>/learned-words.bin`, không có giờ, và bỏ qua ô mật khẩu.
- **Chương trình khác điều khiển (đọc mã):** thông báo phân tán `com.viettelex.endWord` không xác thực người gửi, nhưng chỉ khiến bộ gõ chốt từ đang soạn. Không có kênh nào đọc được chữ.
- **Bản phát hành:** v1.9.15 do tác giả tải lên tay; CI không phát hành. Vì vậy không gắn được bản nhị phân với mã nguồn.
- `docs/privacy-policy.html` ghi bộ gõ chỉ lên mạng khi người dùng kiểm tra cập nhật hay bật tự kiểm tra (tác giả ghi), khớp với mã.

## 10. XKey (XKey.app và XKeyIM)

- Mã nguồn: https://github.com/xmannv/xkey, đọc ở commit `e847037` (26/11/2026). XKey.app chặn phím bằng event tap kiểu sửa được. XKeyIM là bộ gõ IMK, thêm event tap khi có quyền ([`WebEditorInput.md`](WebEditorInput.md) mục 2).
- **Mạng (đọc mã):**
  - XKey.app dùng Sparkle, tự kiểm tra mỗi ngày từ `xmannv.github.io/xkey/appcast.xml`, không gửi hồ sơ hệ thống.
  - Tính năng dịch mặc định tắt (`translationEnabled`). Khi bật, phím tắt dịch lấy chữ đang chọn qua Accessibility; không có chữ chọn thì lấy cả nội dung ô nhập, và khi Accessibility không đọc được thì giả ⌘C rồi đọc clipboard. Chữ đó gửi tới `translate.googleapis.com`; lỗi thì gửi tiếp `transmart.qq.com` rồi `translate.volcengine.com`.
  - App chỉ tải từ điển chính tả khi người dùng bấm.
  - README ghi XKey chạy hoàn toàn cục bộ và không thu thập dữ liệu (tác giả ghi). Câu này trái với việc tự kiểm tra cập nhật và việc dịch gửi chữ cho ba dịch vụ bên ngoài.
- **Ghi việc gõ (đọc mã `Shared/DebugLogger.swift`):** chế độ gỡ lỗi mặc định tắt. Khi bật, cả XKey.app lẫn XKeyIM ghi vào `~/XKey_Debug.log` từ đang gõ, chữ chèn, từng phím và 50 ký tự đầu của chữ đem dịch, kèm giờ. XKey.app hiện cửa sổ gỡ lỗi khi chế độ này bật, còn XKeyIM ghi mà không hiện gì.
- **Chương trình khác điều khiển:** URL scheme `xkey://` chỉ mở cài đặt (đọc mã). Cài đặt nằm trong plist của App Group, nên chương trình khác cùng tài khoản có thể sửa khoá gỡ lỗi để bật ghi phím (suy luận, cần kiểm chứng).
- **Bản phát hành:** v1.2.31 do tác giả tải lên tay. Vì vậy không gắn được bản nhị phân với mã nguồn.

## 11. Phím Việt

- Mã nguồn: https://github.com/phamcongdanh98/Phim_Viet, đọc ở commit `f46d7da` (21/11/2026). Bản chính là bộ gõ IMK; app Phím Việt Key chặn phím bằng event tap ở mức HID, người dùng tự mở ([`WebEditorInput.md`](WebEditorInput.md) mục 3).
- **Mạng (đọc mã):** không thấy (đã grep URLSession, URLRequest, NWConnection, WKWebView, Sparkle và thư viện mạng của Rust). App chỉ mở System Settings.
- **Ghi việc gõ (đọc mã):** hàm ghi log thay chữ bằng độ dài, trừ khi build với cờ gỡ lỗi mà script build không đặt. Bản phát hành ghi ở mức notice bundle id, vị trí con trỏ và độ dài tài liệu khi bộ gõ được kích hoạt hay thôi tin một app. Phím Việt Key ghi số ký tự xoá và chèn ở mỗi lần sửa, không ghi chữ.
- **Chương trình khác điều khiển (đọc mã):** thông báo phân tán chỉ khiến app đọc lại cài đặt, không mang dữ liệu.
- **Bản phát hành:** v0.1.0 do tác giả tải lên tay, ký bằng chứng chỉ tự tạo, không notarize (tác giả ghi). Vì vậy không gắn được bản nhị phân với mã nguồn.
- README ghi app không kết nối mạng và log không chứa nội dung gõ (tác giả ghi), khớp với mã.

## 12. UVie (UVieMac và UVieIM)

- Mã nguồn: https://github.com/uvie-project/uvie-mac, đọc ở commit `9c32c0d` (24/11/2026); engine https://github.com/uvie-project/uvie-rs ở commit `5d73d61` (22/11/2026). Một tệp chạy đóng thành hai bundle: UVieMac chặn phím bằng event tap, UVieIM là bộ gõ IMK mặc định tắt.
- **Mạng (đọc mã):**
  - Phần app dùng Sparkle, bật tự kiểm tra và tự tải, tự cài bản mới. Ngoài Sparkle, `UpdateChecker` hỏi API GitHub Releases ngay khi mở app rồi mỗi ngày một lần. Phần bộ gõ không gọi mạng.
  - Engine `uvie-rs` không có thư viện phụ thuộc lúc chạy và không có mã mạng.
  - Gửi log là thao tác tay: app chép log vào clipboard rồi mở trang issue trên GitHub.
- **Ghi việc gõ (đọc mã `Sources/UVieMac/Utils/Logger.swift`, `Sources/UVieMac/Core/AXTextInjector.swift`):**
  - Ghi vết phím mặc định tắt. Khi bật, app ghi phím, chữ ra, bundle id và ngữ cảnh vào `~/Library/Logs/UVieMac/`.
  - Trong Spotlight, app không cần bật gì cũng ghi mỗi lần chèn chữ một dòng unified log mức info, đánh dấu `.public`, có nội dung cả ô tìm kiếm trước và sau khi sửa. Theo tài liệu Apple, mức info chỉ lưu khi có công cụ đang thu log. Khi ghi vào ô thất bại, app ghi dòng mức warning có chữ mới, và mức này được lưu xuống đĩa.
  - Các dòng này trông như log gỡ lỗi để lại (suy luận).
- **Chương trình khác điều khiển (đọc mã):** thông báo cài đặt không mang dữ liệu.
- **Bản phát hành:** UVieMac v3.1.1 do GitHub Actions build từ commit của tag, có notarize. Thư viện engine cũng do CI build từ tag.

## 13. Vikey

- Mã nguồn: https://github.com/tonyminibot/Vikey, đọc ở commit `7848fee` (26/11/2026). Trên macOS, Vikey là app event tap tách từ OpenKey, không dùng IMK.
- **Mạng (đọc mã):**
  - Sparkle tự kiểm tra mỗi ngày và tự tải, tự cài bản mới. Appcast và DMG nằm ở `vikey.app`, không phải GitHub.
  - Khi mở app, nếu có báo cáo crash `.ips` của Vikey trong ba ngày gần nhất, app hỏi người dùng có gửi không, kèm ô "luôn gửi". Người dùng đồng ý thì app gửi nguyên file (đã thay đường dẫn thư mục nhà bằng `~`), phiên bản app và phiên bản macOS tới `vikey.app/api/crash`. Máy chủ lưu báo cáo vào Cloudflare R2 và D1.
  - Trang chính sách riêng tư của Vikey ghi app chỉ lên mạng để kiểm tra cập nhật (tác giả ghi), không nhắc báo cáo crash.
- **Ghi việc gõ (đọc mã):** "Ghi nhật ký gõ" trong menu gỡ lỗi mặc định tắt. Khi bật, app ghi phím của từng từ, giờ tới mili giây, bundle id và tên miền của tab trình duyệt vào `~/Library/Application Support/Vikey/typing-log.jsonl` (quyền 0600, tối đa 20 MB). Nhật ký bỏ qua Secure Input, các trình quản lý mật khẩu và terminal.
- **Quyền khác (đọc mã):** khi người dùng bật chuyển kiểu gõ theo trang web (mặc định tắt), app đọc URL của tab trình duyệt qua AppleScript.
- **Bản phát hành:** v1.0.34 do tác giả build trên máy rồi tải lên. Vì vậy không gắn được bản nhị phân với mã nguồn; Sparkle cũng lấy bản mới từ vikey.app chứ không từ GitHub.

## 14. Ngó Sen

- Repo https://github.com/ngosen/ngosen, đọc ở commit `795439b` (27/11/2026), chỉ có bộ gõ cho Linux (fcitx5, IBus). Không có bản macOS.

## 15. fcitx5-macos (fcitx5-unikey, fcitx5-bamboo)

- Mã nguồn: https://github.com/fcitx-contrib/fcitx5-macos, đọc ở commit `6322853` (06/11/2026), kèm submodule fcitx5-beast `66ef1ce`. Engine fcitx5-unikey đọc ở `e1bd21c` (27/11/2026), fcitx5-bamboo ở `fb02a24` (05/09/2026). Bộ gõ và cửa sổ cài đặt chạy chung một tiến trình ([`WebEditorInput.md`](WebEditorInput.md) mục 4).
- **Mạng (đọc mã):**
  - App chỉ gọi mạng khi người dùng bấm kiểm tra cập nhật hay mở trình quản lý plugin. Cả hai tải từ GitHub Releases, không gửi định danh.
  - Tệp tải về chỉ dựa vào HTTPS, không kiểm chữ ký hay mã băm. Bản cập nhật được giải nén bằng quyền quản trị qua AppleScript (có hỏi mật khẩu), rồi gỡ cờ quarantine và ký lại ad-hoc.
  - App dùng lại tệp có sẵn trong `~/Library/fcitx5/cache`. Vậy chương trình khác cùng tài khoản đặt sẵn tệp vào đó là được giải nén bằng quyền quản trị khi người dùng nhập mật khẩu (suy luận, cần kiểm chứng).
  - Engine unikey và bamboo không có mã mạng.
- **Ghi việc gõ (đọc mã):** lúc khởi động, app chuyển stderr vào `/tmp/Fcitx5.log` ở mọi bản. Bản phát hành ghi vào đó bundle id mỗi lần tạo ô, vào ô hay rời ô, không có giờ và không có chữ gõ. Các dòng có chữ gõ (chữ quanh con trỏ của unikey, nội dung clipboard) chỉ có ở mức Debug.
- **Chương trình khác điều khiển (đọc mã):** addon beast bật mặc định, mở máy chủ HTTP ở `/tmp/fcitx5.sock` không xác thực và không có dấu hiệu trên giao diện. Qua đó, chương trình khác đọc và ghi được mọi cấu hình addon và bật, tắt, đổi bộ gõ. Máy chủ không có lệnh đọc chữ đã gõ.
- **Bản phát hành:** tag `0.4.2` do GitHub Actions build từ commit của tag.

## 16. KeyIn

- Mã nguồn: https://github.com/tuoitrevohoc/KeyIn, đọc ở commit `876b024` (05/11/2026). Bộ gõ IMK, có cả tiếng Trung qua librime ([`WebEditorInput.md`](WebEditorInput.md) mục 5).
- **Mạng (đọc mã):** không thấy. Thư viện phụ thuộc chỉ có `serde_json` và librime.
- **Ghi việc gõ (đọc mã):** học tiếng Trung mặc định bật. Từ người dùng đã chọn được lưu vào cơ sở dữ liệu của librime trong `~/Library/Application Support/KeyIn/Rime` (quyền 0700). README có nói việc này.
- **Bản phát hành:** CI build, ký và notarize gói từ tag `v0.5.4`, nhưng tệp trên trang phát hành do tác giả tự tải lên sau đó. Không tải về thì không gắn được tệp đó với lần build của CI.
- README ghi bộ gõ không có dịch vụ mạng hay telemetry (tác giả ghi), khớp với mã.

## 17. VietIME

- Mã nguồn: https://github.com/truongtv91/VietIME, đọc ở commit `702a087` (02/11/2026) và tag `V1.0`. Bộ gõ IMK ([`WebEditorInput.md`](WebEditorInput.md) mục 5).
- **Mạng (đọc mã):** không thấy.
- **Ghi việc gõ (đọc mã `src/main.swift` ở tag `V1.0`):** bản V1.0 ghi mỗi phím, gồm giờ, mã phím và ký tự, vào `/tmp/vietime.log`, không có điều kiện nào. Một commit sau đó gỡ đoạn này, nên mã mới nhất không ghi gì. Bản phát hành V1.0 vẫn còn trên trang phát hành.
- **Bản phát hành:** repo không có workflow. Tác giả tự tải tệp zip lên, nên không gắn được bản nhị phân với mã nguồn. Script cài gỡ cờ quarantine để Gatekeeper không chặn.

## 18. InputKey

- Mã nguồn: https://github.com/vuminhquang/InputKey, đọc ở commit `489a742` (26/10/2026); tag v5.2.16 chỉ khác ở tài liệu. Bản IMK nằm trong `Implementations/macOS/InputMethodKit` ([`WebEditorInput.md`](WebEditorInput.md) mục 5).
- **Mạng và ghi việc gõ (đọc mã):** không thấy. UserDefaults chỉ giữ cài đặt.
- **Nạp mã ngoài (đọc mã):** bộ gõ nạp thư viện ngôn ngữ (dylib) từ thư mục trong bundle hoặc từ thư mục mà biến môi trường `INPUTKEY_LANGUAGE_PACK_DIR` chỉ tới.
- **Bản phát hành:** CI build từ tag, không ký Developer ID.

## 19. GoTV (GoTiengViet của isthaison)

- Mã nguồn: https://github.com/isthaison/gotv (trước là `isthaison/gotiengviet`), đọc ở commit `a20a47d` (28/11/2026). Bộ gõ IMK, một tiến trình duy nhất ([`WebEditorInput.md`](WebEditorInput.md) mục 5).
- **Mạng (đọc mã):**
  - Ngay trong tiến trình bộ gõ, lúc khởi động rồi nhiều nhất mỗi ngày một lần, bộ gõ chạy `curl` hỏi API GitHub Releases.
  - Sau đó, với mỗi gói từ điển đang bật (mặc định tiếng Việt, T-SQL, C, C#), bộ gõ hỏi lại GitHub và tải từ điển mới. Từ điển mới thay ngay, không hỏi và không kiểm chữ ký.
  - Yêu cầu chỉ mang User-Agent cố định, không có định danh hay chữ gõ. Không thấy tuỳ chọn tắt.
  - Bộ gõ chỉ tải bản cài mới khi người dùng bấm tải.
- **Ghi việc gõ (đọc mã):** gợi ý từ mặc định bật. Khi người dùng chọn một gợi ý, từ đó được lưu vào `~/.config/gotv/learned-words.txt`, và cặp chữ gõ sai cùng từ đúng vào `learned-corrections.txt`, không có giờ.
- **Chương trình khác điều khiển (đọc mã):** thông báo phân tán `vn.gotv.ShowSettings` không xác thực người gửi, nhưng chỉ mở cửa sổ cài đặt.
- **Bản phát hành:** CI build từ tag `v0.9.34`, không ký và không notarize.
- Trang `site/privacy.html` có nói việc kiểm tra cập nhật và làm mới từ điển qua GitHub (tác giả ghi). README gọi từ điển là offline và không nhắc các kết nối tự động.

## 20. ViKey

- Mã nguồn: https://github.com/phuongtai/ViKey, đọc ở commit `ea98168` (25/09/2026). ViKey không phải bộ gõ IMK: app chặn phím bằng event tap, cần quyền Accessibility, và ở Chrome hay Edge thì đặt chữ đang chọn qua Accessibility.
- **Mạng (đọc mã):** mỗi lần khởi động, app hỏi API GitHub Releases trong cùng tiến trình với event tap. Khi người dùng bấm cập nhật, app tải zip và so SHA-256 với mã băm lấy từ chính API đó, rồi chạy script thay app. Cách so này chỉ bắt tệp hỏng, không xác thực nguồn.
- **Ghi việc gõ (đọc mã):** không thấy.
- **Bản phát hành:** CI build bản 1.0.7 từ tag, nhưng commit của tag chưa vào `main`. Bản được ký ad-hoc. Repo còn chứa một bản build sẵn `dist/ViKey.app` không gắn được với mã nguồn.
- README có nói app tự kiểm tra cập nhật lúc khởi động (tác giả ghi).

## 21. rustype

- Mã nguồn: https://github.com/tr-nam/rustype, đọc ở commit `ca84bf9` (28/11/2026). Phần `rustype-macos/` là bộ gõ IMK, sửa chữ bằng `deleteBackward:` rồi `insertText`, không dùng chữ đánh dấu.
- **Mạng, ghi việc gõ và điều khiển từ ngoài (đọc mã):** không thấy. Engine `rustype-core` không có thư viện phụ thuộc và không đọc ghi tệp hay mạng.
- **Bản phát hành:** CI build từ commit của tag `v0.2.3`, không ký (tác giả ghi).
- `docs/PRIVACY.md` ghi không có kết nối mạng, trừ trình cài trên Linux (tác giả ghi), khớp với mã macOS.

## Nguồn

- VieLotus: https://github.com/stevedat/VieLotus-IM ; `PRIVACY.md`: https://github.com/stevedat/VieLotus-IM/blob/main/PRIVACY.md
- OpenKey: https://github.com/tuyenvm/OpenKey
- EVKey: https://github.com/lamquangminh/EVKey
- Gõ Nhanh: https://github.com/khaphanspace/gonhanh.org
- PHTV: https://github.com/phamhungtien/PHTV ; `docs/PRIVACY.md`: https://github.com/phamhungtien/PHTV/blob/main/docs/PRIVACY.md
- goxkey: https://github.com/huytd/goxkey
- DauKey: https://github.com/emizuki/daukey
- VnKey: https://github.com/marixdev/vnkey
- VietTelex: https://github.com/ptrinh/VietTelex
- XKey: https://github.com/xmannv/xkey
- Phím Việt: https://github.com/phamcongdanh98/Phim_Viet
- UVie: https://github.com/uvie-project/uvie-mac ; https://github.com/uvie-project/uvie-rs
- Vikey: https://github.com/tonyminibot/Vikey
- Ngó Sen: https://github.com/ngosen/ngosen
- fcitx5-macos: https://github.com/fcitx-contrib/fcitx5-macos ; fcitx5-beast: https://github.com/fcitx-contrib/fcitx5-beast ; fcitx5-unikey: https://github.com/fcitx/fcitx5-unikey ; fcitx5-bamboo: https://github.com/fcitx/fcitx5-bamboo
- KeyIn: https://github.com/tuoitrevohoc/KeyIn
- VietIME: https://github.com/truongtv91/VietIME
- InputKey: https://github.com/vuminhquang/InputKey
- GoTV: https://github.com/isthaison/gotv
- ViKey: https://github.com/phuongtai/ViKey
- rustype: https://github.com/tr-nam/rustype
- Apple, mức lưu của unified log: https://developer.apple.com/documentation/os/generating-log-messages-from-your-code
- Sparkle, hồ sơ hệ thống: https://sparkle-project.org/documentation/system-profiling/
