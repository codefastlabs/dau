# Gõ trong Google Docs: các bộ gõ macOS khác làm gì

Google Docs trong Chrome và Safari làm Dấu sai chữ: mọi lần thay hai, ba ký tự đều hỏng, vì Google Docs báo vị trí con trỏ luôn là `(1, 0)` và trước con trỏ chỉ đưa bộ gõ một ký tự (số đo và chẩn đoán: [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10). File này ghi các bộ gõ tiếng Việt khác trên macOS, nhất là bộ gõ dựng trên InputMethodKit (IMK) như Dấu, gõ vào Google Docs bằng cách nào, để chọn cách sửa cho Dấu. Người góp mã đọc trước khi đổi cách Dấu gõ vào Google Docs.

Cách ghi: mỗi khẳng định ghi nguồn. "Đọc mã" là điều đọc thấy trong mã nguồn của dự án đó, tả bằng lời của file này (không chép mã, D10 (Engine tự viết)). "Tác giả ghi" là điều chú thích, tài liệu hay trả lời issue của dự án nói, chưa ai kiểm lại. "Suy luận, cần kiểm chứng" là ý của file này. Không chạy mã của dự án nào.

## Hiện trạng (02/12/2026)

### Bảng tóm tắt

| Bộ gõ | Kiến trúc | Sửa chữ đã gõ | Trong Google Docs |
|---|---|---|---|
| VietTelex | IMK; thêm event tap khi có quyền Trợ năng | mặc định thay tại chỗ (`insertText` với `replacementRange`); app hay ô không đạt thì chữ đánh dấu (marked text) hoặc event tap | nhận ra ô Google Docs qua URL bằng Accessibility và ép chữ đánh dấu; không có quyền Trợ năng thì mọi ô của trình duyệt đều chữ đánh dấu (mục 1) |
| XKey (XKeyIM) | IMK; khi có quyền thì event tap làm hết | chữ đánh dấu ở mọi app; bỏ chế độ thay tại chỗ, trừ Spotlight, Raycast, Alfred | không quyền: chữ đánh dấu. Có quyền: event tap, quy tắc riêng cho Google Docs (gửi chậm, từng ký tự, ký tự rỗng trước) (mục 2) |
| Phím Việt | IMK (bản chính); app event tap tách riêng | chữ đánh dấu cho tới khi app chứng minh đọc lại đúng ở hai vị trí khác nhau, rồi thay tại chỗ, kiểm sau mỗi lần ghi | không có xử lý riêng; tác giả ghi Google Docs sẽ tự về chữ đánh dấu, ô kiểm thử Google Docs còn trống (mục 3) |
| VieLotus (Sen Việt) | IMK; không event tap, không xin quyền Trợ năng | chọn theo nhóm app đoán từ bundle id: thay tại chỗ ở app AppKit (Safari, Notes, Xcode); chữ đánh dấu ở app Chromium và Electron; app thay tại chỗ mà vị trí lệch thì cả app về chữ đánh dấu | không có xử lý riêng; Chrome dùng chữ đánh dấu như mọi app Chromium, Safari thay tại chỗ tới khi thấy lệch (mục 12) |
| fcitx5-macos (fcitx5-unikey, fcitx5-bamboo) | IMK | luôn chữ đánh dấu cho cả từ; chốt bằng `insertText` không có vùng thay | không có xử lý riêng (mục 4) |
| KeyIn, VietIME, InputKey, GoTiengViet (isthaison) | IMK | chỉ chữ đánh dấu | không có xử lý riêng (mục 5) |
| Telex của Apple | IMK | chữ đánh dấu | gõ đúng (Dấu đo, [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10); tác giả VietTelex cũng ghi bộ gõ của Apple gạch chân trong Google Docs; theo WebKit, Telex đơn giản thay tại chỗ và chỉ lùi về chữ đánh dấu khi app không áp đúng (mục 6) |
| OpenKey, EVKey, Gõ Nhanh, PHTV, goxkey, DauKey, VnKey; XKey.app | event tap, Backspace giả | xoá bằng Backspace giả rồi gõ chữ mới | tuỳ chọn hay quy tắc "gửi từng phím", gửi chậm, ký tự rỗng trước (mục 7) |
| Keyman (SIL, nhiều thứ tiếng) | IMK, kèm gửi phím ⌫ giả (cần quyền Trợ năng) | app "tuân thủ": thay tại chỗ bằng `insertText` với vùng thay; app khác: ⌫ giả rồi chèn | Chrome bị ghi cứng là app không tuân thủ, vì Google Docs (mục 11.1) |
| macSKK, Gureum, Squirrel, OpenVanilla, iAvro (tiếng Nhật, Hàn, Trung, Bangla) | IMK | chữ đánh dấu; macSKK đưa chữ vừa chốt về chữ đánh dấu, chỉ sau khi đọc lại thấy đúng chữ đó | không có xử lý riêng (mục 11.2) |

### Kết luận

- **Không bộ gõ IMK nào đã đọc gõ Google Docs bằng thay tại chỗ.** VietTelex ép chữ đánh dấu cho cả từ riêng ở Google Docs; XKeyIM khi không có quyền Trợ năng, fcitx5-macos và các bộ gõ ở mục 5 dùng chữ đánh dấu ở mọi app; Phím Việt dùng chữ đánh dấu tới khi app chứng minh đọc lại đúng; VieLotus dùng chữ đánh dấu ở mọi app Chromium, kể cả Chrome (mục 12). Tác giả VietTelex ghi rằng chữ đánh dấu là cách duy nhất chạy đúng với trình soạn thảo của Google Docs (mục 1). Khớp với số đo của Dấu: Telex của Apple gõ đúng ở đó. Theo hai tác giả khác thì nó cũng dùng chữ đánh dấu (mục 6; Dấu chưa đo điều này).
- **Nhận ra ô Google Docs:**
  - VietTelex đọc URL của vùng web đang có con trỏ bằng Accessibility, nên cần quyền Trợ năng. Dấu không xin quyền đó (N4 (Không tự đổi cài đặt hệ thống), ý cuối).
  - Chỉ dùng IMK thì có Phím Việt: một app được tin khi đọc lại đúng ở **hai vị trí khác nhau**. Tác giả ghi lý do: app báo một vị trí sai cố định chỉ có thể trùng đúng ở một vị trí. Đây chính là ca `(1, 0)` của Google Docs. Nhưng Phím Việt tin hay không theo cả app (bundle id), nên một tab Google Docs làm cả Chrome về chữ đánh dấu tới hết phiên (mục 3).
  - VietTelex có thêm một phép thử riêng từng ô chỉ dùng IMK: kiểm sau lần thay, hỏng hai lần thì ô đó về chữ đánh dấu. "Ô" được tính lại khi bộ gõ được kích hoạt và khi có click hay phím tắt, vì theo tác giả, Chromium báo cả cửa sổ là một client IMK. Phép thử này không bắt được Google Docs: theo tác giả, ô nhập ẩn của Google Docs tự báo một vị trí nhất quán (mục 1).
- **Vì sao trước con trỏ bộ gõ chỉ thấy một ký tự (đọc mã Chromium, mục 8 và 10).**
  - Ở Chrome cho macOS, `selectedRange` và `attributedSubstring(forProposedRange:actualRange:)` trả từ một bản sao chữ quanh vùng chọn mà trang gửi lên, không hỏi trang ngay lúc gọi.
  - Khi ô dùng EditContext, bản sao đó cắt từ chính chuỗi `editContext.text` mà trang tự đặt, tối đa 100 ký tự mỗi bên vùng chọn.
  - Một kỹ sư Mozilla viết (W3C edit-context issue #151, 10/2026) rằng Google Docs dùng một phần tử EditContext vô hình (không phải canvas) và vẽ canvas đè lên. Không có nguồn nào nói Google Docs đặt bao nhiêu chữ vào đó.
  - Dấu đã đo (17 và 22/11/2026, mục 10.6): trước con trỏ chỉ có đúng một ký tự ở cả hai trình duyệt. Ở Chrome, đó là ký tự ngay trước con trỏ; từ vị trí 1 trở đi còn một đoạn chữ dài gần bằng câu đã gõ, nhưng không phải chữ nằm sau con trỏ. Ở Safari, cả ô chỉ có một ký tự vô hình (zero-width) Google Docs đặt sẵn.
- **Thay tại chỗ trong Google Docs (mục 10):** không có đường nào chỉ dùng API chính thức để thay quá một ký tự. Sửa nhiều bước qua cửa sổ đã đo và không được (mục 10.6 A).
  - Gửi thẳng vùng thay rộng hơn vị trí, `(0, N)` với N từ 2 trở lên, không chạy (đã đo 22/11/2026, mục 10.6 C). Ở Chrome, Google Docs không áp lần thay đó và tab thôi áp đúng mọi lần thay sau cho tới khi tải lại trang. Ở Safari, Google Docs chỉ thay một ký tự.
  - Đọc lại trong lúc đang xử lý một phím không thấy thay đổi: Dấu đã đo ở Chrome ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 6.2).
  - Sửa nhiều bước theo cửa sổ một ký tự, chạy sau khi phím đã xử lý xong: không được. Ở Chrome, xoá ký tự trong cửa sổ xong thì cửa sổ không trượt về chữ trước mà hiện một dấu cách. Tab đó thôi nhận mọi lần thay chữ cho tới khi tải lại trang; ở Safari cửa sổ không có chữ thật để bắt đầu (mục 10.6 A).
  - Các tuỳ chọn hỗ trợ tiếp cận của Google Docs không đo: kể cả khi chạy được, chúng chỉ là cách vòng người dùng phải tự bật (mục 10.6 B).
  - Một đề xuất đang ở giai đoạn prototype trong Chromium (`contextrequest`, 10/2026) sẽ cho bộ gõ xin thêm chữ quanh con trỏ, nếu Google Docs dùng nó.
- **Bộ gõ IMK cho tiếng khác (mục 11):** không bộ nào thay tại chỗ được trong Google Docs chỉ bằng API chính thức.
  - Keyman là bộ gõ IMK duy nhất tìm được có cùng cách làm với Dấu: thay chữ đã xuất bằng `insertText` có vùng thay, sau khi kiểm app bằng `selectedRange`. Keyman ghi cứng Chrome (cả app) là "không tuân thủ" từ 12/2023. Chú thích trong mã nói lý do: Google Docs trả một vị trí tương đối nhưng sai, nên không tự phát hiện được.
  - Ở app không tuân thủ, Keyman xoá bằng phím ⌫ giả gửi qua `CGEventPost`, nên cần quyền Trợ năng: trái N4 và là cách Dấu đã loại.
  - Các bộ gõ IMK khác (tiếng Nhật, Hàn, Trung, Bangla, Ấn Độ) đều soạn bằng chữ đánh dấu. Không bộ nào có xử lý riêng cho Google Docs.
  - Không tìm được nguồn đáng tin nói chuyển lại tiếng Nhật chạy hay không trong Google Docs.
  - Công cụ nhập liệu dựng sẵn của Google Docs chỉ hiện với ngôn ngữ không dùng chữ Latin, theo trang trợ giúp.
- **Chế độ chữ nổi (⌘⌥H) của Google Docs:** không tìm thấy nguồn nào nói nó đổi chữ mà bộ gõ đọc được. Nguồn gần nhất: người dùng Squirrel (bộ gõ tiếng Trung, IMK) báo rằng bật "screen magnifier support" trong Cài đặt hỗ trợ tiếp cận của Google Docs sửa vị trí khung chọn chữ. Vậy các tuỳ chọn hỗ trợ tiếp cận của Google Docs có đổi ô nhập ẩn, ít nhất về vị trí; về chữ thì chưa ai nói (mục 9). Chỉ đo mới trả lời được.
- **Không giấu được gạch chân của chữ đang soạn trong Google Docs (bản thử Debug, đọc mã Chromium và WebKit, mục 10.7).** Bản thử gửi chữ đánh dấu với năm bộ thuộc tính khác nhau: chuỗi trơn, kiểu gạch chân 0, gạch chân màu `NSColor.clear`, chuỗi có thuộc tính rỗng và chỉ có nền `NSColor.clear`. Google Docs vẫn gạch chân chữ đang soạn với cả năm bộ, trên cả Chrome và Safari, kể cả hai bộ mà theo mã Chromium thì trang không nhận đoạn gạch chân nào. Vậy Google Docs tự vẽ gạch chân, và bộ gõ không đổi được điều đó qua thuộc tính. GoTiengViet (isthaison) dùng kiểu gạch chân 0 để giấu gạch chân, nhưng cách đó không có tác dụng ở cả hai trình duyệt.

### Ý cho cách sửa của Dấu (suy luận, cần kiểm chứng)

Các phương án đã xét cho Google Docs, đối chiếu với điều bộ gõ khác làm và với `docs/Decisions.md`. Các cách đã loại và lý do nằm ở `docs/Decisions.md` mục "Đã cân nhắc và loại bỏ"; Google Docs là giới hạn đã biết.

- **Tự bật chữ đánh dấu cho từng ô khi con trỏ đứng yên.**
  - Bộ gõ khác: Phím Việt và VietTelex làm gần như vậy, chỉ bằng IMK.
  - Tín hiệu Dấu đã có: ở phím có thay chữ, `selectedRange` vẫn là `(1, 0)` sau khi Dấu đã gõ vài chữ vào đó. Đây là tín hiệu "vị trí sai cố định" của Phím Việt và cùng loại với "app báo con trỏ sai" mà VietTelex dùng.
  - Giới hạn chung của hai bộ gõ đó: từ đang gõ khi phát hiện thì không cứu được, vì các chữ trước đã nằm trong tài liệu và Google Docs không cho thay chúng. Phím Việt tránh từ hỏng đó bằng cách gõ chữ đánh dấu cho hai từ đầu của mọi app.
  - Đơn vị nhớ: tác giả VietTelex ghi Chrome báo cả cửa sổ là một client. Dấu đo thấy khác (25/11/2026, máy M1 Pro, Chrome 157.0.8103.79, bản Debug có log định danh client): mỗi tab là một client IMK riêng với một controller riêng của Dấu, và quay về tab nào thì nhận lại đúng client và controller của tab đó. Vậy trạng thái giữ trong controller là trạng thái của tab và còn nguyên khi chuyển tab. VietTelex quên khi có click, phím tắt hay kích hoạt lại.
  - Dấu không làm hướng này, vì khi đó Dấu tự đổi cách gõ mà người dùng không chọn (`docs/Decisions.md` mục "Đã cân nhắc và loại bỏ"). Số đo của hướng này, trên bản Debug có tự gạch chân (26/11/2026, máy M1 Pro, macOS 27.2.1, Chrome 157.0.8103.79, Safari 27.2, 80 ± 30 ms): ở mỗi tab mới, Google Docs trên Safari sai một từ đầu rồi đúng hết câu (3/3 lượt), trên Chrome sai hai từ đầu rồi đúng hết câu (3/3 lượt); Cursor, Word trên web, Chrome trang bận và VS Code không bị nhận nhầm.
- **Cài đặt phía người dùng trong Google Docs** (chế độ chữ nổi, hỗ trợ trình đọc màn hình, hỗ trợ kính lúp): không có nguồn nói nó sửa được. Dấu không đo, vì kể cả khi chạy được thì đó cũng chỉ là cách vòng người dùng phải tự bật (mục 10.6 B).
- **Nhận ra Google Docs theo URL hay tiêu đề cửa sổ** (VietTelex, XKey): cần quyền Trợ năng, trái N4. Tiêu đề cửa sổ còn đổi theo ngôn ngữ giao diện ("Google Tài liệu").
- **Bật gạch chân theo app như hiện nay** (D13, D5): người dùng bật cho Chrome thì mọi ô của Chrome mất D20 (Thêm dấu cho từ đã gõ), để chữa một trang. Cùng lý do D43 (Ô bỏ qua vùng thay chữ) không gắn nhãn cho app mà terminal chỉ là một ô.
- **Gửi từng phím, gửi chậm** (OpenKey, XKey, PHTV, Gõ Nhanh): mẹo của event tap, không áp được cho IMK. Thay hai, ba ký tự cần vùng thay vượt ra ngoài chữ Google Docs cho thấy. Bản IMK của ý này là sửa nhiều bước theo cửa sổ một ký tự (mục 10, thí nghiệm A): tách một lần thay thành nhiều lần `insertText`, trái N3 (Ít lời gọi vào ứng dụng đích).
- **Giữ thay tại chỗ:** mọi đường trong tầm bộ gõ đã đo và không được (mục 10). Đường còn lại là `contextrequest` của Chromium, nằm ngoài tầm Dấu (mục 10.5).

## 1. VietTelex

- Mã nguồn: https://github.com/ptrinh/VietTelex (MIT), đọc ở commit `74b0fa7` (17/11/2026). Bộ gõ IMK cài vào `~/Library/Input Methods`, kèm một event tap trong cùng tiến trình khi có quyền Trợ năng.
- **Cách sửa chữ đã gõ (tác giả ghi trong `docs/MACOS_IME_NOTES.md` và `typing-modes.yml`):**
  - Mặc định thay tại chỗ: mỗi phím đổi chữ quy thành "xoá n ký tự, chèn chuỗi mới", gửi bằng một `insertText` có vùng thay. Vị trí đầu từ đọc một lần ở phím đầu của từ, sau đó tự theo dõi, không hỏi `selectedRange` sau mỗi lần chèn.
  - Mỗi app có một chế độ trong bảng `typing-modes.yml`: thay tại chỗ, event tap, chữ đánh dấu, chọn rồi gõ đè, hoặc "dò theo ô bằng Accessibility" (Chrome, Brave, Edge, Safari dùng chế độ này).
  - App chưa có trong bảng thì được thử một lần sau lần thay đầu. Bỏ qua vùng thay thì chuyển sang chữ đánh dấu và nhớ lại.
- **Trong trình duyệt (đọc mã, chú thích trong `App/Sources/TerminalTap.swift` và `App/Sources/AppState.swift`):**
  - Thanh địa chỉ: chọn rồi gõ đè.
  - Nội dung trang Chromium: event tap (Backspace giả). Tác giả ghi lý do: `insertText` với vùng thay không có hợp đồng nào với trình soạn thảo JavaScript. Google Docs, Discord, Zalo từng hỏng theo ba kiểu khác nhau trong một tuần. Ca Discord không thể phát hiện từ bên trong: mọi lần tự báo đều nói đã thay đúng trong khi chữ trên màn hình bị nối thêm.
  - Nội dung trang Safari/WebKit: thay tại chỗ. Theo tác giả, Safari trên macOS 26 bỏ các phím giả của event tap trong trang.
  - Ô có URL `docs.google.com/document` (cả `antigravity.google.com` và TikTok): **chữ đánh dấu**. Nhận ra bằng cách đi ngược cây Accessibility từ phần tử đang có con trỏ, đọc thuộc tính URL của các vùng web; ô nhập ẩn nằm trong iframe lồng, nên đi tiếp lên vùng web bên ngoài.
  - Google Sheets: chèn U+202F để huỷ gợi ý, xoá, rồi gõ lại.
  - Không có quyền Trợ năng: mọi ô của trình duyệt về chữ đánh dấu.
- **Vì sao Google Docs phải dùng chữ đánh dấu (tác giả ghi):**
  - Google Docs vẽ theo luồng sự kiện riêng và bỏ qua vùng thay. Thay tại chỗ thì chữ bị nối thêm và ⌫ do bộ gõ theo dõi không còn tác dụng ("Quoocs" ra "Quoôcốc", báo lỗi ngày 30/07/2026).
  - Google Docs xử lý sự kiện soạn chữ (composition) bình thường.
  - Ô nhập ẩn của Google Docs tự báo một vị trí con trỏ nhất quán, nên phép thử từng ô không bao giờ phát hiện ra nó; chỉ nhận ra theo URL mới được.
- **Phép thử từng ô chỉ dùng IMK (đọc mã, `App/Sources/TelexInputController.swift`):**
  - Theo tác giả, Chromium báo cả cửa sổ là một client IMK, nên "ô" được tính lại mỗi lần bộ gõ được kích hoạt và mỗi lần có click hay phím tắt ⌘. Dấu đo thấy mỗi tab một client (ý "Đơn vị nhớ" ở trên).
  - Sau một lần thay, VietTelex so vị trí con trỏ với vị trí lẽ ra có nếu app thay đúng và nếu app nối thêm. Hai lần "nối thêm" thì ô đó dùng chữ đánh dấu tới lần tính lại sau. Vị trí nằm trước đầu từ thì coi là "chưa biết"; bốn lần chưa biết liên tiếp cũng về chữ đánh dấu.
  - Bài học tác giả ghi: Chrome có thể trả chữ cũ ngay sau `insertText`, nên một tín hiệu tự báo trái với tín hiệu khác chỉ là "chưa biết", không phải "hỏng".
- **Báo lỗi liên quan:**
  - Issue #37 (Google Docs trên Safari): ⌫ và dấu cách thôi tác dụng giữa từ ở chế độ chữ đánh dấu. Nguyên nhân là lỗi của chính VietTelex, đã sửa ở 1.5.10. Tác giả trả lời rằng gạch chân trong Google Docs là cố ý, vì chữ đánh dấu là cách duy nhất đúng với trình soạn thảo của Google Docs. Bàn phím tiếng Việt có sẵn của macOS cũng gạch chân như vậy ở đó.
  - `docs/MACOS_IME_NOTES.md`, mục về trình soạn thảo web loại chữ đánh dấu: ở ô bình luận TikTok trên Safari, từ cuối đang soạn không vào tài liệu nếu sau đó không có một phím thật. Một cách vá (nhấn Enter hai lần) đã bỏ vì làm Google Docs tệ hơn: phải nhấn Enter hai lần mới xuống dòng.

## 2. XKey (XKeyIM)

- Mã nguồn: https://github.com/xmannv/xkey (MIT), đọc ở commit `9b5c9ab` (17/11/2026). Gồm app XKey (event tap) và XKeyIM (`com.codetay.inputmethod.XKey`, IMK).
- **Cách sửa chữ đã gõ (đọc mã `XKeyIM/XKeyIMController.swift`, `XKeyIM/IMKitTransport.swift`, `XKeyIM/TapController.swift`; tài liệu thiết kế `docs/superpowers/specs/2026-08-28-xkeyim-event-tap-design.md`):**
  - Có quyền nghe và gửi phím: event tap của XKeyIM làm hết việc (Backspace giả như XKey.app), còn bộ điều khiển IMK trả `false` cho mọi phím.
  - Không có quyền: chữ đánh dấu cho cả từ ở mọi app. Riêng Spotlight, Raycast, Alfred và ô của SecurityAgent dùng `insertText` có vùng thay.
  - Tài liệu thiết kế ghi lý do bỏ chế độ thay tại chỗ: mọi lỗi ghi chữ gần đây (Chrome chốt gợi ý tự hoàn thành, Warp báo con trỏ cố định, iTerm2 nối thêm thay vì thay, mất dấu sau ⌘A) đều nằm ở tầng ghi chữ qua IMK.
- **Google Docs:**
  - Quy tắc dựng sẵn theo tiêu đề cửa sổ ("Google Docs" hoặc "Google Tài liệu", mọi trình duyệt), trong `Shared/AppBehaviorDetector.swift`: gửi chậm, gửi từng ký tự, chèn một ký tự rỗng trước. Quy tắc này áp cho đường event tap. Tiêu đề cửa sổ đọc bằng Accessibility.
  - Cùng quy tắc có ghi "không dùng chữ đánh dấu" cho IMK, nhưng đọc mã thì XKeyIM hiện không đọc gợi ý đó (chỉ màn hình gỡ lỗi của XKey.app in ra).
  - README hướng dẫn người dùng giao diện tiếng Việt tự thêm quy tắc cho tiêu đề "Google Tài liệu". Theo mã hiện tại, quy tắc dựng sẵn đã có tiêu đề đó.
  - Issue #97 ("Lỗi khi gõ trên Google Docs"): người bảo trì chỉ tới mục quy tắc theo ứng dụng trong README, không có chẩn đoán.

## 3. Phím Việt

- Mã nguồn: https://github.com/phamcongdanh98/Phim_Viet (MIT), đọc ở commit `8f75fc2` (09/11/2026). Bản chính là bộ gõ IMK, không event tap, không xin quyền Trợ năng. "Phím Việt Key" là app event tap tách riêng, người dùng tự mở.
- **Cách sửa chữ đã gõ (đọc mã `macos/PhimViet/Composition/ClientTrust.swift`, `DirectEdit.swift`, `CompositionSession.swift`; tác giả ghi trong `docs/DECISIONS.md`, `docs/KNOWN_ISSUES.md`):**
  - Mỗi app bắt đầu bằng chữ đánh dấu. Sau khi chốt một từ, bộ gõ đọc chữ ngay trước con trỏ; khớp đúng chữ vừa chốt là một lần chứng minh.
  - App được tin khi có hai lần chứng minh ở **hai vị trí khác nhau**. Lý do tác giả ghi: app báo vị trí sai cố định chỉ có thể trùng đúng ở một vị trí.
  - App được tin thì thay tại chỗ, chỉ thay phần đuôi khác. Trước khi thay phải đọc lại chữ trước con trỏ và thấy khớp; sau khi thay thì kiểm vị trí con trỏ (cho phép báo trễ một phím).
  - Đọc không khớp thì không ghi gì, bỏ từ đó và **thôi tin cả app tới hết phiên**: app đó về chữ đánh dấu.
  - Tin theo bundle id, nên một ô hỏng làm cả app về chữ đánh dấu (vấn đề S2 trong `docs/KNOWN_ISSUES.md`).
- **Google Docs:**
  - Không có xử lý riêng. `docs/MANUAL_TEST.md` có mục "Chrome — Google Docs", ghi rằng Google Docs dùng ô nhập ẩn và nếu đọc lại không khớp sẽ tự về chữ đánh dấu. Mọi ô kết quả của mục đó còn trống.
  - Theo mã, ở ca `(1, 0)`: nếu Chrome chưa được tin thì hai lần chứng minh ở cùng vị trí 1 không đủ, Chrome ở lại chữ đánh dấu. Nếu Chrome đã được tin từ trang khác thì lần thay hai, ba ký tự đầu tiên ở Google Docs đọc không khớp: từ đó bị bỏ và cả Chrome về chữ đánh dấu (suy luận, cần kiểm chứng).
- **Chrome (tác giả ghi, `docs/DECISIONS.md` D9–D11):**
  - Chrome báo `markedRange` theo toạ độ riêng, nên phép chứng minh chỉ dựa vào `selectedRange` và chữ đọc lại.
  - Chrome và Electron trả độ dài tài liệu là 0, nên coi 0 là "không biết".
  - Chữ đánh dấu gửi dạng chuỗi trơn thì Chrome tô nền, nên phải gửi kèm thuộc tính gạch chân mảnh.
  - Chốt chữ đánh dấu ngay trong lúc xử lý phím tắt thì Chrome bỏ phím tắt đó (⌘A phải nhấn hai lần); tác giả sửa bằng cách chốt khi nhận `flagsChanged`.

## 4. fcitx5-macos, fcitx5-unikey, fcitx5-bamboo

- Mã nguồn: https://github.com/fcitx-contrib/fcitx5-macos (GPLv3) ở commit `6322853`; https://github.com/fcitx/fcitx5-unikey ở commit `ed9170c`; https://github.com/fcitx/fcitx5-bamboo. fcitx5-unikey và fcitx5-bamboo là gói tiếng Việt chính thức của fcitx5-macos (`src/config/officialplugins.swift`).
- **Cách sửa chữ đã gõ (đọc mã `macosfrontend/macosfrontend.swift`, `macosfrontend/macosfrontend.h`, `src/controller.swift`):**
  - Chữ đang soạn luôn là chữ đánh dấu, gạch chân mảnh như bộ gõ bính âm của macOS.
  - Chốt bằng `insertText` không có vùng thay.
  - Phần "xoá chữ quanh con trỏ" của fcitx5 để trống trên macOS, nên mọi cách sửa chữ đã chốt của engine không có tác dụng ở đây.
  - Ở mỗi phím không kèm ⌘ hay ⌃, bộ gõ đọc tới 1024 đơn vị UTF-16 mỗi bên con trỏ bằng `attributedSubstring` và đưa cho engine.
  - Khi không có chữ đang soạn, nó đặt một chữ đánh dấu giả (dấu cách rộng 0) để Chrome, VS Code, Terminal không xử lý ⌫ hai lần và không bỏ qua bộ gõ. Một danh sách app được miễn việc này.
- **fcitx5-unikey (đọc mã `src/unikey-config.h`, `src/unikey-im.cpp`):**
  - Hai tuỳ chọn về chữ quanh con trỏ: "dựng lại trạng thái từ chữ quanh con trỏ", mặc định bật; "cho phép sửa chữ quanh con trỏ (thử nghiệm)", mặc định tắt.
  - Cách thứ nhất đọc từ ngay trước con trỏ để gõ tiếp vào từ đó, giống ý của D20.
  - Cách thứ hai xoá từ đó khỏi tài liệu rồi soạn lại nó thành chữ đánh dấu. Cách này cần phần "xoá chữ quanh con trỏ" mà fcitx5-macos để trống (suy luận, cần kiểm chứng).
- fcitx5-bamboo có tuỳ chọn gạch chân hay không cho chữ đang soạn (`src/bambooconfig.h`).
- **Google Docs:** không thấy xử lý riêng trong mã. Không tìm được tracker issue của fcitx5-macos qua `gh search issues` (kho không cho tìm).

## 5. Bộ gõ IMK chỉ dùng chữ đánh dấu

Không thấy xử lý riêng cho Google Docs hay trình duyệt trong các bộ gõ dưới đây (đọc mã, grep "docs.google", "Google Docs", "Chrome").

- KeyIn (https://github.com/tuoitrevohoc/KeyIn, commit `876b024`): `native/main.m` gửi chữ đánh dấu kèm vùng thay, chốt bằng `insertText`.
- VietIME (https://github.com/truongtv91/VietIME, commit `702a087`): chữ đánh dấu, chốt bằng `insertText` không có vùng thay.
- InputKey (https://github.com/vuminhquang/InputKey, commit `489a742`, bản IMK trong `Implementations/macOS/InputMethodKit`): chữ đánh dấu, chốt bằng `insertText` không có vùng thay.
- GoTiengViet của isthaison (https://github.com/isthaison/gotiengviet, commit `06ae35d`, bản macOS ghi là bản xem trước): chữ đánh dấu với kiểu gạch chân "không". Chú thích trong mã nói cách này bỏ được gạch chân ở mọi app, kể cả trình duyệt. Đọc mã thì Chrome và Safari vẫn vẽ gạch chân cho kiểu đó (mục 8 và 10.7).
- Đã thử tìm nhưng không có: kho `manhpham90vn/xkey` (bộ gõ Rust có IMK, theo kết quả tìm kiếm) không clone được, kho không tồn tại.

## 6. Telex của Apple

- Bộ gõ IMK của macOS (`com.apple.inputmethod.VietnameseIM.VietnameseTelex`). Dấu đo: gõ đúng chữ gõ liền trong Google Docs, nơi Dấu sai ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10).
- Dấu chưa đo việc nó dùng chữ đánh dấu ở Google Docs. Hai tác giả khác ghi điều này: VietTelex (issue #37: bàn phím tiếng Việt có sẵn của macOS gạch chân trong Google Docs) và Phím Việt (`docs/DECISIONS.md` D12: bộ gõ tiếng Việt mặc định của Apple gạch chân). [`docs/internal/research/TerminalAndUnderline.md`](TerminalAndUnderline.md) cũng gọi nó là gạch chân ở terminal.
- Theo commit 313286@main của WebKit, Telex đơn giản của Apple (commit gọi theo tên) là bộ gõ "không chế độ": gõ bằng `insertText` có vùng thay, hỏi `selectedRange` trong lúc xử lý phím để kiểm chữ đã vào chưa và chuyển sang chữ đánh dấu tới hết phiên nếu chưa. Nên gạch chân mà hai tác giả trên thấy có thể là chế độ lùi đó, không phải cách gõ mặc định. Bộ gõ Telex (không đơn giản) có cùng cơ chế không: chưa rõ. Chi tiết: [`docs/internal/research/IMKCapabilities.md`](IMKCapabilities.md) mục 5.

## 7. Bộ gõ event tap (đối chiếu)

Các bộ gõ này chặn phím toàn hệ thống, xoá chữ cũ bằng Backspace giả rồi gõ chữ mới, cần quyền Trợ năng. Dấu không làm cách này (`docs/Decisions.md` mục "Đã cân nhắc và loại bỏ"). Vấn đề của chúng ở Google Docs là thứ tự và tốc độ các phím giả, không phải vùng thay.

- **OpenKey** (https://github.com/tuyenvm/OpenKey):
  - Issue #89 (Google Docs trên Safari, còn mở) và #171 (Google Docs, Sheets): tác giả bảo bật "Gửi từng phím". Tác giả viết rằng các bộ gõ khác cũng hỏng với Google Docs.
  - Tuỳ chọn này đã ghi ở [`docs/internal/research/OpenKeyNotes.md`](OpenKeyNotes.md) mục 2, dòng 23.
- **EVKey** (đóng nguồn): issue #47 ở https://github.com/lamquangminh/EVKey (Google Docs + Safari, macOS 12.3.1: chữ tự bị xoá) còn mở, không có cách sửa.
- **Gõ Nhanh** (https://github.com/khaphanspace/gonhanh.org, commit `542a679`):
  - `platforms/macos/RustBridge.swift`: nội dung trang Safari, kể cả Google Docs, gửi từng ký tự với độ trễ; trình duyệt khác dùng Backspace thường.
  - `docs/system-architecture.md` ghi Google Docs là "canvas", dùng Backspace.
  - `docs/common-issues.md` mục 3.1 ghi Google Docs có thể lặp chữ ("trường" ra "TTrường") hoặc mất dấu khi gõ nhanh và khuyên dùng bộ gõ có tuỳ chọn sửa lỗi Google Docs riêng.
  - Issue #235: thêm chế độ gửi từng phím cho Google Docs trên Safari (bản 1.0.108).
- **PHTV** (https://github.com/phamhungtien/PHTV, commit `0a42ef4`): `CHANGELOG.md` ghi nhận ra Google Docs, Sheets, Slides, Forms qua URL hoặc tiêu đề cửa sổ (Accessibility) để giữ cách gửi ký tự rỗng trước, tránh mất ký tự. Issue #134: lặp chữ trong Google Sheets ("Dương" ra "Duương"), sửa ở bản 2.5.5.
- **XKey.app**: quy tắc Google Docs ở mục 2.
- **goxkey** (https://github.com/huytd/goxkey), **DauKey** (https://github.com/emizuki/daukey), **VnKey** (https://github.com/marixdev/vnkey): đọc mã thấy event tap; không thấy xử lý riêng cho Google Docs.
- **GoTiengViet** (bản thương mại), **EVKey**: đóng nguồn, chưa đọc mã.

## 8. Chrome đưa gì cho bộ gõ (đọc mã Chromium)

Mã: `content/app_shim_remote_cocoa/render_widget_host_view_cocoa.mm` và `third_party/blink/renderer/core/editing/ime/input_method_controller.cc`, nhánh `main` lấy ngày 17/11/2026 (https://chromium.googlesource.com/chromium/src/+/main/). Chưa đối chiếu với đúng bản Chrome 157 Dấu đã đo.

- `selectedRange` trả vùng chọn mà view đang giữ.
- `attributedSubstring(forProposedRange:actualRange:)` chỉ cắt từ bản sao "chữ đang có" (chữ quanh vùng chọn, kèm vị trí bắt đầu của nó). Ngoài bản sao đó thì trả nil.
- Cả hai được cập nhật khi trang báo vùng chọn đổi, không hỏi trang ngay lúc bộ gõ gọi. Vì vậy bộ gõ chỉ thấy chữ mà phần tử đang nhận phím có.
- Sau `insertText` không có vùng thay, view tự dời vùng chọn và chèn tạm chữ vừa gõ vào bản sao, chờ trang cập nhật. Chú thích trong mã nói API của macOS là đồng bộ còn Chrome bất đồng bộ (crbug 40165347).
- `insertText` có vùng thay và `setMarkedText` có vùng thay đều chuyển vùng đó cho trang. Trang (Blink, hoặc mã JavaScript của trình soạn thảo khi dùng EditContext) quyết định áp vùng đó thế nào.
- **Gạch chân của chữ đánh dấu:**
  - Chromium chỉ tạo gạch chân cho đoạn có thuộc tính gạch chân và với mọi giá trị của thuộc tính đó (kể cả "không") đều là gạch chân mảnh hoặc dày.
  - Chuỗi trơn: gạch chân mảnh mặc định.
  - Không có đoạn gạch chân nào: Blink thêm gạch chân mảnh và màu nền mặc định cho chữ đang soạn.
  - Trang tự vẽ như Google Docs thì vẽ theo cách của nó.
- **Google Docs nhận chữ thế nào:**
  - Ghi chú giải thích EditContext của W3C viết rằng Google Docs dùng một phần tử contenteditable nằm ngoài màn hình để nhận chữ.
  - Thư "Intent to Ship: EditContext API" (blink-dev, 31/10/2023, Chrome 121) viết rằng trong origin trial, nhóm Google Docs đã dùng EditContext để nhận chữ từ bộ gõ, thay cho phần tử contenteditable ẩn được dời theo con trỏ và rằng Google Docs sẽ dùng nó khi Chrome phát hành.
  - W3C edit-context issue #151 (mở 05/10/2026, một kỹ sư Mozilla viết) nói Google Docs dùng một phần tử EditContext vô hình (không phải canvas) và vẽ canvas đè lên. Đây là nguồn mới nhất tìm được về cách Google Docs nhận chữ; không có nguồn của chính Google.
  - Chú thích của VietTelex (mục 1) nói ô nhập ẩn nằm trong một iframe lồng; đó là lời tác giả, chưa kiểm. Hai nguồn này không trái nhau: phần tử gắn EditContext có thể nằm trong iframe.

## 9. Đối chiếu: ô nhập nhỏ và cài đặt hỗ trợ tiếp cận của Google Docs

- **Không tìm thấy nguồn nào nói thẳng** rằng Google Docs chỉ đưa cho bộ gõ một ký tự quanh con trỏ, với bộ gõ tiếng Nhật (chuyển lại, reconversion), tiếng Trung hay tiếng Hàn trên macOS. Đã tìm: tìm kiếm web tiếng Anh, tiếng Nhật, tiếng Việt; issue của Squirrel, macSKK (không có kết quả), fcitx5-macos (không tìm được).
- **Nguồn gần nhất về ô nhập ẩn:**
  - Squirrel issue #345 (2019, đóng "wontfix", trùng #975): trong Google Docs, khung chọn chữ không theo con trỏ mà nằm ở đầu màn hình. Một người dùng nói bộ gõ của Sogou và bính âm của macOS cũng bị. Người bảo trì nói cần Google sửa.
  - Trong cùng issue, người dùng chỉ cách vá: bật "Turn on screen magnifier support" trong Tools › Accessibility settings của Google Docs. Một người báo vẫn không được trên Edge (2021), một người báo được (2024).
  - Khung chọn chữ đặt theo vị trí mà ô nhập trả cho `firstRect(forCharacterRange:actualRange:)`. Ô nhập ẩn trả vị trí sai. Tuỳ chọn kính lúp đổi vị trí đó (suy luận, cần kiểm chứng).
- **Chế độ chữ nổi (⌘⌥H):**
  - Trang trợ giúp của Google ("Use Google Docs Editors with a screen reader") tả: màn hình chữ nổi hiện nội dung, các nút định tuyến con trỏ dời được con trỏ, trình đọc màn hình đọc theo cài đặt đọc từng ký tự và từng từ của nó. Trang khuyên tắt chữ nổi nếu không dùng màn hình chữ nổi hoặc thấy Sheets, Slides chậm. Không nói gì về bộ gõ.
  - Bài Google Workspace Updates (31/08/2020) về chữ nổi cũng không nói gì về bộ gõ.
  - Một bài tiếng Việt (gcs.vn, 28/01/2026, giả định Windows và UniKey, EVKey, OpenKey) nói chế độ chữ nổi có thể làm con trỏ nhảy về đầu dòng và khuyên **tắt** nó. Bài không nối việc đó với lỗi gõ tiếng Việt.
  - Kết luận: không có nguồn nói chế độ chữ nổi hay hỗ trợ trình đọc màn hình làm bộ gõ thấy cả đoạn văn. Chỉ một lượt đo trên Dấu (Debug, ghi `selectedRange` như lượt chẩn đoán ở mục 5.10) mới trả lời được.

## 10. Thay tại chỗ trong Google Docs: các đường đã xét

Mục này xét các cách giữ thay tại chỗ trong Google Docs chỉ bằng API chính thức: không xin quyền Trợ năng, không dùng chữ đánh dấu.

Kết luận: không đường nào trong tầm bộ gõ thay được quá một ký tự trong Google Docs. Các đường đã đo đều không được (mục 10.5, 10.6). Đường duy nhất chưa đóng là `contextrequest` của Chromium, nằm ngoài tầm Dấu (mục 10.5).

Mốc là quan sát của Dấu ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10, Chrome 157):
- Vị trí con trỏ là `(1, 0)` ở mọi phím, ở cả Chrome và Safari.
- Google Docs áp mọi lần thay một ký tự ngay trước con trỏ.
- Trước con trỏ chỉ có đúng một ký tự (đo 22/11/2026, 10.6 C). Ở Chrome, đó là ký tự ngay trước con trỏ, và từ vị trí 1 trở đi còn một đoạn chữ không phải chữ sau con trỏ. Ở Safari, cả ô chỉ có một ký tự vô hình. `length()` trả 0 ở cả hai.

Trong mục này, "cửa sổ một ký tự" là phần chữ trước con trỏ mà bộ gõ chạm tới được: đúng một ký tự, trượt theo con trỏ.

### 10.1 Google Docs dùng EditContext, nhưng đặt bao nhiêu chữ thì không nguồn nào nói

- **Có dùng EditContext không:**
  - blink-dev "Intent to Ship: EditContext API" (31/10/2023): nhóm Google Docs đã dùng EditContext trong origin trial và sẽ dùng khi Chrome phát hành (Chrome 121).
  - W3C edit-context issue #151 (05/10/2026, một kỹ sư Mozilla viết): Google Docs dùng một phần tử EditContext vô hình (không phải canvas) và vẽ canvas đè lên.
  - Không tìm được nguồn của chính Google, từ 2024 tới 2026, xác nhận cách làm hiện tại.
- **Đặt chữ gì vào EditContext:** không có nguồn. Các nguồn gần nhất nói về chi phí, không nói về Google Docs:
  - blink-dev "Intent to Prototype: EditContext On-Demand Text & Selection Updates" (20/10/2026): nêu Google Docs và Slides là trình soạn thảo tài liệu lớn và đề xuất `invalidate()` cùng sự kiện `contextrequest`.
  - W3C edit-context issue #156 (14/10/2026), lý do của đề xuất đó:
    - Hiện nay trang phải đẩy chữ và vùng chọn (`updateText`, `updateSelection`) ở mọi thay đổi.
    - Chép vài đoạn văn từ mô hình riêng ra một chuỗi ở mỗi phím tốn CPU và bộ nhớ.
    - Chuyển lại (reconversion), đọc chính tả bằng giọng nói và công cụ viết cần "vài đoạn văn" quanh vùng chọn.
    - `updateSelection` bị kẹp trong độ dài của `editContext.text`.
    - Issue #107 (09/2024) cũng nêu chi phí giữ `editContext.text`.
  - Suy ra Google Docs chỉ đặt một ký tự trước con trỏ để khỏi chép chữ ở mỗi phím. Ý này khớp số đo của Dấu và đúng loại chi phí #156 tả (suy luận). Ở Chrome, chuỗi đó còn một đoạn chữ sau vị trí 1, không phải chữ sau con trỏ; Google Docs đặt nó để làm gì thì không có nguồn (10.6 C).
- **Báo lỗi bộ gõ nhận quá ít chữ:** không tìm thấy crbug hay issue W3C nào nói thẳng về Google Docs với bộ gõ tiếng Việt, tiếng Nhật, tiếng Hàn, tự sửa hay thay thế chữ của macOS. #156 là bản tổng quát của vấn đề này.

### 10.2 Chrome xử lý vùng thay và cập nhật bản sao thế nào (đọc mã)

Mã: `render_widget_host_view_cocoa.mm`, `render_widget_host_view_mac.mm`, `render_frame_impl.cc`, `edit_context.cc`, `runtime_enabled_features.json5`, nhánh `main` ngày 17/11/2026.

- **Vùng thay đi tới trang:** `insertText` có vùng thay được chuyển ngay cho renderer thành lệnh chốt chữ, kèm vùng đó, cả khi đang xử lý phím. Bản sao trong view không được sửa tạm (chỉ nhánh không có vùng thay mới sửa tạm).
- **EditContext kẹp vùng thay:** ngoài lúc đang soạn chữ (cờ `EditContextBeforeInputForIme` ở trạng thái "stable"):
  - EditContext đặt vùng chọn bằng vùng thay, kẹp trong `[0, độ dài editContext.text]`.
  - Rồi nó phát `beforeinput` (trang có thể đổi đích bằng `updateText`, `updateSelection`), chèn chữ vào vùng chọn và phát `textupdate`, kèm chữ mới, đầu và cuối đoạn bị thay, vùng chọn mới.
  - Vậy vùng vượt ra ngoài cửa sổ không bị từ chối mà bị cắt bớt. `NSRange` không có vị trí âm, nên khi Chrome báo `(1, 0)` thì bộ gõ chỉ chạm được đúng một ký tự. Trang có thể tự hiểu sự kiện theo cách khác: Google Docs đóng mã, không biết.
  - Dấu đã đo (22/11/2026, 10.6 C): chuỗi của Google Docs ở Chrome dài hơn một ký tự, nhưng phần sau vị trí 1 không phải chữ sau con trỏ. Vùng `(0, 3)` vì vậy nằm trong chuỗi và không bị cắt; nó chạm cả ký tự trước con trỏ lẫn hai ký tự của phần sau. Google Docs không áp lần thay đó và tab hỏng tới khi tải lại trang.
- **Xoá một ký tự:** `insertText("", replacementRange: (0, 1))` thành một `textupdate` với chữ rỗng thay đoạn 0–1 (đọc mã). Google Docs có xoá ký tự đó trong mô hình của nó không thì không có nguồn. Google Docs đã áp đúng mọi lần thay một ký tự, nên nhiều khả năng là có (suy luận, cần kiểm chứng).
- **Bản sao cập nhật bất đồng bộ:**
  - Trang gọi `updateText` hay `updateSelection`. Khi vùng chọn đổi, EditContext báo cho frame.
  - Renderer lấy chữ quanh vùng chọn (tối đa 100 ký tự mỗi bên) từ EditContext và gửi lên tiến trình trình duyệt qua IPC.
  - `TextInputManager` báo cho view, view thay bản sao.
  - Cần mã JavaScript của trang chạy xong và một lượt IPC. Không có số đo thời gian (suy luận: cỡ vài mili giây tới một khung hình, chưa đo).
- **Hỏi lại trong cùng một phím thì không thấy gì mới:** Dấu đã đo ở Chrome. Trong lúc `handle` còn chạy, hỏi lại 10 lần, cách nhau 2 ms, bản sao vẫn y nguyên ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 6.2). Có lẽ luồng chính của Chrome đang bận trả lời lời gọi của bộ gõ nên chưa nhận tin từ renderer (suy luận). Vậy sửa nhiều bước chỉ chạy được sau khi `handle` đã trả về.
- **Không có đường đọc thêm chữ:** `attributedSubstring` chỉ cắt từ bản sao, ngoài đó trả nil. Chrome chỉ hỏi renderer đồng bộ cho vị trí hình học (chỉ số ký tự tại một điểm, khung của một đoạn), không cho chữ.

### 10.3 Safari

- WebKit chưa có EditContext: caniuse ghi Safari tới 27.2 không hỗ trợ; WebKit bug 269922 chưa kết luận. Nên Google Docs trong Safari phải nhận chữ bằng cách khác, có lẽ phần tử contenteditable ẩn như W3C tả trước đây (suy luận). Phần tử đó giữ bao nhiêu chữ: không có nguồn.
- Báo lỗi có Safari đều từ bộ gõ event tap (Backspace giả), không nói gì về vùng thay của IMK: OpenKey #89, EVKey #47, Gõ Nhanh #235.
- VietTelex: nội dung trang Safari đi thay tại chỗ, nhưng Google Docs trên Safari vẫn bị ép chữ đánh dấu (chú thích trong `App/Sources/AppState.swift`). Issue #37 là Safari ở chế độ chữ đánh dấu.
- Dấu đã đo (17/11/2026, ô `gdocssafari`): Google Docs trên Safari 27.2 cũng trả vị trí `(1, 0)` ở mọi phím; thay một ký tự được, hai ba ký tự không (mục 10.8). Vậy cửa sổ một ký tự là cách Google Docs tự làm, không do EditContext.

### 10.4 Chuyển lại chữ đã chốt của bộ gõ tiếng Nhật

- Không có nguồn đáng tin. Một bài blog tiếng Nhật (đăng 2025, sửa 2026, không dẫn nguồn, không nói hệ điều hành hay trình duyệt) viết rằng Google Docs không có sẵn việc chuyển lại chữ đã chốt.
- Chuyển lại cần chữ quanh con trỏ, nên một cửa sổ một ký tự sẽ chặn nó (suy luận).

### 10.5 Các đường đã xét

| Đường | Kết quả |
|---|---|
| Vùng thay lớn hơn cửa sổ | đã đo, không được (thí nghiệm C dưới): Chrome không áp và tab hỏng tới khi tải lại trang; Safari chỉ thay một ký tự |
| Đọc thêm chữ quanh con trỏ | đã đo (thí nghiệm C): trước con trỏ chỉ một ký tự ở cả hai trình duyệt; vùng vượt quá chữ có sẵn trả nil |
| Hỏi lại trong cùng phím chờ cửa sổ trượt | bản sao không đổi trong lúc `handle` chạy (Dấu đo, mục 6.2 của Compatibility) |
| Sửa nhiều bước sau khi `handle` trả về | đã đo, không được (thí nghiệm A dưới) |
| Chữ đánh dấu mở rồi chốt ngay trong cùng phím | vùng thay của `setMarkedText` tính trong cùng chuỗi `editContext.text` (đọc mã `EditContext::SetComposition`), nên không với tới chữ cũ; và vẫn là chữ đánh dấu |
| Đọc hay sửa qua Accessibility | cần quyền Trợ năng, trái N4 |
| Sinh phím ⌫ thật | cần quyền gửi sự kiện, là cách event tap đã loại (`docs/Decisions.md` mục "Đã cân nhắc và loại bỏ") |
| Safari | đã đo: cũng `(1, 0)`, loại (mục 10.3) |
| Tuỳ chọn hỗ trợ tiếp cận của Google Docs | không làm (thí nghiệm B dưới) |
| `contextrequest` (prototype Chromium, 10/2026) | ngoài tầm Dấu: cần Chrome phát hành và Google Docs dùng. #156 còn hỏi cách trả lời bộ gõ hỏi đồng bộ, đúng trường hợp của macOS. Có thể góp ca tiếng Việt (thay hai, ba ký tự) vào issue đó |

### 10.6 Thí nghiệm trên bản thử

Các thí nghiệm làm trên bản Debug và ghi riêng nhãn "bản thử" (ý "Bản thử không phải kết luận" của `docs/internal/RealRuns.md`). Log không ghi chữ (D8 (Không telemetry)), chỉ ghi vị trí, độ dài, số bước, thời gian. Mã thí nghiệm không giữ lại trong repo, vì các hướng này đã đóng.

- **A. Sửa nhiều bước theo cửa sổ: đã đo 17/11/2026, không được.**
  - Bản thử tách một lần thay hai ký tự trở lên thành nhiều bước chạy sau khi `handle` trả về. Mỗi bước xoá ký tự trong cửa sổ bằng `insertText("", (0, 1))` và chờ cửa sổ trượt về ký tự kế trước; bước cuối ghi phần đuôi mới.
  - Đo trên máy M3 Max, Chrome 157.0.8103.79, Safari 27.2, với câu không có ⌫ của mục 10.8, 80 ± 30 ms một phím.
  - Ở Chrome, xoá xong thì cửa sổ không trượt về chữ kế trước mà chuyển thành một dấu cách. Từ đó tab ấy không áp lần thay chữ nào nữa cho tới khi tải lại trang.
  - Ở Safari, cửa sổ không hiện chữ cuối của từ mà chỉ có một ký tự vô hình (zero-width) Google Docs đặt sẵn, nên thí nghiệm dừng trước khi xoá gì (3 lượt, 19 lần thử). Chữ trong tài liệu không đổi.
  - Kết luận: không dùng được ở cả hai trình duyệt và ở Chrome còn làm hỏng ô nhập của Google Docs tới khi tải lại trang.
- **B. Đo chữ bộ gõ thấy khi bật tuỳ chọn hỗ trợ tiếp cận của Google Docs: không làm.**
  - Phần Safari đã đo ngày 17/11/2026 (mục 10.3). Chữ bộ gõ thấy khi chưa bật tuỳ chọn nào nằm ở thí nghiệm C.
  - Các tuỳ chọn hỗ trợ trình đọc màn hình (⌘⌥Z), chữ nổi (⌘⌥H) và kính lúp là cài đặt trong tài khoản Google của người dùng. Kể cả khi một tuỳ chọn cho bộ gõ thấy cả từ, đó chỉ là cách vòng mà người dùng phải tự bật, không phải cách sửa trong Dấu. Google cũng khuyên tắt chữ nổi nếu không dùng màn hình chữ nổi (mục 9). Vì vậy không đo.
- **C. Đọc rộng và gửi thẳng vùng thay rộng: đã đo 22/11/2026, không được.**
  - Cách làm: bản Debug ghi trước mỗi phím vị trí con trỏ, `length()` và kết quả đọc nhiều vùng (độ dài và số ký tự theo lớp, không ghi chữ). Ở lượt gửi thẳng, phím cần xoá N ký tự khi vị trí là 1 gửi `insertText(…, (0, N))` thay vì cho phím đi thẳng.
  - Đo: máy M3 Max, Chrome 157.0.8103.79, Safari 27.2, câu không có ⌫, 80 ± 30 ms một phím; mỗi trình duyệt một lượt chỉ đọc và một lượt gửi thẳng. Số và chữ ra ở mục 10.8.
  - Kết luận: trước con trỏ chỉ có một ký tự ở cả hai trình duyệt, nên đọc rộng không cho thấy thêm chữ của từ. Gửi thẳng vùng rộng làm hỏng tab ở Chrome và chỉ thay một ký tự ở Safari. Đường này đã đóng.

### 10.7 Chữ đánh dấu không gạch chân

Câu hỏi: bộ gõ gửi chữ đánh dấu bằng `setMarkedText` với thuộc tính nào thì trình duyệt vẽ chữ đang soạn như chữ đã chốt, không có gạch chân. Nếu làm được, Google Docs sẽ gõ bằng chữ đánh dấu mà người dùng vẫn thấy như thay tại chỗ.

Kết luận: không làm được ở Google Docs. Bản thử dưới đây cho thấy Google Docs gạch chân chữ đang soạn với mọi bộ thuộc tính đã thử, trên cả Chrome và Safari. Ở trang thường, cả hai trình duyệt cũng vẫn gạch chân với mọi bộ, trái với vài dự đoán từ đọc mã.

**Bản thử (26/11/2026, máy M1 Pro, macOS 27.2.1, Chrome 157.0.8103.79, Safari 27.2).** Bản Debug có thêm mã thử trong `TimedClient.setMarkedText`, không giữ lại. Mã thử chọn bộ thuộc tính theo một khoá `defaults` toàn cục. Lệnh mỗi ô: `scripts/selftest/typing/run.sh --underline --shot --out <dir> --delay 80 --jitter 30 --word-pause 250 --apps <app> --keys 'Hoom nay minhf hojc tieengs Vieetj voiws banj'`, câu không có dấu cách cuối để từ cuối còn đang soạn lúc chụp. Mỗi ô một lượt cho mỗi bộ thuộc tính; kết quả đọc bằng mắt trên ảnh chụp.

| Bộ thuộc tính | Google Docs, Chrome | Google Docs, Safari | Trang thử, Chrome | Trang thử, Safari |
|---|---|---|---|---|
| Chuỗi trơn | gạch chân, tô nền xanh | gạch chân | gạch chân | gạch chân xanh |
| Kiểu gạch chân 0 | gạch chân | gạch chân | gạch chân | gạch chân xanh |
| `NSUnderlineStyle.single`, màu `NSColor.clear` | gạch chân | gạch chân | gạch chân | gạch chân xanh |
| Thuộc tính rỗng | gạch chân | gạch chân | gạch chân | gạch chân xanh |
| Chỉ nền `NSColor.clear` | gạch chân | gạch chân | gạch chân | gạch chân xanh |

- Chữ ra đúng ở mọi lượt Safari. Ở Chrome, ⌘A ⌘C của script không chép ra chữ khi từ cuối còn đang soạn, với cả chuỗi trơn; ảnh chụp cho thấy chữ đúng.
- Trang thử của Safari vẫn gạch chân với `NSColor.clear` và với nền trong suốt, trong khi đọc mã WebKit dự đoán không có gạch chân. Có thể IMK đổi hay bỏ thuộc tính trước khi chuỗi tới app; chưa rõ, và không cần làm rõ cho Google Docs. Lý do: Google Docs nhận chữ qua phần tử ẩn hay EditContext rồi tự vẽ, nên dù thuộc tính tới được trình duyệt thì gạch chân trên trang vẫn do Google Docs quyết định.

Phần đọc mã dưới đây giải thích từng trình duyệt làm gì với thuộc tính. Mã đọc ngày 26/11/2026:
- Chromium nhánh `main`, commit `6aecf94a` (26/11/2026): `content/app_shim_remote_cocoa/render_widget_host_view_cocoa.mm`, `skia/ext/skia_utils_mac.mm`, `ui/base/ime/ime_text_span.h`, `third_party/blink/renderer/core/editing/ime/input_method_controller.cc`, `edit_context.cc`, `ime_text_span.cc`, `core/editing/markers/styleable_marker.cc`, `core/paint/styleable_marker_painter.cc`, `core/layout/layout_theme.h`, `platform/graphics/color.h`.
- WebKit nhánh `main`, commit `0658390e` (25/11/2026): `Source/WebKit/UIProcess/mac/WebViewImpl.mm`, `Source/WebCore/editing/CompositionUnderline.h`, `CompositionHighlight.h`, `Editor.cpp`, `Source/WebCore/rendering/paint/TextBoxPainter.cpp`, `Source/WTF/wtf/PlatformHave.h`.

Chưa đối chiếu với đúng Chrome 157 và Safari 27.2 Dấu đã đo. Mọi dự đoán về Google Docs dưới đây là suy luận, cần đo.

**Chrome, trang thường (Blink tự vẽ chữ đang soạn):**
- `setMarkedText` của `RenderWidgetHostViewCocoa` phân hai nhánh. Chuỗi trơn (`NSString`) thành một đoạn gạch chân mảnh, liền, phủ cả chuỗi, không ghi màu gạch chân. Chuỗi có thuộc tính đi qua hàm `ExtractUnderlines`.
- `ExtractUnderlines` chỉ đọc hai thuộc tính. Đoạn nào có `NSUnderlineStyleAttributeName` thì thành một đoạn gạch chân; đoạn không có thì bỏ qua. Màu lấy từ `NSUnderlineColorAttributeName`, đổi sang không gian màu device RGB, giữ cả độ trong suốt; không có màu thì là đen. Kiểu gạch chân lớn hơn "single" thành nét dày, mọi giá trị khác thành nét mảnh, kể cả 0 ("không"). Nét luôn là nét liền: hàm không bao giờ sinh kiểu "không" hay độ dày "không". `NSBackgroundColorAttributeName` không được đọc và cũng không có trong `validAttributesForMarkedText` của view.
- Chuỗi có thuộc tính mà không đoạn nào có kiểu gạch chân thì danh sách rỗng. Khi đó `InputMethodController::SetComposition` của Blink tự thêm một đoạn mặc định: gạch chân mảnh, màu trong suốt, nền vàng nhạt (`LayoutTheme::PlatformDefaultCompositionBackgroundColor`). Điều này khớp lời tác giả Phím Việt rằng chuỗi trơn làm Chrome tô nền (mục 3), nếu IMK gói chuỗi trơn thành chuỗi có thuộc tính rỗng trước khi tới Chrome (suy luận, cần kiểm chứng).
- Blink vẽ theo `StyleableMarker` và `StyleableMarkerPainter`. Màu gạch chân bằng đúng màu trong suốt chuẩn (đen, alpha 0) nghĩa là "dùng màu chữ", nên đoạn mặc định và chuỗi trơn đều có gạch chân màu chữ. `NSColor.clear` đổi sang device RGB cũng ra đen alpha 0, nên **gạch chân màu trong suốt vẫn hiện, màu chữ**. Một màu alpha 0 nhưng khác đen (ví dụ trắng alpha 0) không bằng màu trong suốt chuẩn, nên Blink vẽ nó với alpha 0, tức không thấy. Ngoại lệ là khi trang ở chế độ tối: hàm vẽ thay mọi màu gạch chân bằng màu chữ.
- Kết luận cho trang thường của Chrome: chỉ có kiểu gạch chân khác 0 kèm màu alpha 0 khác đen là giấu được nét, và chỉ ở trang sáng (đọc mã, chưa đo).

**Chrome, trang dùng EditContext (Google Docs):**
- Trang dùng EditContext thì Blink không vẽ chữ đang soạn. `EditContext::DispatchTextFormatEvent` gửi cho trang sự kiện `textformatupdate`, mỗi đoạn chỉ mang vị trí, kiểu và độ dày gạch chân. Màu bị bỏ. Đoạn mặc định của Blink ở trên không áp cho EditContext, nên danh sách rỗng thì trang nhận sự kiện không có đoạn nào.
- Vì `ExtractUnderlines` luôn sinh nét liền, cứ có `NSUnderlineStyleAttributeName` (bất kể giá trị hay màu) thì Google Docs nhận "gạch liền, mảnh" hoặc "gạch liền, dày". Cách duy nhất để không báo gạch chân là chuỗi có thuộc tính nhưng không có kiểu gạch chân.
- Google Docs có vẽ gạch chân theo `textformatupdate` không hay luôn tự vẽ gạch chân cho chữ đang soạn: không tìm được nguồn. Chỉ có lời tác giả VietTelex rằng Google Docs gạch chân chữ đánh dấu (mục 1), mà bộ gõ đó gửi kiểu gạch chân. Bản thử ở đầu mục trả lời câu này: Google Docs trên Chrome vẫn gạch chân với thuộc tính rỗng và với chỉ nền `NSColor.clear`, hai bộ không có kiểu gạch chân. Vậy Google Docs tự vẽ gạch chân cho chữ đang soạn.

**Safari (WebKit):**
- `WebViewImpl::setMarkedText` cũng phân hai nhánh. Chuỗi trơn thành một gạch chân màu chữ, nét mảnh.
- Trên macOS, WebKit bật `HAVE(REDESIGNED_TEXT_CURSOR)` và `HAVE(INLINE_PREDICTIONS)`. Khi đó chuỗi có thuộc tính đi một trong hai chế độ, chọn theo đoạn đầu tiên có thuộc tính liên quan (`shouldUseHighlightsForMarkedText`). Có `NSUnderlineStyleAttributeName` hay `NSUnderlineColorAttributeName` thì là chế độ gạch chân. Chỉ có `NSBackgroundColorAttributeName` hay `NSForegroundColorAttributeName` thì là chế độ tô (`CompositionHighlight`), không có gạch chân nào.
- Chế độ gạch chân (`compositionUnderlines`): đoạn có màu gạch chân đúng bằng `NSColor.clear` (so bằng `isEqual:`) bị bỏ. Mọi đoạn còn lại gộp thành một gạch chân màu cho trước. Khi mọi đoạn đều bị bỏ, hàm chạy tiếp vòng đọc cũ và tạo gạch chân màu cho trước, chính là màu trong suốt. Lúc vẽ, `TextBoxPainter::fillCompositionUnderline` theo giao diện con trỏ mới bỏ qua gạch chân có màu không nhìn thấy. Giao diện cũ thì vẽ nét bằng màu trong suốt. Cả hai đều không thấy. Màu nào khác `NSColor.clear`, kể cả trắng alpha 0, đều thành gạch chân màu nhấn của hệ thống trong giao diện mới, vì nhánh đó bỏ màu cho trước và chỉ kiểm màu có nhìn thấy không. Kiểu gạch chân 0 không có màu cũng thành gạch chân thấy được.
- Chế độ tô: nền của đoạn vẽ bằng `NSBackgroundColorAttributeName`. Màu `NSColor.clear` thì không thấy nền, và không có gạch chân. Chuỗi có thuộc tính mà không thuộc tính nào kể trên thì không có gạch chân lẫn đoạn tô, và `TextBoxPainter` tô cả chữ đang soạn bằng màu nền mặc định (`CompositionHighlight::defaultCompositionFillColor`).
- Google Docs trong Safari nhận chữ qua một phần tử ẩn (mục 10.3, suy luận) và tự vẽ chữ. Sự kiện `compositionupdate` của DOM chỉ mang chữ, không mang kiểu. Vậy thuộc tính của bộ gõ chỉ đổi cách WebKit vẽ trong phần tử ẩn mà người dùng không thấy; Google Docs vẽ gạch chân hay không là việc của riêng nó (suy luận, cần kiểm chứng).

**IMK ở giữa:**
- Theo tài liệu Apple, `mark(forStyle:at:)` của `IMKInputController` trả từ điển thuộc tính để đánh dấu một đoạn. Hàm mặc định lấy `compositionAttributes(at:)` rồi thêm gạch chân và màu gạch chân theo kiểu (`kTSMHiliteSelectedRawText`, `kTSMHiliteConvertedText`, `kTSMHiliteSelectedConvertedText`) và thêm khoá `markedClauseSegment`. Vậy muốn không có gạch chân thì bộ gõ tự dựng từ điển, không gọi hàm này.
- Tài liệu `NSTextInputClient.setMarkedText` ghi chuỗi có thể là `NSString` hay `NSAttributedString`. Với `NSString`, ô nhận phải tự vẽ chữ đang soạn cho khác biệt.
- IMK có đổi chuỗi trơn thành chuỗi có thuộc tính hay lọc thuộc tính theo `validAttributesForMarkedText` của ô nhận khi chuyển sang tiến trình của app không: Apple không ghi. Mục Chrome ở trên cho một dấu hiệu gián tiếp (suy luận, cần kiểm chứng). `NSColor.clear` sau khi qua ranh giới tiến trình có còn `isEqual:` với `NSColor.clear` của WebKit không cũng chưa kiểm.

### 10.8 Số đo của chẩn đoán ngày 17/11 và lượt dò ngày 22/11/2026

Câu thử, nhịp và lệnh của lượt ngày 17/11 nằm ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10.

- Chẩn đoán ở Google Docs (17/11/2026, cùng máy và Chrome, bộ gõ Debug `34644a3`, ô `gdocs` với `--out`, một lượt với câu trên và một lượt với câu không có ⌫ "Hoom nay minhf hojc tieengs Vieetj voiws banj, buooir hojc online raats vui. "):
  - Câu không có ⌫ cũng sai ("Hôm nay minhf học tiêngs Viêtj voiws banj, buôỉ học online râts vui."), nên lỗi không do D20.
  - Ở cả 24 lần hỏi, Google Docs trả vị trí con trỏ `(1, 0)` dù con trỏ ở đâu trong tài liệu. Chữ bộ gõ đọc được quanh con trỏ đo ở lượt dò ngày 22/11 (dưới).
  - Google Docs áp đúng chỗ mọi lần thay một ký tự (12/12, như "oo" → "ô", "hojc" → "học"). Mọi lần thay hai, ba ký tự (dấu thanh trên vần "inh", "ăn", "ơi"…) đều không được gửi đi: vị trí 1 nhỏ hơn số ký tự cần xoá, nên Dấu coi là không khớp (`resync`) và cho phím đi thẳng (12/12). Google Docs làm gì với một lần thay như vậy đo ở lượt dò ngày 22/11 (dưới). Sau đó Dấu đọc lại được đúng một ký tự làm từ, nên "buooir" ra "buôỉ" (r đặt lên "i"). Lần đọc của D20 không có chữ (`seed_none`).
  - Telex của Apple đúng, có lẽ vì nó soạn chữ bằng chữ đánh dấu (marked text) thay vì thay chữ đã có (suy luận, chưa đo).
  - Hai giả thuyết đã bị loại. Giả thuyết thứ nhất là Google Docs bỏ qua vùng thay; nếu vậy thì cả lần thay một ký tự cũng sai ("Hoôm"). Giả thuyết thứ hai là Google Docs trả vị trí chậm; nhưng khoảng cách giữa hai phím luôn ≥ 20 ms, không có `mismatch`, vị trí không đổi theo nhịp và ba lượt Release ra cùng một chữ.
- Google Docs trên Safari 27.2 (17/11/2026, cùng máy, bộ gõ Debug `34644a3`, ô `gdocssafari`, cùng hai câu, một lượt mỗi câu) cũng sai, gần giống Chrome ("Homo nay minhf hocj tiengé Vietẹ voiws banj, buôir học online râts vui."; câu không có ⌫ ra "Hôm nay minhf học tiêngs Viêtj voiws banj, buôir học online râts vui."). Safari cũng trả vị trí `(1, 0)` ở cả 24 lần hỏi; thay một ký tự thì được, lần thay hai, ba ký tự thì Dấu không gửi đi, như ở Chrome. Safari chưa có EditContext, nên việc chỉ đưa bộ gõ một ký tự trước con trỏ là cách Google Docs tự làm ở cả hai trình duyệt, không do EditContext của Chrome.
- Dò ngày 22/11/2026 (máy M3 Max, Chrome 157.0.8103.79, Safari 27.2). Bộ gõ là bản Debug của `5637bdf` có thêm mã dò, không giữ lại trong repo. Câu thử là câu không có ⌫ ở trên, 80 ± 30 ms một phím. Mã dò ghi trước mỗi phím vị trí con trỏ, `length()` và kết quả đọc các vùng `(0, 1)`, `(0, 8)`, `(0, 64)`, `(0, 4096)`, 64 ký tự trước và 16 ký tự sau con trỏ. Với mỗi vùng, mã dò chỉ ghi độ dài và số ký tự theo lớp (chữ cái, ký tự vô hình, dấu cách, khác), không ghi chữ (D8). Ở lượt gửi thẳng, lần thay cần xoá N ký tự khi vị trí là 1 được gửi thành `insertText(…, (0, N))`, thay vì cho phím đi thẳng.
  - **Trước con trỏ chỉ có đúng một ký tự, ở cả hai trình duyệt.** Vị trí là `(1, 0)` ở mọi phím đang gõ (Chrome 82/92 lần đọc, Safari 79/80; các lần còn lại rơi vào lúc gõ chuỗi đánh dấu hay lúc script chọn chữ). `length()` luôn trả 0. Đọc vùng vượt quá chữ có sẵn thì trả nil, không cắt bớt.
  - **Chrome:** ký tự ở vị trí 0 đổi lớp theo phím vừa gõ, nên đó là ký tự ngay trước con trỏ. Từ vị trí 1 trở đi còn một đoạn chữ dài gần bằng câu đã gõ: đọc `(0, 64)` có chữ khi câu đã quá 64 ký tự, đọc 16 ký tự từ vị trí 1 có chữ cái dù sau con trỏ trong tài liệu không có gì. Đoạn đó không phải chữ nằm sau con trỏ. Nó là chữ gì thì chưa rõ, vì mã dò không ghi chữ.
  - **Safari:** cả ô chỉ có một ký tự vô hình (79/79). Mọi vùng dài hơn một ký tự đều trả nil.
  - **Thay `(0, N)` với N từ 2 trở lên không chạy ở trình duyệt nào.** Chrome (1 lượt): Google Docs không áp lần thay đầu tiên ("minhf" ra "minh", mất cả dấu lẫn phím f). Sau đó vị trí báo về tăng dần theo phím, nhưng mọi lần thay sau đều mất dấu ("Hôm nay minh hoc tiengs Viet voi ban, buoi hoc online rat vui."). Tải lại trang thì tab về như cũ (một lượt chỉ đọc sau đó ra đúng chữ của ngày 17/11). Safari (1 lượt): Google Docs chỉ thay một ký tự rồi chèn cả phần mới ("Hôm nay minình học tiênếng Viêệt voơới baạn, buôổi học online râất vui."), tab vẫn chạy bình thường.
  - Lượt chỉ đọc ra cùng chữ với ngày 17/11 ở cả hai trình duyệt. Bản `5637bdf` đã tự chèn ký tự (N3), nên chẩn đoán ngày 17/11 cũng đúng với cách Dấu gửi ký tự hiện nay.

## 11. Bộ gõ IMK cho tiếng khác

Câu hỏi: có bộ gõ IMK nào cho tiếng khác làm như Dấu (sửa chữ đã xuất bằng `insertText` có vùng thay, không dùng chữ đánh dấu) mà gõ đúng trong Google Docs không. Mã đọc ngày 18/11/2026, chỉ đọc, không chạy.

### 11.1 Keyman (SIL)

- Mã nguồn: https://github.com/keymanapp/keyman (MIT), thư mục `mac/Keyman4MacIM`, commit `e5b4e13`. Bộ gõ IMK cho hàng nghìn bàn phím: Amharic, Khmer, Myanmar, Thái, các tiếng châu Phi, tiếng Việt… Luật của bàn phím viết lại chữ ngay trước con trỏ, nên Keyman thường phải xoá và thay chữ đã xuất. Đây là cùng bài toán với Dấu.
- **Đọc và sửa chữ đã xuất (đọc mã `TextApiCompliance.m`, `KMInputMethodEventHandler.m`, `KeySender.m`):**
  - Keyman xếp mỗi client vào loại "tuân thủ" hay "không tuân thủ".
    - Phép kiểm: hỏi `selectedRange`. Sau lần chèn đầu, xem vị trí có dời đúng như dự kiến không: chèn khác độ dài chữ bị xoá thì vị trí phải đổi. Rồi đọc lại tối đa 80 ký tự trước con trỏ bằng `attributedSubstring` và xem có kết thúc bằng chữ vừa chèn không.
    - Chú thích trong mã ghi: nhiều app trả một vùng chọn hợp lệ nhưng sai, như `{0, 0}`, bất kể con trỏ ở đâu.
  - App tuân thủ: thay bằng một `insertText` có vùng thay tính từ `selectedRange` hiện tại. Xoá mà không chèn thì thay hai ký tự bằng một. Chú thích trong mã nói `insertText` với chuỗi rỗng kèm vùng thay bị coi là lời gọi không hợp lệ và bị bỏ qua.
  - App không tuân thủ:
    - Keyman chỉ dùng ngữ cảnh nó tự nhớ.
    - Keyman xoá bằng phím ⌫ giả gửi qua `CGEventPost`, rồi gửi một mã phím riêng tới đúng tiến trình đó để biết các phím ⌫ đã được xử lý xong, rồi mới chèn chữ mới.
    - Cách này cần quyền Trợ năng hoặc quyền gửi sự kiện (`Privacy/PrivacyConsent.m`). Trang trợ giúp nói thiếu quyền thì có thể có chữ lặp hoặc chữ không bị xoá.
  - Có một danh sách app không tuân thủ ghi cứng và một danh sách người dùng tự thêm (khoá `KMLegacyApps`, có thể viết bằng biểu thức chính quy). Keyman tự phát hiện nhiều app (như của Adobe), không cần ghi cứng.
- **Google Docs và trình duyệt:**
  - `com.google.Chrome` nằm trong danh sách ghi cứng, kèm chú thích ngày 13/12/2023: phải ghi cứng Chrome vì Google Docs trả một vị trí tương đối nhưng sai, nên không cách nào tự phát hiện. Vậy **cả Chrome**, mọi trang, đi đường ⌫ giả. VS Code và Slack cũng bị ghi cứng (2026): xoá thừa một ký tự khi chèn có vùng thay.
  - KB0118 ("Compliant and Non-compliant Applications"): app không hỗ trợ API thay hay xoá chữ thì Keyman sinh phím ⌫. Cách này có thể ra chữ sai khi app xoá nhiều hơn Keyman định. Trên macOS, app không tuân thủ thường trả 0 hay một hằng số bất kể người dùng gõ ở đâu.
  - Issue #10246 (12/2023, Google Docs trên Chrome): ⌫ qua chữ có dấu tổ hợp xoá luôn chữ trước. Người bảo trì ghi rằng hành vi đó không thể phát hiện trong lúc nó xảy ra. Đóng năm 2026 với ghi chú "chạy đúng ở Keyman 19 beta", có thể do Google sửa.
  - Issue #11942 (2024, Amharic, Google Docs trên Safari): sau khi dời con trỏ bằng mũi tên, bàn phím bỏ qua ngữ cảnh. Người bảo trì trả lời Safari không phải app tuân thủ, nên Keyman không đọc được ngữ cảnh khi con trỏ dời. Safari không có trong danh sách ghi cứng, nên đây là kết quả tự phát hiện (suy luận).
  - Issue #14879 (2025, macOS 26): Google Sheets trên Safari lặp chữ, Google Docs trên Safari chỉ ra chữ Latin; hết ở macOS 26.2 và Safari 26.2. Chrome chạy đúng.
  - Issue #6656 (2022): sai chữ ở Word trên web (Chrome) và Google Docs trên Safari; đóng 2026 với ghi chú chạy đúng ở Keyman 19 beta.
- **Dấu học được gì:**
  - Phép kiểm "vị trí có dời sau lần chèn đầu" giống ý của Phím Việt (mục 3). Keyman cũng kết luận rằng Google Docs không bị phép kiểm đó bắt được. Đường lui của Keyman là ⌫ giả, Dấu không làm được (N4; mục "Đã cân nhắc và loại bỏ" của `docs/Decisions.md`).
  - Keyman, bộ gõ IMK nhiều năm tuổi với chính bài toán của Dấu, không tìm ra cách thay tại chỗ trong Google Docs chỉ bằng API của IMK.

### 11.2 Các bộ gõ IMK khác

| Bộ gõ | Thứ tiếng | Sửa chữ đã xuất | Google Docs |
|---|---|---|---|
| macSKK (https://github.com/mtgto/macSKK, commit `e05095c`) | Nhật | chữ đánh dấu. "Huỷ chốt" (確定アンドゥ) đưa chữ vừa chốt về chữ đánh dấu bằng `setMarkedText` có vùng thay, **chỉ sau khi** đọc `attributedSubstring` thấy đúng chữ đó ở vị trí đó. Terminal chỉ nhận vùng kết thúc ngay trước con trỏ; iTerm2 và Hyper không dùng vùng thay | không có xử lý riêng; tìm issue không có kết quả |
| Gureum (https://github.com/gureum/gureum, commit `46c62e5`) | Hàn | chữ đánh dấu | issue #705 (2020, Chrome): sau chữ Hàn chỉ gõ được một chữ số hay ký hiệu, không gõ liền được; một người báo bản mới đã hết |
| Squirrel / Rime (https://github.com/rime/squirrel, commit `b7970a9`) | Trung | chữ đánh dấu, chốt bằng `insertText` không có vùng thay | #345, #975: khung chọn chữ không theo con trỏ (mục 9); #6 (2012): hai dấu câu |
| OpenVanilla (https://github.com/openvanilla/openvanilla, commit `ecf3260`) | Trung, nhiều bảng mã | chữ đánh dấu | không thấy |
| iAvro (https://github.com/torifat/iAvro, commit `645c505`) | Bangla | chữ đánh dấu, chốt khi chọn chữ | không thấy |
| Lipika (bản fork https://github.com/HughP/Lipika_IME, commit `12003ca`, 2014) | các tiếng Ấn Độ | mã cũ: đọc chữ trước con trỏ bằng `attributedSubstring`, kéo nó về chữ đánh dấu bằng `setMarkedText` có vùng thay lùi về trước | không thấy. Kho gốc mới hơn không tìm được |

- Bộ gõ riêng cho Amharic, Myanmar, Thái, Tamil, Sinhala, Mông Cổ trên macOS: không tìm được dự án IMK mã mở nào ngoài Keyman. Các thứ tiếng này trên macOS thường gõ bằng bàn phím của Keyman.
- Ý của macSKK và Lipika (kéo chữ đã chốt về chữ đánh dấu bằng vùng thay) vẫn là chữ đánh dấu. Ở Google Docs nó cũng vướng cửa sổ một ký tự: vùng thay của `setMarkedText` tính trong cùng chuỗi đó (mục 10.5).

### 11.3 Chuyển lại tiếng Nhật trong Google Docs

- Không tìm được nguồn chính (Google, Apple, ATOK, Google Japanese Input, macSKK, Azooky) nói chuyển lại chạy hay không trong Google Docs trên macOS.
- Nguồn thứ cấp duy nhất là một blog (mục 10.4) viết rằng Google Docs không có sẵn việc chuyển lại chữ đã chốt; bài không dẫn nguồn, không nói hệ điều hành.
- Theo cửa sổ một ký tự Dấu đo được, chuyển lại cả một từ không thể có (suy luận).

### 11.4 Hướng dẫn của Google

- **Công cụ nhập liệu dựng sẵn của Google Docs:** trang trợ giúp "Translate documents or write in a different language" viết rằng menu Input tools hiện trên thanh công cụ khi chọn một ngôn ngữ không dùng chữ Latin (ví dụ tiếng Hindi, tiếng Trung). Menu có gõ theo âm, bàn phím ảo hoặc phím thật, viết tay; mở bằng ⌘⌥⇧K. Trang không nói gì về tiếng Việt hay bộ gõ của hệ điều hành.
- **Google Input Tools** (trang danh sách ngôn ngữ): tiếng Việt có "IME", bàn phím Telex, TCVN, VIQR và viết tay. Trang không nói công cụ nào có trong Google Docs. Trang dịch vụ liệt kê Search, Gmail, Drive, Translate, YouTube, không có Docs.
- Tiện ích Chrome AVIM (gõ tiếng Việt bên trong trang, không phải bộ gõ của hệ điều hành) ghi Google Docs trong mục "WHERE IT WORKS" (cập nhật 08/09/2026). Đây là mã chạy trong trang, Dấu không dùng được cách này (suy luận).
- **Hỗ trợ bộ gõ cần chữ quanh con trỏ:** không tìm thấy trang nào của Google Docs nói về vấn đề này. Phía Chromium và W3C chỉ có đề xuất `contextrequest` (mục 10.1), đang ở giai đoạn prototype.

## 12. VieLotus (Sen Việt)

- Mã nguồn: https://github.com/stevedat/VieLotus-IM (MIT), đọc ở commit `0d87d6e` (26/11/2026, cùng bản phát hành v2.0.11). Bản macOS là bộ gõ IMK viết bằng Swift, cài bằng Homebrew cask. Cùng repo có engine C++ cho Windows và Linux. Tác giả ghi trong `docs/ARCHITECTURE.md` rằng bản macOS không dùng event tap và không xin quyền Trợ năng khi gõ.
- **Cách sửa chữ đã gõ (đọc mã `Sources/VieLotusCore/ClientAdapter.swift`, `Resources/typing-modes.yml`, `Sources/VieLotusIM/VieLotusIMController.swift`, `Sources/VieLotusIM/Preferences.swift`):**
  - Mỗi app dùng một trong bốn chế độ: thay tại chỗ (`insertText` có vùng thay), chữ đánh dấu, "Terminal Direct" ([`TerminalAndUnderline.md`](TerminalAndUnderline.md) mục 4) và để phím đi thẳng. Chế độ người dùng chọn cho từng app thắng chế độ chung người dùng chọn. Sau đó tới file quy tắc `typing-modes.yml`, cuối cùng là nhóm app đoán từ bundle id.
  - Nhóm app đoán theo chuỗi con của bundle id. App có tên chứa `chrome`, `brave`, `vscode`, `cursor`, `slack`, `notion`, `zalo`, `claude` và app có `Electron Framework.framework` hay CEF trong bundle thuộc nhóm Chromium, dùng chữ đánh dấu. Safari, Firefox, Notes, Xcode và JetBrains thuộc nhóm AppKit, dùng thay tại chỗ. App không thuộc nhóm nào cũng thay tại chỗ.
  - Ở app thay tại chỗ, khi `selectedRange` trả NSNotFound hoặc phép kiểm vị trí (`DirectReplacementGuard`) thấy vị trí app báo lệch vị trí bộ gõ tự theo dõi trong lúc soạn từ, bộ gõ chuyển sang chữ đánh dấu. Bộ gõ ghim cả app (bundle id) vào chữ đánh dấu. Danh sách ghim chỉ nằm trong bộ nhớ và mất khi tiến trình bộ gõ chạy lại; người dùng gỡ được từng app trong cài đặt.
  - Ở chế độ chữ đánh dấu, ⌫ về từ đã chốt mở lại từ đó, và bộ gõ thay cả từ bằng `insertText` có vùng thay. Chú thích trong mã ghi lý do: `setMarkedText` có vùng thay làm Chromium nhân đôi từ.
  - Một tuỳ chọn thử nghiệm, mặc định tắt, cho app Chromium thay tại chỗ kèm phép kiểm vị trí. ⌫ không dời vị trí thì ô đó về chữ đánh dấu tới khi chuyển ô.
- **Gạch chân:** một tuỳ chọn chỉ đặt được bằng `defaults write` đổi thuộc tính của chữ đánh dấu ở nhóm Chromium thành màu device RGB alpha 1/255, `NSColor.clear` hoặc kiểu gạch chân 0. Mặc định là gạch chân đơn của Apple, nên chữ đang soạn có gạch chân như Telex của Apple. Ở Google Docs, bộ alpha 1/255 không nằm trong năm bộ Dấu đã thử, nhưng Google Docs tự vẽ gạch chân và Chrome bỏ màu gạch chân trước khi chuyển cho trang dùng EditContext (mục 10.7). Vậy tuỳ chọn này không giấu được gạch chân ở Google Docs (suy luận, cần kiểm chứng).
- **Google Docs:** VieLotus không có xử lý riêng. Chuỗi "docs.google" chỉ có trong hàm nhận ra URL ở thanh địa chỉ.
  - Ở Chrome và trình duyệt Chromium khác, mọi tab và mọi ô dùng chữ đánh dấu, nên Google Docs nhận chữ như với Telex của Apple (mục 6).
  - Ở Safari, VieLotus thay tại chỗ. Google Docs báo vị trí `(1, 0)` cố định ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10), nên theo mã thì phép kiểm vị trí thấy lệch ngay trong từ đầu và ghim cả Safari vào chữ đánh dấu. Từ đang gõ lúc đó có thể đã sai (suy luận, cần kiểm chứng).
- **Kiểm thử tác giả ghi:** `docs/FIELD_TEST_CHECKLIST.md` ghi Safari, Chrome và Edge là "PASS (maintainer-reported)", không có chi tiết. Danh sách không có ô Google Docs.

## Nguồn

Kho mã (đọc ngày 17, 18 và 29/11/2026, commit ghi ở từng mục):

- VietTelex: https://github.com/ptrinh/VietTelex ; issue #37: https://github.com/ptrinh/VietTelex/issues/37
- XKey: https://github.com/xmannv/xkey ; issue #97: https://github.com/xmannv/xkey/issues/97
- Phím Việt: https://github.com/phamcongdanh98/Phim_Viet
- VieLotus (Sen Việt): https://github.com/stevedat/VieLotus-IM
- fcitx5-macos: https://github.com/fcitx-contrib/fcitx5-macos ; fcitx5-unikey: https://github.com/fcitx/fcitx5-unikey ; fcitx5-bamboo: https://github.com/fcitx/fcitx5-bamboo
- KeyIn: https://github.com/tuoitrevohoc/KeyIn ; VietIME: https://github.com/truongtv91/VietIME ; InputKey: https://github.com/vuminhquang/InputKey ; GoTiengViet (isthaison): https://github.com/isthaison/gotiengviet
- OpenKey: https://github.com/tuyenvm/OpenKey/issues/89 ; https://github.com/tuyenvm/OpenKey/issues/171
- EVKey: https://github.com/lamquangminh/EVKey/issues/47
- Gõ Nhanh: https://github.com/khaphanspace/gonhanh.org ; issue #235: https://github.com/khaphanspace/gonhanh.org/issues/235
- PHTV: https://github.com/phamhungtien/PHTV ; issue #134: https://github.com/phamhungtien/PHTV/issues/134
- goxkey: https://github.com/huytd/goxkey ; DauKey: https://github.com/emizuki/daukey ; VnKey: https://github.com/marixdev/vnkey
- Squirrel: https://github.com/rime/squirrel/issues/345 ; https://github.com/rime/squirrel/issues/975
- Keyman: https://github.com/keymanapp/keyman (thư mục `mac/Keyman4MacIM`) ; issue #10246: https://github.com/keymanapp/keyman/issues/10246 ; #11942: https://github.com/keymanapp/keyman/issues/11942 ; #14879: https://github.com/keymanapp/keyman/issues/14879 ; #6656: https://github.com/keymanapp/keyman/issues/6656
- Keyman KB0118: https://help.keyman.com/kb/118 ; quyền trên macOS: https://help.keyman.com/products/mac/19.0/troubleshooting/configure-security
- macSKK: https://github.com/mtgto/macSKK ; Gureum: https://github.com/gureum/gureum ; issue #705: https://github.com/gureum/gureum/issues/705 ; OpenVanilla: https://github.com/openvanilla/openvanilla ; iAvro: https://github.com/torifat/iAvro ; Lipika (fork): https://github.com/HughP/Lipika_IME ; Squirrel: https://github.com/rime/squirrel

Chromium, chuẩn web, Google:

- Chromium, `render_widget_host_view_cocoa.mm`: https://chromium.googlesource.com/chromium/src/+/main/content/app_shim_remote_cocoa/render_widget_host_view_cocoa.mm
- Blink, `input_method_controller.cc`: https://chromium.googlesource.com/chromium/src/+/main/third_party/blink/renderer/core/editing/ime/input_method_controller.cc
- Intent to Ship: EditContext API: https://groups.google.com/a/chromium.org/g/blink-dev/c/yOxNDSaviyU
- EditContext explainer (W3C): https://w3c.github.io/editing/docs/EditContext/explainer.html
- Chrome for Developers, EditContext: https://developer.chrome.com/blog/introducing-editcontext-api
- Google Docs Editors Help, trình đọc màn hình và chữ nổi: https://support.google.com/docs/answer/6282736
- Google Workspace Updates, chữ nổi (31/08/2020): https://workspaceupdates.googleblog.com/2020/08/improved-braille-google-docs-accessibility.html
- gcs.vn, "Google Docs bị nhảy chữ": https://gcs.vn/google-docs-bi-nhay-chu/
- Chromium, `render_widget_host_view_mac.mm`: https://chromium.googlesource.com/chromium/src/+/main/content/browser/renderer_host/render_widget_host_view_mac.mm
- Chromium, `render_frame_impl.cc` (`SyncSelectionIfRequired`): https://chromium.googlesource.com/chromium/src/+/main/content/renderer/render_frame_impl.cc
- Blink, `edit_context.cc`: https://chromium.googlesource.com/chromium/src/+/main/third_party/blink/renderer/core/editing/ime/edit_context.cc
- Blink, `runtime_enabled_features.json5`: https://chromium.googlesource.com/chromium/src/+/main/third_party/blink/renderer/platform/runtime_enabled_features.json5
- Blink, vẽ gạch chân của chữ đang soạn (mục 10.7): https://chromium.googlesource.com/chromium/src/+/main/third_party/blink/renderer/core/paint/styleable_marker_painter.cc ; https://chromium.googlesource.com/chromium/src/+/main/third_party/blink/renderer/core/editing/markers/styleable_marker.cc ; `ImeTextSpan`: https://chromium.googlesource.com/chromium/src/+/main/ui/base/ime/ime_text_span.h ; đổi màu `NSColor`: https://chromium.googlesource.com/chromium/src/+/main/skia/ext/skia_utils_mac.mm
- WebKit (mục 10.7): https://github.com/WebKit/WebKit/blob/main/Source/WebKit/UIProcess/mac/WebViewImpl.mm ; https://github.com/WebKit/WebKit/blob/main/Source/WebCore/rendering/paint/TextBoxPainter.cpp ; https://github.com/WebKit/WebKit/blob/main/Source/WebCore/editing/CompositionUnderline.h ; https://github.com/WebKit/WebKit/blob/main/Source/WebCore/editing/CompositionHighlight.h
- W3C edit-context issue #151 (Google Docs dùng EditContext vô hình): https://github.com/w3c/edit-context/issues/151
- W3C edit-context issue #156 (lấy chữ theo yêu cầu): https://github.com/w3c/edit-context/issues/156 ; issue #107: https://github.com/w3c/edit-context/issues/107
- Intent to Prototype: EditContext On-Demand Text & Selection Updates (20/10/2026): http://www.mail-archive.com/blink-dev@chromium.org/msg17807.html
- WebKit bug 269922: https://bugs.webkit.org/show_bug.cgi?id=269922 ; caniuse EditContext: https://caniuse.com/mdn-api_editcontext
- Blog tiếng Nhật về chuyển lại trong Google Docs (nguồn thứ cấp): https://m32006400n.xsrv.jp/infrastructure/googledocument-1000/
- Google Docs Editors Help, công cụ nhập liệu: https://support.google.com/docs/answer/187189
- Google Input Tools, ngôn ngữ: https://www.google.com/inputtools/help/languages.html ; dịch vụ: https://www.google.com/inputtools/services/
- AVIM (tiện ích Chrome): https://chromewebstore.google.com/detail/avim-vietnamese-input-met/opgbbffpdglhkpglnlkiclakjlpiedoh

Apple (`NSTextInputClient`; `selectedRange` tính từ đầu kho chữ của ô nhận, từ 0 tới độ dài tài liệu):

- https://developer.apple.com/documentation/appkit/nstextinputclient/selectedrange()
- https://developer.apple.com/documentation/appkit/nstextinputclient/attributedsubstring(forproposedrange:actualrange:)
- https://developer.apple.com/documentation/appkit/nstextinputclient/inserttext(_:replacementrange:)
- https://developer.apple.com/documentation/appkit/nstextinputclient/setmarkedtext(_:selectedrange:replacementrange:)
- `IMKInputController.mark(forStyle:at:)`: https://developer.apple.com/documentation/inputmethodkit/imkinputcontroller/mark(forstyle:at:)
