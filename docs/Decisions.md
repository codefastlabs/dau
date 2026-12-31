# Sổ quyết định

Sổ này là nguồn chuẩn duy nhất cho mọi nguyên tắc (N) và quyết định (D) đang có hiệu lực. Người dùng và người góp mã đọc sổ để biết Dấu theo luật nào và vì sao. Mỗi mục có số và tên ngắn. Tài liệu khác dẫn tới mục theo dạng "D4 (Từ nước ngoài)". Lần dẫn đầu tiên trong mỗi file kèm tên.

- **Cách đọc:** tra số ở mục lục. Mỗi mục gồm luật, hệ quả đã chấp nhận (nếu có), một hai câu **Vì sao** và **Xem thêm**. Số đo, ví dụ thêm và phương án đã so nằm ở tài liệu nghiên cứu (`docs/internal/research/`) và ở [`Compatibility.md`](internal/Compatibility.md). Cách mã làm nằm ở [`docs/internal/Architecture.md`](internal/Architecture.md).
- **Cách đổi:** sửa thẳng luật và lý do ở đây. Ngày và số đo dẫn tới thay đổi ghi ở commit message; người cần bản cũ đọc `git log -p docs/Decisions.md`. Thay đổi trong sổ nằm cùng commit với thay đổi mã.

## Mục lục

| Số | Tên | Luật |
|---|---|---|
| [N1](#n1-không-làm-lại-việc-hệ-thống-đã-có) | Không làm lại việc hệ thống đã có | Hệ thống đã có thì Dấu không làm lại, trừ khi có lý do đo được. |
| [N2](#n2-bộ-gõ-không-có-quyền-mạng) | Bộ gõ không có quyền mạng | Tiến trình bộ gõ không có quyền mạng. Mọi kết nối nằm ở app chủ. |
| [N3](#n3-ít-lời-gọi-vào-ứng-dụng-đích) | Ít lời gọi vào ứng dụng đích | Mỗi phím gọi `insertText` tối đa một lần, trừ phím kết thúc lần giữ chữ sau phím tắt. Dấu chỉ hỏi vị trí hay đọc chữ trong các trường hợp được nêu. |
| [N4](#n4-không-tự-đổi-cài-đặt-hệ-thống) | Không tự đổi cài đặt hệ thống | Dấu chỉ đổi cài đặt hệ thống khi người dùng bấm đúng nút làm việc đó. |
| [N5](#n5-chỉ-hứa-điều-đã-kiểm-chứng) | Chỉ hứa điều đã kiểm chứng | Mọi chữ hiển thị cho người dùng phải là lời hứa đã kiểm chứng. |
| [D1](#d1-nền-tảng) | Nền tảng | Dấu chỉ chạy trên macOS 14 trở lên, là binary universal và viết bằng Swift. |
| [D2](#d2-chuyển-việtanh) | Chuyển Việt/Anh | Dấu có một input mode "Tiếng Việt", còn tiếng Anh gõ bằng nguồn tiếng Anh của macOS. |
| [D3](#d3-không-macro-chỉ-unicode-dựng-sẵn) | Không macro, chỉ Unicode dựng sẵn | Dấu không làm macro, bảng mã cũ hay công cụ chuyển mã và chỉ xuất NFC. |
| [D4](#d4-từ-nước-ngoài) | Từ nước ngoài | Từ không phải âm tiết hợp lệ được khôi phục khi kết thúc từ. Dấu không dùng từ điển. |
| [D5](#d5-quy-tắc-theo-ứng-dụng) | Quy tắc theo ứng dụng | Quy tắc riêng của một app chỉ quy định có gạch chân hay không. |
| [D6](#d6-phát-hành) | Phát hành | Dấu phát hành theo GPLv3 dưới dạng DMG ký Developer ID và notarize. Homebrew cask nằm trong tap riêng từ beta đầu tiên. Dấu không lên App Store. |
| [D7](#d7-cập-nhật-và-loại-bản-dựng) | Cập nhật và loại bản dựng | Sparkle 2 cập nhật qua kênh Beta và kênh Chính thức, kênh mặc định theo giai đoạn lúc cài. Bản dựng chia thành bản phát hành và bản phát triển. |
| [D8](#d8-không-telemetry) | Không telemetry | Dấu không gửi gì đi. Bản Release không ghi gì theo từng phím. |
| [D9](#d9-giao-diện) | Giao diện | Giao diện dùng control hệ thống, theo System Settings và chỉ dùng màu hệ thống. |
| [D10](#d10-engine-tự-viết) | Engine tự viết | Engine viết bằng Swift thuần. OpenKey chỉ là tài liệu tham khảo. |
| [D11](#d11-kiểm-tra-ngữ-cảnh) | Kiểm tra ngữ cảnh | Dấu hỏi vị trí con trỏ ở mỗi phím có thay chữ. Khi vị trí lệch, Dấu dựng lại bộ đệm, chứng minh app chậm hoặc reset. |
| [D12](#d12-ưu-tiên-tiến-trình) | Ưu tiên tiến trình | Dấu không bật ưu tiên tiến trình khi chưa đo thấy cần. |
| [D13](#d13-gạch-chân-là-đường-lui-cuối-cùng) | Gạch chân là đường lui cuối cùng | Dấu thay chữ tại chỗ. Gạch chân chỉ có khi người dùng tự bật. Nhãn "Đề xuất" gắn theo số đo. Lỗi gõ xếp ba mức theo điều kiện đã đo; mức 3, cùng lỗi ở app có nhãn mà gạch chân gõ đúng, không chặn phát hành. |
| [D14](#d14-onboarding) | Onboarding | Onboarding có ba bước. Bước 1 chỉ hiện khi một bộ gõ chặn phím đang chạy. |
| [D15](#d15-cài-đặt-mặc-định) | Cài đặt mặc định | Mặc định là Telex và đặt dấu kiểu mới, với đặt dấu tự do, tự khôi phục và thêm dấu cho từ đã gõ đều bật. |
| [D16](#d16-bảo-trì-và-gỡ-cài-đặt) | Bảo trì và gỡ cài đặt | App chỉ gỡ bộ gõ sau khi người dùng bỏ Dấu khỏi nguồn đầu vào bằng nút "–", rồi tự chuyển chính nó vào Thùng rác. |
| [D17](#d17-trợ-năng) | Trợ năng | Hệ thống để VoiceOver đọc tên nguồn. Dấu không thông báo thêm. |
| [D18](#d18-phòng-thủ-với-imk) | Phòng thủ với IMK | Dấu coi mọi đầu vào là có thể bất thường và không crash vì chúng. |
| [D19](#d19-quay-về-bản-trước) | Quay về bản trước | Khi quay về bản trước, tự cập nhật tạm tắt tới khi có bản mới hơn bản lỗi. |
| [D20](#d20-thêm-dấu-cho-từ-đã-gõ) | Thêm dấu cho từ đã gõ | Phím dấu áp lên chữ đang hiện trước con trỏ khi kết quả là âm tiết hợp lệ hay chữ viết tắt có đ. |
| [D21](#d21-gõ-tắt-phụ-âm) | Gõ tắt phụ âm | Gõ tắt phụ âm là tuỳ chọn Nâng cao, chỉ chạy khi kết thúc từ và khi kết quả hợp lệ. |
| [D22](#d22-gõ-tắt-loại-trừ-z-f-w-j) | Gõ tắt loại trừ z, f, w, j | Hai tuỳ chọn gõ tắt phụ âm và cho phép z, f, w, j loại trừ nhau. |
| [D23](#d23-w--qu-chỉ-ở-vni) | w → qu chỉ ở VNI | Với Telex, w đầu từ luôn là ư. |
| [D24](#d24-tên-và-định-danh) | Tên và định danh | Trước người dùng, "Dấu" luôn viết có dấu. Định danh kỹ thuật theo tên miền đảo, tên file tải về bắt đầu bằng `dau-`. |
| [D25](#d25-nhận-diện) | Nhận diện | Chỉ bản phát hành mang biểu tượng chuẩn. |
| [D26](#d26-gõ-đúp-phím-dấu) | Gõ đúp phím dấu | Gõ đúp phím dấu xoá dấu và khoá phím dấu tới hết từ hoặc tới khi ⌫ xoá chữ của phím gõ đúp. |
| [D27](#d27-không-có-phím-gõ-nhanh-ơ-ư) | Không có phím gõ nhanh ơ, ư | `[` và `]` luôn là dấu câu. |
| [D28](#d28-đặt-dấu-tự-do) | Đặt dấu tự do | Phím dấu gõ ở đâu trong từ cũng được. Dấu tự vào đúng chỗ. |
| [D29](#d29-telex-đơn-giản) | Telex đơn giản | Telex đơn giản là Telex, trừ w chỉ biến đổi khi trong từ có a, o, u. |
| [D30](#d30-kiểm-tra-chính-tả) | Kiểm tra chính tả | Khi từ không còn là tiền tố hợp lệ thì engine ngừng biến đổi. |
| [D31](#d31-âm-tiết-tiếng-việt-hợp-lệ) | Âm tiết tiếng Việt hợp lệ | Âm tiết hợp lệ định nghĩa theo chính tả chuẩn, có nới cho địa danh. Chữ viết tắt và giá tiền có đ được giữ. |
| [D32](#d32-backspace) | Backspace | Backspace bỏ chữ cuối đang hiện cùng mọi dấu trên chữ đó. Từ đi tiếp như khi chưa gõ chữ đó. |
| [D33](#d33-độ-dài-từ) | Độ dài từ | Từ dài hơn 7 chữ cái được khôi phục ngay. Phần còn lại của từ để nguyên. |
| [D34](#d34-chữ-hoa-với-phím-biến-đổi) | Chữ hoa với phím biến đổi | Chữ hoa hay thường theo chữ cái gõ đầu tiên. |
| [D35](#d35-uơ-và-ươ) | "uơ" và "ươ" | Cặp u-o có móc là "uơ" ở cuối từ và thành "ươ" khi gõ thêm. |
| [D36](#d36-vni-chữ-số-thành-dấu) | VNI: chữ số thành dấu | Với VNI, chữ số sau âm tiết hợp lệ thành dấu. |
| [D37](#d37-cài-bộ-gõ) | Cài bộ gõ | App chủ không chạy sandbox, bản chủ giữ bộ gõ đã cài trùng với bản nhúng và app kiểm chữ ký bộ gõ. |
| [D38](#d38-chữ-trên-giao-diện) | Chữ trên giao diện | Tên giao diện của macOS hiện đúng như macOS của người dùng đang hiện. |
| [D39](#d39-ủng-hộ-dự-án) | Ủng hộ dự án | Dấu nhận ủng hộ tự nguyện cho người làm Dấu, vẫn hoàn toàn miễn phí và ghi công người ủng hộ khi họ đồng ý. |
| [D40](#d40-chữ-dựng-sẵn-và-phím-z) | Chữ dựng sẵn và phím z | Chữ dựng sẵn và chữ cái nước ngoài (ß, ñ) là chữ cái của từ. Phím z không bỏ mũ hay móc. |
| [D41](#d41-ngôn-ngữ-giao-diện) | Ngôn ngữ giao diện | Giao diện có tiếng Việt và tiếng Anh, chọn theo ngôn ngữ ưu tiên của macOS. Nội dung song ngữ đặt tiếng Việt trước. |
| [D42](#d42-ngưỡng-hiệu-năng) | Ngưỡng hiệu năng | Trước mỗi bản phát hành phải chạy bài tải nặng. Vượt ngưỡng thì không phát hành. |
| [D43](#d43-ô-bỏ-qua-vùng-thay-chữ) | Ô bỏ qua vùng thay chữ | Dấu không xử lý riêng ô bỏ qua vùng thay chữ. Người dùng tự bật gạch chân để gõ đúng ở đó. Ghostty, Warp, CapCut và LibreOffice mang nhãn "Đề xuất". |
| [D44](#d44-văn-xuôi-tiếng-việt) | Văn xuôi tiếng Việt | Tài liệu viết thành câu tiếng Việt tự nhiên, rõ ràng, đủ ý và giữ tối đa ý nghĩa gốc, không theo khuôn câu tiếng Anh; chữ trên trang web viết giọng trong sáng, trang nhã; văn bản trong `.claude/` viết bằng tiếng Anh. |
| [D45](#d45-trang-web) | Trang web | Trang web là trang tĩnh dựng bằng TanStack Start bản React, nằm trong repo của Dấu ở `site/`, có tiếng Việt ở `/` và tiếng Anh ở `/en`, chỉ đếm lượt xem và sự kiện không cookie, không định danh. |
| [D46](#d46-viết-hoa-đầu-câu) | Viết hoa đầu câu | Tuỳ chọn mặc định tắt: chữ đầu câu thành chữ hoa như khi người gõ nhấn ⇧. Không áp dụng ở app soạn mã và app đang bật gạch chân. |
| [D47](#d47-hai-dấu-cách-thành-dấu-chấm) | Hai dấu cách thành dấu chấm | Dấu đổi hai dấu cách gõ liền nhau thành dấu chấm và một dấu cách, theo cài đặt của macOS. Không áp dụng ở app soạn mã và app đang bật gạch chân. |

Cuối sổ: [Đã biết nhưng không làm](#đã-biết-nhưng-không-làm), [Đã cân nhắc và loại bỏ](#đã-cân-nhắc-và-loại-bỏ), [Câu hỏi mở](#câu-hỏi-mở).

## Nguyên tắc

### N1. Không làm lại việc hệ thống đã có

Hệ thống đã có thì Dấu không tự làm lại. Ngoại lệ phải có lý do đo được (ví dụ D4 (Từ nước ngoài)).

### N2. Bộ gõ không có quyền mạng

Tiến trình bộ gõ không có quyền mạng. Mọi kết nối mạng nằm ở app chủ, cụ thể là phần cập nhật.

### N3. Ít lời gọi vào ứng dụng đích

Khi đang gõ, Dấu gọi vào ứng dụng đích ít nhất có thể.

- Mỗi phím gọi `insertText` tối đa một lần. Phím khác ký tự kết thúc lần giữ chữ sau phím tắt (D11, ý "Bản sao phím bổ trợ") gọi thêm một lần cho chữ đang giữ.
- Ở mọi app, ký tự mà engine để nguyên (chữ, số, dấu câu, dấu cách, phím không kèm ⌘, ⌃, ⌥) do Dấu chèn bằng `insertText` tại con trỏ (`NSNotFound`), không để phím đi thẳng. Phím đi thẳng chỉ gồm ⌫ (D32 (Backspace)), Return, Tab, Esc và mũi tên (trừ phím mà D13 (Gạch chân là đường lui cuối cùng) đổi thành ký tự ở màn hình terminal), phím chức năng, phím có ⌘, ⌃, ⌥, phím gõ đè vùng chọn (ý dưới), phím chết (phím không cho ký tự, như dấu ´ của bàn phím quốc tế), sự kiện mang nhiều ký tự một lúc và phím đến khi Dấu còn đang xử lý phím trước. Ký tự đến khi Dấu còn đang xử lý phím trước mà Dấu đang giữ chữ sau phím tắt thì vào hàng đang giữ. Với loại cuối, từ đang gõ kết thúc khi phím trước xong (D18 (Phòng thủ với IMK)). Không có ngoại lệ theo app (D5 (Quy tắc theo ứng dụng)).
- Dấu hỏi vị trí con trỏ (`selectedRange`) ở mỗi phím có thay chữ, không tự cộng dồn từ một vị trí gốc. Chế độ gạch chân là ngoại lệ (D13 (Gạch chân là đường lui cuối cùng)). Ở ô chỉ giữ từ trước con trỏ (D11, ý "Ô chỉ giữ từ trước con trỏ"), Dấu tự tính vị trí từ chữ nó đã gửi và chỉ dùng câu trả lời để kiểm. Khi chưa chắc ô thuộc loại nào, lần thay ở đó đọc chữ một lần dù câu trả lời trùng vị trí Dấu theo dõi. Phím Dấu tự chèn và phím đi thẳng không hỏi, trừ lần đọc của D20 (Thêm dấu cho từ đã gõ), lần đọc của D46 (Viết hoa đầu câu) ở chữ cái đầu của từ, lần đọc của D47 (Hai dấu cách thành dấu chấm) ở dấu cách thứ hai, lần đọc của D11 (Kiểm tra ngữ cảnh) ở từ đã hết hợp lệ, lần hỏi ở ký tự Dấu tự chèn đầu tiên sau phím tắt hay sau phím không gõ chữ (Esc, ⌦, phím chức năng, phím chết, sự kiện mang nhiều ký tự) và lần hỏi khi ⌘, ⌃ hay ⌥ nhả ra mà không phím hay cú bấm nào kèm phím đó tới bộ gõ (cả hai ở D11, ý "Sau phím tắt"), lần hỏi ở phím không gõ chữ khi từ đang gõ sẽ được khôi phục (ý dưới), lần hỏi khi app có thể đã giữ Return lại (ý "Ngoại lệ app giữ Return"), lần hỏi khi ⌫ tới giữa từ và lần hỏi lại ở phím đầu tiên cần biết ⌫ đã xoá gì (cả hai ở D11, ý "⌫ trong từ"), cùng phím của ý "Ngoại lệ dò loại ô" dưới đây. Ngay sau `insertText` có vùng thay, Dấu hỏi thêm một lần để biết ô áp chữ ngay hay chọn vùng rồi mới gõ (D4, ý "Ô chọn rồi gõ"), tối đa ba lần mỗi lần kích hoạt, và thôi hỏi khi đã biết. Ký tự Dấu giữ lại sau phím tắt ở Chrome (D11, ý "Bản sao phím bổ trợ") không gọi gì vào app; khi Dấu thôi giữ, mọi ký tự đó đi trong một `insertText`, và phím khác ký tự kết thúc lần giữ có thêm lời gọi của chính nó.
- Dấu chỉ đọc chữ trước con trỏ khi một quyết định cho phép, mỗi trường hợp một lần. Đó là lệch vị trí, từ đã hết hợp lệ, ⌫ trong từ (cả ba ở D11), phím đầu khi chưa biết chữ trước con trỏ (D20), chữ cái đầu của từ khi chưa biết từ đó có mở đầu câu không (D46 (Viết hoa đầu câu), chỉ khi bật), dấu cách thứ hai trong hai dấu cách liền nhau (D47 (Hai dấu cách thành dấu chấm)) và lời đòi chốt từ của app khi con trỏ đã qua khoảng trắng sau từ (D4 (Từ nước ngoài), ý "Khi app đòi chốt từ"), cùng các thao tác của ý dưới khi con trỏ đã ở sau vị trí Dấu theo dõi.
- Ở phím không gõ chữ (phím di chuyển con trỏ, Esc, ⌦, phím chức năng, phím chết, sự kiện mang nhiều ký tự), phím tắt và lúc ⌘ nhấn xuống, cùng ⌫, cú bấm chuột và lúc ⌃ nhấn xuống ở app thuộc ý "Ngoại lệ app giữ Return", khi từ đang gõ sẽ được khôi phục nếu kết thúc (D4, ý "Ranh giới từ không tới bộ gõ"), Dấu hỏi `selectedRange` một lần, đọc chữ tối đa một lần và gọi `insertText` tối đa một lần. Ở ⌫, Dấu cũng hỏi khi từ sẽ được khôi phục là từ thiếu chữ vừa gõ ("law", Return, "n", ⌫). Ở các app đó, mọi ⌫ khi Dấu còn biết vị trí con trỏ, kể cả ⌫ ngoài từ, hỏi `selectedRange` một lần và chỉ đọc chữ khi con trỏ ở sau vị trí Dấu theo dõi, để biết ⌫ sắp xoá một Return bị giữ hay một chữ. Ngoài ra, từ không đổi khi kết thúc hay không có từ thì không gọi gì vào app, trừ lần hỏi ở ⌫ dưới đây.
- Ở ⌫ trong từ đang gõ, Dấu hỏi `selectedRange` một lần trước khi app xử lý phím đó, ở mọi app và với mọi từ, và đọc chữ tối đa một lần khi con trỏ không ở vị trí Dấu theo dõi hay khi chưa có vị trí đó (D11, ý "⌫ trong từ"). ⌫ ngoài từ không hỏi vị trí, trừ ở app có thể giữ Return (ý trên) và ở ô chữ của AppKit (ý dưới).
- Ở ô chữ của AppKit, ⌫ ngoài từ cũng hỏi `selectedRange` một lần. Phím ngay sau ⌫ ở đó hỏi một lần, và đọc chữ một lần khi con trỏ còn nguyên chỗ (D11, ý "⌫ trong từ"); phím vốn đã hỏi hay đọc thì dùng chung. Mũi tên, Esc, phím tắt và phím sau một ⌫ xoá vùng chọn thì không hỏi. Để biết loại ô, ở mọi app Dấu hỏi `validAttributesForMarkedText` tối đa một lần ở mỗi lần kích hoạt: ở ⌫ đầu tiên, hay trước lần đầu tiên câu trả lời có thể là của app chậm (D11, ý "App trả lời chậm").
- Khi app đòi chốt từ mà từ đang gõ sẽ được khôi phục (D4, ý "Khi app đòi chốt từ"), Dấu hỏi `selectedRange` một lần, đọc chữ tối đa một lần và gọi `insertText` tối đa một lần, dù lời đòi đó không phải một phím. Lời đòi chốt từ khi từ không đổi hay khi không có từ không gọi gì vào app.
- **Ngoại lệ sau ⌫ chưa áp:** phím đến trong hạn chờ ngay sau một ⌫ đi thẳng mà Dấu biết chữ bị xoá thì hỏi `selectedRange`, kể cả phím Dấu tự chèn. Nếu câu trả lời đầu là vị trí con trỏ trước khi ⌫ áp (theo hệ vị trí đang dùng, D11), Dấu hỏi lại tới khi app áp xong ⌫ hoặc hết hạn 20 ms, rồi xử lý phím như thường, kể cả một lần đọc chữ nếu đường đó cần. Hết hạn thì Dấu xử lý như khi không chờ. Không có ngoại lệ theo app.
- **Ngoại lệ gõ đè vùng chọn:** khi lần hỏi của D20, hay lần đọc của D11 ở từ đã hết hợp lệ, cho thấy ô có vùng chọn (độ dài lớn hơn 0) và engine để nguyên phím, phím đó đi thẳng để app tự thay vùng chọn. Phím kế tiếp đến trong hạn chờ thì hỏi `selectedRange` và chờ app áp phím đó, như sau ⌫. Khi D20 tắt, và ở dấu cách hay dấu câu (D20 không đọc ở phím đó), Dấu tự chèn phím đè lên vùng chọn, kể cả khi đã hỏi vị trí theo ý "Ngoại lệ app giữ Return". Phím đầu mà engine đổi chữ vẫn do Dấu chèn. Không có ngoại lệ theo app.
- **Ngoại lệ sau phím di chuyển chưa áp:** phím đến trong hạn chờ ngay sau một loạt phím di chuyển con trỏ hay vùng chọn liền nhau (mũi tên, Home, End, Page Up, Page Down, kèm mọi phím bổ trợ) thì hỏi `selectedRange` và chờ như sau ⌫, nếu Dấu biết vị trí con trỏ trước phím đầu của loạt. Loạt chỉ có một phím thì mọi câu trả lời khác vị trí ấy là app đã áp phím, vì Dấu không biết trước phím đó đưa con trỏ tới đâu. Loạt nhiều phím mà mọi phím là ← hay → không kèm ⇧, ⌘, ⌃, ⌥ thì app đã áp cả loạt khi câu trả lời là vị trí ấy dời đúng số ký tự của loạt. Loạt khác chờ như loạt một phím, vì Dấu không biết loạt đó đưa con trỏ tới đâu nên không phân biệt được câu trả lời có vài phím đầu với câu trả lời có cả loạt. Hết hạn thì Dấu xử lý phím với câu trả lời cuối cùng, như khi không chờ. Không có ngoại lệ theo app.
- **Ngoại lệ dò loại ô:** khi chưa biết loại ô (D4, ý "Ô chọn rồi gõ"), phím chỉ thêm chữ tại con trỏ vào từ đang gõ, mà sau phím đó từ sẽ đổi nếu kết thúc ngay (D4 khôi phục hay D21 gõ tắt), thì Dấu không chèn chữ tại con trỏ. Dấu gửi phím đó thành lần thay đơn vị cuối của từ bằng chính đơn vị ấy cộng chữ mới ("windows": phím "n" thay "i" bằng "in"), mỗi lần kích hoạt một lần. Phím đó hỏi `selectedRange` như mọi phím có thay chữ, rồi hỏi thêm một lần như sau mọi lần thay. Câu trả lời không cho thay (không có vị trí hay lệch vị trí) thì Dấu chèn chữ tại con trỏ như thường, trừ khi chữ đọc được cho thấy app đã tự kết thúc từ trước đó: khi ấy Dấu tách từ theo D4 (ý "Ranh giới từ không tới bộ gõ"). Không có ngoại lệ theo app.
- **Ngoại lệ app giữ Return:** ở app chưa từng đưa Return hay Tab cho bộ gõ, hay bị thấy giữ một trong hai phím lại và chưa đưa đủ ba phím liên tiếp từ đó (D4, ý "Ranh giới từ không tới bộ gõ"), phím của từ đang gõ hỏi `selectedRange` một lần nếu phím đó sẽ đổi chữ khi một từ mới bắt đầu ở chính phím đó hay ở một phím sau lần app trả lời trước. Phím vốn đã hỏi thì dùng chung câu trả lời đó. Dấu chỉ đọc chữ khi con trỏ ở sau vị trí Dấu theo dõi, và mỗi phím vẫn đọc tối đa một lần. Riêng phím ngay sau ⌫ đọc trước khi chờ ⌫: chữ đọc được cho thấy một Return bị giữ thì câu trả lời đã đúng và Dấu không chờ, còn không thì Dấu chờ rồi có thể đọc thêm một lần ở câu trả lời mới. Lần đọc đó dài thêm đúng khoảng con trỏ đi trước, tối đa 64 ký tự, vì Return trong ô mã nguồn còn thụt đầu dòng. Ký tự đầu tiên Dấu tự chèn sau mỗi lần reset, hay sau ⌫ lùi quá chữ Dấu đã gõ, cũng hỏi một lần để có vị trí mà theo dõi, nếu chưa có lần đọc nào của D20 cho biết vị trí. Sau ⌫, Dấu bỏ lần hỏi vị trí này khi phím tới chưa đầy 50 ms, vì app có thể chưa áp ⌫. Vị trí đó không kèm chữ đọc được, nên chưa cho biết ô đếm từ đâu (D11, ý "Ô chỉ giữ từ trước con trỏ"). Các app khác không có lần hỏi nào thuộc ngoại lệ này.
- **Ngoại lệ màn hình terminal:** ở chế độ gạch chân, trong app tự khai là terminal (D13), Return, Tab, Esc hay mũi tên nhấn ngay sau từ đang gạch chân hỏi `markedRange` và `selectedRange`, mỗi thứ một lần trước khi chốt từ, để biết con trỏ có đứng ngay sau từ đó không. Mọi phím khác ở chế độ gạch chân không hỏi gì.
- **Chỉ chờ khi có ích:** khi một lần chờ ⌫ hay chờ phím gõ đè vùng chọn hết hạn mà câu trả lời không đổi lần nào, Dấu thôi chờ ở client đó tới lần kích hoạt sau, ở cả ba ngoại lệ chờ trên. Lần chờ sau phím hay loạt phím di chuyển không tính, vì phím di chuyển có thể không dời con trỏ.

**Vì sao:** `insertText(_:replacementRange:)` cần vị trí của từ trong chữ ô nhận đang giữ (tài liệu Apple của `NSTextInputClient`), mà cộng dồn vị trí thì không biết lúc app tự sửa chữ hay con trỏ đi chỗ khác.

**Vì sao Dấu tự chèn ký tự:** WebKit giữ phím đi thẳng trong một hàng riêng, còn lời gọi của bộ gõ tới trang ngay, nên chỉ khi mọi ký tự đều do bộ gõ gửi thì thứ tự mới đúng ở mọi app. ⌫ vẫn đi thẳng vì ứng dụng Chromium tự xoá cho ⌫ (D32).

**Vì sao ngoại lệ sau ⌫ chưa áp:** WebKit giữ cả ⌫ trong hàng đó, nên khi trang bận, phím ngay sau ⌫ có thể tới trước lúc ⌫ áp. Hạn chờ bằng ngưỡng p99 của D42, vì ở Chrome mọi lần chờ đều hết hạn.

**Vì sao ngoại lệ gõ đè vùng chọn:** Google Docs trên Safari áp sai ký tự bộ gõ chèn khi có vùng chọn, còn phím đi thẳng thì đúng.

**Vì sao ngoại lệ sau phím di chuyển chưa áp:** WebKit giữ cả phím di chuyển trong hàng phím. Khi trang bận, ký tự Dấu chèn ngay sau ⇧⌥← tới trang trước lúc trang tạo vùng chọn, nên ký tự đó nằm sau chữ thay vì thay chữ đã chọn. Hàng đó gửi trang mỗi lần một phím, nên sau một loạt phím, câu trả lời đầu có thể chỉ có vài phím đầu của loạt: sau "Ha Nooij←←←←f", câu trả lời 13 hay 12 thay cho 10 làm dấu rơi vào "Nội" hoặc chữ "f" bị chèn nguyên. Với ← và → không kèm phím bổ trợ, mỗi phím dời con trỏ một ký tự, nên Dấu biết loạt kết thúc ở đâu.

**Vì sao ngoại lệ dò loại ô:** loại ô chỉ lộ ra ở lần hỏi ngay sau một lần thay. Khi từ đầu tiên từ lúc kích hoạt chỉ đổi tại con trỏ, lần thay đầu tiên là lần khôi phục ở Enter hay Tab, mà ở ô chọn rồi gõ lần đó đã xoá từ (D4). Từ không đổi khi kết thúc thì Enter không thay gì, nên Dấu không dò ở từ đó.

**Vì sao ngoại lệ app giữ Return:** "không thấy phím nào" không có nghĩa là chữ không đổi. Hỏi ở đúng các phím mà câu trả lời đổi được kết quả thì gõ đúng ở mọi từ, còn chi phí chỉ có ở app giữ phím và ở đoạn trước Return đầu tiên của mỗi app. Từ tiếng Việt gần như không tốn thêm lần hỏi nào, vì phím đặt dấu vốn đã hỏi.

**Vì sao hỏi ở ⌫ trong từ:** chỉ lúc ⌫ tới, câu trả lời của app mới cho biết ⌫ sẽ xoá gì. Hỏi sau đó thì không phân biệt được app chậm với app đã dùng ⌫ để xoá gợi ý của nó, nên ở trang bận, từ tiếng Anh gõ nhầm rồi ⌫ giữ chữ Telex dở.

**Vì sao chỉ chờ khi có ích:** Chrome trả lời từ bộ đệm không cập nhật trong lúc bộ gõ chặn phím. Vì vậy mọi lần chờ ở Chrome đều hết hạn và chỉ cộng 20 ms vào phím, bằng đúng ngưỡng p99 của D42.

**Xem thêm:** bảng phím nào hỏi gì ở [`Architecture.md`](internal/Architecture.md) mục "Vị trí thay chữ"; số đo ở [`Compatibility.md`](internal/Compatibility.md) mục 5.1, 5.10, 5.13, còn chi phí `selectedRange` theo app ở mục 5 cùng file.

### N4. Không tự đổi cài đặt hệ thống

Dấu không tự ý đổi cài đặt hệ thống của người dùng.

- Dấu chỉ đổi cài đặt hệ thống khi người dùng bấm đúng nút làm việc đó ("Bật Dấu", "Gỡ cài đặt"). Việc đổi luôn có Hoàn tác hoặc xác nhận. Việc bật vẫn do người dùng xác nhận trong hộp thoại của macOS.
- Với mọi thứ khác, Dấu chỉ hướng dẫn hoặc mở đúng màn hình Cài đặt.
- Sau khi bật, Dấu đọc lại trạng thái thật trước khi báo thành công (N5 (Chỉ hứa điều đã kiểm chứng)).
- Việc đi kèm hai nút đó do quyết định nêu: "Bật Dấu" và "Bật lại" xoá bộ đệm danh sách nguồn và thoát System Settings (D37 (Cài bộ gõ)), còn "Gỡ cài đặt" xoá bộ đệm của System Settings sau khi người dùng đã bỏ Dấu khỏi nguồn đầu vào bằng "–" (D16 (Bảo trì và gỡ cài đặt)).
- Dấu không xin quyền Trợ năng (Accessibility), vì thay tại chỗ không cần quyền đó, kể cả ở Chrome, VS Code, Terminal.

### N5. Chỉ hứa điều đã kiểm chứng

Chữ hiển thị cho người dùng phải là lời hứa đã kiểm chứng được.

## Quyết định

### D1. Nền tảng

Dấu chỉ chạy trên macOS, tối thiểu macOS 14, là binary universal (Apple silicon và Intel) và viết bằng Swift trong Xcode. Dấu không làm bản cho Windows, Linux hay web.

- Dấu mới được kiểm trên macOS 27 với máy Apple silicon và trên macOS 15 với máy Intel (cài từ DMG, bật, gõ thử). Beta đầu tiên nói rõ điều đó và không hứa macOS 14 hay macOS 26 tới khi kiểm (N5).

**Vì sao:** Windows có UniKey, Android có Gboard của Google và iOS có bàn phím tiếng Việt của Apple, nên trên các nền tảng đó người dùng ít phải tìm bộ gõ khác. Trên macOS, khoảng hai chục bộ gõ tiếng Việt bên thứ ba ([`CompetitorPrivacy.md`](internal/research/CompetitorPrivacy.md)) cho thấy bộ gõ có sẵn chưa đủ dùng, nên Dấu chỉ làm cho macOS.

### D2. Chuyển Việt/Anh

- Dấu chỉ có **một** input mode, "Tiếng Việt".
- Người dùng gõ tiếng Anh bằng nguồn đầu vào tiếng Anh của macOS (U.S., ABC) và chuyển nguồn bằng phím tắt nguồn đầu vào của macOS.
- Chỉ báo dưới con trỏ do hệ thống hiển thị (N1 (Không làm lại việc hệ thống đã có)).
- Dấu không có phím chuyển riêng, không có thông báo nổi và không phát âm thanh.
- Từ tiếng Anh lẫn trong câu tiếng Việt do D4 xử lý.

**Vì sao:** chế độ tiếng Anh trong Dấu chỉ cho phím đi thẳng, nên trùng bàn phím tiếng Anh của macOS (N1), lại khó tìm và làm mất tiện ích của nguồn macOS như dùng Caps Lock để chuyển.

### D3. Không macro, chỉ Unicode dựng sẵn

Dấu không làm macro (macOS đã có Thay thế văn bản), bảng mã cũ (TCVN3, VNI-Windows…) hay công cụ chuyển mã (N1). Dấu chỉ xuất Unicode dựng sẵn (NFC).

### D4. Từ nước ngoài

Dấu dùng một quy tắc duy nhất cho từ nước ngoài.

- Khi kết thúc từ, từ không phải âm tiết tiếng Việt hợp lệ (D31 (Âm tiết tiếng Việt hợp lệ)) được khôi phục đúng như phím đã gõ ("windows").
- Từ vừa là tiếng Anh vừa là tiếng Việt hợp lệ thì tiếng Việt thắng ("car" → "cả"). Muốn giữ chữ gốc thì gõ đúp phím dấu theo chuẩn Telex ("carr" → "car").
- Dấu không dùng từ điển tiếng Anh.
- **Ranh giới từ:** mọi ký tự kết thúc từ có in ra (Space, Enter, Tab và **mọi** dấu câu, ký hiệu, kể cả `! ? ( ) "`) kích hoạt kiểm tra và khôi phục như nhau, trừ Enter và Tab ở ô chọn rồi gõ (ý dưới).
- **Ranh giới từ không tới bộ gõ:** có app tự chạy Return hay Tab mà không đưa phím cho bộ gõ, như Zed, và không API công khai nào của Apple báo điều đó. Vì vậy Dấu coi từ đang giữ là phỏng đoán cần kiểm bằng vị trí con trỏ. Khi app chưa từng đưa Return hay Tab cho bộ gõ, Dấu hỏi con trỏ ở mọi phím mà chữ sẽ khác nếu một từ mới đã bắt đầu sau lần app trả lời trước (N3 (Ít lời gọi vào ứng dụng đích)). App đã đưa một trong hai phím thì Dấu thôi hỏi thêm và chỉ dựa vào các lần hỏi vốn có. App từng bị thấy giữ phím lại thì vẫn được hỏi cho tới khi nó đưa ba phím như vậy liên tiếp mà không bị thấy giữ thêm phím nào, vì khoảng trắng Dấu thấy có thể do app tự chèn. Dấu nhớ điều này theo bundle ID tới khi tiến trình bộ gõ thoát, học từ chính app chứ không theo danh sách tên (D5 (Quy tắc theo ứng dụng)). Khi chữ đọc được ở phím hiện tại cho thấy ngay sau chữ Dấu đang giữ là khoảng trắng hay xuống dòng mà Dấu không gõ, rồi tới đúng các chữ Dấu đã gõ tại con trỏ từ lần app trả lời trước, Dấu kết thúc từ đó như khi nhận được phím ấy, kể cả khôi phục. Nhiều ranh giới bị lỡ liên tiếp thì mỗi từ giữa chúng cũng kết thúc như vậy ("anh↩anh↩quas" ra ba dòng, dòng cuối là "quá"). Sau đó Dấu xử lý các phím sau ranh giới cùng phím hiện tại như một từ mới ("Sunrise↩tooi" ra "Sunrise", xuống dòng, "tôi"). Cả hai việc đi chung một lần `insertText`. Từ trước ranh giới dài quá mức engine theo dõi (D33 (Độ dài từ)) giữ nguyên chữ đang hiện ("management↩tooi" ra "management", xuống dòng, "tôi"). Ở phím không gõ chữ (N3), phím tắt và lúc ⌘ nhấn xuống, khi từ đang giữ sẽ đổi nếu kết thúc, Dấu hỏi con trỏ một lần (N3). Ở app chưa đưa hay từng giữ Return, Dấu làm như vậy cả ở ⌫, cú bấm chuột mà client của từ đang gõ báo và lúc ⌃ nhấn xuống mà ⌘ không đang giữ. ⌫ cần việc này vì nó có thể xoá chính ranh giới đó, và sau đó chữ trong app không còn cho thấy từ đã kết thúc ("Sunrise↩⌫␣" ra "Sunrise␣"). Khi giữa con trỏ và chữ Dấu vừa gõ chỉ có khoảng trắng, ⌫ xoá khoảng trắng đó chứ không xoá chữ nào, nên từ kết thúc như khi Dấu thấy Return và phím sau thêm dấu cho từ đó theo D20 ("to↩⌫is" ra "tói", "tooi␣↩⌫⌫s" ra "tối"). Câu trả lời ở sau vị trí Dấu theo dõi thì Dấu đọc chữ một lần, và nếu thấy ranh giới như trên thì Dấu kết thúc từ trước ranh giới rồi mới để phím đi ("Sunrise↩←" và "Sunrise↩" rồi ⌘S giữ "Sunrise"). Dấu làm việc này ngay lúc ⌘ nhấn xuống, vì app như Zed chạy ⌘S mà không đưa phím S cho bộ gõ. Khi thấy ranh giới ở lúc ⌘ hay ⌃ nhấn xuống, chữ đã gõ sau ranh giới vẫn là từ đang gõ. Từ lúc ⌘ nhấn xuống tới khi ⌘ nhả ra Dấu không tìm ranh giới nữa, vì khoảng trắng mới có thể do phím tắt chèn vào (⌘V). Khoảng trắng có sẵn sau từ mà con trỏ vừa đi qua, khi bộ gõ không thấy thao tác dời con trỏ, đọc ra giống hệt một Return bị lỡ, nên từ cũng được khôi phục như ở dấu cách. Ký tự khác khoảng trắng và xuống dòng không tính là ranh giới bị lỡ, vì chúng tới bộ gõ như phím thường. Ngoại lệ là chữ app viết tiếp ngay sau dấu xuống dòng để mở dòng mới, như "// " của ghi chú hay "- " của danh sách: khi chữ đó kết thúc bằng một ký tự không thuộc từ nào, cả khoảng từ dấu xuống dòng là một ranh giới ("// program↩tooi" ra "// program", xuống dòng, "// tôi").
- **Ô chọn rồi gõ:** ở ô áp chữ thay bằng cách chọn vùng thay rồi mới gõ chữ mới, Enter (cả Return lẫn Enter của bàn phím số) và Tab không khôi phục. Từ giữ nguyên chữ đang hiện và phím tới ứng dụng như thường. Dấu cách và dấu câu vẫn khôi phục. Dấu nhận ra ô này khi `selectedRange` ngay sau lần thay trả đúng vùng vừa thay (N3), không theo tên ứng dụng (D5 (Quy tắc theo ứng dụng)). Ô chưa nhận ra thì khôi phục như mọi ô. Để lần hỏi đó có trước Enter hay Tab cả khi từ chỉ đổi tại con trỏ, như "w" đầu từ thành "ư" ở Telex, Dấu gửi phím chữ đầu tiên sau đó mà từ sẽ đổi nếu kết thúc ngay thành một lần thay (N3, ý "Ngoại lệ dò loại ô"). Vì vậy "windows" gõ ngay sau lúc kích hoạt vẫn giữ "ưindows" ở ô chọn rồi gõ. Hệ quả đã chấp nhận: từ một chữ cái mà gõ tắt (D21) đổi khi kết thúc ("j" thành "gi") không có đơn vị nào trước phím để thay. Khi đó là từ đầu tiên từ lúc kích hoạt, ô chọn rồi gõ vẫn xoá từ ở Enter hay Tab.
- **Khi app đòi chốt từ:** có app giữ một phím cho mình, không đưa phím đó cho bộ gõ mà đòi bộ gõ chốt từ đang gõ (`commitComposition`), như Sublime Text với Tab. Khi con trỏ còn ngay sau từ hay chỉ cách từ bằng khoảng trắng (dấu cách, Tab, xuống dòng), Dấu kết thúc từ như ở dấu cách; ngoài ra Dấu chỉ reset. Dấu chờ 30 ms trước khi xét, vì app cũng đòi chốt từ khi đổi ô nhập, ứng dụng hay nguồn đầu vào, và khi đó `deactivateServer` tới trong lúc chờ và reset từ. Phím hay cú bấm tới trong lúc chờ cũng chỉ reset. Ở ô chọn rồi gõ, ở ô chỉ giữ từ trước con trỏ (D11 (Kiểm tra ngữ cảnh)) và ở chế độ gạch chân (D13 (Gạch chân là đường lui cuối cùng)), lời đòi chốt từ chỉ reset. Nếu `deactivateServer` tới sau 30 ms thì từ được khôi phục như ở dấu cách, và vì con trỏ đã được kiểm nên chữ không bị thay sai chỗ.
- Mũi tên, Esc, click chuột (kể cả cú bấm app không báo, D11), tổ hợp có ⌘, ⌃ hoặc ⌥, cùng việc đổi cài đặt, nguồn đầu vào, ô nhập hay ứng dụng giữa chừng một từ chỉ reset bộ đệm, **không** khôi phục, trừ trường hợp ở ý "Khi app đòi chốt từ" và ý "Ranh giới từ không tới bộ gõ".
- **Mốc khôi phục:** "đúng như phím đã gõ" tính từ mốc gần nhất. Mặc định mốc là đầu từ. Sau gõ đúp (D26 (Gõ đúp phím dấu)) hoặc khi từ được đọc từ ứng dụng (D20), mốc là chữ đang hiển thị lúc đó, cộng các phím gõ sau ("tesst␣" → "test␣"). Backspace bỏ phím của chữ bị xoá khỏi các phím đã gõ và chỉ dời mốc trong trường hợp D32 (Backspace) nêu ("withq⌫␣" → "with␣"). Ngoại lệ: chữ đã nhớ của từ vừa khôi phục sau gõ đúp, và từ để nguyên như đã gõ khi ⌫ lùi vào rồi gõ lại chữ vừa xoá, tính lại từ phím của từ đó (D20, ý "Từ D4 vừa khôi phục sau gõ đúp" và ý "Gõ lại chữ vừa xoá").
  - Khi chữ khôi phục từ mốc do gõ đúp vẫn còn dấu tiếng Việt (dấu thanh, mũ, móc, trăng hay đ), lần gõ đúp đó không đưa được chữ gốc ra. Dấu bỏ mốc đó và khôi phục từ mốc trước nó ("monsoon␣" → "monsoon␣", "worry␣" → "worry␣"; "tesst␣" vẫn ra "test␣"). Mốc do đọc từ ứng dụng hay do Backspace dời không bị bỏ.

**Giới hạn đã biết — tự sửa chính tả của macOS:** trên macOS 27.2 (bản đã đo), ở app bật tự sửa chính tả, hệ thống có thể sửa chữ vừa gõ sau dấu cách, với mọi bộ gõ, kể cả chữ Dấu đã trả đúng và chữ cái đứng một mình ("carr" → "car" rồi thành "cả"). Dấu không tắt tự sửa (N4 (Không tự đổi cài đặt hệ thống)), không chặn hệ thống thêm dấu cho từ gõ không dấu và không đoán từ người gõ định viết. Người gõ quay lại thêm dấu thì tính trên chữ đang hiện (D20, ý "Từ hệ thống vừa sửa"). Người dùng hoàn tác bằng ⌘Z hoặc bấm vào chữ bị sửa.

**Vì sao:** từ điển tiếng Anh chỉ có tác dụng ở nhóm từ trùng, mà ở đó lại làm hỏng các từ tiếng Việt rất phổ biến như "cả", "sẽ". Mũi tên, click và tổ hợp phím không khôi phục vì con trỏ có thể đã đi chỗ khác, nên khôi phục theo bộ đệm dễ thay sai vùng. Ở ô chọn rồi gõ, Enter hay Tab tới ứng dụng sau lúc vùng thay được chọn và trước chữ thay, nên lệnh của phím chạy trên vùng chọn và xoá từ; không khôi phục thì không mất chữ. Không lời gọi nào trong chính phím Enter cứu được từ ở ô chưa nhận ra: JetBrains Runtime biến chữ thay thành ký tự của chính phím Enter, lệnh Enter chạy trên vùng chọn trước, rồi IntelliJ bỏ các ký tự đó. Vì thế Dấu phải biết loại ô trước Enter. Zed đưa phím mang ký tự điều khiển (Return, Tab) cho bảng phím tắt của nó trước bộ gõ khi ô không có chữ đánh dấu, nên Dấu chỉ thấy ranh giới đó qua chữ đọc được. Khi app đòi chốt từ, con trỏ lúc đổi ô hay đổi nguồn vẫn ngay sau từ như lúc app giữ phím Tab, nên chỉ việc `deactivateServer` có tới hay không mới tách được hai trường hợp. Trong 166 lần đòi chốt từ có `deactivateServer` theo sau mà log đã ghi, lâu nhất là 13,7 ms, nên 30 ms đủ chờ mà vẫn ngắn hơn khoảng cách giữa hai phím ở nhịp người gõ ([`Compatibility.md`](internal/Compatibility.md) mục 5.13).

**Xem thêm:** các ca tự sửa ở [`Compatibility.md`](internal/Compatibility.md) mục 6.1; Return và Tab không tới bộ gõ ở mục 5.13 cùng file.

### D5. Quy tắc theo ứng dụng

- Quy tắc riêng của một app chỉ quy định có hay không gạch chân khi gõ trong app đó (D13). Quy tắc này luôn áp dụng.
- Dấu **không** tự đổi Việt/Anh theo app và không có "Nhớ chế độ theo từng ứng dụng".
- Nhớ nguồn đầu vào theo từng cửa sổ thuộc về tuỳ chọn "Tự động chuyển sang nguồn đầu vào của tài liệu" của macOS (N1). Cài đặt của Dấu không hiện tuỳ chọn đó.

**Vì sao:** Dấu chỉ có một input mode (D2 (Chuyển Việt/Anh)), nên đổi sang U.S. cần `TISSelectInputSource` mà chưa chứng minh được là đổi bộ gõ của ô đang gõ. Khi U.S. đang bật, Dấu cũng không nhận sự kiện nào để đổi lại.

### D6. Phát hành

Dấu phát hành theo GPLv3, dạng DMG trên GitHub Releases. Dấu không có trên Mac App Store.

- **Ký:** bản phát hành ký Developer ID và notarize, cùng một quy trình trên CI. Tài khoản Apple Developer Program đăng ký dưới dạng cá nhân. codefastlabs là tên mà người bảo trì dùng cho các dự án của mình, không phải một tổ chức riêng.
  - Bản chính thức chỉ quảng bá từ một beta đã ký Developer ID và notarize, nên tệp người dùng Beta đã thử là tệp người dùng kênh Chính thức nhận.
  - Các beta tới `v0.1.0-beta.3` ra trước khi có tài khoản, ký bằng chứng chỉ Apple Development của Personal Team `M58DANM3ZP` và không notarize.
- **Homebrew:** từ beta đầu tiên, cask `dau` (`auto_updates true`) nằm trong tap riêng `codefastlabs/homebrew-tap`. Lệnh cài là `brew install --cask codefastlabs/tap/dau`.
- **Cask và nút "Tải về" theo bản nào:** cả hai theo giai đoạn, như kênh mặc định (D7 (Cập nhật và loại bản dựng)). Chưa có bản chính thức thì chúng trỏ vào beta mới nhất đã công bố; đã có thì chỉ trỏ vào bản chính thức. Cask chỉ quyết định bản cài lần đầu, vì Sparkle nâng bản chứ không phải `brew upgrade`.
- Khi repo đạt ngưỡng nổi bật của Homebrew, cask được gửi vào `homebrew/cask` với tên `dau`, còn tap riêng xoá cask và khai nó trong `tap_migrations.json` ([cách Homebrew chuyển gói](https://docs.brew.sh/Migrating-A-Formula-To-A-Tap)).

**Hệ quả đã chấp nhận:** người cài một beta tới `v0.1.0-beta.3` qua một bước Gatekeeper lần đầu; Sparkle nâng các bản đó lên bản đã notarize. Chữ ký mang họ tên của người bảo trì chứ không mang tên codefastlabs, vì Apple chỉ cho chữ ký mang tên tổ chức khi tài khoản đăng ký dạng tổ chức (cần pháp nhân và mã D-U-N-S).

**Vì sao:** bản ký Developer ID và notarize mở được ngay sau khi tải về. Beta đầu tiên ra trước khi có tài khoản để người dùng thử sớm, vì Personal Team miễn phí đã đủ cho App Group (D24 (Tên và định danh)) và kiểm chữ ký bộ gõ (D37), còn Sparkle tin bản cập nhật nhờ chữ ký EdDSA. Apple không phân phối input method qua Mac App Store. `homebrew/cask` chỉ nhận repo đạt [ngưỡng nổi bật](https://docs.brew.sh/Package-Acceptance-Policy#notability).

### D7. Cập nhật và loại bản dựng

- Sparkle 2 nằm trong app chủ, appcast ký EdDSA ở `https://dau.codefastlabs.com/appcast.xml`, với hai kênh Beta và Chính thức. Phát hành theo đợt làm sau bản chính thức đầu tiên.
- Chỉ bản phát hành có URL appcast và khoá công khai EdDSA, nên chỉ bản phát hành kiểm tra và cài bản mới. Sparkle không chạy trong bản phát triển, nên không bao giờ thay bản phát triển bằng bản phát hành.
- **Kênh:** người dùng chọn kênh ở trang Cập nhật & hỗ trợ. Không có cask Homebrew riêng cho Beta (D6 (Phát hành)).
  - Kênh mặc định theo giai đoạn lúc cài, là Beta khi appcast chưa có bản chính thức và Chính thức khi đã có. App ghi kênh ở lần tải appcast thành công đầu tiên, sau đó chỉ người dùng đổi được. Bản chính thức ra đời không chuyển kênh của ai.
  - Khi appcast chưa có bản chính thức, lựa chọn Chính thức hiện nhưng bị tắt, kèm dòng giải thích. App biết điều đó bằng cách đọc appcast lúc chạy, không bằng cờ build.
  - Trong appcast, mục beta gắn kênh `beta` của Sparkle; mục không gắn kênh là bản chính thức, kênh nào cũng thấy. Quảng bá beta cuối là bỏ thẻ kênh khỏi mục của nó.
  - Người rời kênh Beta giữ bản đang chạy tới khi có bản chính thức với số build cao hơn, vì Sparkle không hạ bản.
- Danh sách ứng dụng tương thích đi kèm app, đổi theo bản cập nhật app và không tải riêng.
- **Cửa sổ của Sparkle:** thông báo, tải và cài bản mới dùng cửa sổ chuẩn của Sparkle, có tiếng Việt và tiếng Anh (D41 (Ngôn ngữ giao diện)). Phần cập nhật của trang Cập nhật & hỗ trợ chỉ có nút "Kiểm tra bản mới…", giờ kiểm tra lần cuối, công tắc "Tự động kiểm tra bản mới" và hàng chọn kênh. Menu Dấu của app cũng có mục "Kiểm tra bản mới…".
- **Khi nào kiểm tra:** Dấu.app thoát khi đóng cửa sổ cuối, nên app chỉ kiểm tra khi mở Dấu, tối đa mỗi ngày một lần. Kiểm tra cả khi Dấu không mở là việc chưa gắn mốc.
- **Không cài ngầm:** app luôn hỏi trước khi cài. Cài xong, Sparkle mở lại Dấu và bản chủ vừa mở thay bộ gõ đã cài, lúc người dùng đang ở Dấu chứ không gõ ở app khác (D37, ý "Thay bộ gõ đã cài").
- **Loại bản dựng:** Dấu có đúng bốn loại bản dựng.
  - **Bản phát triển Debug** dùng để chẩn đoán và chỉ có trên máy người dựng từ mã nguồn. Bản này có log chẩn đoán mà bản Release không có (D8 (Không telemetry)).
  - **Bản phát triển Release** dùng để thử mã mới như bản thật. Loại này gồm bản Release tự dựng từ mã nguồn, bản fork và bản Nightly nếu có. Bản Nightly do CI dựng và chỉ phát qua GitHub, không qua Sparkle.
  - **Bản beta** là bản phát hành chỉ tới kênh Beta.
  - **Bản chính thức** là bản phát hành tới cả hai kênh.
  - **Bản phát hành** là bản quy trình phát hành trên CI dựng ở cấu hình Release với cờ build chính thức, ký Developer ID, notarize (D6) và công bố trên GitHub Releases. Mọi bản khác là **bản phát triển** và không có kênh. Chữ ký phân biệt hai nhóm: bản phát hành ký Developer ID, còn bản phát triển ký Apple Development của team người dựng (D24 (Tên và định danh)). Các beta tới `v0.1.0-beta.3` ký Apple Development (D6), nên với chúng thì cờ build phân biệt hai nhóm (biểu tượng và URL appcast, D25).
  - **Bản Debug** và **bản Release** là cấu hình build của Xcode. "Release" không có nghĩa là bản phát hành.
- **Đổi chứng chỉ ký** (D6): Sparkle nhận bản mới theo chữ ký EdDSA, nên bản ký Developer ID cập nhật được máy đang chạy beta ký Apple Development (tới `v0.1.0-beta.3`). Tài khoản Developer ID mang cùng Team ID với Personal Team (D24 (Tên và định danh)), nên App Group, cài đặt và phép kiểm chữ ký bộ gõ (D37 (Cài bộ gõ)) như nhau với cả hai chứng chỉ. macOS giữ trạng thái bật và chọn của bộ gõ khi bản cài đổi chứng chỉ. Bản ký Developer ID dùng App Group không hiện hộp thoại.
- Quay về bản trước (D19 (Quay về bản trước)) làm sau bản chính thức đầu tiên.
- **Số phiên bản** theo cách Apple đánh số:
  - Số hiển thị (`CFBundleShortVersionString`) gồm ba số nguyên như "1.3.0", không có chữ beta. Mọi beta của một phiên bản và bản chính thức của nó cùng một số hiển thị.
  - `CFBundleVersion` là số build tăng dần, mỗi bản dựng một số. Sparkle so sánh bản bằng số này.
  - Chữ "beta" chỉ nằm ngoài tệp nhị phân, ở tag git (`v1.3.0-beta.2`), bản pre-release trên GitHub và appcast. Trong app và cửa sổ của Sparkle, các beta phân biệt bằng số build trong ngoặc (D25 (Nhận diện)).
  - **Bản chính thức là tệp nhị phân của bản beta cuối, giữ nguyên, không dựng lại.** Tag `v1.3.0` đặt vào đúng commit của beta cuối. Muốn sửa gì sau beta cuối thì phát thêm một beta.
  - Beta đầu tiên là tag `v0.1.0-beta.1`, số hiển thị "0.1.0".
- Tính năng mới có thể nằm sau công tắc "Thử nghiệm" trong bản chính thức như một cài đặt cục bộ. Tính năng đó được kiểm chéo với các tính năng cùng tác động lên một đầu vào như mọi tính năng khác.
- Dấu không phát hành dần theo số liệu, không có cờ tính năng điều khiển từ xa và không dùng TestFlight.

**Hệ quả đã chấp nhận:** nếu người dùng chọn cài rồi thoát Dấu (⌘Q) trước khi cài xong, Sparkle cài lúc thoát mà không mở lại Dấu. Bộ gõ cũ chạy tới lần mở Dấu sau. Dấu không thêm mã cho trường hợp này.

**Vì sao:** phát hành dần và cờ điều khiển từ xa cần số liệu từ máy người dùng (D8), nên Dấu dựa vào người dùng Beta và báo lỗi. Bản chính thức là nguyên tệp của beta cuối để mọi người nhận đúng tệp người dùng Beta đã chạy, vì dựng lại từ cùng commit chưa chắc ra cùng tệp.

### D8. Không telemetry

- Dấu không có telemetry. Báo lỗi chỉ đi qua GitHub issue điền sẵn, người dùng xem lại trước khi gửi. Không có đường email, vì Dấu chưa có địa chỉ nhận báo lỗi.
- Dấu không bao giờ gửi nội dung người dùng đã gõ.
- Log chẩn đoán dùng `os.Logger` và nằm trên máy.
- Bản Release không ghi gì theo từng phím, kể cả bản ghi không có chữ. Nhật ký từng phím chỉ có ở bản Debug và chỉ bật bằng khoá `DauPerfLog`.
- Log của bộ gõ ở bản Release không ghi app nào đang gõ hay gõ lúc nào, kể cả bundle ID theo từng lần kích hoạt và kể cả ở mức riêng tư (`.private`). Đường dẫn ghi ở mức riêng tư. Log chỉ ghi sự kiện của chính Dấu (khởi chạy, thoát, nạp cài đặt, mở app chủ) và lỗi của chính Dấu.
- Lỗi của chính Dấu ghi ở cả bản Release. Lỗi có thể lặp ở mỗi phím hay mỗi lần kích hoạt chỉ ghi một lần mỗi tiến trình, để giờ của dòng log không thành giờ gõ.

**Vì sao:** giờ và app của từng phím hay từng lần kích hoạt là siêu dữ liệu về cách gõ. Giá trị công khai trong log thì tiến trình nào chạy dưới tài khoản admin cũng đọc được, không cần quyền Theo dõi đầu vào. Mức riêng tư che được tên app nhưng không che được giờ của dòng log.

**Xem thêm:** [`DiagnosticLogging.md`](internal/research/DiagnosticLogging.md) mục 1.3.

### D9. Giao diện

- Giao diện theo macOS hiện hành (mockup vẽ theo macOS 27). App dùng control hệ thống qua SwiftUI, cửa sổ Cài đặt có sidebar và không tự vẽ control (N1).
- **Chuẩn đối chiếu:** app dùng thành phần của macOS với thông số mặc định. Khi mockup và macOS khác nhau về bố cục, khoảng cách, cỡ chữ hay hình dáng control thì theo **System Settings của macOS hiện hành**. Mockup quy định nội dung (mục nào, chữ gì, thứ tự, icon, màu hệ thống). App không chỉnh thông số của thành phần hệ thống để khớp pixel mockup.
- Mọi thay đổi giao diện sửa artboard trên canvas trước. Artboard được duyệt rồi mới sửa mã. Mã xong thì đối chiếu lại với artboard.
- **Màu:** app chỉ dùng màu hệ thống, không dùng mã hex, không có ngoại lệ. Ô icon sidebar dùng `systemBlue/systemPurple/systemOrange/systemGreen`, glyph trắng đặc. Nhãn "Mới" có nền `accentColor`. Banner "Dấu chưa được bật" dùng cam hệ thống.
- Nút mở/thu "Nâng cao" được phép ghép từ nút hệ thống và chevron.
- **Vỏ cửa sổ Cài đặt:** cửa sổ không có cụm Lùi/Tiến. Thanh công cụ cao như nhau trên mọi trang, kể cả trang không có nút. Tiêu đề trang là `navigationTitle` của hệ thống; app không tự vẽ tiêu đề và không ẩn tiêu đề cửa sổ qua `NSWindow`.
- **Sidebar cố định như System Settings:** sidebar có độ rộng cố định, không kéo rộng hẹp, không thu gọn được và không có lệnh "Show/Hide Sidebar" (⌃⌘S). Con trỏ ở đường chia là mũi tên thường. Sidebar dựng bằng `NSSplitViewController` của chính app, chỉ dùng thuộc tính có tài liệu Apple, không với vào cấu trúc bên trong của SwiftUI.

**Hệ quả đã chấp nhận:** ô tìm và hàng đầu của sidebar lệch System Settings 1–2 pt vì dùng lề chuẩn. Trên macOS 14 và 15 (chưa kiểm giao diện ở đó), thanh công cụ co lại ở trang không có nút, vì mục khoảng trống của hệ thống chỉ có từ macOS 26; app không thêm view giả để che.

**Vì sao:** chỉnh thông số cho khớp mockup vừa trái N1 vừa dễ vỡ khi macOS đổi. App chỉ tự ghép ở chỗ System Settings hay SwiftUI không có thành phần tương ứng, như hàng mở/thu và API khoá sidebar.

**Xem thêm:** số đo ở [`SystemSettingsReference.md`](internal/research/SystemSettingsReference.md) và `scripts/selftest/settings-window/Reference.swift`; API ở [`SwiftUIWindowAPI.md`](internal/research/SwiftUIWindowAPI.md); cách dựng ở [`Architecture.md`](internal/Architecture.md) mục "Cửa sổ Cài đặt".

### D10. Engine tự viết

Engine do Dấu tự viết bằng Swift thuần (struct, hàm thuần, không Foundation).

- OpenKey chỉ là tài liệu tham khảo. Người phát triển đọc mã nguồn OpenKey để hiểu tính năng và ca biên, rồi ghi vào `docs/internal/research/OpenKeyNotes.md`. Dấu không nhúng mã OpenKey và không dùng kết quả chạy OpenKey làm đáp án test.
- Dấu không dùng UniKey.

### D11. Kiểm tra ngữ cảnh

- Engine tự theo dõi trạng thái trong bộ nhớ. Ở mỗi phím có thay chữ, Dấu hỏi `selectedRange` một lần để lấy vị trí con trỏ trong chữ ô nhận đang giữ (N3 (Ít lời gọi vào ứng dụng đích)), thường tính từ đầu văn bản hay đầu dòng.
- Khi vị trí khác dự đoán (app tự sửa chữ hoặc con trỏ đã đi chỗ khác), Dấu reset bộ đệm và không thay chữ, trừ các trường hợp dưới đây.
- **Vùng thay còn chọn:** có app, như Blink, báo vùng thay thành một vùng chọn trong lúc đang áp dở một thao tác. Câu trả lời là vùng chọn trùng vùng thay của một thao tác Dấu đã gửi, trong giới hạn chậm, thì Dấu coi là vị trí con trỏ trước thao tác ấy. Dấu xét ý này trước mọi cách hiểu khác của vùng chọn, gồm ý "Gợi ý tự hoàn thành" và ý "Ngoại lệ gõ đè vùng chọn" của N3.
- **Gợi ý tự hoàn thành:** khi Dấu đang giữ một từ, vùng bôi đen bắt đầu đúng chỗ con trỏ là gợi ý tự hoàn thành của app (thanh địa chỉ của trình duyệt). Dấu thay cả từ lẫn phần gợi ý, như phím thường gõ đè vùng chọn.
- **Dựng lại khi lệch:** nếu app cho đọc chữ, Dấu đọc từ ngay trước con trỏ. Khi chữ đọc được cho thấy một ranh giới từ không tới bộ gõ, Dấu làm theo D4 (ý "Ranh giới từ không tới bộ gõ"). Ngoài trường hợp đó, Dấu dựng lại bộ đệm từ chữ thật rồi xử lý phím, khi phím trước cách ít nhất 50 ms hoặc khi từ trước vị trí app trả kết thúc bằng mọi ký tự Dấu đã chèn tại con trỏ từ lần app trả lời trước, tối thiểu hai ký tự. Không có điều kiện nào trong hai điều kiện đó thì phím vào như phím đầu của một từ mới. Không đọc được hoặc không có từ thì Dấu reset.
- **App trả lời chậm:** Dấu tự theo dõi vị trí con trỏ qua các từ, cùng các thao tác và chữ nó vừa gõ. Ở phím có thay chữ mà `selectedRange` khác vị trí đó, ở mọi tốc độ gõ, Dấu đọc chữ trước con trỏ một lần. Nếu chữ đó chứng minh app chỉ chưa áp vài thao tác vừa gõ (số thao tác được chậm có giới hạn), Dấu thay ở vị trí nó theo dõi thay vì tin chữ cũ app trả. Lần đọc của D20 (Thêm dấu cho từ đã gõ) và của ý "Từ đã hết hợp lệ" dùng phép chứng minh này, mỗi lần đọc có giới hạn chậm riêng ([`Architecture.md`](internal/Architecture.md) mục "App trả lời chậm"). Các bất biến:
  - Vùng thay luôn kết thúc ở vị trí Dấu theo dõi, theo hệ vị trí đang dùng.
  - Vị trí app trả mà có thể là vị trí cũ thì không ghi đè vị trí Dấu theo dõi.
  - Không chứng minh được và đang ở giữa từ thì Dấu làm như "Dựng lại khi lệch", trừ ý về loạt phím dồn ở dưới. Ở lần thay đầu của một từ, khi app chậm trong giới hạn và trước vị trí app trả không có đủ cả từ, Dấu vẫn thay ở vị trí nó theo dõi.
  - Ở đầu văn bản, khi mọi chữ trước con trỏ là chữ Dấu vừa gõ và phím thuộc cùng loạt phím dồn, Dấu coi là app chậm mà không cần chữ của app để so. Sau một quãng nghỉ thì luật này không áp dụng.
  - Trong một loạt phím dồn, khi Dấu đã quên bớt các thao tác cũ (lịch sử có giới hạn) và câu trả lời lùi về trước mọi thao tác Dấu còn nhớ, Dấu vẫn thay ở vị trí nó theo dõi, trừ khi chữ trước câu trả lời kết thúc bằng trọn từ đang gõ. Còn đủ lịch sử mà chữ của app trái với các thao tác Dấu đã gửi thì câu trả lời của app vẫn đứng, như ở ô bỏ qua vùng thay (D43). Câu trả lời và chữ trước nó giống hệt lần vừa chứng minh là chậm thì Dấu không chứng minh lại. Hệ quả đã chấp nhận: ở phím đầu sau một quãng nghỉ, khi app vẫn chậm hơn số thao tác được chậm, Dấu tin câu trả lời cũ.
  - Dấu chỉ xét app chậm ở ô có thể chậm, và nhận ra loại ô qua các thuộc tính mà ô khai cho chữ đánh dấu, không theo tên ứng dụng (D5 (Quy tắc theo ứng dụng)). Ô chữ của AppKit áp từng phím trước khi phím sau tới bộ gõ, nên câu trả lời của nó luôn đúng lúc. Trang của WebKit áp mọi chữ Dấu chèn trước khi trả lời, trừ ở hai phím đầu của một Safari vừa mở ([`LateAnswerFixes.md`](internal/research/LateAnswerFixes.md) mục 5.5). Phím mà trang tự xử lý (⌫, Return, phím di chuyển, phím tắt) thì có thể còn chờ trong hàng. Trong các phím đó, Dấu chỉ còn theo dõi vị trí qua ⌫, nên ở WebKit, câu trả lời chậm mà khác vị trí Dấu theo dõi chỉ có thể tới ngay sau ⌫, với con trỏ ở sau vị trí đó. Ô chữ của app Mac Catalyst, như ô soạn tin của Tin nhắn, xét theo cùng cách với WebKit. Ba loại ô này là nơi macOS tự sửa chính tả ("Trangg" thành "Trang"), và trong các ô đã đo, chỉ chúng khai phương án chữ cho chữ đánh dấu. Vì vậy, ngoài trường hợp ⌫ đó, câu trả lời khác chỗ Dấu theo dõi là chữ hay vùng chọn đã đổi thật, và ở ô cho đọc chữ thì chữ của app quyết định. Từ đang gõ còn đủ ngay trước chỗ app trả thì gõ tiếp ở đó và không mất phím nào. Chữ cần thay không còn ở đó thì Dấu không thay nhầm chữ đứng trước: Dấu dựng lại từ (ý "Dựng lại khi lệch"), còn khi có vùng chọn thì phím gõ đè vùng đó và bắt đầu từ mới.
  - Hệ quả đã chấp nhận: ở app tự xử lý ⌫ hay ← mà không đưa phím đó cho bộ gõ, như Terminal của macOS, chữ còn lại sau phím đó có thể khớp một trạng thái cũ của các thao tác Dấu đã gửi. Phép chứng minh khi đó qua, và chữ đã xoá hiện lại.
- **⌫ trong từ:** ⌫ đi thẳng tới app (D32 (Backspace)), và app có thể dùng nó để xoá thứ nó tự thêm sau từ, như một gợi ý tự hoàn thành hay dấu xuống dòng của một Return bị giữ (D4, ý "Ranh giới từ không tới bộ gõ"). Khi đó chữ của từ còn nguyên, và app trả lời giống hệt một app chưa áp ⌫. Vì vậy Dấu hỏi vị trí con trỏ ngay khi ⌫ tới giữa từ, trước khi app xử lý phím đó, rồi hỏi lại một lần ở phím đầu tiên cần biết ⌫ đã xoá gì.
  - Khi ⌫ tới, vùng chọn bắt đầu ngay sau từ là gợi ý của app: ⌫ chỉ xoá gợi ý đó, nên từ giữ nguyên như khi chưa có ⌫. Khi Dấu chưa theo dõi vị trí con trỏ thì chữ đọc được trước vùng chọn phải kết thúc bằng từ, vì vùng chọn có thể là chính từ đó. Con trỏ đứng ở vị trí Dấu theo dõi mà không có vùng chọn thì ⌫ xoá chữ cuối của từ. Câu trả lời khác thì chưa rõ ⌫ xoá gì, trừ khi chữ đọc được cho thấy ⌫ xoá khoảng trắng của một Return bị giữ (D4, ý "Ranh giới từ không tới bộ gõ").
  - Dấu hỏi lại ở phím đầu tiên mà các phím còn lại của từ làm chữ ra khác so với khi từ chỉ có chữ đang hiện, và ở phím ngay sau ⌫ rút lại phím đầu (D20, ý "Gõ lại chữ vừa xoá"). Phím thay chữ vốn đã hỏi thì dùng chung câu trả lời. ⌫ được xác nhận khi app trả đúng vị trí Dấu theo dõi, khi chữ đọc được cho thấy từ đang gõ đứng ngay trước con trỏ hay ngay trước một ranh giới từ bị lỡ, hoặc khi app còn chậm. Không xác nhận được thì từ đi tiếp từ chữ đang hiện, như một từ đọc từ ứng dụng (D32, ý "Khi không còn phím để dựa"), và phím đ gõ tiếp vào chữ viết tắt (D31) thì được chèn nguyên.
  - App còn chậm trong hai trường hợp. Một là lúc ⌫ tới con trỏ đã đứng đúng chỗ, và chữ đọc được chỉ thiếu những gì gõ từ ⌫ đó trở đi. Hai là ở phím ngay sau ⌫, app trả đúng câu trả lời lúc ⌫ tới và chữ trước nó là chữ của một lúc trước, vì app đã áp ⌫ thì trả lời khác. Sau một quãng nghỉ từ 0,3 giây trở lên, Dấu coi app đã áp mọi phím gõ trước đó, vì trang bận tới 300:1000 không giữ phím lâu hơn thế. Chữ cũ hiện ra sau quãng nghỉ đó là chữ đã đổi, như khi người dùng bấm chuột hay hoàn tác bằng menu mà app không báo. Trang dừng lâu hơn thì có giữ phím qua quãng nghỉ ([`LateAnswerFixes.md`](internal/research/LateAnswerFixes.md) mục 4).
  - Có ô vẽ gợi ý ngay sau từ mà không báo cho bộ gõ, và ⌫ đầu tiên chỉ bỏ gợi ý đó, như ô tìm của Spotlight. Ở ô chữ của chính AppKit, chưa lượt gõ thật nào thấy câu trả lời chậm ([`InPlaceSupport.md`](internal/research/InPlaceSupport.md) mục 2). Vì vậy ở đó Dấu hỏi vị trí cả ở phím ngay sau ⌫ (chữ, dấu cách, dấu câu, Return, Tab hay một ⌫ nữa) và khi một phím bổ trợ nhấn riêng nhả ra. Con trỏ còn nguyên chỗ thì Dấu đọc chữ trước nó một lần: từ đang gõ (ngoài từ thì ký tự vừa gõ) vẫn ở đó thì ⌫ không xoá gì, và từ đi tiếp như khi chưa có ⌫. Chữ khác đi thì ⌫ đã xoá và thứ khác vừa thế chỗ, như dấu xuống dòng của một Return app tự chạy. Khi Dấu không biết chữ nào trước con trỏ hay ô không cho đọc chữ thì ⌫ cũng tính là đã xoá. Dấu nhận ra ô này khi ô khai cả phông chữ lẫn ngôn ngữ cho chữ đánh dấu, không theo tên ứng dụng (D5 (Quy tắc theo ứng dụng)). Ở ô khác, con trỏ đứng yên cũng có thể là app còn chậm, nên Dấu giữ cách ở trên.
  - Hệ quả đã chấp nhận: ở app chậm, gợi ý mà app thêm sau câu trả lời ở ⌫ thì Dấu không thấy, nên Dấu coi ⌫ đã xoá chữ cuối.
  - Hệ quả đã chấp nhận: ⌫ mà app dùng để bỏ gợi ý không xoá chữ nào, như với mọi bàn phím, nên người xoá theo nhịp mà không nhìn thấy thừa một chữ ("noi⌫oij" ra "nôiij" ở Spotlight).
- **Cú bấm không báo:** Chrome không đưa cú bấm chuột cho bộ gõ. macOS đếm số lần bấm chuột của phiên đăng nhập và cho mọi tiến trình đọc con số đó, không cần quyền. Ở mỗi phím, Dấu so con số với lần trước; con số tăng mà không client nào báo thì Dấu quên từ đang gõ và vị trí con trỏ như sau một cú bấm có báo (D4), rồi đọc lại chữ ở phím kế tiếp như thường. Dấu chỉ đọc con số, không biết cú bấm ở đâu. Ô chữ của AppKit và trang của WebKit báo mọi cú bấm vào chữ, nên ở đó cú bấm không báo là vào thực đơn hay nút, và từ đang gõ đi tiếp.
- **Sau phím tắt:** phím tắt (như ⌘Z, ⌘⇧Z, ⌘A) đi thẳng tới app và có thể đổi chữ hay dời con trỏ, nên sau phím tắt Dấu không còn theo dõi vị trí con trỏ. Phím chữ cái đầu tiên lấy lại vị trí qua lần đọc của D20. Khi ký tự đầu tiên sau phím tắt, hay sau Esc và phím không gõ chữ khác không phải phím di chuyển con trỏ (N3), là ký tự Dấu tự chèn (dấu cách, dấu câu) ở ô cho biết vị trí (D18 (Phòng thủ với IMK)), Dấu hỏi `selectedRange` một lần. Câu trả lời là một vị trí, không có vùng chọn, thì Dấu lấy nó làm vị trí theo dõi, để phép chứng minh của ý "App trả lời chậm" dùng được ở từ sau đó. App chạy phím tắt của menu (⌘A, ⌘Z ở TextEdit và Notes) mà không đưa phím đó cho bộ gõ, và Terminal của macOS tự chạy cả phím kèm ⌃ hay ⌥ (⌃W, ⌃U, ⌥⌫); bộ gõ chỉ thấy phím bổ trợ nhấn rồi nhả. Khi thả hết ⌘, ⌃ và ⌥ mà một phím trong số đó không có phím hay cú bấm nào kèm nó tới bộ gõ, Dấu hỏi `selectedRange` một lần. Câu trả lời là một vị trí không có vùng chọn, đúng vị trí Dấu đang theo dõi hoặc khi Dấu chưa theo dõi vị trí nào, thì từ đang gõ giữ nguyên, như khi chỉ nhấn riêng phím bổ trợ. Câu trả lời khác thì Dấu xử lý như sau một phím tắt. Hệ quả đã chấp nhận: ở app trả lời chậm, câu trả lời khi chỉ nhấn riêng phím bổ trợ có thể thiếu phím cuối, và từ đang gõ kết thúc như sau phím tắt ("express⌘␣" ra "êps "). Vị trí neo ngay sau phím tắt, ở ký tự Dấu tự chèn hay ở lần đọc của D20, có thể là vị trí trước khi app áp phím tắt: Chrome chạy phím tắt của menu (⌘A, ⌘Z, ⌘⇧Z) chỉ khi trang trả phím đó lại, nên các phím gõ trong lúc ấy tới trang trước phím tắt. Vì vậy Dấu biết chắc chữ mình gõ từ lúc neo, còn vị trí neo chỉ là tạm cho tới khi chữ đọc được cho biết. Ở lần thay mà phép chứng minh không qua, hay chỉ qua khi coi app thiếu mọi thao tác từ lúc neo, Dấu so chữ trước câu trả lời với chữ đã gõ từ lúc neo, trong đó app được thiếu tối đa hai thao tác cuối như ở nhịp người gõ, và phần chữ đọc được đem so có ít nhất hai đơn vị:
  - Chữ đó kết thúc bằng mọi chữ đã gõ từ lúc neo và có từ đang gõ ở cuối: Dấu dời vị trí theo dõi tới vị trí app thật có và thay ở đó (Chrome áp ⌘Z sau câu trả lời ở dấu cách: "Hôm nay trời đẹp⌘Z quas" ra "Hôm nay trời đ quá").
  - Chữ đó chỉ còn phần cuối của từ đang gõ, đứng sau một ký tự không thuộc từ hay ở đầu văn bản, và mọi chữ đã gõ từ lúc neo là từ đó: ⌘A tới muộn đã chọn rồi để phím sau gõ đè phần đầu của từ. Dấu viết lại cả từ thay cho phần còn lại (Chrome áp ⌘A sau chữ "C": "…đẹp⌘AChucs" ra "Chúc"). Chữ bị gõ đè thuộc một từ đã kết thúc thì Dấu không viết lại, vì chữ gõ từ lúc neo khi đó không còn là một từ.
  - Ngoài hai trường hợp đó, câu trả lời của app đứng, như khi Dấu không theo dõi.
- **Bản sao phím bổ trợ:** Chrome gửi lại cho bộ gõ mỗi sự kiện phím bổ trợ khi trang trả nó về, theo thứ tự bàn phím gửi; bản sao của lần nhả ⌘ sau phím tắt tới khi lệnh của phím tắt đã gửi cho trang. Bản sao lặp lại mã phím và phím bổ trợ, phân biệt phím trái với phím phải, của một thay đổi bàn phím chưa có bản sao, trong vài giây; chỉ ⌘, ⇧, ⌥ và ⌃ được xét. Trước khi client gửi bản sao nào, Dấu chỉ tính là bản sao thay đổi mà bàn phím không gửi được: thay đổi không đổi trạng thái và lặp lại đúng thay đổi mới nhất của bàn phím, hay thay đổi mà chính phím bổ trợ của nó trái với trạng thái bàn phím đang giữ, tới sau thay đổi bàn phím gần nhất lâu hơn khoảng trạng thái đó có thể trễ. Thay đổi trái với trạng thái bàn phím chỉ được tính là bản sao khi trạng thái đó là một trạng thái Dấu đã thấy gần đây; trạng thái Dấu chưa thấy nghĩa là bàn phím đã đi trước và thay đổi là của bàn phím, xử lý muộn. Bản sao không tính ở ý ⌘ nhả của "Sau phím tắt". Ở client đã gửi bản sao, sau một phím có ⌘ tới bộ gõ, trừ phím di chuyển con trỏ (N3, ý "Ngoại lệ sau phím di chuyển chưa áp"), Dấu giữ các ký tự gõ tiếp mà không gửi gì, cho tới khi bản sao của lần nhả ⌘ sau phím đó tới; rồi Dấu chèn chúng tại con trỏ trong một lần `insertText`, và chữ đó tới trang sau lệnh của phím tắt. Phím khác ký tự, cú bấm và mọi lần kết thúc từ chèn chữ đang giữ trước, nên phím khác ký tự kết thúc lần giữ đi sau một `insertText` của chữ đang giữ. Đổi client thì chữ đang giữ bỏ đi. Bản sao không tới sau `ModifierCopies.shortcutWait` thì Dấu chèn chữ đang giữ và không giữ nữa cho tới khi client gửi bản sao của một thay đổi ⌘. Hệ quả đã chấp nhận: ở trang bận, chữ gõ sau phím tắt hiện một lượt khi trang trả phím tắt; ở trang nuốt sự kiện ⌘, chữ đầu tiên sau phím tắt chậm tới hạn chờ một lần. Phím tắt đầu tiên trước khi client gửi bản sao nào thì không được giữ, và khi đó ý "Sau phím tắt" ở trên áp dụng. Chữ đang giữ đi qua engine như phím đầu của một từ mới, không qua lần đọc của D20: lúc thôi giữ, câu trả lời của app có thể còn là trạng thái trước phím tắt (với ⌘Z, ⌘⇧Z thì chắc chắn, vì Chrome không báo vùng chọn mới; với ⌘A là suy luận), nên đọc khi đó sẽ thêm dấu nhầm vào từ cũ ("⌘A sao" ra dấu sắc cho từ trước). Hệ quả đã chấp nhận: khi chữ bị giữ (trang bận, phím dồn), phím dấu gõ cho từ trước con trỏ ngay sau một phím tắt không chọn gì (⌘S, ⌘C) ra chữ thường ("toi⌘Ss" ra "tois"). Từ mới bắt đầu bằng phím dấu sau ⌘A hay ⌘Z thường gặp hơn nhiều.
- **Ô chỉ giữ từ trước con trỏ:** có ô chỉ đưa bộ gõ từ ngay trước con trỏ (hoặc một ký tự khi không có từ) và áp vùng thay trong chữ đó, như trình soạn thảo Grok Build khi chế độ hỗ trợ trình đọc màn hình của Monaco tắt. Dấu nhận ra loại ô này từ câu trả lời, không theo tên app (D5), và chỉ khi ô có thể trả lời chậm (ý "App trả lời chậm"). Ở loại ô đó, vùng thay luôn tính từ chữ Dấu đã gõ, còn câu trả lời chỉ để kiểm. Ở giữa từ đang gõ, câu trả lời khớp một trạng thái cũ mà Dấu còn nhớ thì app chỉ đang chậm, dù chậm bao nhiêu thao tác. Lần đọc của D20 giữ giới hạn của ý "App trả lời chậm", vì ở chỗ ngắt từ trình soạn thảo có thể vừa đổi từ theo gợi ý; câu trả lời trùng vị trí Dấu theo dõi thì không cần giới hạn đó. Người dùng có thể đã chuyển sang một ô đếm từ đầu văn bản trong cùng app, như ô chat cạnh trình soạn thảo. Vì vậy sau mỗi lần neo vị trí, Dấu đọc chữ ở lần thay kế tiếp mà hai loại ô cho hai vùng khác nhau, tới khi chữ đọc được cho biết loại ô. Khi chữ đó hợp với cả hai loại, Dấu chọn loại mà app chậm ít thao tác hơn; chậm bằng nhau thì Dấu giữ loại đang dùng. Khi chữ đó chỉ khớp chữ Dấu đã gõ ở loại đếm từ đầu văn bản, Dấu đổi loại, trừ khi phím dồn và hai loại cho cùng một vùng.
  - Dấu chỉ xét ở lần đọc vốn có của ý "App trả lời chậm" và của D20, khi phép chứng minh app chậm không qua. Câu trả lời phải cho thấy toàn bộ chữ app giữ, khớp chữ ô giữ ở một trạng thái gần đây tính từ chữ Dấu đã gửi (kể cả trạng thái đó cộng ký tự Dấu chèn sau nó) và không trùng trạng thái nào của văn bản tính từ đầu văn bản. Câu trả lời một đơn vị chỉ được tính khi đó là một chữ cái khớp một trạng thái của từ đang gõ đã chậm ít nhất một thao tác, không khớp trạng thái hiện tại. Google Docs luôn trả một ký tự là ký tự ngay trước con trỏ, nên chỉ còn bị nhận nhầm khi chữ cái cuối của từ trùng chữ cái đầu của chính từ đó; ca này chưa đo.
  - Khi vị trí theo dõi đến từ một lần hỏi không kèm đọc (N3, ý "Ngoại lệ app giữ Return", và ý "Sau phím tắt" ở trên, kể cả ở app đưa Return) và chưa câu trả lời nào xác nhận nó, câu trả lời mà toàn bộ chữ app giữ là đúng từ đang gõ, hay là chữ cuối của từ, được tin như khi chưa theo dõi con trỏ. Ô loại này trả lời đúng lúc như vậy, còn app chậm đếm từ đầu văn bản cũng có thể trả lời y hệt. Cái giá là một ca hiếm ở app chậm hơn một phím khi D20 tắt: văn bản chỉ có "a", ⌘S rồi "bas " ra "á ba" (đo offline).
  - Ở loại ô này, Dấu tự tính chữ ô giữ sau mọi thao tác nó đã gửi theo luật ngăn từ của Monaco và thay k đơn vị cuối của chữ đó. Câu trả lời chỉ dùng để kiểm: trùng vị trí Dấu tính là app đúng giờ, khớp một trạng thái gần đây là app chậm, không khớp thì xử lý như lệch.
  - Khi câu trả lời cho thấy chữ ngoài từ trước con trỏ hoặc khi đổi client, Dấu về cách tính từ đầu văn bản.
- **Ô bỏ qua vùng thay chữ** (như terminal hay ô chữ của CapCut): Dấu không xử lý riêng (D43 (Ô bỏ qua vùng thay chữ)).
- **Từ đã hết hợp lệ:** khi từ trong bộ đệm đã hết hợp lệ (D30 (Kiểm tra chính tả), không tính D33 (Độ dài từ)) mà người dùng gõ phím dấu thanh hoặc phím biến đổi, Dấu đọc chữ trước con trỏ một lần cho từ đó. Nếu từ trước con trỏ không kết thúc bằng từ trong bộ đệm, Dấu dựng lại từ chữ thật rồi xử lý phím, với cùng điều kiện và cùng ngoại lệ về ranh giới từ không tới bộ gõ như ý "Dựng lại khi lệch". Chữ cái đứng ngay trước từ trong bộ đệm thuộc từ khác khi D20 đã cho phím bắt đầu từ mới sau chúng ("address␣⌫⌫⌫⌫⌫⌫⌫e⌫ddress␣" ra "address␣"). Khi phím trước cách chưa tới 50 ms, Dấu chỉ đọc nếu bộ đệm còn chữ có từ trước lần app trả lời trước. Mỗi từ không phải tiếng Việt được đọc tối đa một lần. Chữ đọc được ở đúng vị trí Dấu theo dõi mà chỉ thiếu các phép thay cùng độ dài vừa gửi (như "ww" vừa đổi "ư" thành "w"), hay thiếu các phép thay đó mà có chữ vừa chèn sau chúng ("sev" cho "sẻv" ở "serv", dạng của bộ đệm Chromium), là app trả lời chậm, nên Dấu không dựng lại từ. Ở phím ngay sau một ⌫ mà app còn trả câu trả lời lúc ⌫ tới thì cũng vậy (ý "⌫ trong từ"). Ở ô có thể chậm, chữ đọc được là chữ của một lúc trước, có thể kèm chữ vừa chèn ("pe" cho "pơe" ở "power", khi trang bận), cũng là app trả lời chậm, nếu mọi thao tác còn thiếu đều gõ sau quãng nghỉ từ 0,3 giây trở lên gần nhất. Một từ bị chọn bằng chuột rồi gõ đè cho chữ giống hệt, nhưng tay rời sang chuột thì luôn có quãng nghỉ đó, nên Dấu dựng lại từ. Có trang dừng lâu hơn quãng nghỉ đó. Vì vậy, khi chữ đọc được chỉ thiếu một, hai ký tự gõ sau cùng, không kể chữ vừa chèn, thì các thao tác còn thiếu chỉ cần gõ sau lần cuối app trả lời đúng lúc.
  - Hệ quả đã chấp nhận: nếu app tự đổi từ về đúng chữ trước phép thay đó mà bộ gõ không thấy, phím dấu tiếp theo vào như chữ cái ("ww", app về "ư", rồi "s" ra "ưs"), kể cả khi đã gõ thêm một chữ ("ar", app về "a", rồi "ea" ra "area").

**Vì sao:** app có thể tự sửa chữ, dời con trỏ mà không báo bộ gõ, hay trả vị trí và chữ cũ khi trang bận, nên Dấu kiểm vị trí ở mỗi lần thay và chỉ tin vị trí nó tự theo dõi trong các trường hợp luật trên nêu. Phép chứng minh app chậm coi app áp mọi thao tác theo thứ tự Dấu gửi, điều đúng với Chromium và Firefox theo mã nguồn và đúng với Safari nhờ N3. Trong loạt phím dồn, người dùng không kịp bấm chuột hay dùng phím tắt, nên ở app đưa cho bộ gõ mọi phím sửa chữ hay dời con trỏ, câu trả lời lùi quá mọi thao tác Dấu còn nhớ chỉ có thể là chữ cũ. Cũng vì app áp theo thứ tự, câu trả lời đã có mọi ký tự Dấu chèn sau lần trả lời trước không thể là chữ cũ. Luật cần tối thiểu hai ký tự vì bộ đệm Chromium trả chữ cũ cộng đúng ký tự Dấu chèn sau cùng.

**Xem thêm:** cơ chế ở [`Architecture.md`](internal/Architecture.md) mục "App trả lời chậm"; ô chỉ giữ từ trước con trỏ ở [`MonacoInput.md`](internal/research/MonacoInput.md) mục 6.

### D12. Ưu tiên tiến trình

Dấu không bật `.latencyCritical` hay `beginActivity` theo mặc định. Dấu chỉ thêm chúng khi bài tải nặng chứng minh có App Nap hoặc bộ gõ bị xếp vào nhân tiết kiệm điện.

**Vì sao:** dưới tải, Dấu đúng chữ ở Safari, Chrome, VS Code và thời gian mỗi phím gần như không đổi so với lúc rảnh. Đo ngày 10/11/2026, máy M1 Pro, bộ gõ Debug, `scripts/selftest/load/heavy.sh` với mọi nhân bận: thời gian xử lý phím có thay chữ không cao hơn lúc rảnh ở ô nào, trừ p99 ở Chrome tăng từ 6,0 lên 6,7 ms. App Nap và nhân tiết kiệm điện chưa đo trực tiếp.

### D13. Gạch chân là đường lui cuối cùng

- Thay tại chỗ là cách gõ của Dấu. Gõ sai ở một app là lỗi của Dấu và phải sửa, không giải quyết bằng gạch chân (marked text). Có hai ngoại lệ. Ở ô bỏ qua vùng thay chữ (terminal như Ghostty, xterm.js), gạch chân là cách gõ đúng và Dấu không xử lý riêng (D43). Google Docs là giới hạn đã biết, không xếp mức và không chặn phát hành, vì mọi đường sửa trong tầm bộ gõ đã thử mà không được (mục "Đã cân nhắc và loại bỏ").
- Gạch chân chỉ là đường lui cho app mà thay tại chỗ chưa sửa được. Người dùng tự bật theo từng app (D5). **Mặc định mọi app không gạch chân**, và Dấu không tự đổi sang gạch chân thay người dùng, kể cả ở ô mà nó nhận ra là không thay được chữ.
- Từ đang gõ gửi tới app kèm thuộc tính gạch chân, như Telex của Apple. Thiếu nó thì app vẽ theo kiểu mặc định của mình: ô chữ của Apple, CapCut và LibreOffice tô nền lên từ đó.
- Nhãn "Đề xuất" trong danh sách tương thích chỉ gắn cho app mà số đo cho thấy thay tại chỗ còn sai ở tốc độ gõ thật. Sửa được ở app nào thì bỏ nhãn của app đó. Dấu không gắn nhãn theo công nghệ giao diện khi chưa đo. Gửi cả chuỗi một lần (0 ms) không phải tốc độ gõ thật, nên không dùng làm tiêu chí.
- Ở chế độ gạch chân, ký tự chốt chữ (dấu cách, dấu câu) gửi cùng chữ chốt trong một `insertText`, không đi thẳng, cùng lý do với N3.
- Ở chế độ gạch chân, ⌘, ⌃ hay ⌥ nhấn xuống là chốt từ đúng như đang hiện, không khôi phục, như tổ hợp có các phím đó (D4). Terminal của macOS bỏ phím mà bộ gõ trả lại trong cùng sự kiện với lần chốt từ (⌃W, ⌃U, ⌥⌫, ⌥←), còn ⌘V thì nó chạy mà không đưa phím cho bộ gõ, nên chữ dán đứng trước từ. Vì vậy từ phải chốt trước khi phím của tổ hợp tới. Hệ quả đã chấp nhận: nhấn rồi thả một trong ba phím đó giữa từ thì phần gõ tiếp là một từ mới.
- **Phím kết thúc từ ở màn hình terminal:** Terminal của macOS bỏ phím mà bộ gõ trả lại ngay sau lần chốt từ, và khác với ⌘, ⌃, ⌥, không có sự kiện nào báo trước Return. Vì vậy ở chế độ gạch chân, khi app là terminal và con trỏ đứng ngay sau từ đang gạch chân, Dấu gửi ký tự của phím cùng chữ chốt, trong một `insertText`, thay vì trả phím lại; Terminal cũng bỏ lần chèn thứ hai trong cùng một phím. Luật này áp cho Return, Enter của bàn phím số, Tab, Esc và bốn mũi tên không kèm phím bổ trợ. Return và Tab vẫn khôi phục từ như D4.
  - Terminal nhận ra theo điều app tự khai, không theo tên app (D5): vai trò `Shell` cho một loại tài liệu trong Info.plist (`CFBundleTypeRole`). Điều kiện về con trỏ loại ô nhập thường của chính app đó, như thanh tìm kiếm, vì ô đó trả cả từ là vùng chọn.
  - Terminal đặt con trỏ ở chỗ khác (Ghostty, Warp và WezTerm trả 0, iTerm2 trả đầu từ, kitty trả cả từ, Rio trả "không có vị trí") thì nhận phím như ở mọi app. Theo mã nguồn, mỗi app này cần một cách khác nhau: iTerm2 và WezTerm tự chạy phím trả lại, Ghostty và kitty bỏ phím nhưng nhận ký tự, còn ở Warp và Rio ký tự nằm lại trong lệnh đang gõ ([`TerminalAndUnderline.md`](internal/research/TerminalAndUnderline.md) mục 3).
  - Mũi tên có hai dạng ký tự, `ESC O` và `ESC [`, và bộ gõ không biết chương trình đang xin dạng nào. ← và → đi dạng `ESC O`, vì mọi chương trình đã thử đều nhận đúng. ↑ và ↓ đi dạng `ESC [`, vì zsh mặc định của macOS gắn dạng kia với một lệnh khác phím thật. Hệ quả là ↑ và ↓ còn sai ở chương trình chỉ nhận dạng `ESC O`, như dấu nhắc Python 3.15 ([`TerminalAndUnderline.md`](internal/research/TerminalAndUnderline.md) mục 3).
  - Ở app không khai vai trò `Shell`, phím luôn trả cho app, vì `CR` trong một ô thường chỉ là xuống dòng: ô chat không gửi tin.
  - Hệ quả đã chấp nhận: ở Terminal, phím khác nhấn ngay sau từ đang gạch chân (⇧⇥, ⇧↩, ⌦, Home, End, phím chức năng) vẫn mất, và nhấn lần nữa thì chạy.
- Ghostty, Warp, Terminal của macOS, Figma, CapCut và LibreOffice là các app có nhãn. Ở Terminal, thay tại chỗ sai sau ⌫ và sai khi Return chạy ngay một từ cần khôi phục: Terminal không đưa hai phím đó cho bộ gõ, nên "cd windows" rồi Return chạy "cd ưindows". Ở Figma, vùng thiết kế là ô gõ chính và thay tại chỗ ở đó sai, nên app mang nhãn dù ô nhập thường của nó gõ đúng.
- **Mức của lỗi gõ:** lỗi gõ xếp mức theo điều kiện đã đo mà nó xảy ra.
  - Mức 1 là sai ở nhịp người gõ (từ khoảng 50 ms giữa hai phím) khi máy và trang bình thường, hay sai ở bài tải của D42 (Ngưỡng hiệu năng). Lỗi mức 1 chặn phát hành.
  - Mức 2 là sai ở nhịp người gõ trong điều kiện xấu mà người dùng vẫn gặp: trang bận tới 300:1000 (`--busy`), máy tải nặng ngoài bài tải của D42 hay một chuỗi phím hiếm. Điều kiện nằm giữa mức 1 và mức 3 cũng là mức 2, như phím cách nhau trên 10 ms mà dưới 50 ms hay trang bận giữa 300:1000 và 600:1000. Lỗi mức 2 là việc mở của mốc đang làm.
  - Mức 3 là chỉ sai ở điều kiện dựng ra, vượt mức dùng thật: cả chuỗi phím cách nhau từ 10 ms trở xuống, hay trang treo phần lớn thời gian (từ 600:1000). Lỗi mức 3 không chặn mốc hay bản phát hành và nằm ở [`Compatibility.md`](internal/Compatibility.md) mục 6.11, kèm ranh giới đã đo.
  - Một lỗi chỉ xếp mức 3 khi đã đo ranh giới (điều kiện nhẹ hơn mà Dấu đúng) và đã rõ cơ chế; lỗi chưa rõ cơ chế ở mức 2. Lỗi mức 3 gặp ở điều kiện nhẹ hơn hay có người dùng báo thì lên mức. Lỗi mức 3 vẫn là lỗi của Dấu, không phải hệ quả đã chấp nhận.
  - Ở app mang nhãn "Đề xuất", lỗi của thay tại chỗ không xếp mức và không chặn phát hành khi gạch chân đã đo đúng ở nhịp người gõ trên chính ca đó. Lỗi đó vẫn là của Dấu: sửa được thì sửa và bỏ nhãn. Ca mà gạch chân chưa đo thì xếp mức như thường. Lỗi của chế độ gạch chân cũng xếp mức như mọi lỗi, trừ việc không có D20 (Thêm dấu cho từ đã gõ), là hệ quả đã chấp nhận ở D43.

**Vì sao:** bộ gõ mặc định của macOS tự chuyển sang gạch chân ở một số app. Dấu muốn làm tốt hơn cách đó và để người dùng tự chọn. Ở Ghostty, Warp, Terminal của macOS, CapCut, LibreOffice và vùng thiết kế của Figma, số đo cho thấy thay tại chỗ còn sai mà gạch chân thì ra đúng chữ; kết quả đo ở app này không suy ra cho app kia. Không bộ gõ nào đúng ở mọi điều kiện, nên công sức đặt vào chỗ người dùng gặp; phép thử cực đoan dùng để tìm cơ chế.

**Xem thêm:** [`Compatibility.md`](internal/Compatibility.md) mục 6.2; số đo của Terminal, Ghostty, Warp và Figma ở mục 5.5, 5.6, 5.14 và 5.15 cùng file.

### D14. Onboarding

- **Bước 1** chỉ hiện khi một bộ gõ chặn phím (OpenKey, EVKey, GoTiengViet…) đang chạy trong phiên người dùng. App phát hiện nó qua `NSWorkspace` theo bundle ID, hướng dẫn tắt và không tự thoát nó (N4). Đã cài mà không chạy thì không chặn bước nào.
- Nguồn tiếng Việt kiểu IMK khác đang bật (Telex hay VNI của Apple, XKeyIM) không phải xung đột. App chỉ nhắc nhẹ về nó ở bước 2 và không chặn bước nào.
- **Bước 2** bật Dấu, một nguồn đầu vào duy nhất (D2). Nếu bộ gõ đã cài có chữ ký sai, bước này yêu cầu cài lại trước (D37).
- **Bước 3** cho chọn kiểu gõ và gõ thử.
- Ở bản không phải bản chủ mà bộ gõ chưa cài, ba bước thay bằng màn hướng dẫn chuyển Dấu vào thư mục Applications (D37).

**Vì sao:** bộ gõ chặn phím bằng event tap biến đổi phím bất kể nguồn nào đang chọn, nên gõ chồng với Dấu. Bộ gõ IMK chỉ xử lý phím khi chính nó đang được chọn.

**Xem thêm:** danh sách bộ gõ ở [`InputMethodInstall.md`](internal/research/InputMethodInstall.md) mục 8; mã ở [`Architecture.md`](internal/Architecture.md) mục "Danh sách tương thích, bộ gõ cũ".

### D15. Cài đặt mặc định

Kiểu gõ mặc định là Telex. Vị trí dấu thanh mặc định là kiểu mới (hoà, thuý). Đặt dấu tự do, tự khôi phục từ không phải tiếng Việt và "Thêm dấu cho từ đã gõ" mặc định bật. Viết hoa đầu câu (D46 (Viết hoa đầu câu)) mặc định tắt. Nhóm Nâng cao (gõ tắt phụ âm, cho phép z, f, w, j) mặc định tắt.

### D16. Bảo trì và gỡ cài đặt

- App có nút "Gỡ cài đặt", vì bộ gõ nằm trong `~/Library/Input Methods` và không gỡ được bằng cách kéo vào Thùng rác. "Quay về bản trước" (D19) làm sau bản chính thức đầu tiên.
- **Gỡ cài đặt cần người dùng bấm "–":**
  - Sau khi người dùng xác nhận, app mở thẳng danh sách Input Sources của System Settings và hướng dẫn bỏ "Dấu – Tiếng Việt" bằng "–".
  - App không tự chuyển bàn phím. Nếu Dấu đang được chọn, sheet nhắc chọn bàn phím khác khi nút "–" bị mờ.
  - Chỉ khi tự nhận ra Dấu đã ra khỏi `com.apple.inputsources`, app mới chuyển bộ gõ vào Thùng rác, dừng nó và xoá bộ đệm danh sách nguồn của System Settings, để "+" không còn dòng không tên. Người dùng không bấm "–" thì app không gỡ gì.
- **Dấu đã cài nhưng không có trong nguồn đầu vào:** app gỡ luôn sau alert xác nhận, không mở System Settings và không hiện sheet bấm "–".
- Huỷ hoặc lỗi thì app không xoá gì và không đổi nguồn đầu vào nào.
- App không đụng container riêng của bộ gõ (`~/Library/Containers/com.codefastlabs.dau.inputmethod.Dau`), vì app khác đụng vào container có thể làm macOS hỏi quyền.
- **Gỡ trọn cả app:** sau khi bộ gõ đã ra khỏi máy, app chuyển chính nó (bản đang chạy) vào Thùng rác rồi thoát. Nếu không chuyển được (thiếu quyền ghi, chạy từ ảnh đĩa), alert cuối có nút "Hiển thị trong Finder" mở Finder chọn sẵn app để người dùng tự kéo vào Thùng rác, rồi app thoát.

**Vì sao:** chỉ System Settings ghi được danh sách nguồn đang bật, nên việc gỡ do người dùng xác nhận bằng "–". Gỡ mà không qua "–" để lại mục "đã bật" ẩn. Khi cài lại, macOS bật Dấu ngay mà không hỏi.

**Xem thêm:** [`InputMethodInstall.md`](internal/research/InputMethodInstall.md) mục 5.

### D17. Trợ năng

- Chuyển Việt/Anh là chuyển nguồn đầu vào của hệ thống, nên VoiceOver tự đọc tên nguồn (N1). Dấu không tự thông báo thêm.
- Khi VoiceOver bật, ⌃⌥Space không chuyển nguồn vì ⌃⌥ là phím bổ trợ của VoiceOver. Người dùng VoiceOver chuyển nguồn bằng menu nguồn đầu vào, đường mà onboarding cũng chỉ.
- Nếu hệ thống không đọc thì quyết định này được xét lại.

**Vì sao:** để VoiceOver không đọc hai lần.

### D18. Phòng thủ với IMK

Dấu coi mọi tham số từ IMK là có thể nil hoặc bất thường và không bao giờ crash vì đầu vào.

- Số do app trả (`selectedRange` và các vùng khác) kiểm biên ở một chỗ trước khi dùng. Số âm, `NSNotFound` hay vượt trần thì coi như app không cho dùng vị trí. Dấu không thay chữ theo nó.
- Lời gọi từ IMK hay từ app đến trong lúc Dấu đang xử lý một phím hoặc đang chốt chữ hoãn tới khi xong, không chạy lồng.
- Thông báo từ tiến trình khác (đổi nguồn, đổi cài đặt, yêu cầu thoát) chỉ là gợi ý để đọc lại trạng thái thật, không tự làm reset hay đổi hành vi.
- **Kiểm bằng fuzz:** engine có test fuzz với seed cố định trong `swift test`, chạy mọi cấu hình với đầu vào thù địch. Người sửa engine hay đường xử lý đầu vào giữ test đó xanh và thêm loại đầu vào mới vào nó.

**Vì sao:** rà soát mã đã tìm ra hai đường crash vì tràn số mà test theo ca không chạm tới, còn fuzz tái hiện được cả hai.

### D19. Quay về bản trước

Quay về bản trước tạm tắt tự động cập nhật cho tới khi có bản mới hơn bản lỗi. Cài đặt và quy tắc ứng dụng giữ nguyên.

- Tính năng này làm sau bản chính thức đầu tiên (D7).
- Bản cũ đặt vào chỗ bản chủ, nên bộ gõ lùi theo ở lần mở kế tiếp (D37).

**Vì sao:** để Sparkle không cài lại bản vừa gặp lỗi.

### D20. Thêm dấu cho từ đã gõ

Tính năng "Thêm dấu cho từ đã gõ" đọc chữ đang hiển thị như chữ cái, không như chuỗi phím đã gõ. Tính năng áp cả phím dấu thanh lẫn phím biến đổi (aa, ee, oo, w, dd…) theo luật bình thường trên chữ đó. Tính năng chỉ áp dụng khi kết quả là âm tiết tiếng Việt hợp lệ hay chữ viết tắt có đ (D31); nếu không, Dấu chèn nguyên phím đó như chữ cái.

- Tính năng không xung đột với D4: "car" giữ bằng "carr", quay lại gõ thêm "s" vẫn ra "cars". Gõ liền trong cùng từ thì theo D26.
- Dấu không tự thêm biến đổi khác để từ thành hợp lệ ("viet" + j → "vietj").
- "Hợp lệ" ở đây xét theo mức tiền tố của D30 (Kiểm tra chính tả), như lúc đang gõ, với một khác biệt. Nguyên âm phải giữ đúng dấu phụ đang hiển thị, vì Dấu không tự thêm biến đổi khác. Vì vậy "viet" + j → "vietj", không chờ mũ như lúc gõ "viẹt". Hệ quả là "hoc" + f hiện "hòc". Khi kết thúc từ thì D31 khôi phục thành "hocf".
- Gõ đúp trên từ đọc lại vẫn là xoá dấu theo D26 ("cả" + r → "car").
- Dấu không giữ "lịch sử từ" để Backspace quay lại sửa như OpenKey, trừ hai ý "Từ D4 vừa khôi phục sau gõ đúp" và "Gõ lại chữ vừa xoá" dưới đây.
- **Sau phím tắt đổi ô:** ở ô chỉ giữ từ trước con trỏ (D11), phím ký tự gõ ngay sau một phím tắt có ⌘ luôn bắt đầu từ mới. Phím tắt có thể vừa đưa người gõ sang ô khác (⌘L ở Grok Build) mà app chưa báo, nên chữ đọc được có thể còn là của ô vừa rời. Coi nó là từ đã gõ thì chữ đầu của từ mới mất ("bài", ⌘L, "sáng" ra "áiangs"). Luật không áp cho hoàn tác, làm lại, cắt, chép, dán, chọn tất cả và lưu (⌘Z, ⌘⇧Z, ⌘X, ⌘C, ⌘V, ⌘A, ⌘S), vì các phím này không đổi ô. Luật hết khi ô nhận phím khác, như ⌫, mũi tên, Return hay ⌘V; ⌘A, ⌘C và ⌘S thì chưa làm luật hết, vì ô trống không báo gì ở các phím này. Hệ quả đã chấp nhận: gõ dở một từ, bấm một phím tắt khác mà vẫn ở lại ô (như ⌘B) rồi gõ tiếp thì phần sau là từ mới ("hoc", ⌘B, "j" ra "hocj").
- **Khi nào đọc:** Dấu đọc ở phím chữ cái, phím dấu thanh hoặc phím biến đổi đầu tiên khi bộ đệm trống mà chưa biết chữ trước con trỏ (sau reset, click, ⌫, Return hoặc Tab), kể cả khi trước con trỏ không có chữ hay phím cuối cùng được chèn nguyên. Mỗi lần gồm một `selectedRange` và một lần đọc chữ trước con trỏ (N3). Gõ liền qua dấu cách thì không đọc.
- **Phạm vi:**
  - Tính năng không áp dụng ở app đang bật gạch chân (D13), vì chế độ đó không thay chữ đã chốt.
  - App không trả vị trí hay chữ cho một lần đọc thì phím đó đi như phím đầu của từ mới. Hai lần đọc liền nhau đều không nhận được gì thì Dấu không đọc lại tới lần kích hoạt sau; một lần đọc được ở giữa thì bộ đếm bắt đầu lại.
  - Dấu đọc ở mọi nhịp gõ, kể cả khi phím dồn. Chữ đọc được kiểm như ở D11, ý "App trả lời chậm"; không tin được thì phím đó không đặt dấu vào chữ đã có.
  - Dấu chỉ xét phần chữ ngay trước con trỏ ("hoc|tap" + j → "họctap").
- **Chữ cái gõ sát chữ có sẵn:** khi phím đầu tiên là chữ cái thường, Dấu cũng đọc từ ngay trước con trỏ. Chữ đó chỉ nối vào từ khi từ ghép vẫn là tiền tố hợp lệ theo D30 ("q" có sẵn + "uer" → "quẻ"); ngược lại, chữ đó bắt đầu từ mới. Vì vậy chữ cái gõ sau khi ⌫ qua dấu cách nối lại vào từ trước nếu kết quả hợp lệ ("ba␣⌫nj" → "bạn").
- **Ba ngoại lệ:**
  - (a) Chữ cuối của từ có sẵn là chữ thường mà phím là chữ hoa thì phím đó bắt đầu từ mới ("#Hà" + "Nooij" → "#HàNội"), trừ khi phím đó đặt dấu thanh hoặc biến đổi lên từ có sẵn ("hoc" + "J" → "học").
  - (b) Từ có sẵn không phải tiếng Việt thì chữ gõ tiếp, kể cả phím dấu, thuộc về từ đó và được chèn nguyên tới hết từ ("foo" + "bar" → "foobar"), trừ phím đ ở chữ viết tắt (D31). Từ không phải tiếng Việt khi nó không là tiền tố hợp lệ theo D30, dài hơn 7 chữ cái như D33 hoặc có chữ cái engine không biết. (b) thắng (a), vì chữ hoa giữa từ nước ngoài là kiểu viết camelCase.
  - (c) Phím đầu tiên là phím dấu thanh hoặc phím biến đổi mà không áp dụng được lên từ tiếng Việt có sẵn thì phím đó bắt đầu từ mới như chữ cái ("anh" + "emx" → "anhẽm"). Gõ đúp để xoá dấu theo D26 vẫn tính là áp dụng được.
- **Từ hệ thống vừa sửa:** tự sửa chính tả của macOS (D4) có thể đổi từ Dấu vừa trả ngay sau dấu cách. Giả sử người gõ ⌫ qua dấu cách hoặc dấu câu vừa kết thúc từ (không tính Return, Tab) rồi gõ phím dấu và kết quả D20 trên từ Dấu đã trả trùng chữ đang hiện (không phân biệt hoa thường). Khi đó Dấu giữ nguyên chữ ("Tôi hoc␣⌫j bài" → "Tôi học bài"). Hệ thống sửa thành chữ khác kết quả đó thì D20 tính trên chữ đang hiện.
  - Luật này không áp dụng khi từ Dấu đã trả kết thúc lúc còn hiện chữ của phím gõ đúp (D26) hoặc là từ D4 đã khôi phục, vì người gõ đã chọn chữ không dấu. Từ mà Backspace đã xoá chữ của phím gõ đúp thì tính như mọi từ.
  - Dấu chỉ nhớ đúng từ vừa trả và quên nó khi có click, mũi tên, phím tắt, đổi nguồn hay ⌫ thứ hai.
- **Từ D4 vừa khôi phục sau gõ đúp:** khi D4 bỏ mốc gõ đúp ở cuối từ (D4, ý "Mốc khôi phục"), Dấu nhớ chữ đang ghép ngay trước lúc khôi phục. Mỗi ⌫ lùi vào từ bỏ chữ cuối ở cả chữ trên màn hình lẫn chữ đã nhớ (D32). Khi chuỗi ⌫ dừng ngay sau khi xoá chữ do phím gõ đúp thêm vào, phím tiếp theo áp lên chữ đã nhớ thay cho chữ trên màn hình nếu kết quả còn là tiền tố hợp lệ theo D30 ("nhaamff␣⌫⌫f␣" → "nhầm␣"); mốc khôi phục của từ khi đó là chữ đang hiện trên màn hình, như mọi từ đọc lại ("worry␣⌫⌫⌫ry␣" → "worry␣"). Chưa xoá tới chữ đó hay đã xoá quá chữ đó thì từ theo luật thường ("monsoom␣⌫⌫n␣" → "monsoon␣"). Chữ đã nhớ cũng không dùng khi ⌫ xoá luôn dấu của một phím trước đó, tức khi gõ phím gõ đúp hai lần lên chữ đã nhớ không cho lại chữ lúc phím đó vừa gõ ("oroo" ⌫ bỏ cả dấu hỏi của r). Dấu chỉ dùng chữ đã nhớ cho phím đầu tiên sau chuỗi ⌫, và cho phím ngay sau một ⌫ rút lại phím đó (ý "Gõ lại chữ vừa xoá"). Dấu quên nó khi có phím khác ⌫, click, mũi tên, phím tắt, đổi nguồn, khi ⌫ xoá hết từ (trừ ⌫ rút lại phím đầu) hay khi chữ đọc được khác chữ đã nhớ. Lần khôi phục giữa từ của D33 không nhớ chữ.
- **Gõ lại chữ vừa xoá:** ⌫ lùi vào một từ mà khi kết thúc D4 để nguyên như đã gõ (từ không phải âm tiết hợp lệ, kể cả từ dài hơn 7 chữ cái của D33), rồi gõ lại đúng chữ đầu tiên vừa xoá. Khi đó Dấu tính tiếp như gõ lại từ đầu các phím của chữ đang hiện cộng phím đó ("their␣⌫⌫⌫ir␣" → "their␣", "ddungsg␣⌫⌫⌫s␣" → "đúng␣"). Ở phím đầu, chữ đã nhớ của ý trên thắng khi áp được ("nhaamff␣⌫⌫f␣" → "nhầm␣"), và ngoại lệ (a) cũng thắng, nên chữ hoa gõ sau chữ thường vẫn bắt đầu từ mới ("xinChaof␣⌫⌫⌫⌫⌫⌫Chaof␣" → "xinChào␣"). Chữ đã nhớ chỉ thắng ở phím đó: phím kế tiếp gõ lại đúng chữ thứ hai vừa xoá thì từ trở về các phím đã gõ ("defender␣⌫⌫⌫er␣" → "defender␣"). Một ⌫ ngay sau phím đầu (phím áp lên chữ đã nhớ hay gõ lại chữ vừa xoá) là người gõ rút phím đó lại: phím ký tự kế tiếp, bất kể phím nào, đi như phím đầu sau chuỗi ⌫ trên từ đã khôi phục, và Return hay Tab kết thúc từ đã khôi phục như chuỗi ⌫ để lại, nên phím và ⌫ đó không đổi gì ("nhaamff␣⌫⌫f⌫f␣" → "nhầm␣", "defender␣⌫⌫⌫e⌫er␣" → "defender␣", "defender␣⌫⌫⌫e⌫a␣" như "defender␣⌫⌫⌫a␣", "defender␣⌫⌫⌫e⌫⏎" → "defend⏎"), kể cả khi ⌫ đã xoá cả từ một ký tự ("are␣⌫⌫⌫r⌫re␣" → "are␣"). Dấu thay chữ trên màn hình mà không đọc lại. Ở ô chọn rồi gõ, Return hay Tab ở đó giữ chữ trên màn hình, vì D4 ý "Ô chọn rồi gõ" thắng. Mũi tên, click và phím tắt sau ⌫ đó giữ chữ ⌫ để lại trên màn hình, như sau mọi ⌫ (D32). Ngoài các trường hợp sau phím đầu đó, Dấu chỉ xét phím đầu tiên sau chuỗi ⌫ và không áp ý này khi chữ đọc được khác chữ đã nhớ. Dấu quên từ đó khi có phím khác ⌫, click, mũi tên, phím tắt, đổi nguồn hay khi ⌫ xoá hết từ (trừ ⌫ rút lại phím đầu).
- **Sau sự kiện reset của D4:** sự kiện reset của D4 (mũi tên, click, đổi nguồn, ⌘, ⌃, ⌥) chỉ xoá bộ đệm, không chặn D20, nên phím dấu kế tiếp có thể đặt dấu vào chữ ngay trước con trỏ ("tô|i" + s → "tối"). Có hai ngoại lệ: ký tự Dấu giữ lại sau phím tắt ở client gửi bản sao không qua D20 (D11, ý "Bản sao phím bổ trợ") và ý "Sau phím tắt đổi ô" ở trên. Muốn không có hành vi này thì tắt công tắc D20.

**Hệ quả đã chấp nhận:** từ tiếng Anh mà ⌫⌫ rồi gõ lại chính chữ cuối, khi chữ đó là phím dấu, thì ra chữ Việt ("express␣⌫⌫s␣" → "ếp␣"), vì chuỗi phím trùng với cách sửa một lần lỡ gõ đúp. Ngược lại, chuỗi phím trùng với gõ lại từ vừa xoá thì ra các phím đã gõ, kể cả khi người gõ muốn chữ Việt: người muốn "để" gõ thừa "ddeeer", ⌫⌫⌫ rồi gõ lại đúng "er" thì được "ddeeer␣" (VNI tương tự: "d9e66n␣⌫⌫⌫6n␣" → "d9e66n␣"). Từ mới viết thường hoặc viết hoa như từ có sẵn, gõ dính sau từ tiếng Việt mà vài chữ đầu ghép lại vẫn hợp lệ, thì vẫn nối ("ba" + "nawm" → "banawm"). Theo ngoại lệ (b), từ tiếng Việt gõ dính sau từ nước ngoài cũng được chèn nguyên ("iPhone" + "mowis" → "iPhonemowis"). Với từ hệ thống vừa sửa, gõ lại phím dấu để xoá dấu hệ thống vừa thêm không đổi gì ở lần đầu; z hay ⌘Z vẫn xoá được.

**Vì sao:** đọc chữ đang hiện cho người gõ quay lại thêm dấu vào từ đã gõ mà không xung đột với D4. Cách nối và ba ngoại lệ chọn bằng mô phỏng engine trên 10.303 ca ngoài, trong đó luôn nối làm hỏng 34 ca.

**Xem thêm:** mô phỏng ở [`external-test-inputs/README.md`](internal/research/external-test-inputs/README.md) mục 3.4; cơ chế ở [`Architecture.md`](internal/Architecture.md) mục "Thêm dấu cho từ đã gõ".

### D21. Gõ tắt phụ âm

Gõ tắt phụ âm thuộc nhóm Nâng cao và mặc định tắt.

- Gõ tắt chỉ áp dụng khi kết thúc từ (ranh giới theo D4) và khi kết quả là âm tiết tiếng Việt hợp lệ; nếu không thì D4 khôi phục. OpenKey thì cho gõ tắt chạy trước và chặn luôn bước khôi phục.
- Từ trùng như "fix" → "phĩ" vẫn xảy ra vì người dùng đã chủ động bật tuỳ chọn. Test ghi rõ các ca này.
- Khi tuỳ chọn bật, trong lúc gõ, f, j (VNI thêm w) ở đầu từ và g, h, k ở cuối từ được coi là phụ âm tạm hợp lệ để phím dấu vẫn có tác dụng ("fanf" hiện "fàn", kết thúc từ ra "phàn").
- Dấu không làm Quick Telex (cc → ch, nn → ng…).

**Vì sao:** Quick Telex kích hoạt cả giữa từ nên phá từ tiếng Anh có phụ âm đôi ("connect" → "congect") và trùng mục đích với gõ tắt phụ âm.

**Xem thêm:** cách OpenKey làm ở [`OpenKeyNotes.md`](internal/research/OpenKeyNotes.md) (B9).

### D22. Gõ tắt loại trừ z, f, w, j

Gõ tắt phụ âm và "Cho phép phụ âm z, f, w, j" loại trừ nhau. Bật mục này thì mục kia tắt. Giao diện ghi rõ điều đó. Với Telex, w đầu từ luôn thành ư (D23 (w → qu chỉ ở VNI)), nên "cho phép w" không có tác dụng; giao diện ghi chú điều này khi người dùng đang dùng Telex.

**Vì sao:** hai tuỳ chọn cùng tác động lên f, j, w ở đầu từ.

### D23. w → qu chỉ ở VNI

Gõ tắt w → qu chỉ có ở VNI. Với Telex, w ở đầu từ luôn là ư ("wa" → "ưa").

**Vì sao:** trong OpenKey, quy tắc w → qu không bao giờ kích hoạt ở Telex.

### D24. Tên và định danh

- "Dấu" là tên thương hiệu, như "Phở". Ở mọi ngôn ngữ, tên vẫn viết là "Dấu", không dịch và không viết không dấu (`scripts/check-l10n/check.sh` chặn "Dau" trong chuỗi giao diện). Tên luôn có dấu ở mọi chỗ người dùng thấy: tên app, tên nguồn đầu vào ("Dấu – Tiếng Việt", trên macOS tiếng Anh là "Dấu – Vietnamese", D41), website và logo.
- Bản không dấu "dau" chỉ dùng cho định danh kỹ thuật (bundle ID, tên target, repo, cask) và không bao giờ đứng một mình trước người dùng.
- Tên file người dùng tải về hay lưu (DMG, dSYM, ảnh) cũng là định danh kỹ thuật. Tên đó viết chữ thường kebab-case và bắt đầu bằng `dau-` (`dau-0.1.0-beta.3.dmg`, `dau-vietqr.png`). Tên thương hiệu hiện ở tên ổ đĩa và tên app.
- Tên miền là `dau.codefastlabs.com`. Định danh kỹ thuật theo tên miền đảo: app `com.codefastlabs.dau`, bộ gõ `com.codefastlabs.dau.inputmethod.Dau`, input mode `com.codefastlabs.dau.inputmethod.Dau.vi`, App Group `<Team ID>.com.codefastlabs.dau.shared`. Tên cask Homebrew là `dau`, trong tap `codefastlabs/homebrew-tap` (D6).
- Mọi bản phải ký bằng một Team ID, vì App Group cần Team ID. Bản phát hành và bản phát triển của người bảo trì (Team mặc định trong `Config/Signing.xcconfig`) dùng cùng Team ID `M58DANM3ZP`, cả trước và sau khi chuyển sang Developer ID (D6). Personal Team và tài khoản Apple Developer Program của người bảo trì có chung Team ID này. Người góp mã ký bằng team của mình.

**Hệ quả đã chấp nhận:** `v0.1.0-beta.1` và `v0.1.0-beta.2` giữ tên file `Dau-…` cũ, vì appcast và cask đã trỏ vào chúng.

**Vì sao:** "dau" đứng một mình dễ bị đọc thành "đau" hay "dầu". Bản ký ad-hoc bị macOS 27 từ chối App Group mà không báo gì, còn bản có Team ID, kể cả Personal Team miễn phí, dùng được App Group không cần hồ sơ cấp phép và không có hộp thoại. Bản phát triển khác Team với bản phát hành thì dùng App Group khác và hiện banner "Cài lại" khi bộ gõ đang cài là bản phát hành.

### D25. Nhận diện

- Biểu tượng là chữ "ấ" màu Giấy trên nền Mực, riêng dấu sắc màu Son. Logo chữ "Dấu" dùng phông Be Vietnam Pro, một màu. App vẫn dùng phông và màu hệ thống (D9 (Giao diện)).
- Hình trang trí theo mùa trên dải của thẻ ủng hộ (website) dùng Son cho phong bao lì xì và Vàng mai cho hoa mai. Ngoại lệ này chỉ nằm trong hình minh hoạ đó, không bao giờ làm chữ, nút hay nền, và không dùng Hổ phách.
- **Biểu tượng theo loại bản** (D7):
  - Biểu tượng chuẩn chỉ có ở bản phát hành, chọn bằng một cờ build mà chỉ quy trình phát hành trên CI đặt. Mọi bản phát triển dùng biểu tượng **bản phát triển**: giữ chữ "ấ", **nền Chì, dải chéo màu Hổ phách ở góc dưới phải**, để vẫn nhận ra khi macOS bỏ màu. Biểu tượng đó không có chữ, không dùng Son cho dải và không đảo màu.
  - Kênh Beta dùng biểu tượng chuẩn. Bản phát hành ghi số build trong ngoặc ("Dấu 1.3.0 (6520)") ở trang Cập nhật & hỗ trợ và thanh bên, như bảng About chuẩn của AppKit và cửa sổ của Sparkle. Hàng "Kênh phát hành" cho biết Dấu nhận bản mới từ kênh nào, không cho biết bản đang chạy là beta hay chính thức, vì hai bản đó là cùng một tệp (D7).
  - Báo lỗi điền sẵn (D8) ghi cả số build và commit ("Dấu 1.3.0 (6520, a1b2c3d)").
  - Bản phát triển ghi commit thay cho số build ("Dấu 1.0.0 (a1b2c3d)"), cả ở bảng About. Chỉ bản Debug ghi thêm "Debug" ("Dấu 1.0.0 (a1b2c3d, Debug)"), cả cho bộ gõ đã cài. Debug và Release không có hai biểu tượng riêng. Trang Cập nhật & hỗ trợ không có dòng ghi loại bản. `scripts/dev/dau-version.sh` in commit và cấu hình của từng bản đã cài.
  - Bundle ID (D37) và tên ("Dấu", "Dấu – Tiếng Việt") không đổi theo loại bản, vì đổi tên nguồn giữa hai lần cài có thể vướng bộ đệm TIS.
  - Biểu tượng "V" trên thanh menu giống nhau ở mọi bản (ảnh template, D9).

**Vì sao:** biểu tượng chỉ trả lời câu "đây có phải bản phát hành không". Bằng chứng thật là SHA-256 của DMG khớp trang tải về, chữ ký Developer ID đã notarize (từ khi chuyển, D6) và phép kiểm chữ ký bộ gõ (D37).

**Xem thêm:** màu và artboard ở [`Brand.md`](internal/Brand.md).

### D26. Gõ đúp phím dấu

Sau khi gõ đúp phím dấu để giữ chữ gốc (chuẩn Telex, D4), các phím dấu tiếp theo trong cùng từ được chèn nguyên như chữ cái, tới khi kết thúc từ hoặc tới khi Backspace xoá chữ của phím gõ đúp ("carrs" → "cars").

- Gõ đúp phím biến đổi ("aaa" → "aa") và gõ đúp ở VNI ("a11" → "a1") theo cùng luật.
- **Backspace:** khi chữ của phím gõ đúp còn trên màn hình, khoá giữ nguyên. Khi Backspace xoá chữ đó, khoá mở và phím sau lại đặt dấu và biến đổi như thường ("carr" ⌫ r → "cả"); chính lần Backspace đó cho kết quả như khi còn khoá.
- Khoá không sang từ sau.
- "ooo" là ngoại lệ: "ooo" → "oo" nhưng **không** khoá phím dấu sau đó, để gõ được "xoòng" ("xooongf" → "xoòng").
- Ở chữ viết tắt (D31), phím d gõ thêm cũng **không** khoá mà đổi lần lượt các chữ d ở cuối từ: đ, dd, dđ, đđ, đd, ddd. Nhờ vậy cặp d và đ nào cũng gõ được: `HDDD` → "HDD", `GDDDDT` → "GDĐT", `LDDDDD` → "LĐĐ", `VPDDDDDD` → "VPĐD". Từ mới chỉ có một chữ đ thường thì vẫn khoá (`dddd` → "ddd"), vì đó là mã ngày của Excel.
- "ww" trên "ưa" cũng bỏ móc như mọi nguyên âm khác ("huaww" → "huaw").
- Chữ ư từ một phím w đứng riêng (D23) là một ngoại lệ khác. Khi sau chữ ư đó đã có nguyên âm khác, phím w sau không bỏ móc của nó mà là chữ cái. Khi kết thúc từ thì D4 khôi phục ("Warwick" giữ nguyên). "ww" → "w" vẫn theo D26.

**Hệ quả đã chấp nhận:**

- Từ tiếng Anh có chữ cái lặp trùng phím dấu thanh mất một chữ nếu gõ bình thường ("password" → "pasword", "coffee" → "cofee"). Muốn giữ thì gõ chữ đó 3 lần ("passsword", "cofffee").
- Từ tiếng Anh có chữ cái lặp trùng phím dấu thanh hoặc phím biến đổi mà chữ sau lần gõ đúp không còn dấu thì vẫn mất một chữ ("versus" → "veus"). Chữ còn dấu thì D4 khôi phục từ mốc trước lần gõ đúp ("worry" và "express" giữ nguyên).
- Backspace lùi qua chữ của phím gõ đúp rồi gõ lại thì từ thành chữ Việt ("tesst" ⌫⌫ "st" → "tét"); muốn giữ chữ gốc thì gõ đúp lại.
- "carr" ⌫ r ⌫ r ra "cr", vì Backspace trên "cả" bỏ cả chữ "ả" (D32).

**Vì sao:** khôi phục theo phím gốc thay vì chữ hiển thị làm các từ vừa là tiếng Anh vừa là âm tiết hợp lệ (test, best) không còn cách nào gõ ở chế độ Tiếng Việt. Backspace mở khoá vì chữ của phím gõ đúp là dấu hiệu người gõ chọn chữ gốc; xoá chữ đó thì "tiếng Việt thắng" của D4 áp dụng lại.

**Xem thêm:** ca thử của bộ gõ khác ở [`external-test-inputs/README.md`](internal/research/external-test-inputs/README.md) mục 1; mô phỏng sửa chữ ở [`EditingTypedText.md`](internal/research/EditingTypedText.md) mục 4.

### D27. Không có phím gõ nhanh ơ, ư

Telex của Dấu không có phím gõ nhanh `[` → ơ, `]` → ư. `[` và `]` luôn là dấu câu và kết thúc từ.

### D28. Đặt dấu tự do

Đặt dấu tự do mặc định bật (D15 (Cài đặt mặc định)).

- **Khi bật:** phím dấu thanh gõ ở đâu sau nguyên âm đầu cũng được, kể cả sau phụ âm cuối. Dấu thanh tự vào đúng nguyên âm và tự dời khi gõ thêm nguyên âm ("hof" + a → "hoà").
  - Phím d sau nguyên âm vẫn biến d đầu từ thành đ ("did" → "đi"); từ trùng thì tiếng Việt thắng theo D4.
  - Phím biến đổi (aa, ee, oo, w, dd; VNI 6, 7, 8, 9) và phím dấu thanh tác dụng lên nguyên âm hay phụ âm phù hợp trong từ, không cần đứng sát ("tuongw" → "tương").
- **Khi tắt:** phím dấu thanh chỉ có tác dụng khi gõ ngay sau nguyên âm, nhưng dấu đã đặt vẫn tự dời khi gõ thêm nguyên âm. Phím biến đổi nguyên âm (w, aa, ee, oo; VNI 6, 7, 8) vẫn tác dụng từ xa. d chỉ thành đ khi hai d liền nhau ("did" giữ "did").
- **Phím biến đổi khác loại:** gõ phím biến đổi lên nguyên âm đã có dấu phụ khác thì đổi sang dấu mới, kể cả trên cụm hai nguyên âm ("aaw" → "ă").

### D29. Telex đơn giản

Telex đơn giản là Telex, trừ một điểm: w chỉ biến đổi khi trong từ có a, o, u để nhận dấu trăng hoặc móc, không cần đứng sát (D28 (Đặt dấu tự do)). Không có các nguyên âm đó thì w là chữ w, nên "web", "www" gõ thoải mái. Như Telex, Telex đơn giản không có `[ ]` (D27 (Không có phím gõ nhanh ơ, ư)) và không có gõ tắt w → qu (D23).

**Xem thêm:** Simple Telex 1 của OpenKey ở [`OpenKeyNotes.md`](internal/research/OpenKeyNotes.md) mục 2.5.

### D30. Kiểm tra chính tả

Kiểm tra chính tả luôn chạy trong engine và không có công tắc riêng. Khi từ đã sai chính tả, engine ngừng biến đổi các phím tiếp theo, trừ phím đ trong chữ viết tắt (D31).

- Trong lúc gõ, engine chỉ xét từ có còn là **tiền tố** của một âm tiết hợp lệ hay không ("hocj" → "học"). Quy tắc đầy đủ của D31 chỉ áp khi kết thúc từ.
- Sau Backspace (D32), trạng thái sai chính tả tính lại từ chữ còn hiển thị, trừ từ đã dài quá 7 chữ cái (D33 (Độ dài từ)): từ đó vẫn chèn nguyên phím tới khi xoá hết.
- Công tắc "Tự khôi phục từ không phải tiếng Việt" chỉ điều khiển việc khôi phục, cả khi kết thúc từ lẫn giữa từ khi từ quá dài (D33).
- **Dấu thanh trên vần tắc:** "tiền tố hợp lệ" chỉ xét chữ cái, còn dấu thanh chỉ được kiểm theo D31 khi kết thúc từ. Vì vậy huyền, hỏi, ngã trên vần có âm cuối p, t, c, ch vẫn được nhận giữa từ ("hoc" + f hiện "hòc"). Khi kết thúc từ, D4 khôi phục từ đó.

**Hệ quả đã chấp nhận:** giữa từ tiếng Anh có thể nháy chữ có dấu ("mẻt…"). Khi tắt tự khôi phục, chữ sai chính tả ở lại.

**Vì sao:** nhận dấu thanh trên vần tắc giữa từ để người gõ vẫn sửa được dấu bằng phím dấu thanh khác ("hocfj" → "học") và vẫn đặt dấu tự do được (D28).

### D31. Âm tiết tiếng Việt hợp lệ

Định nghĩa này dùng cho D4, D20, D21 (Gõ tắt phụ âm) và D30, theo chính tả chuẩn.

- Phụ âm đầu thuộc danh sách chuẩn, có thêm "p" (pin, pa-tê).
- c, k, q, g, gh, ng, ngh phân bố theo chính tả. gh và ngh chỉ đứng trước i, e, ê. c, g, ng không đứng trước i, e, ê, y. k đứng trước i, e, ê, y. Theo luật nới cho địa danh thì k đứng trước mọi nguyên âm. c không đứng trước oa, oă, oe, uy, uê, uâ, vì chính tả viết qu. q luôn đi với u.
- iê không đứng đầu âm tiết mà viết là yê (yên). yê sau phụ âm chỉ có trong uyê (khuyên).
- Vần phải thuộc bảng vần hợp lệ do Dấu tự lập theo chính tả, không chép bảng của OpenKey. Bảng vần có "oao" (ngoao) và "uêu" (nguều).
- Vần kết thúc bằng p, t, c, ch chỉ mang sắc hoặc nặng, nên không có dấu thanh là không hợp lệ ("bak" với gõ tắt phụ âm vẫn giữ "bak").
- ă, â không đứng cuối âm tiết ("traw" khôi phục thành "traw").
- **Chữ cái đứng một mình:** từ chỉ gồm đúng một chữ ă hoặc â (có hoặc không có dấu thanh) hoặc một chữ đ được giữ khi kết thúc từ, hoa hay thường như nhau (`DD/c` → "Đ/c"). Muốn giữ chữ gốc thì gõ đúp phím (D26: `aaa` → "aa"). Với D20, chữ "a" hoặc "d" có sẵn sát con trỏ rồi gõ `a`, `w` hoặc `d` cũng là từ một chữ, nên ra "â", "ă", "đ".
- **Chữ viết tắt và giá tiền có đ:** một từ không phải âm tiết vẫn giữ đ khi kết thúc từ trong hai trường hợp.
  - Từ không có nguyên âm, hoa hay thường như nhau: `SDDT` → "SĐT", `NDD-CP` → "NĐ-CP", `NDD100` → "NĐ100", `50.000dd` → "50.000đ". Chữ y của "Qy" là viết tắt của "quy" nên không tính (`QyDD` → "QyĐ"). Riêng một chữ đ đứng trước chữ số mà không có chữ cái nào khác thì về phím đã gõ, như mã "DD1" và khối thi "D90" ở VNI.
  - Từ viết hoa cả từ và không có dấu thanh: `ATLDD` → "ATLĐ", `HDDBA` → "HĐBA", `DDUCA` → "ĐUCA". Chữ đ do phím d gõ sau nguyên âm (D28 (Đặt dấu tự do)) không tính, nên "DIED" và "DEDUCT" giữ nguyên.
- **Phím đ trong chữ viết tắt:** ở hai loại từ trên, phím đ (Telex `d`, VNI `9`) gõ ngay sau một chữ d biến chữ đó thành đ khi chữ d đứng đầu từ hay đứng sau phụ âm hoặc chữ số. Sau nguyên âm thì không, vì ở đó hai chữ d liền nhau là tiếng Anh ("ADD", "HIDDEN"). Từ đọc từ ứng dụng cũng theo luật này (D20: "HD" có sẵn + `D` → "HĐ"). Phím d gõ thêm nữa theo D26 (`HDDD` → "HDD").
- Phím dấu gõ ngay sau "qu" được nhận như sau "gi" ("qusa" → "quá"). "qui" vẫn không hợp lệ, vì chính tả chuẩn chỉ có "quy".
- b, m, p, v đi với âm đệm o, u là hợp lệ (buýt, voan), nên "more" → "moẻ" theo D4.
- **Nới cho địa danh:** k được đứng trước mọi nguyên âm (Kon Tum), "kr" được làm phụ âm đầu (Krông Pắc) và k được làm âm cuối **chỉ sau ă**, với cùng ràng buộc dấu như c (Đắk Lắk). Dấu không dùng danh sách ngoại lệ, cùng tinh thần với D4.
  - Vần "ăk" chỉ được nhận khi ă đã có trước k ("Lawks" → "Lắk"). Phím biến đổi gõ sau k ("lakws") không biến đổi.

**Hệ quả đã chấp nhận:**

- "AA", "DD", "aw", "dd" gõ hai phím ra "Â", "Đ", "ă", "đ"; muốn chữ gốc thì gõ đúp. Với luật nới cho địa danh, 5 trên 428 từ tiếng Anh đổi (karma → kẩm).
- Tên và mã tiếng Anh thuộc hai loại từ trên cũng đổi: "HDD" → "HĐ", "DDR4" → "ĐR4", "STDDEV" → "STĐEV", mã màu "ffdd00" → "ffđ00". Muốn chữ gốc thì gõ thêm một chữ d. Ở VNI, mã có 9 ngay sau d cũng vậy ("HD98" → "HĐ8"); muốn chữ số thì gõ thêm một phím 9 (D36).
- Đ đứng ngay sau nguyên âm ("DAĐT") và Ư trong chữ viết tắt ("BCĐTƯ") không gõ liền được. Với "DAĐT", người gõ viết "DA ĐT" rồi xoá dấu cách.

**Vì sao:** người dạy tiếng Việt gõ từng mặt chữ ("a, ă, â… d, đ") và chữ viết tắt "Đ/c" bắt đầu bằng một chữ đ đứng riêng. Chữ viết tắt có đ (SĐT, QĐ, LĐTBXH, ATLĐ) và giá tiền có trong mọi loại văn bản tiếng Việt, còn ở tiếng Anh thì "dd" gần như luôn đứng sau nguyên âm ("add", "middle"). k làm âm cuối chỉ sau ă vì cho k cuối ở mọi vần làm hỏng 19 từ tiếng Anh (ask → ák).

**Xem thêm:** ba điểm "qu", âm đệm sau b, m, p, v và hai vần "oao", "uêu" lấy từ ca thử ở [`external-test-inputs/README.md`](internal/research/external-test-inputs/README.md) mục 2.2; số đo của chữ viết tắt ở mục 7.3 cùng file.

### D32. Backspace

Backspace bỏ chữ cuối đang hiển thị cùng mọi dấu trên chữ đó. Dấu thanh nằm ở chữ khác thì giữ nguyên chỗ ("hoà" ⌫ → "ho", "toán" ⌫ → "toá").

- **Phím của chữ bị xoá:** sau Backspace, từ đi tiếp như khi chưa gõ các phím của chữ bị xoá, gồm phím thêm chữ đó và các phím dấu nằm trên nó. Vì vậy D4 (Từ nước ngoài) khôi phục theo các phím còn lại ("withq⌫␣" → "with␣", "windoes⌫⌫ws␣" → "windows␣").
- **Dấu mà chữ bị xoá đã dời:** chữ bị xoá có thể đã dời dấu thanh sang chữ khác hay làm cặp "uơ", "ưo" thành "ươ" (D35 ("uơ" và "ươ")). Phần đó ở lại trên màn hình tới phím kế tiếp. Phím đó, kể cả phím kết thúc từ, đưa chữ về đúng như các phím còn lại tạo ra ("muafn⌫" hiện "muà", "muafn⌫␣" → "mùa␣"; "thuowrk⌫␣" → "thuở␣").
- **Khi không còn phím để dựa:** mốc khôi phục là chữ đang hiển thị ở từ được đọc từ ứng dụng (D20), ở từ mà Dấu không chắc ⌫ đã xoá chữ nào (D11 (Kiểm tra ngữ cảnh), ý "⌫ trong từ") và ở từ hiếm mà không bộ phím còn lại nào ra chữ đó. Ở từ đọc từ ứng dụng có hai ngoại lệ là chữ đã nhớ của từ D4 vừa khôi phục sau gõ đúp, và từ D4 để nguyên như đã gõ khi ⌫ lùi vào rồi gõ lại chữ vừa xoá (D20, ý "Gõ lại chữ vừa xoá").
- **⌫ chỉ xoá gợi ý của app:** từ giữ nguyên, kể cả các phím của nó (D11, ý "⌫ trong từ").
- Ở chế độ thay tại chỗ, ⌫ luôn đi thẳng tới app và Dấu không thay chữ của từ đang gõ khi ⌫. Từ đứng trước một Return bị app giữ lại thì vẫn được khôi phục trước khi ⌫ đi (D4, ý "Ranh giới từ không tới bộ gõ").

**Hệ quả đã chấp nhận:** từ Việt gõ nhầm một chữ rồi ⌫ mà còn thiếu dấu thanh thì về đúng phím đã gõ khi kết thúc từ, như khi không gõ nhầm ("ddeq⌫p␣" → "ddep␣").

**Vì sao:** người gõ không phân biệt được từ đang gõ với từ đã nằm trong app (D13 (Gạch chân là đường lui cuối cùng)). ⌫ trên từ đã nằm trong app do app tự xoá chữ cuối cùng dấu trên chữ đó, nên ⌫ trong từ đang gõ làm đúng như vậy. Người gõ nhầm một chữ rồi xoá nó chờ kết quả như khi không gõ nhầm, còn lấy chữ đang hiển thị làm mốc thì từ tiếng Anh giữ lại chữ Telex dở ("ưith"). Dấu gõ lại từ đầu các phím còn lại và chỉ dùng chúng khi chữ ra khớp chữ đang hiển thị, nên phím và chữ không lệch nhau như ở OpenKey.

**Xem thêm:** bốn cách xử lý ⌫ so trên mọi âm tiết ở [`BackspacePolicy.md`](internal/research/BackspacePolicy.md); ba cách đặt mốc khôi phục sau ⌫ ở [`EditingTypedText.md`](internal/research/EditingTypedText.md) mục 4.2.

### D33. Độ dài từ

Từ dài hơn âm tiết dài nhất (7 chữ cái, như "nghiêng") được khôi phục ngay về chuỗi phím đã gõ nếu đã biến đổi, không chờ kết thúc từ. Dấu chèn nguyên mọi phím còn lại tới hết từ.

- Khi công tắc "Tự khôi phục từ không phải tiếng Việt" tắt, engine chỉ ngừng biến đổi mà không khôi phục (D30).
- Chữ viết tắt có đ (D31) cũng chèn nguyên phím từ chữ thứ tám nhưng giữ đ đã có ("ĐHBKTPHCM").
- Xoá hết từ bằng Backspace thì trạng thái chèn nguyên chấm dứt.

**Vì sao:** nhờ vậy bộ đệm có dung lượng cố định, không cấp phát thêm và không mất chữ.

### D34. Chữ hoa với phím biến đổi

Phím biến đổi và phím dấu thanh không đổi kiểu hoa của chữ. Chữ viết hoa hay thường theo chữ cái gõ đầu tiên ("dD" → "đ", "Dd" → "Đ").

### D35. "uơ" và "ươ"

Móc trên cặp u-o (Telex "uow"/"uwo", VNI "uo7") cho "uơ" khi cặp đứng cuối từ ("thuở") và tự thành "ươ" khi gõ thêm chữ sau ("nguwowif" → "người").

- **Thứ tự u + móc + o:** Telex "uwo" và VNI "u7o" theo cùng luật ("thuwor" → "thuở").
- Phím móc gõ thêm trên cặp đó thêm móc cho u ("nguwowif" → "người"), chứ không bỏ móc theo D26.

**Hệ quả đã chấp nhận:** "thuwowr␣" giữa từ thành "thưở", không phải vần hợp lệ, nên khi kết thúc từ D4 khôi phục phím đã gõ.

### D36. VNI: chữ số thành dấu

Với VNI, chữ số sau âm tiết hợp lệ thành dấu ("lan2" → "làn"), cùng luật tiếng Việt thắng (D4).

- Muốn giữ chữ số thì gõ đúp ("U223" → "U23", D26).
- Dấu chèn nguyên chữ số gõ khi bộ đệm rỗng ("2024"), trừ khi trước con trỏ là âm tiết hợp lệ mà D20 đọc lại: khi đó chữ số thành dấu như khi vừa gõ từ đó.
- Mục Cách gõ dấu của trang web ghi rõ luật này.

### D37. Cài bộ gõ

- **App chủ không chạy sandbox.** Bộ gõ vẫn chạy sandbox và không có quyền mạng (N2 (Bộ gõ không có quyền mạng)). App Group giữ nguyên.
- **Không đổi giữa các bản:** bundle ID, ID mode `….Dau.vi`, tên kết nối, tên file, tên tiến trình bộ gõ và ngôn ngữ của nguồn. Tên hiển thị và biểu tượng nguồn cũng nên giữ nguyên.
- **Bật lần đầu:** khi người dùng bấm "Bật Dấu", app chép bộ gõ, rồi ngay trước khi đăng ký xoá bộ đệm danh sách nguồn đầu vào của System Settings và của từng app (thư mục không có quyền thì bỏ qua và ghi nhật ký). App thoát System Settings nếu đang chạy, rồi xin macOS bật mục cha; macOS mở System Settings và hỏi "Allow “Dấu” to enable “…”?". Trên macOS 27.2, ở tài khoản đã từng cài Dấu, các bước này cho bật mà không cần đăng xuất.
- App chỉ tính là đã bật khi `com.apple.inputsources` › `AppleEnabledThirdPartyInputSources` có mục của Dấu, không tin cờ enabled của TIS. Sau khi bật, app quét lại một lượt; bộ đệm nào vẫn không có Dấu vì dựng lại giữa lúc xoá và lúc đăng ký thì app xoá rồi đăng ký lại một lần.
- Gỡ cài đặt chỉ xoá bộ đệm của System Settings (D16). Bộ đệm riêng của từng app vẫn nhớ bộ gõ đã gỡ; hậu quả chưa đo.
- **Đường lui:** hành vi bộ đệm không có tài liệu Apple và có thể khác ở bản macOS sau. Đọc lại không thấy mục của Dấu thì app hướng dẫn tự thêm bằng "+"; "+" không có Dấu thì người dùng đăng xuất một lần (Apple DTS).
- **Một app vẫn không chọn được Dấu** khi bộ đệm riêng của nó không xoá được (thư mục hệ thống bảo vệ). Dấu hướng dẫn đăng xuất rồi đăng nhập lại một lần ở màn "Đã bật" của onboarding, cửa sổ Báo lỗi và phần Hỏi đáp của trang tải về.
- Homebrew cask chỉ khai `app`.
- **Bản chủ:** Dấu.app nằm trực tiếp trong `/Applications`, tìm theo bundle ID chứ không theo tên file và không tính liên kết tượng trưng, là bản chủ của bộ gõ đã cài. `/Applications` không có thì bản nằm trực tiếp trong `~/Applications` là bản chủ. Một bản đang chạy là bản chủ khi mã băm chữ ký (cdhash) của nó trùng bản đó, bất kể chạy từ đường dẫn nào; thư mục có hơn một bản thì trùng bản nào cũng được. Khi đó mở bản nào thì bộ gõ theo bản đó. App không thêm màn yêu cầu xoá bớt.
- **Chỉ bản chủ cài và thay bộ gõ:** bản không phải bản chủ (ảnh đĩa, Downloads, thư mục build) không chép, không thay, không cài lại và không kiểm chữ ký bộ gõ đã cài. Khi bộ gõ chưa cài, bản đó hướng dẫn chuyển Dấu vào thư mục Applications rồi mở lại. Ở bản đó, cửa sổ Cài đặt, nút bật lại bộ gõ đã cài và nút gỡ cài đặt vẫn dùng được.
- **Bộ gõ đã cài là bản nhúng của bản chủ:** mỗi lần mở, bản chủ so mã băm chữ ký của bộ gõ đã cài với bản nhúng ở mọi kiến trúc, khác thì thay bằng bản nhúng mà không đổi trạng thái bật hay chọn. Bản chủ không so số phiên bản. Bộ gõ chưa cài thì bản chủ không làm gì, vì lần cài đầu do người dùng bấm.
- **Thay bộ gõ đã cài** (cài lại, nâng cấp, lùi bản):
  - App chép bản nhúng vào một thư mục tạm ẩn trong thư mục đích, gỡ cờ quarantine, kiểm chữ ký bản tạm, rồi đổi chỗ cả khối trong một bước, không ghi đè từng file lên bundle đang chạy.
  - App dừng bộ gõ cũ bằng một thông báo Darwin. Bộ gõ chốt từ đang gõ rồi tự thoát và chỉ thoát khi bundle trên đĩa không còn là bản nó đã chạy. Quá hạn mà bộ gõ còn chạy thì app chủ dừng đúng tiến trình bộ gõ của Dấu.
  - Khi bộ gõ cũ đang chạy lúc thay, app chủ chạy bản mới ngay sau khi bản cũ thoát, không mở cửa sổ và không đi qua đường người dùng tự mở bộ gõ. Nếu chờ macOS chạy bản mới ở phím kế tiếp thì các phím gõ trong khoảng một giây mà bản mới cần để khởi động đi thẳng vào app ở dạng thô. Khi không có tiến trình bộ gõ nào đang chạy, app không chạy bản mới; macOS chạy nó khi một app cần.
  - App không dừng tiến trình hệ thống nào (`imklaunchagent`, `TextInputMenuAgent`…), đăng ký lại bộ gõ và không đổi trạng thái bật hay chọn.
  - Lần thay diễn ra khi bản chủ vừa mở, lúc người dùng không gõ ở app khác (D7).
- **Kiểm chữ ký:** mỗi lần mở app và mỗi lần app lên trước, app kiểm bộ gõ đã cài theo một yêu cầu mã (code requirement): chữ ký hợp lệ ở mọi kiến trúc, chứng chỉ do Apple cấp, chứng chỉ lá thuộc Team ID của app chủ và định danh là bundle ID của bộ gõ. App chủ không có Team ID thì không bản nào đạt. Không đạt thì app hiện banner "Cài lại". Bản tạm lúc cài và thay cũng kiểm theo yêu cầu đó.
  - Mục "Cài đặt Dấu…" của bộ gõ kiểm app chủ trước khi mở, theo bundle ID app chủ và cùng Team ID với bộ gõ. Bản nào đọc được mà không đạt thì không được mở.
  - **Giới hạn:** kiểm chữ ký chỉ phát hiện, không chặn. Mọi tiến trình của người dùng ghi được `~/Library/Input Methods`. Bản thay thế giữ trạng thái đã bật nên macOS không hỏi lại. Chưa đo macOS có chặn bundle bị thay hay vẫn đưa phím cho nó; nếu vẫn đưa thì bản đó nhận phím tới lúc người dùng mở app chủ. Cách chặn là cài vào thư mục chỉ quản trị viên ghi được. Dấu chỉ cài cho từng tài khoản (`~/Library/Input Methods`) nên chấp nhận giới hạn này; cài cho cả máy để sau, khi có người dùng cần.
- **Chữ ký sai thì không tự thay:** khi bộ gõ đã cài có chữ ký sai hoặc khác Team ID, app không tự thay, kể cả khi nó khác bản nhúng; banner "Cài lại" hiện ra và người dùng bấm. Trong onboarding (D14 (Onboarding)), bước 2 hiện màn lỗi cài với nút "Cài lại" thay cho "Bật Dấu", cài lại xong mới bật. Bản chủ không bật một bộ gõ có chữ ký sai.

**Hệ quả đã chấp nhận:**

- Bản đổi biểu tượng thì macOS còn hiện biểu tượng cũ tới khi đăng xuất, vì Dấu không dừng tiến trình hệ thống giữ ảnh đó. Tên nguồn chưa đo, nên mọi bản giữ cùng tên (D25).
- Trong lúc một app giữ Secure Input (ô mật khẩu đang được chọn), người dùng không chọn lại được Dấu, vì macOS chỉ cho chọn bộ gõ bên thứ ba nằm ở `/Library/Input Methods` do root sở hữu. Dấu đang được chọn sẵn vẫn gõ được. Cài cho cả máy thì tránh được, nhưng cần quyền quản trị mỗi lần cài, cập nhật và gỡ, mà tài khoản thường (như máy công ty) không có.

**Vì sao:** app chủ phải chép bộ gõ, nâng cấp tại chỗ và dừng bộ gõ cũ, mà app có sandbox thì không gỡ được cờ quarantine và không dừng được app khác. Bộ đệm danh sách nguồn không tự làm mới khi có nguồn mới, nên app xoá nó để bật không cần đăng xuất; bản chủ giữ bộ gõ khớp bản app đã cài, kể cả khi lùi bản.

**Xem thêm:** [`InputMethodInstall.md`](internal/research/InputMethodInstall.md) (mục 6 nâng cấp; mục 1 và 3 số đo khi bật); cách mã làm ở [`Architecture.md`](internal/Architecture.md) mục "Cài, bật, thay, gỡ bộ gõ".

### D38. Chữ trên giao diện

- Chữ của Dấu theo ngôn ngữ giao diện của Dấu (D41).
- Mọi tên giao diện của macOS (System Settings, Keyboard, Input Sources, Allow, tên bàn phím…) hiện **đúng như macOS của người dùng đang hiện**, theo ngôn ngữ của macOS chứ không theo ngôn ngữ của app. Dấu lấy chữ từ chuỗi của hệ thống và không tự dịch.
- Tên "Thùng rác" (Trash) trong thông báo gỡ cài đặt cũng đọc từ chuỗi của macOS; không đọc được thì dùng tên tiếng Anh.
- Khi nói về khái niệm chung, câu tiếng Việt dùng thuật ngữ Apple tiếng Việt ("nguồn đầu vào", không phải "nguồn nhập liệu"), câu tiếng Anh dùng thuật ngữ Apple tiếng Anh ("input source").
- D38 áp cho chữ người dùng thấy. Tài liệu nội bộ có thể còn "nguồn nhập liệu".

**Vì sao:** hướng dẫn chỉ đúng khi tên khớp với thứ người dùng thấy.

### D39. Ủng hộ dự án

- Dấu nhận ủng hộ tự nguyện qua GitHub Sponsors và qua chuyển khoản trong nước bằng mã VietQR cho người không có thẻ thanh toán quốc tế. Dấu vẫn hoàn toàn miễn phí (D6): không có bản trả phí, không khoá tính năng, không quảng cáo.
- **Tiền ủng hộ đến tay người làm Dấu,** với tư cách cá nhân, như lời cảm ơn cho công sức. Một phần dùng cho chi phí của Dấu, trước hết là tài khoản Apple Developer Program (99 USD/năm) để ký Developer ID và notarize (D6). Trang web và app nói đúng điều này, không nói như thể tiền đến một nhóm hay tổ chức. Tài khoản Sponsors của `codefastlabs` và tài khoản ngân hàng nhận chuyển khoản là của người làm Dấu, người cũng lo phần thuế và pháp lý.
- **Mục tiêu tài khoản Apple:** mục Góp sức ghi mục tiêu này cùng trạng thái "đang gây quỹ" hay "đã đăng ký ngày …", không ghi số tiền. Trạng thái không nói tiền đăng ký đến từ đâu. Khoản đã chi từ tiền ủng hộ ghi ở phần "đã chi" như mọi khoản khác.
- **Người ủng hộ tự chọn số tiền.** Mã VietQR mang sẵn số tiền và nội dung người ủng hộ chọn, sinh ngay trên trình duyệt, không gọi dịch vụ ngoài (D45 (Trang web)). Không có số tiền nào được chọn sẵn.
- Chân trang tải về có liên kết "Ủng hộ dự án". Trang Cập nhật & hỗ trợ của app có hàng "Ủng hộ dự án" với nút "Ủng hộ…" mở mục Góp sức của trang web.
- **Ghi nhận người ủng hộ.** Dấu ghi công người ủng hộ ở bốn chỗ:
  - Trang Cập nhật & hỗ trợ của app có mục "Người ủng hộ". Danh sách đi kèm bản phát hành như danh sách tương thích (D7); app không tải danh sách qua mạng.
  - Mục Góp sức của trang web có phần Cảm ơn hiện cùng danh sách đó.
  - Ghi chú phát hành của mỗi bản nêu những người ủng hộ trong khoảng thời gian làm ra bản đó.
  - Mục Góp sức ghi tiền ủng hộ đã dùng vào việc gì, chỉ ghi khoản đã chi thật (N5).
- Danh sách tên nằm ở một file trong repo. App, trang web và ghi chú phát hành cùng lấy tên từ file đó.
- Dấu chỉ nêu tên khi người ủng hộ đồng ý. Ủng hộ qua GitHub Sponsors ở chế độ công khai tính là đồng ý. Người chuyển khoản VietQR muốn được nêu tên thì ghi tên vào nội dung chuyển khoản; Dấu không bao giờ nêu tên chủ tài khoản ngân hàng.
- Dấu không hiện số tiền, không xếp hạng người ủng hộ và không có huy hiệu hay đặc quyền nào trong app.

**Vì sao:** Dấu không có tài khoản người dùng và không gửi dữ liệu đi (D8, N2), nên ghi nhận là ghi công công khai có sự đồng ý, không phải đặc quyền xác minh qua mạng. Số tiền và xếp hạng lộ thông tin riêng và tạo áp lực.

### D40. Chữ dựng sẵn và phím z

- Chữ tiếng Việt dựng sẵn đến như một phím (từ bàn phím khác hay khi dán từng chữ) được coi là một chữ cái của từ đang gõ ("chuýên" → "chuyến").
- Chữ cái không có trong tiếng Việt (ß, ñ, ø, в…) là một chữ cái của từ đang gõ, nên cả từ là từ nước ngoài và giữ nguyên như đã gõ theo D4 ("Straßes" → "Straßes", "señor" → "señor"). Lỡ gõ một chữ như vậy rồi ⌫ thì từ trở lại như trước ("hocjß⌫" → "học"), trừ khi nó là chữ thứ tám, vì D33 (Độ dài từ) đã khôi phục cả từ. Ký hiệu như € và °, cùng chữ cái có mã sau U+7FFF, vẫn kết thúc từ. Luật này áp cho chữ có phím riêng, như ở bố cục tiếng Đức hay Tây Ban Nha. Chữ gõ bằng ⌥ hay phím chết thì theo D4: từ đang gõ chỉ reset.
- Trong Telex, phím z gõ khi từ chưa có dấu thanh là chữ z, không bỏ mũ hay móc ("kongoz" → "kongoz").

**Xem thêm:** ca thử ở [`external-test-inputs/README.md`](internal/research/external-test-inputs/README.md) mục 1.

### D41. Ngôn ngữ giao diện

App chủ và bộ gõ có tiếng Việt và tiếng Anh.

- **Chọn ngôn ngữ:** Dấu lấy ngôn ngữ đầu tiên có bản dịch trong danh sách ngôn ngữ ưu tiên của macOS, không có thì dùng tiếng Anh. Ngôn ngữ khác chỉ được thêm khi có người nói thạo duyệt bản dịch (N5).
- **String Catalog:** ngôn ngữ gốc là tiếng Anh (`developmentLanguage: en`) và khoá là câu tiếng Anh. Tiếng Việt là bản dịch và phải đủ mọi chuỗi; thiếu chuỗi nào thì người dùng Việt thấy tiếng Anh ở chuỗi đó.
- **Tên nguồn đầu vào:** "Dấu – Tiếng Việt" trên macOS tiếng Việt và "Dấu – Vietnamese" trên macOS tiếng Anh. macOS chọn tên theo ngôn ngữ hệ thống, Dấu không đổi được. ID input mode không đổi (D24, D37). Câu chữ của Dấu nhắc tên nguồn thì dùng đúng tên macOS đang hiện, như ở D38 (Chữ trên giao diện).
- **Nội dung song ngữ:** chỗ nào đặt hai thứ tiếng cạnh nhau, như ghi chú phát hành, hộp thoại cập nhật hay mẫu issue, thì tiếng Việt đứng trước.
- **Đặt ngôn ngữ riêng cho Dấu:** người dùng dùng mục ngôn ngữ riêng từng ứng dụng của macOS (System Settings › General › Language & Region › Applications). Dấu không làm ô chọn riêng. Cài đặt không có hàng "Ngôn ngữ" (N1). Menu bộ gõ theo ngôn ngữ hệ thống (câu hỏi mở "Bộ gõ trong mục ngôn ngữ riêng từng ứng dụng").

**Vì sao:** Dấu có hai nhóm người dùng, người Việt và người nước ngoài học tiếng Việt. Người Việt là nhóm chính, nên nội dung song ngữ đặt tiếng Việt trước. Khoá là câu tiếng Anh vì macOS tự lùi về ngôn ngữ gốc. Mục ngôn ngữ của macOS đã làm việc của một ô chọn riêng (N1).

### D42. Ngưỡng hiệu năng

Trước mỗi bản phát hành, chạy `scripts/selftest/load/heavy.sh` với bộ gõ bản Debug, 20 phím mỗi giây, ở Safari, Chrome, VS Code, lúc rảnh và dưới tải.

- Chữ gõ ra phải khớp đáp án ở mọi ô.
- Với phím có thay chữ, thời gian xử lý phía bộ gõ có p50 không quá 3 ms và p99 không quá 20 ms ở từng ô. Mỗi ô có khoảng 40 phím thay chữ, nên p99 của một ô là phím chậm nhất của ô đó.
- Đối chứng là Telex của Apple: chữ nó gõ ra dưới tải phải giống chữ của chính nó lúc rảnh, khác thì lần chạy đó không hợp lệ.
- Bộ nhớ của tiến trình bộ gõ (RSS, đo trước và sau mỗi nhóm) không quá 96 MB.
- Vượt ngưỡng thì không phát hành cho tới khi rõ nguyên nhân.

**Vì sao:** ngưỡng cao hơn mức cao nhất đã đo khoảng 1,4–1,6 lần, để một lần chạy xấu không gây báo động giả. Mức cao nhất đó là p50 1,92 ms, p99 14,2 ms và bộ nhớ 64 MB, đo bằng bản Debug trên máy M1 Pro ngày 10 và 12/11/2026. Đo trên bản Debug vì bản Release không ghi gì theo từng phím (D8). Lời gọi chẩn đoán của bản Debug nằm ngoài thời gian đo; chênh lệch giữa Debug và Release chưa đo.

### D43. Ô bỏ qua vùng thay chữ

Có ô nhận chữ của `insertText(_:replacementRange:)` nhưng bỏ qua vùng thay, nên chữ mới thêm vào sau thay vì thay chữ cũ. Các ô đã đo là Ghostty, terminal dựng bằng xterm.js (terminal tích hợp của VS Code và của Grok Build), terminal Reworked của WebStorm, ô chữ của CapCut và LibreOffice. Terminal trong app Claude cùng cơ chế nhưng chưa đo. Ô lệnh của Warp báo con trỏ ở `{0,0}`, nên Dấu không thay mà để phím đi nguyên; Warp có bỏ qua vùng thay hay không thì chưa đo. **Dấu không xử lý riêng các ô này** mà thay tại chỗ như mọi ô, nên chữ ở đó ra sai. Cách gõ đúng là gạch chân, do người dùng tự bật theo app (D13).

- **Ghostty, Warp, CapCut và LibreOffice mang nhãn "Đề xuất"** (D13). Ghostty cả app là terminal, nên bật gạch chân không hại ô nào khác. Ở Warp, ô lệnh là ô gõ chính và thay tại chỗ ở đó không đổi được chữ; các ô khác của Warp chưa đo. Ở CapCut và LibreOffice, ô chữ là ô gõ chính.
- **App mà terminal chỉ là một ô** (VS Code, Zed, Grok Build, app Claude, WebStorm) không được gắn nhãn vì terminal, vì bật gạch chân cho cả app thì mọi ô mất D20 chỉ để chữa một ô.

**Hệ quả đã chấp nhận:** không bật gạch chân thì chữ trong các ô này sai từ đầu tới cuối. Ở Ghostty và Warp có gạch chân, Return nhấn ngay sau từ đang gạch chân bị nuốt; đây là lỗi của hai app đó và Telex của Apple cũng bị. Gạch chân không có D20 (D13).

**Vì sao:** gạch chân đo ra đúng ở mọi ô đã đo, còn cách sửa tại chỗ đã thử cho terminal tốn khoảng 2 600 dòng mã và test mà vẫn không đạt. Mỗi nhánh riêng trong đường xử lý phím là thêm một chỗ có thể sinh lỗi.

**Xem thêm:** cơ chế theo từng bộ giao diện ở [`InPlaceSupport.md`](internal/research/InPlaceSupport.md), ở [`GhosttyInput.md`](internal/research/GhosttyInput.md) cho Ghostty và [`TerminalAndUnderline.md`](internal/research/TerminalAndUnderline.md) cho xterm.js; số đo ở [`Compatibility.md`](internal/Compatibility.md) mục 5.6, 5.9, 5.14, 6.8; cách sửa tại chỗ đã thử là phần mã mà commit `5eb1edb` gỡ.

### D44. Văn xuôi tiếng Việt

Tài liệu tiếng Việt viết thành câu đủ ý, tự nhiên, rõ ràng và chính xác, như một người viết tiếng Việt viết cho người khác đọc. Câu rút gọn đến mức người đọc phải tự điền chủ ngữ, vị ngữ hoặc tự đoán mối liên hệ giữa các vế thì chưa viết xong.

- Mỗi câu nói trọn một ý, có đủ chủ ngữ và vị ngữ. Nhiều ý ngang hàng thì mỗi ý một câu, xuống dòng hoặc sau gạch đầu dòng; mỗi gạch là một câu đủ ý, không phải cụm danh từ cộc. Các câu nối tiếp nhau viết thành đoạn văn, không nhồi nhiều việc vào một câu bằng dấu hai chấm, gạch chéo hay ngoặc đơn chỉ để lấy ngắn.
- Khi viết lại hoặc viết mới, giữ tối đa ý nghĩa gốc: không thêm sự kiện, không bỏ số đo, không làm lệch dữ liệu kiểm chứng, không đổi thuật ngữ trong [`Glossary.md`](internal/Glossary.md). Số N/D, mã lệnh và đường dẫn giữ nguyên.
- Luật áp cho mọi tài liệu markdown, kể cả sổ này, trừ `.claude/` (ý dưới). Tài liệu hiện có được viết lại từng bước, có đối chiếu với bản cũ.
- Văn bản trong `.claude/` (file agent, lệnh) viết bằng tiếng Anh, vì người đọc là agent; luật văn xuôi tiếng Việt không áp cho chúng. Chữ mà agent ghi vào tài liệu của repo, chat với người bảo trì và đầu ra của script vẫn theo D44.
- **Văn tiếng Việt, không văn dịch.** Câu theo cú pháp tiếng Việt, không theo khuôn câu tiếng Anh, ở cả tài liệu lẫn chuỗi giao diện tiếng Việt. Danh mục lỗi và cách sửa ở [`docs/CLAUDE.md`](CLAUDE.md) mục "Văn tiếng Việt, không văn dịch"; nguồn ở [`VietnameseProse.md`](internal/research/VietnameseProse.md).
- **Ghi chú phát hành viết như đang nói với người dùng Mac, không dịch từ bản tiếng Anh.** Thuật ngữ giữ tiếng Anh (app, editor, browser, Space, Return), chỉ tên có sẵn trên giao diện của Dấu mới viết tiếng Việt. Luật từ ngữ ở [`Glossary.md`](internal/Glossary.md) mục "Từ trong ghi chú phát hành". Câu được lược chủ ngữ khi người đọc vẫn hiểu ngay.
- Tiêu đề và cột nhãn dùng cụm danh từ rõ nghĩa, không viết tắt khó hiểu. Phần diễn giải, tóm tắt luật và ghi chú phân tích là văn xuôi đủ câu.
- Chuỗi giao diện theo quy chuẩn của macOS về độ dài và cách gọi tên, nhưng dấu câu và cú pháp theo luật văn tiếng Việt.
- Chữ trên trang web là lời giới thiệu sản phẩm, viết bằng giọng trong sáng và trang nhã. Tiêu đề và câu dẫn được viết gọn, dùng phép đối, từ láy và thành ngữ có nghĩa đen khớp nội dung, và không câu nào buộc phải mở bằng chủ ngữ "Dấu". Hướng dẫn từng bước, quyền riêng tư và hỏi đáp vẫn viết câu đủ ý. Luật văn tiếng Việt, không văn dịch áp cho mọi chữ trên trang.

**Hệ quả đã chấp nhận:** phần diễn giải dài hơn.

**Vì sao:** câu cụt buộc người đọc tự dịch lại trong đầu ở mọi loại tài liệu, nên luật không miễn trừ tài liệu nào mà người đọc là người. Trang web có giọng riêng vì câu đủ chủ ngữ ở mọi chỗ làm lời giới thiệu đọc như biên bản.

**Xem thêm:** [`docs/CLAUDE.md`](CLAUDE.md), mục "Thứ tự theo người đọc" và "Câu đủ ý".

### D45. Trang web

- **Công nghệ:** trang dựng bằng TanStack Start bản React và Tailwind CSS, prerender thành HTML tĩnh lúc build. Trang không có server lúc chạy, không dùng Nitro và không dùng API mà TanStack ghi là thử nghiệm. Vercel phục vụ đầu ra như file tĩnh.
- **Chỗ đặt:** mã trang nằm trong repo của Dấu, ở `site/`. `site/appcast.xml` giữ nguyên chỗ và được chép nguyên byte vào đầu ra. Trang đọc lúc build đúng các file dữ liệu app dùng (danh sách tương thích, người ủng hộ, D39 (Ủng hộ dự án)).
- **Ngôn ngữ:** tiếng Việt ở `/`, tiếng Anh ở `/en`, `x-default` trỏ về `/en` như cách D41 lùi về tiếng Anh. Trang không tự chuyển theo ngôn ngữ trình duyệt. App mở trang theo ngôn ngữ app đang hiện (D41).
- **Đo lượt xem:** trang đếm lượt xem bằng Vercel Web Analytics, không cookie, không định danh người đọc. Sự kiện (bấm tải về, sao chép lệnh Homebrew, đổi ngôn ngữ) đi qua `@codefast/tracking`, chỉ ở làn không cần đồng ý (`consentRequirement: "exempt"`), nên không có định danh ẩn danh, banner xin đồng ý, Google Analytics hay mạng quảng cáo. Ở gói Hobby, Vercel chỉ ghi lượt xem; mã gửi sự kiện giữ sẵn cho khi lên Pro. Trang không gọi bên thứ ba: script, điểm nhận số liệu và phông đều trên cùng tên miền.
- **Chỉ giao diện sáng:** trang chỉ có một bảng màu sáng và khai báo `color-scheme: light`, không đổi theo chế độ tối của hệ thống và không có nút chuyển.

**Vì sao:** trang tĩnh đủ cho nội dung trang, còn repo chung giữ appcast và dữ liệu dùng chung trên một đường, vì địa chỉ feed nằm trong mọi bản app đã phát hành. Trang chỉ đếm không cookie, không định danh để giữ tinh thần D8. Trang giới thiệu chỉ giữ một bảng màu như trang của Apple tiếng Việt ([`AppleVietnameseWebsite.md`](internal/research/AppleVietnameseWebsite.md)), nên mỗi artboard, ảnh chụp và lượt đo Lighthouse chỉ cần làm một lần.

**Xem thêm:** nội dung ở [`Website.md`](internal/Website.md); cấu hình và số đo ở [`WebsiteStack.md`](internal/research/WebsiteStack.md).

### D46. Viết hoa đầu câu

Khi người dùng bật tuỳ chọn này, chữ cái thường đầu tiên của một câu thành chữ hoa. Dấu xử lý chữ đó như khi người gõ nhấn ⇧, nên dấu, khôi phục từ (D4 (Từ nước ngoài)) và kiểu hoa (D34 (Chữ hoa với phím biến đổi)) theo đúng luật của chữ hoa ("camr own banj. henj gawpj laij" → "Cảm ơn bạn. Hẹn gặp lại"). Tuỳ chọn mặc định tắt (D15 (Cài đặt mặc định)).

- **Câu bắt đầu** ở đầu ô, đầu dòng mới và sau `.`, `!`, `?` kèm dấu cách. Giữa dấu kết câu và dấu cách có thể có dấu đóng ngoặc kép. Dấu mở ngoặc kép và "(" đứng ngay trước chữ thì tính là thuộc về chữ đó.
- **Không phải đầu câu:** sau dấu ba chấm, sau chữ viết tắt mà mỗi chữ cái có một dấu chấm ("v.v.", "U.S.") và sau dấu kết câu không kèm dấu cách ("dau.app").
- **Rút lại:** người gõ ⌫ ngay sau khi chữ hoa vừa hiện rồi gõ lại đúng chữ cái đó thì chữ giữ nguyên như đã gõ. Chữ đã giữ thường như vậy mà ⌫ rồi gõ lại ngay thì vẫn là chữ thường. Mọi trường hợp khác vẫn viết hoa, vì người gõ đang sửa lỗi gõ: gõ chữ cái khác, hay xoá cả từ rồi gõ lại ("chaop", xoá cả từ, "chaof" → "Chào"). Đã gõ xong từ mới muốn giữ chữ thường thì xoá về đầu câu, gõ chữ cái đó, ⌫ rồi gõ lại.
- **Phạm vi:** tuỳ chọn không áp dụng ở bốn chỗ.
  - App soạn mã, vì đầu dòng mã không phải đầu câu. Dấu nhận ra loại app này qua điều app tự khai trong Info.plist: app là terminal (vai trò `Shell`), hoặc app sửa (vai trò `Editor`) một loại tài liệu là mã nguồn. Dấu không dùng danh sách tên app (D5 (Quy tắc theo ứng dụng)).
  - App đang bật gạch chân (D13 (Gạch chân là đường lui cuối cùng)), vì chế độ đó không đọc chữ trước con trỏ.
  - Chữ gõ đè lên vùng chọn, vì phím đó đi thẳng cho app (N3 (Ít lời gọi vào ứng dụng đích)).
  - Ký tự Dấu giữ lại sau phím tắt (D11 (Kiểm tra ngữ cảnh), ý "Bản sao phím bổ trợ"), vì khi đó app còn trả lời theo trạng thái trước phím tắt.
- **Lời gọi vào app:** Dấu dùng chữ mà lần đọc của D20 (Thêm dấu cho từ đã gõ) đã lấy và các ký tự Dấu vừa gõ. Khi hai nguồn đó chưa đủ để biết, Dấu hỏi `selectedRange` và đọc chữ, mỗi thứ một lần, ở chữ cái đầu của từ. Đó là khi D20 đang tắt và khi con trỏ vừa đổi chỗ rồi người gõ dấu cách hay dấu câu trước. Lần đọc như vậy không nhận được gì thì Dấu thôi đọc tới lần kích hoạt sau, và chữ giữ nguyên như đã gõ.

**Hệ quả đã chấp nhận:** từ sau chữ viết tắt có một dấu chấm được viết hoa ("TP. hồ" → "TP. Hồ", "vd. cà phê" → "vd. Cà phê"). Ô tên đăng nhập và ô địa chỉ cũng nhận chữ đầu viết hoa, vì IMK không cho biết loại ô. App soạn mã không khai loại tài liệu nào thì Dấu không nhận ra. Cả ba ca đều sửa được bằng ý "Rút lại" hoặc bằng cách tắt tuỳ chọn. Khi trước con trỏ app chỉ cho thấy đúng một dấu cách, Dấu giữ chữ như đã gõ, vì Google Docs luôn chỉ đưa một ký tự dù con trỏ ở giữa câu. Cũng ở Google Docs khi không bật gạch chân, chữ đứng ngay sau "(" hay dấu mở ngoặc kép ở giữa câu bị viết hoa.

**Vì sao:** đây là ngoại lệ có lý do đo được của N1 (Không làm lại việc hệ thống đã có). Cài đặt "Capitalize words automatically" của macOS bỏ sót mọi từ có phím cuối làm đổi chữ, mà dấu thanh thường gõ ở cuối từ. Cài đặt đó cũng không chạy khi app tắt tự sửa chính tả. Tuỳ chọn mặc định tắt vì nhiều ô không chứa câu văn.

**Xem thêm:** số đo cài đặt của macOS ở [`Compatibility.md`](internal/Compatibility.md) mục 6.1.

### D47. Hai dấu cách thành dấu chấm

Gõ hai dấu cách liền nhau sau một từ thì dấu cách đầu thành dấu chấm ("xong", hai dấu cách, "banj" → "xong. bạn"). Dấu làm điều này khi cài đặt "Add period with double-space" của macOS đang bật và không có tuỳ chọn riêng.

- **Khi nào đổi:** theo luật của macOS. Hai lần nhấn cách nhau dưới 0,4 giây, lần sau không phải do giữ phím, và ký tự trước dấu cách đầu không phải khoảng trắng hay dấu ngắt (`.`, `,`, `!`, `?`, `:`, `;`, `-`, gạch ngang dài).
- **Phạm vi:** không áp dụng ở app soạn mã (cách nhận ra ở D46 (Viết hoa đầu câu)), vì ở đó hai dấu cách dùng để căn cột và đứng trước chú thích cuối dòng. App đang bật gạch chân (D13 (Gạch chân là đường lui cuối cùng)) cũng không áp dụng, vì chế độ đó không đọc chữ trước con trỏ.
- **Lời gọi vào app:** dấu cách thứ hai hỏi `selectedRange` một lần, đọc chữ một lần và gửi một `insertText` thay dấu cách đầu bằng dấu chấm và dấu cách. Dấu cách giữ nguyên như đã gõ khi app không cho đọc chữ, khi app chỉ đưa cho bộ gõ từ đang gõ hoặc khi câu trả lời có thể là của app chậm (D11 (Kiểm tra ngữ cảnh), ý "App trả lời chậm").
- **Từ macOS vừa sửa:** ở các ô mà macOS tự sửa chính tả (D11, ý "App trả lời chậm"), macOS có thể sửa từ ngay ở dấu cách đầu ("Trangg" thành "Trang"). Dấu chấm khi đó đứng sau từ đã sửa ("Trang. ").

**Hệ quả đã chấp nhận:**

- Ở app soạn mã, bộ gõ của Apple vẫn đổi thành dấu chấm còn Dấu thì không.
- Ở ô có thể trả lời chậm, như trang trong Chrome, khi Thay thế văn bản vừa đổi độ dài của từ ở dấu cách đầu thì hai dấu cách giữ nguyên. Vị trí con trỏ lúc đó trông giống câu trả lời của app chậm, mà thay nhầm chỗ thì hỏng chữ đã gõ.

**Vì sao:** đây là ngoại lệ có lý do đo được của N1 (Không làm lại việc hệ thống đã có). macOS chỉ đổi khi bộ gõ trả cả hai dấu cách về cho app, còn Dấu tự chèn mọi dấu cách để chữ không đảo thứ tự (N3 (Ít lời gọi vào ứng dụng đích)).

**Xem thêm:** cơ chế và luật của macOS ở [`IMKAPINotes.md`](internal/research/IMKAPINotes.md) mục "Hai dấu cách thành dấu chấm"; số đo theo app ở [`Compatibility.md`](internal/Compatibility.md) mục 6.1.

## Đã biết nhưng không làm

Bộ gõ khác có các tính năng dưới đây, còn Dấu cố ý không làm; muốn làm thì sửa quyết định được dẫn trước. Cột "Bộ gõ khác có" theo `docs/internal/research/OpenKeyNotes.md` (OpenKey) và `docs/internal/research/external-test-inputs/README.md` (uvie-rs); "—" là chưa đối chiếu.

| Tính năng | Bộ gõ khác có | Vì sao Dấu không làm |
|---|---|---|
| Macro, gõ tắt văn bản | OpenKey | D3, N1 |
| Bảng mã cũ (TCVN3, VNI-Windows, CP1258, Unicode tổ hợp), nhớ bảng mã theo ứng dụng | OpenKey | D3 |
| Công cụ chuyển mã, kể cả chuẩn hoá Unicode cho chữ dán vào | OpenKey | D3, N1 |
| Tự đổi Việt/Anh theo ứng dụng | OpenKey | D5, D2 |
| Từ điển tiếng Anh để giữ từ tiếng Anh | — | D4 |
| Quick Telex (cc → ch, nn → ng…) | OpenKey | D21 |
| `[ ]` thành ơ ư | OpenKey | D27 |
| Phím chuyển Việt/Anh riêng (nhấn-nhả ⌃ hoặc ⇧), tiếng bíp khi chuyển | OpenKey | D2 |
| Tạm tắt bộ gõ hoặc kiểm tra chính tả bằng nhấn-nhả ⌃/⌘ | OpenKey | D2, D30 |
| Biểu tượng riêng trên thanh menu, mục "Thoát" | — | D2, N1 |
| Thông báo nổi và âm thanh khi chuyển Việt/Anh | — | D2, N1 |
| Thống kê gõ phím, telemetry | — | D8 |
| Phát hành trên Mac App Store | — | D6, D37 |
| Tự thêm mũ/móc còn thiếu để từ thành hợp lệ ("thuocs" → "thuốc"), tự tách âm tiết giữa từ ("neeboo" → "nê" + "bô") | uvie-rs | D20, D30 |

## Đã cân nhắc và loại bỏ

Các cách làm dưới đây đã bị loại.

- Rust/WASM và đa nền tảng.
- Thử gõ trên trang web.
- Event tap kèm Backspace giả (cách của OpenKey).
- Gửi ký tự xoá DEL qua InputMethodKit cho terminal (D43), vì không đạt và tốn mã.
- Gạch chân mặc định cho Ghostty (D13). Ghostty chỉ mang nhãn "Đề xuất" và người dùng tự bật gạch chân, vì mặc định theo bundle ID là mã Dấu phải giữ cho một app mà nhiều người dùng không cài.
- Ghi bundle ID của app đang gõ ở mức riêng tư (`.private`) trong log bản Release (D8), vì giờ của dòng log vẫn lộ lúc gõ.
- Dùng `NSSpellChecker` trong đường nóng.
- Nhúng engine UniKey qua C++ interop.
- Chạy engine OpenKey làm đáp án cho test (oracle).
- Tách engine ra giấy phép MIT hay MPL riêng.
- Nâng giới hạn lịch sử thao tác của D11, hay giữ vị trí tự theo dõi với mọi câu trả lời lùi không chứng minh được trong loạt phím dồn.
- Sau phím tắt ở Chrome (D11, ý "Sau phím tắt" và "Bản sao phím bổ trợ"): không neo vị trí, chờ app áp phím tắt rồi mới xử lý phím, hay tin câu trả lời của app khi phép chứng minh không qua. Không neo thì câu trả lời chậm thay nhầm chỗ; chờ trong lúc xử lý phím không được vì Chrome chỉ áp phím tắt sau khi bộ gõ trả phím (Dấu giữ chữ mà vẫn trả phím ngay); tin câu trả lời thì thay nhầm chỗ khi vị trí neo là vị trí trước phím tắt.
- Chỉ coi chữ dạng phần đầu là bằng chứng app chậm sau khi client đã đưa ⌫ hay phím di chuyển trong lần kích hoạt, để chữ đã xoá không hiện lại trong Terminal của macOS. Luật này làm Firefox gõ sai khi trang bận, ngay từ đầu lần kích hoạt ([`UnseenEdits.md`](internal/research/UnseenEdits.md) mục 3.3).
- Dấu tự gõ bằng chữ đánh dấu ở từng từ của ô không thay được chữ, như ô của CapCut và LibreOffice (D43). Cách này nhận ra ô mà không theo tên app và gõ đúng ngay từ từ đầu, nhưng gạch chân là lựa chọn của người dùng (D13): Dấu chỉ đề xuất bằng nhãn.
- Các cách cho Google Docs gõ được. Google Docs vẫn sai khi thay tại chỗ và là giới hạn đã biết ([`Compatibility.md`](internal/Compatibility.md) mục 5.10; nguyên nhân ở [`WebEditorInput.md`](internal/research/WebEditorInput.md)). Các cách đã loại:
  - Danh sách trang theo URL cần quyền Trợ năng (N4).
  - Input mode "Tiếng Việt (gạch chân)" thứ hai trái D2, vốn chỉ cho một input mode.
  - Quy tắc theo app ba trạng thái không tách được Google Docs với các tab khác trong cùng trình duyệt.
  - Mọi đường sửa thay tại chỗ ngay trong Google Docs trong tầm bộ gõ đã thử và không được.
  - Gạch chân cho mọi app làm mọi app mất D20. Telex của Apple chỉ gạch chân ở một số app, như app Chromium và Electron, và thay tại chỗ ở các app của Apple ([`IMKCapabilities.md`](internal/research/IMKCapabilities.md) mục 5).
  - Tự nhận ra ô giấu chữ và tự gạch chân riêng ô đó làm Dấu đổi cách gõ mà người dùng không chọn và không tắt được.
  - Cài đặt trợ năng trong Google Docs hay Telex của Apple cho tab Google Docs là cách vòng người dùng phải tự làm.
  - Gạch chân vô hình không làm được, vì Google Docs tự vẽ gạch chân cho chữ đang soạn.

## Câu hỏi mở

Mục này chỉ giữ câu chưa có trả lời. Khi một câu đã được trả lời, luật chuyển vào quyết định liên quan và câu hỏi rời khỏi mục này.

- **Hộp thoại và đăng xuất khi bật bộ gõ** (D37): trên macOS 27.2 và 15.8.1, bật có hộp thoại xin phép và không cần đăng xuất. Chưa biết điều đó có đúng trên macOS 14, macOS 26, với bản ký Developer ID (kể cả bản mang quarantine) và trên tài khoản macOS mới hay không.
- **Bản chủ trong `~/Applications`** (D37): sandbox của bộ gõ không đọc được bản trong thư mục nhà, nên mục "Cài đặt Dấu…" không kiểm được chữ ký của bản đó và chỉ mở nó khi `/Applications` không có bản nào đạt. Việc mở nó từ sandbox có chạy thật không thì chưa đo.
- **Bộ gõ trong mục ngôn ngữ riêng từng ứng dụng** (D41): chưa biết mục đó có chọn được bộ gõ Dấu không. Nếu chọn được, cũng chưa biết menu bộ gõ có đổi theo không.
- **VoiceOver đọc tên nguồn tiếng Việt** (D17): chưa biết VoiceOver có đọc đúng "Dấu – Tiếng Việt" khi macOS để tiếng Việt không.
- **Tên "Dấu"** (D24): việc tra nhãn hiệu (Cục Sở hữu trí tuệ VN) chưa làm. Bộ gõ macOS DauKey (`emizuki/daukey`) có tên đọc gần giống, nhưng định danh không trùng.
