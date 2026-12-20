# Khả năng của InputMethodKit so với cách Dấu đang dùng

Kiểm toán các API của InputMethodKit (IMK) và phía app (`NSTextInputClient`, `NSTextInputContext`), để tìm API của Apple có thể sửa các lỗi đang mở thay cho cách vá vòng. Danh sách lỗi đang mở: [`docs/internal/Progress.md`](../Progress.md) mục "Trạng thái hiện tại", ý "Việc mở". Điều đã ghi ở [`docs/internal/research/IMKAPINotes.md`](IMKAPINotes.md) (tham số nil, TSMDocumentAccess, cặp surrogate, kết nối `IMKServer` và sandbox) không chép lại ở đây. Người góp mã đọc trước khi vá một lỗi tương thích, để biết Apple đã có API cho việc đó chưa.

Cách ghi nguồn cho từng khẳng định:

- **[Apple]**: header trong SDK `MacOSX27.2.sdk` của Xcode 27.2 (`IMKInputController.h`, `IMKServer.h`, `IMKInputSession.h`, `NSTextInputClient.h`, `NSTextInputContext.h`, `AERegistry.h`) hoặc trang tài liệu của Apple.
- **[WebKit]**, **[Chromium]**, **[VS Code]**: đọc mã nhánh main ngày 18/11/2026, ghi file và tên hàm. Chưa đối chiếu với đúng bản Safari 27.2, Chrome 157, Cursor 3.30.14 đã đo.
- **[Đo offline]**: chạy trên máy M1 Pro, macOS 27.2.1, không mở cửa sổ, không chạm app nào (mục 3.1).
- **[Suy luận]**: ý của file này, cần kiểm chứng.

## Hiện trạng (01/12/2026)

**Kết luận chung:** IMK công khai không có API nào sửa thẳng các lỗi đang mở. Mọi lời gọi tới app vẫn chỉ là các lời gọi Dấu đã dùng (`selectedRange`, đọc chữ, `insertText`, `setMarkedText`); các API còn lại là hình học (khung chữ, chỉ số theo điểm), thông tin phiên (bundle ID, độ dài tài liệu) hoặc luồng soạn chữ dựng sẵn mà Dấu không cần. Phần có giá trị nằm ở mã của app: WebKit và VS Code cho thấy nguyên nhân hoặc tín hiệu mà Dấu chưa dùng.

Các việc còn mở, xếp theo triển vọng:

1. **Cursor trả vị trí theo từ:** mã VS Code cho một giải thích khớp quan sát. Ô nhập dạng `textarea` của VS Code trên macOS chỉ chứa **từ ngay trước con trỏ** khi trình soạn thảo tin là không có trình đọc màn hình. Ở chế độ hỗ trợ trình đọc màn hình, ô đó chứa một trang chữ; ô dùng EditContext chứa các dòng có con trỏ. Đo trước: đọc hai cài đặt `editor.editContext`, `editor.accessibilitySupport` của Cursor, rồi chạy ô `edit` 5 ms một lượt với `editor.accessibilitySupport` đặt "on" và một lượt đặt "off". Mục 4.6.
2. **Google Docs:** không có API công khai nào cho bộ gõ thấy hay sửa quá cửa sổ một ký tự. WebKit có một đường riêng báo cho bộ gõ "trang này cần chữ đánh dấu" với docs.google.com, nhưng `IMKTextInput` không có lời gọi đó, nên bộ gõ bên thứ ba không dùng được. Mục 4.3.
3. **Chữ đánh dấu không gạch chân:** không làm được ở Chromium (đọc mã), làm được ở WebKit bằng thuộc tính màu chữ (đọc mã) và vẫn là chữ đánh dấu với mọi hệ quả của nó. Không phải hướng sửa. Mục 3.

Các việc đã giải quyết mà không cần API mới:

- **Safari thay sai khi trang chưa nhận kịp phím:** Dấu tự chèn mọi ký tự engine để nguyên (N3 (Ít lời gọi vào ứng dụng đích), 22/11/2026), vì IMK không có cách nào khác giữ thứ tự với các phím đang chờ trong hàng của WebKit. Mục 4.1.
- **⌫ rồi phím dấu ở Safari khi trang bận:** Dấu chờ ⌫ áp xong rồi mới xử lý phím kế (ngoại lệ của N3), còn ⌫ vẫn đi thẳng ở mọi app (D32 (Backspace)). Mục 4.2.
- **WebStorm reset sau mỗi phím:** không còn từ khi Dấu tự chèn ký tự (N3). Lượt đo ngày 01/12/2026 không có reset nào trong lúc gõ và không có lời gọi `commitComposition` nào ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.9). Mục 4.4.
- **App không gửi `activateServer` sau khi cài lại bộ gõ:** phím đầu tiên của một controller chưa từng kích hoạt tự chạy phần việc kích hoạt với client của chính phím đó. Đã đo trên Safari ngày 01/12/2026. Mục 4.5.
- **Phím gõ lúc bộ gõ mới đang khởi động:** tiến trình bộ gõ mới cần khoảng một giây để khởi động, và phím gõ trong khoảng đó đi thẳng vào app ở dạng thô. App chủ chạy bản mới ngay sau khi bản cũ thoát, nên bản mới sẵn sàng trước khi người dùng gõ. Lượt đo ngày 01/12/2026 trên Safari cho thấy phím gõ 0,5 giây sau khi cài tới Dấu. Mục 4.5.

Điều mới so với tài liệu khác (mục 5): theo commit message của WebKit, Telex đơn giản của Apple (commit gọi theo tên, không ghi ID nguồn) gõ bằng `insertText` có vùng thay (thay tại chỗ), kiểm lại bằng `selectedRange` và tự chuyển sang chữ đánh dấu khi app không áp đúng. Phát hiện này khác cách nói "Telex của Apple dùng chữ đánh dấu" ở [`docs/internal/research/WebEditorInput.md`](WebEditorInput.md) mục 6.

## 1. Dấu đang dùng gì

Kiểm bằng grep trong mã của bộ gõ ở `Apps/DauInputMethod/Sources/` và `Packages/DauInputMethodCore/Sources/` (nhánh main, 22/11/2026).

- `DauInputController` ghi đè `recognizedEvents`, `handle(_:client:)`, `activateServer`, `deactivateServer`, `commitComposition`, `inputControllerWillClose`, `setValue(_:forTag:client:)` và `menu`. Controller này không ghi đè `init(server:delegate:client:)`.
- Mọi lời gọi vào client (`IMKTextInput`) trong lúc gõ đi qua `TimedClient` (`DauInputController.swift`). Đó là `selectedRange`, `attributedSubstring(from:)`, `insertText(_:replacementRange:)` và `setMarkedText(_:selectionRange:replacementRange:)`. `setMarkedText` chỉ dùng ở chế độ gạch chân, với chuỗi trơn và vùng thay `NSNotFound` (`MarkedComposer.showMarked`).
- Dấu gọi `bundleIdentifier()` một lần mỗi lần kích hoạt, trong `readClientApp`. Lần kích hoạt đến từ `activateServer` hoặc từ phím đầu tiên của một controller chưa từng kích hoạt (mục 4.5).
- Dấu chỉ hỏi `selectedRange` ở chế độ thay tại chỗ, qua `InPlaceComposer.askSelection`. Dấu gọi hàm này ở `replace` khi phím thay chữ trước con trỏ mà chưa hỏi vị trí ở bước trước, ở `addMarks` (lần đọc của D20), ở `checkLockedWord` (lần đọc của D11 ở từ đã hết hợp lệ) và ở `prepareToTypeAtCaret`, cho phím chèn tại con trỏ (ngoại lệ sau ⌫ chưa áp của N3, và ký tự đầu tiên sau phím tắt của D11 ý "Sau phím tắt"). Chế độ gạch chân không bao giờ hỏi `selectedRange`. Ngoài `askSelection`, `probeField` hỏi thêm một lần ngay sau lần thay khi ô chưa phân loại xong (N3, D4 ý "Ô chọn rồi gõ"). Log hiệu năng của bản Debug không hỏi thêm lần nào.
- Dấu dùng `IMKInputController.client()` ở bốn chỗ, đều để chốt hoặc bỏ từ đang gõ ngoài một phím: `quitRequested` (app chủ yêu cầu thoát), `inputSourceDidChange` (đổi nguồn đầu vào mà IMK không báo), `apply` (đổi cài đặt) và `setTypingMethod` (chọn kiểu gõ trong menu).
- `main.swift` tạo `IMKServer(name:bundleIdentifier:)` một lần.

## 2. Bảng API

Cột "Giúp gì" ghi việc mở mà API có thể chạm tới; "—" là không giúp việc nào.

### 2.1 Phía bộ gõ: `IMKInputController` và các giao thức nó nhận

| API | Apple nói gì | Dấu | WebKit, Chromium | Giúp gì |
|---|---|---|---|---|
| `handle(_:client:)` | Nhận mọi keyDown và chuột dạng `NSEvent`; trả có nếu đã xử lý. Là một trong ba cách nhận phím, bộ gõ chọn một [Apple] | có | — | cách nhận phím hiện tại |
| `inputText(_:key:modifiers:client:)`, `inputText(_:client:)` | Hai cách nhận phím khác: ký tự kèm mã phím, hoặc chuỗi khi phím không ánh xạ ra lệnh [Apple] | không | — | — |
| `didCommand(by:client:)` | Gọi khi hệ thống ánh xạ phím ra một lệnh (`insertNewline:`, `deleteBackward:`…); trả không để phím tới app. Chỉ thuộc cách nhận phím theo ánh xạ phím [Apple] | không | Chromium vẫn gửi phím gốc cho trang sau lời gọi của bộ gõ, bất kể bộ gõ nhận phím theo cách nào (`keyEvent:` trong `render_widget_host_view_cocoa.mm`) [Chromium] | — (mục 4.2) |
| `recognizedEvents(_:)` | Mặc định chỉ keyDown. Khi chỉ nhận keyDown, IMK tự gửi `commitComposition` lúc người dùng bấm chuột ngoài vùng đang soạn [Apple] | có, thêm chuột và `flagsChanged` (D11, ý "Sau phím tắt") | — | — |
| `activateServer(_:)`, `deactivateServer(_:)` | "Kích hoạt", "thôi kích hoạt" bộ gõ; header không nói khi nào hệ thống gọi [Apple] | có | — | app không gửi `activateServer` sau khi cài lại bộ gõ, mục 4.5 |
| `init(server:delegate:client:)` | IMKServer tạo một controller cho mỗi phiên nhập của client; client lưu trong controller [Apple] | không ghi đè | — | mục 4.5 |
| `client()` | Trả client của controller, luôn theo `IMKTextInput` [Apple] | có (`apply`) | — | mục 4.5 |
| `inputControllerWillClose()` | Báo controller sắp bị đóng [Apple] | có | — | — |
| `commitComposition(_:)` | Client muốn kết thúc phiên soạn ngay; bộ gõ thường gọi `insertText` rồi dọn bộ đệm [Apple] | có, reset (gạch chân: chốt chữ đang hiện) | JBR gửi một lời báo bỏ chữ đang soạn sau mỗi `insertText` ([`docs/internal/research/JetBrainsInput.md`](JetBrainsInput.md) mục 1.2); lời báo đó tới bộ gõ thành `commitComposition` hay không thì chưa có nguồn | WebStorm, mục 4.4 |
| `updateComposition()` | Gọi `composedString(_:)` rồi gửi cho client bằng `setMarkedText`, kèm `selectionRange()` và `replacementRange()` [Apple] | không | — | — (luồng soạn dựng sẵn; Dấu tự gọi `setMarkedText`) |
| `composedString(_:)`, `originalString(_:)` | Chuỗi đang soạn, chuỗi gốc trước khi soạn [Apple] | không | — | — |
| `cancelComposition()` | Thôi soạn, gửi `originalString` cho client bằng `insertText` [Apple] | không | — | — |
| `selectionRange()`, `replacementRange()` | Mặc định: con trỏ ở cuối chữ đánh dấu; vùng thay `NSNotFound` (chèn tại con trỏ). Ghi đè `replacementRange()` để đặt chữ đánh dấu ở chỗ khác con trỏ, ví dụ thay một từ bằng từ đồng nghĩa [Apple]; giá trị mặc định đã đo, mục 3.1 | không | — | — |
| `mark(forStyle:at:)` | Trả bộ thuộc tính để đánh dấu một đoạn chữ đánh dấu, cho kiểu 3, 4, 5 (`kTSMHiliteSelectedRawText`, `kTSMHiliteConvertedText`, `kTSMHiliteSelectedConvertedText`) [Apple]; giá trị đã đo, mục 3.1 | không | mục 3 | — (mục 3) |
| `compositionAttributes(at:)` | Thuộc tính thêm (phông, glyph) cho chữ đánh dấu; mặc định rỗng [Apple] | không | WebKit bỏ qua phông và glyph của chữ đánh dấu (`WebViewImpl::setMarkedText`) [WebKit] | — |
| `setValue(_:forTag:client:)`, `value(forTag:client:)`, `modes(_:)` | Đặt, đọc trạng thái của bộ gõ; danh sách mode [Apple] | `setValue` có | — | — |
| `menu()`, `doCommand(by:command:)`, `showPreferences(_:)` | Menu của bộ gõ và hành động của nó [Apple] | `menu` có | — | — |
| `IMKMouseHandling` (`mouseDown(onCharacterIndex:…)`…) | Chuột tại một chỉ số ký tự trong chữ của client [Apple] | không | — | — |
| `candidates(_:)`, `hidePalettes()`, các hàm của cửa sổ ứng viên | Cửa sổ chọn chữ [Apple] | không | — | — |

### 2.2 Phía bộ gõ: `IMKServer`

| API | Apple nói gì | Dấu | Giúp gì |
|---|---|---|---|
| `init(name:bundleIdentifier:)` | Đọc lớp controller từ Info.plist, đăng ký kết nối theo tên; mỗi phiên của client một controller, controller chỉ nhận lời gọi của một phiên [Apple] | có | — |
| `lastKeyEventWasDeadKey()` | Phím vừa rồi có phải phím chết không [Apple] | không | — |
| `paletteWillTerminate()` | Chỉ cho bộ gõ dạng bảng [Apple] | không | — |

Header không nói app có nối lại vào tiến trình bộ gõ mới và có gọi lại `activateServer` không sau khi tiến trình cũ thoát. Kết nối qua endpoint XPC: [`docs/internal/research/IMKAPINotes.md`](IMKAPINotes.md) mục "Kết nối của IMKServer và sandbox".

### 2.3 Lời gọi vào client: `IMKTextInput`

Header ghi cho cả nhóm: `selectedRange`, `attributedSubstring(from:)` và `length` cần client hỗ trợ TSMDocumentAccess, nên bộ gõ phải chịu được nil và `NSNotFound` [Apple].

| API | Apple nói gì | Dấu | WebKit (Safari) | Chromium | Giúp gì |
|---|---|---|---|---|---|
| `insertText(_:replacementRange:)` | Gửi chữ đã chốt; vùng thay tính từ đầu tài liệu, `NSNotFound` là tại vùng chọn [Apple] | có | Tới trang ngay, không qua hàng phím (`WebViewImpl::insertText` → `WebPage::insertTextAsync`). Chuỗi rỗng khi có vùng chọn thì xoá lùi một ký tự [WebKit]. Safari 27.2 lại bỏ qua chuỗi rỗng (đã đo, mục 4.2) | Có vùng thay: gửi trang ngay. Không vùng thay, trong lúc xử lý phím: gom lại, gửi sau `interpretKeyEvents` (`insertText:replacementRange:`) [Chromium] | Safari, mục 4.1 |
| `setMarkedText(_:selectionRange:replacementRange:)` | Chuỗi trơn có gạch chân mặc định; vùng thay dùng được khi client hỗ trợ TSMDocumentAccess [Apple] | có (gạch chân) | Có vùng thay: chọn vùng rồi soạn; chuỗi rỗng xoá vùng chọn (`WebPage::setCompositionAsync`, `Editor::setComposition`) [WebKit] | Vùng thay chuyển cho trang; chuỗi rỗng là huỷ phiên soạn [Chromium] | ⌫ Safari, mục 4.2; mục 3 |
| `selectedRange()` | Vùng chọn, tính từ đầu tài liệu [Apple] | có | Hỏi trang ngay, trang trả vị trí của chính nó (`getSelectedRangeAsync`) [WebKit] | Trả bản sao trong view, không hỏi trang (`selectedRange`) [Chromium] | — |
| `markedRange()` | Vùng chữ đánh dấu trong tài liệu, không có thì `NSNotFound` [Apple] | không | Hỏi trang [WebKit] | Trả bản sao [Chromium] | — |
| `attributedSubstring(from:)` | Chữ kèm thuộc tính; có thể dài hay ngắn hơn vùng xin [Apple] | có | Hỏi trang ngay [WebKit] | Cắt từ bản sao chữ quanh vùng chọn, ngoài đó nil [Chromium] | — |
| `string(from:actualRange:)` | Như trên nhưng trả cả vùng thật của chuỗi trả về [Apple] | không | trả `actualRange` của trang | `actualRange` là phần giao giữa vùng xin và bản sao, tức lộ ra chỗ bắt đầu của bản sao (`attributedSubstringForProposedRange:actualRange:`) [Chromium] | chẩn đoán Cursor và Google Docs, mục 4.3, 4.6 |
| `length()` | Độ dài tài liệu; có thể rất tốn, tránh gọi thường xuyên [Apple] | không | — | `NSTextInputClient` của Chromium không có lời gọi tương ứng; IMK trả gì thì chưa rõ | — |
| `firstRect(forCharacterRange:actualRange:)` | Khung chữ đầu tiên của vùng, toạ độ màn hình [Apple] | không | Hỏi trang [WebKit] | Hỏi renderer **đồng bộ** (`SyncGetFirstRectForRange`), không dùng bản sao [Chromium]. Đo 02/12/2026 (máy M1 Pro, gọi qua IMK): Chrome 158, VS Code 1.148 và Cursor 3.32.24 trả khung toàn số 0 cho vùng (0, 1) và cho ký tự trước con trỏ, ở 5 lẫn 30 ms; Safari 27.2 trả khung không hợp lệ (cao −1); Notes trả khung thật, dời theo con trỏ | — (mục 4.3) |
| `characterIndex(for:tracking:inMarkedRange:)` | Điểm trên màn hình ra chỉ số ký tự [Apple] | không | Hỏi trang [WebKit] | Hỏi renderer đồng bộ (`SyncGetCharacterIndexAtPoint`) [Chromium] | — |
| `attributes(forCharacterIndex:lineHeightRectangle:)` | Phông, hướng chữ, khung dòng; để đặt cửa sổ ứng viên [Apple] | không | — | — | — |
| `validAttributesForMarkedText()` | Thuộc tính client nhận cho chữ đánh dấu; bộ gõ nên chỉ dùng các thuộc tính này [Apple] | không | gạch chân, màu gạch chân, đoạn soạn, phương án chữ, hoàn tác chèn, **màu nền, màu chữ** (`validAttributesForMarkedTextSingleton`) [WebKit] | gạch chân, màu gạch chân, đoạn soạn, vùng thay (`validAttributesForMarkedText`) [Chromium] | mục 3 |
| `bundleIdentifier()` | Bundle ID của tiến trình chứa phiên nhập [Apple] | có, một lần mỗi lần kích hoạt | — | Chrome đôi khi trả nil ([`docs/internal/Architecture.md`](../Architecture.md) mục "Input mode, quy tắc theo app, cài đặt") | mục 4.5 |
| `uniqueClientIdentifierString()` | Header: bọc quanh `globallyUniqueString` của `NSProcessInfo` [Apple] | không | — | — | — (không phân biệt được ô nhập) |
| `supportsProperty(_:)` | Hỏi phiên có hỗ trợ một thuộc tính TSM không [Apple]. SDK 27.2 không còn khai các hằng thuộc tính tài liệu TSM (grep header HIToolbox chỉ thấy hai hằng nguồn đầu vào) | không | — | — | — |
| `overrideKeyboard(withKeyboardNamed:)`, `selectInputMode(_:)`, `supportsUnicode()`, `windowLevel()` | Bố cục bàn phím, đổi mode, Unicode, mức cửa sổ [Apple] | không | — | — | — |

### 2.4 Phía app: `NSTextInputClient`, `NSTextInputContext`

Các lời gọi của 2.3 tới app thành lời gọi `NSTextInputClient` cùng tên. Điều Apple ghi mà 2.3 chưa có:

- `setMarkedText(_:selectedRange:replacementRange:)`: chuỗi trơn thì app phải vẽ chữ đánh dấu cho khác đi (`NSTextView` dùng `markedTextAttributes`) [Apple]. Header không nói app làm gì với chuỗi có thuộc tính; WebKit và Chromium dùng thuộc tính gạch chân của chuỗi (mục 3).
- `attributedSubstring(forProposedRange:actualRange:)`: có thể trả nil; vùng thật có thể bị chỉnh "theo ranh giới cụm chữ, tối ưu hiệu năng…" [Apple].
- `doCommand(by:)`: app chạy lệnh của phím (`deleteBackward:`…). Bộ gõ không gọi được lời này qua `IMKTextInput`.
- `attributedString()` (tuỳ chọn): toàn bộ chữ của tài liệu, nếu app làm được rẻ [Apple]. `IMKTextInput` không có lời gọi tương ứng.
- `NSTextInputContext.discardMarkedText()`: app báo hệ thống bỏ phiên soạn [Apple]. WebKit gọi nó khi không cho bộ gõ vùng soạn tại chỗ (ô mật khẩu) [WebKit]. Lời báo này tới bộ gõ thành `commitComposition` hay lời gọi khác: [Suy luận], header không nói.
- `NSTextInputContext.invalidateCharacterCoordinates()`, `textInputClientDidUpdateSelection()` (macOS 15.4): app báo vị trí, vùng chọn hay chữ đã đổi [Apple]. IMK công khai không có lời gọi nào báo các tin này cho bộ gõ; theo header, `textInputClientDidUpdateSelection` dành cho Writing Tools.
- `NSTextInputContext.activate()`/`deactivate()`: ngữ cảnh nhập được kích hoạt [Apple]. Chúng ứng với `activateServer`/`deactivateServer` của bộ gõ: [Suy luận].

## 3. Chữ đánh dấu không gạch chân

Câu hỏi: có thể gửi chữ đánh dấu mà app không vẽ gạch chân không, và nếu được thì có thay được tại chỗ ở các app sai không.

### 3.1 IMK trả thuộc tính gì

[Đo offline] 18/11/2026: tạo `IMKInputController(server: nil, delegate: nil, client: nil)` trong một chương trình dòng lệnh (không cửa sổ, không nối với app nào), in `mark(forStyle:at:)` cho kiểu 1–9 và hai giá trị mặc định:

- Kiểu 3, 4, 5: đoạn soạn (`NSMarkedClauseSegment`) bằng số kiểu, kèm thuộc tính gạch chân (giá trị 3, 1, 2) và màu gạch chân (xám đậm, đen).
- Kiểu 1, 2, 6, 7, 8, 9 (kể cả `kTSMHiliteNoHilite` = 9, "đoạn chữ không tô"): chỉ có đoạn soạn, **không có thuộc tính gạch chân**.
- `selectionRange()` mặc định (0, 0); `replacementRange()` mặc định (`NSNotFound`, `NSNotFound`).

Vậy IMK tạo được chuỗi chữ đánh dấu không mang gạch chân. Cái app vẽ ra thì do app quyết định.

### 3.2 App vẽ gì

| Chuỗi gửi cho `setMarkedText` | WebKit (Safari) [WebKit] | Chromium [Chromium] |
|---|---|---|
| Chuỗi trơn (Dấu hiện nay) | gạch chân mảnh màu chữ | gạch chân mảnh đen |
| Có thuộc tính gạch chân, mọi giá trị (kể cả 0) | gạch chân; bỏ đoạn có màu gạch chân trong suốt | gạch chân mảnh hoặc dày; màu gạch chân trong suốt thì vẽ bằng màu chữ (`StyleableMarker::UseTextColor`), nên vẫn thấy |
| Không có thuộc tính gạch chân, không màu nền, không màu chữ (ví dụ chỉ có đoạn soạn, như kiểu 9 ở 3.1) | không gạch chân, nhưng **tô nền vàng nhạt** mặc định cho cả vùng soạn (`TextBoxPainter::paintBackgroundFill`, `CompositionHighlight::defaultCompositionFillColor`) | Blink thêm gạch chân mảnh và màu nền mặc định (`InputMethodController`, nhánh không có đoạn nào) |
| Chỉ có màu chữ (ví dụ màu chữ thường của hệ thống) | đi đường "tô sáng": không gạch chân, không tô nền, chữ vẽ bằng màu đã cho (`shouldUseHighlightsForMarkedText`, `compositionHighlights`) | màu chữ không nằm trong `validAttributesForMarkedText`; chuỗi không có đoạn gạch chân nên như dòng trên |

- AppKit (`NSTextView`): header chỉ nói chuỗi trơn dùng `markedTextAttributes`. Chuỗi có thuộc tính thì vẽ theo thuộc tính đó, nên không gạch chân: [Suy luận], chưa đo.
- Trang tự vẽ (Google Docs) vẽ theo cách của nó. Bản thử ngày 26/11/2026 cho thấy Google Docs gạch chân chữ đang soạn với cả năm bộ thuộc tính đã thử, trên cả Chrome và Safari ([`docs/internal/research/WebEditorInput.md`](WebEditorInput.md) mục 10.7).

### 3.3 Kết luận

- Không có cách nào giấu gạch chân ở Chromium (Chrome, Edge, VS Code, Cursor, mọi app Electron). Khớp với điều [`docs/internal/research/WebEditorInput.md`](WebEditorInput.md) mục 8 đã ghi; mục này thêm hai chi tiết: màu gạch chân trong suốt cũng không giấu được và màu chữ không được nhận.
- Ở WebKit có thể giấu được bằng chuỗi chỉ mang màu chữ. Điều này mới là đọc mã, chưa đo. Bản thử ngày 26/11/2026 không thử bộ này; nó thử `NSColor.clear` cho màu gạch chân và cho nền, và trang thử của Safari vẫn gạch chân với cả hai, trái với đọc mã ([`docs/internal/research/WebEditorInput.md`](WebEditorInput.md) mục 10.7).
- Google Docs không giấu được gạch chân bằng thuộc tính nào, vì trang tự vẽ chữ đang soạn (cùng mục).
- Chữ không gạch chân vẫn là chữ đánh dấu: trang nhận sự kiện soạn chữ (`compositionstart`, `compositionupdate`…), D20 (Thêm dấu cho từ đã gõ) không chạy, Return ngay sau từ đang soạn bị nuốt ở Ghostty (D43 (Ô bỏ qua vùng thay chữ)). Đổi màu không đổi các điều đó.
- **Đối chiếu:** dùng chữ đánh dấu (có hay không gạch chân) làm cách gõ mặc định ở app nào là đổi D13 (Gạch chân là đường lui cuối cùng) và D5 (Quy tắc theo ứng dụng). Theo D13, thay tại chỗ là cách gõ và gạch chân chỉ do người dùng bật. Hướng tự gạch chân ở ô giấu chữ đã làm rồi gỡ (`docs/Decisions.md` mục "Đã cân nhắc và loại bỏ").

## 4. Từng việc mở

### 4.1 Safari thay sai khi trang chưa nhận kịp phím

Nguyên nhân và hướng đã chọn: [`docs/internal/research/LateAnswerFixes.md`](LateAnswerFixes.md) mục 5 và [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.1. Safari đưa mọi sự kiện phím vào hàng của WebKit. Chỉ phím bộ gõ trả `false` mới mang chữ tới trang; lời gọi của bộ gõ tới trang ngay. Dấu tự chèn mọi ký tự engine để nguyên bằng `insertText`, ở mọi app (N3, 22/11/2026).

**API nào có thể giúp:**

- Không API nào của `IMKTextInput` cho bộ gõ biết còn bao nhiêu phím đang chờ hay xin app áp hết trước khi trả lời [Apple].
- Mọi lời gọi của bộ gõ (`insertText`, `setMarkedText`, `selectedRange`, đọc chữ) đi cùng một đường tới trang theo đúng thứ tự gọi (`WebViewImpl::insertText`, `selectedRangeWithCompletionHandler`, `attributedSubstringForProposedRange` → `WebPageProxy` → trang) [WebKit]. Nên cách duy nhất giữ thứ tự là để mọi thao tác chữ do bộ gõ gửi. Đó chính là hướng bộ gõ tự chèn đã chọn (N3): không có API nào rẻ hơn thay được nó.
- Trả "đã xử lý" cho phím mà không gửi chữ không giúp: chữ của phím đó mất.

**Điều có thể đổi trong Safari sau này** [WebKit, lịch sử commit]:

- Cờ `InputMethodUsesCorrectKeyEventOrder` gom `insertText`/`setMarkedText` của bộ gõ trong lúc xử lý một phím vào hàng cùng phím đó, gửi trang kèm phím, giữ đúng thứ tự (`WebViewImpl::interpretKeyEvent`, `insertText`, `setMarkedText`). Khi cờ bật:
  - `selectedRange` và đọc chữ trong lúc xử lý phím trả vị trí và chữ **đã cộng** các `insertText` đang gom, kể cả `insertText` có vùng thay (`selectedRangeWithCompletionHandler`, `attributedSubstringForProposedRange`).
  - Trang nhận phím mà bộ gõ chỉ gửi `insertText` (không chữ đánh dấu) như phím thường: `keydown` mang mã phím thật và có `keypress`.
- Cờ bật mặc định ngày 08/04/2026 (310826@main), gây nhiều lỗi với bộ gõ (có Telex đơn giản của Apple và tiếng Hàn trong Mail), rồi tắt ngày 15/06/2026 (315228@main, "gây quá nhiều lỗi"). Nhánh main hiện để `status: unstable`, mặc định tắt. Hàng phím mà Dấu đã đo ở Safari 27.2 khớp với cờ tắt.
- Nếu Safari bật lại cờ này, cách Dấu tự chèn vẫn đúng thứ tự. Mọi thao tác vẫn là lời gọi của bộ gõ và đi cùng một hàng [Suy luận]. Điều phải kiểm lại khi đó: `selectedRange` trong lúc xử lý phím trả vị trí đã cộng chữ vừa gửi, khác Safari hiện nay.

**Đo:** không cần đo thêm bây giờ. Mỗi bản Safari lớn, chạy lại các ô Safari đã có (ma trận ở `docs/internal/Compatibility.md`).

### 4.2 ⌫ ở Safari và Chromium

**Chromium** ([`docs/internal/history/CompatibilityFixed.md`](../history/CompatibilityFixed.md), mục Backspace): app gửi phím gốc cho trang sau lời gọi của bộ gõ, trừ khi có chữ đánh dấu hay chữ chờ chèn dài hơn một ký tự (`keyEvent:`) [Chromium]. Không API nào của IMK đổi được điều này:

- Nhận ⌫ qua `didCommand(by:client:)` (`deleteBackward:`) thay vì `handle` không đổi gì phía Chromium: Chromium không xét bộ gõ nhận phím bằng cách nào.
- Mẹo duy nhất theo mã là làm cho phím đó có chữ đánh dấu, tức thêm một `setMarkedText` trong cùng phím: trái N3 (Ít lời gọi vào ứng dụng đích, mỗi phím tối đa một `insertText`) và vẫn là chữ đánh dấu. Không đề xuất.
- Dấu không thay chữ khi ⌫ (D32 (Backspace)), nên ở Chromium ⌫ chỉ chạy lệnh xoá của chính app, như ở mọi app khác.

**Safari:** ⌫ vẫn đi thẳng như D32; lỗi "⌫ rồi phím dấu khi trang bận" đã sửa bằng cách chờ ⌫ áp xong rồi mới xử lý phím kế (ngoại lệ N3, hạn 20 ms; [`docs/internal/research/LateAnswerFixes.md`](LateAnswerFixes.md) mục 5.4). Bản thử tự xoá riêng cho Safari không gộp; trong bản thử đó Safari 27.2 bỏ qua `insertText` với chuỗi rỗng (đã đo), nên Dấu thay hai ký tự bằng ký tự đầu.

- Theo mã main, `insertText` rỗng có vùng thay lẽ ra xoá được: trang chọn vùng thay rồi xoá lùi khi chuỗi rỗng và vùng chọn khác rỗng (`WebPage::insertTextAsync`) [WebKit]. Vậy chuỗi rỗng bị bỏ ở chỗ khác: ở phía IMK trong tiến trình app, ở AppKit hoặc Safari 27.2 khác main. Chưa rõ [Suy luận].
- `setMarkedText("", selectionRange: (0, 0), replacementRange: vùng cần xoá)`: trang chọn vùng thay, rồi `Editor::setComposition` với chuỗi rỗng xoá vùng chọn (`WebPage::setCompositionAsync`, `Editor::setComposition`) [WebKit]. Chuỗi rỗng qua `setMarkedText` tới được app (chế độ gạch chân của Dấu dùng nó để xoá chữ đánh dấu). Hệ quả phụ theo mã: trang nhận một sự kiện `compositionend` không có `compositionstart` đi trước [WebKit].
- **Đo rẻ nhất:** một ô Safari, chuỗi `không⌫g` và `Hoc ⌫j` với ⌫ xoá bằng `setMarkedText` rỗng có vùng thay, trên bản Debug. Chỉ đáng làm nếu sau này Dấu tự xoá ⌫ ở Safari; cách chờ ⌫ hiện dùng đã đúng ở các ô đã đo.
- **Đối chiếu:** vẫn một lời gọi mỗi phím (N3). Chỉ có nghĩa nếu sau này Dấu tự xoá ⌫ ở Safari; hiện ⌫ đi thẳng.

### 4.3 Google Docs luôn trả vị trí (1, 0)

Các đường đã xét và đã đo: [`docs/internal/research/WebEditorInput.md`](WebEditorInput.md) mục 10.5, 10.6 (gửi vùng thay lớn hơn cửa sổ thì hỏng; trước con trỏ chỉ đọc được một ký tự; sửa nhiều bước sau khi xử lý phím làm hỏng ô nhập; Safari cũng (1, 0); chữ đánh dấu có vùng thay cũng bị kẹp trong chữ của trang). Mục này chỉ thêm điều mới:

- **WebKit có đường riêng cho docs.google.com** [WebKit]: bảng quirk (`QuirkTable.json`) gắn cho `*://docs.google.com/*` hai hành vi, `InputMethodMustUseCompositionEvents` và `InputMethodUsesCorrectKeyEventOrder`.
  - Cái thứ nhất được trả cho bộ gõ qua lời gọi bất đồng bộ `isMarkedTextRequiredForComposition` (`WebViewImpl::isMarkedTextRequiredForCompositionWithCompletionHandler`, `WKWebViewMac.mm`): trang báo "phải dùng chữ đánh dấu". Lời gọi này thuộc giao thức bất đồng bộ riêng của AppKit, **không có trong `IMKTextInput`** [Apple, header], nên bộ gõ bên thứ ba không hỏi được. Commit 315032@main nói tới "AppKit SPI để tắt nhập không chế độ" (modeless input), tức đường riêng của Apple.
  - Cái thứ hai đang tắt cứng (`Quirks::inputMethodUsesCorrectKeyEventOrder` trả không).
  - Hệ quả: bộ gõ của Apple có đường để biết Google Docs cần chữ đánh dấu; Dấu thì không. Khớp với số đo Telex của Apple gõ đúng ở Google Docs (mục 5).
- **Tín hiệu công khai để nhận ra cửa sổ một ký tự** [Dấu đo, 22/11/2026]: `length()` trả 0 ở cả Chrome và Safari. Đọc vùng vượt quá chữ có sẵn thì trả nil, không trả vùng giao. Ở Chrome, đọc từ vị trí 1 còn ra chữ dù sau con trỏ không có gì. Tín hiệu ổn định nhất là vị trí vẫn `(1, 0)` sau khi Dấu đã chèn vài ký tự ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10). Đây chỉ là cách nhận ra, không phải cách sửa: điều Dấu làm được sau khi nhận ra là chuyển sang chữ đánh dấu, tức tự bật gạch chân, **trái D13 và D5**.
- **Hình học** (`firstRect`, `characterIndex`): Chromium hỏi renderer đồng bộ, nhưng chỉ cho khung và chỉ số trong chữ EditContext của trang, không cho chữ (đã ghi ở [`docs/internal/research/WebEditorInput.md`](WebEditorInput.md) mục 10.2). Không giúp thay quá một ký tự.
- **Đo:** phép đo `actualRange` và `length()` đã chạy ngày 22/11/2026 (tín hiệu ở ý trên). Không còn phép đo nào cho thay tại chỗ. Các tuỳ chọn hỗ trợ tiếp cận của Google Docs không đo, vì chúng chỉ là cách vòng người dùng phải tự bật ([`docs/internal/research/WebEditorInput.md`](WebEditorInput.md) mục 10.6 B).

### 4.4 WebStorm reset sau mỗi phím

Lỗi này không còn từ khi Dấu tự chèn ký tự (N3, 22/11/2026): lượt đo ngày 01/12/2026 không có reset nào trong lúc gõ ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.9). Nay chỉ ⌫, Return, Tab, Esc, mũi tên và phím có ⌘, ⌃, ⌥ đi thẳng. Phần dưới phân tích bản trước N3 và chỉ còn giá trị tra cứu, phòng khi reset quay lại.

Chẩn đoán và giả thuyết: [`docs/internal/research/JetBrainsInput.md`](JetBrainsInput.md) mục 4.2 (kết luận) và [`docs/internal/history/ResearchLog.md`](../history/ResearchLog.md) mục 5 (các giả thuyết). Giả thuyết khớp mọi quan sát là lời báo bỏ chữ đang soạn mà JBR gửi sau mỗi `insertText` tới Dấu thành `commitComposition`, chỉ khi Dấu không đang xử lý phím.

**API nào có thể giúp:**

- IMK không cho bộ gõ biết vì sao `commitComposition` tới (bấm chuột, đổi ô hay lời báo của JBR) [Apple]. `markedRange()` không phân biệt được: ở chế độ thay tại chỗ không bao giờ có chữ đánh dấu.
- Hướng khả dĩ [Suy luận]: ở chế độ thay tại chỗ, coi `commitComposition` là gợi ý, không reset. Lý do:
  - Header định nghĩa `commitComposition` là kết thúc **phiên soạn chữ đánh dấu**; ở chế độ thay tại chỗ không có phiên đó.
  - Bấm chuột tới Dấu qua `handle` (Dấu nhận chuột, `recognizedEvents`), đổi app tới qua `deactivateServer`, đổi client qua `noteClient`.
  - Con trỏ đi chỗ khác mà không có tín hiệu nào thì D11 (Kiểm tra ngữ cảnh) bắt ở phím thay chữ kế tiếp (lệch thì đọc lại hoặc reset); khôi phục D4 ở cuối từ cũng là một lần thay, nên cũng qua phép kiểm đó.
  - Rủi ro: app chỉ báo đổi ô bằng `commitComposition` (không có `deactivateServer`, không đổi client). Khi đó engine ghi phím đi thẳng ở ô mới vào từ cũ, cho tới phím thay chữ đầu tiên. Chưa biết app nào như vậy; [`docs/internal/research/TerminalAndUnderline.md`](TerminalAndUnderline.md) ghi rằng đổi giữa hai phần tử soạn thảo trong VS Code không đổi client và không gọi `activateServer`, nhưng không ghi có `commitComposition` hay không.
  - Chế độ gạch chân vẫn phải chốt chữ khi nhận `commitComposition`.
- **Đo:** bản Debug ghi `commitComposition` và `deactivateServer` vào log. Lượt đo ngày 01/12/2026 ở ô `webstorm` không có dòng `commitComposition` nào ([`JetBrainsInput.md`](JetBrainsInput.md) mục 4.4), nên hướng gợi ý không cần làm. Nếu reset quay lại và log cho thấy nguồn là `commitComposition`, việc kế là test với client giả (offline) cho hướng gợi ý, gồm ca "đổi ô chỉ báo bằng `commitComposition`" (phím đi thẳng ở ô mới rồi phím dấu, rồi kết thúc từ), rồi một lượt app thật gộp WebStorm (chuỗi đã đo ở JetBrainsInput mục 4), VS Code chuyển giữa trình soạn thảo và terminal, Safari và Chrome, để kiểm không hỏng app khác.
- **Đối chiếu:** không trái quyết định nào trong `Decisions.md`; D4 chỉ yêu cầu reset khi đổi ô hay app. D11 vẫn chặn thay sai chỗ. Đổi danh sách sự kiện reset ở [`docs/internal/Architecture.md`](../Architecture.md) mục "Điều khiển và hai chế độ ghi chữ".

### 4.5 App không gửi `activateServer` sau khi cài lại bộ gõ

Hiện tượng: sau khi cài lại bộ gõ, app đang có ô nhập vẫn gửi phím tới tiến trình bộ gõ mới nhưng không gửi `activateServer`. Log của lần đo đó ghi `app=?` (17/11/2026, 2/2 lần, Safari và Chrome). Nguồn là [`docs/internal/history/LogM7.md`](../history/LogM7.md), mục "Trạng thái, việc mở và bảng mốc ngày 29/11/2026", việc mở số 6.

**Cơ chế trong mã Dấu** (đọc `DauInputController`):

- Phần việc kích hoạt nằm trong `DauInputController.activate`. Hàm này đọc bundle ID của app (`clientApp`), áp quy tắc gạch chân theo app (D5), đọc lại cài đặt và đăng ký bộ nghe cài đặt, bộ nghe nguồn đầu vào và bộ nghe yêu cầu thoát.
- Nếu chỉ `activateServer` gọi `activate`, controller nhận phím mà không có `activateServer` sẽ không biết app (`app=?`), không áp quy tắc gạch chân, không nghe đổi cài đặt và không nghe yêu cầu thoát. Kiểu gõ và D20 vẫn đúng, vì controller đọc cài đặt khi được tạo.

**Dấu làm gì:**

- Phím đầu tiên của một controller chưa từng kích hoạt chạy `activate` với client của chính phím đó, rồi mới xử lý phím (`ClientActivation.keyNeedsActivation`). Quy tắc gạch chân của app áp từ chính phím này. Log Debug ghi `activate-first-key` thay cho `activate`.
- Mỗi lần `activateServer` vẫn là một lần kích hoạt đầy đủ, kể cả khi phím đầu đã kích hoạt controller trước đó. Bộ gõ reset từ đang gõ (D4) và đọc lại bundle ID một lần. Các bộ nghe đã đăng ký thì không đăng ký lại.
- `deactivateServer` không xoá trạng thái kích hoạt. Phím đến sau `deactivateServer` không kích hoạt lại, còn `activateServer` kế tiếp kích hoạt như mọi lần.
- Bộ gõ đọc bundle ID ở phím đầu, không ở `init(server:delegate:client:)`. Header nói controller lưu client lúc IMK tạo nó và `client()` trả client đó [Apple], nhưng không nói từ lúc nào client trả lời được `bundleIdentifier()`. Lúc phím tới thì client vừa gửi chính phím đó [Suy luận].
- `ClientActivationTests` kiểm phần quyết định với client giả: phím đến trước mọi lần kích hoạt thì cần kích hoạt, quy tắc gạch chân áp từ phím đó, các phím sau không đọc lại bundle ID, còn `activateServer` đến sau đọc đúng một lần.

**Đối chiếu:** mỗi lần kích hoạt có một lời gọi `bundleIdentifier()`, không theo phím. N3 giới hạn lời gọi khi gõ (`insertText`, `selectedRange`, đọc chữ); lời gọi này một lần mỗi lần kích hoạt như ở `activateServer`. Bản sửa không trái quyết định nào.

**Đo trên app thật** (01/12/2026, máy M1 Pro, macOS 27.2.1, Safari 27.2, bản Debug). Safari ở trước, với một ô `textarea` có focus. Sau khi cài lại bộ gõ, phím được gửi bằng System Events mà không đổi focus. Ở bản chưa có bản sửa, Dấu xử lý phím nhưng log ghi `app=?` và không có lần kích hoạt nào (3/3 lượt). Ở bản có bản sửa, phím đầu mà Dấu nhận ghi `activate-first-key` với `app=com.apple.Safari` (3/3 lượt), tức client trả bundle ID ngay ở phím đầu. Chrome không đo riêng, vì đường sửa không phụ thuộc app và cách đọc bundle ID giống lần kích hoạt thường. Chạy `scripts/selftest/typing/run.sh` ngay sau khi cài thì lỗi không hiện, vì script đưa app ra trước nên app gửi `activateServer`.

**Phím gõ lúc tiến trình bộ gõ mới đang khởi động** (01/12/2026, Safari 27.2, có video của lượt tái hiện). Cài lại một bản khác làm tiến trình cũ dừng. Nếu app chủ không tự chạy bản mới, tiến trình mới chỉ chạy khi có phím tới và sẵn sàng sau khoảng một giây. Các phím gõ trong khoảng đó đi thẳng vào app ở dạng thô. Log của Dấu không có dòng nào cho chúng. Vì vậy " vieetj " gõ 2 giây sau khi cài ra "vieetj".

Khi chữ đứng trước là tiếng Việt, tính năng tự sửa chính tả của macOS sửa chữ thô đó thành "viết" ngay ở dấu cách và đánh dấu từ vừa sửa bằng gạch chân màu xanh (giới hạn tự sửa chính tả ở D4). Ở ô trống hay đầu một dòng mới, chữ giữ nguyên "vieetj". Lần gõ thứ hai, 3 giây sau, luôn ra "việt". Cài lại đúng bản đang chạy thì tiến trình không dừng nên không có phím nào bị bỏ qua. Bản có và bản chưa có kích hoạt ở phím đầu đều như vậy.

**Dấu làm gì:** khi tiến trình bộ gõ cũ đang chạy lúc thay, app chủ chạy bản mới ngay sau khi bản cũ thoát, trước khi người dùng gõ (D37 (Cài bộ gõ), `SystemInputMethodInstaller.startReplacement`). Cách app chạy bộ gõ nằm ở [`docs/internal/Architecture.md`](../Architecture.md) mục "Khởi chạy bộ gõ". Lượt đo dưới đây chạy bộ gõ bằng `NSWorkspace.openApplication`; cách `/usr/bin/open` mà app dùng bây giờ cho cùng độ trễ khởi động ([`InputMethodInstall.md`](InputMethodInstall.md) mục 6). Mọi lần thay đi đường này, gồm `reconcile` (lúc mở app sau cập nhật qua Sparkle, `scripts/dev/install-app.sh`) và `install()` (nút "Cài lại").

**Đo trên app thật** (01/12/2026, máy M1 Pro, macOS 27.2.1, Safari 27.2, bản Debug, có video). Safari ở trước, với một ô `textarea` có focus và bộ gõ cũ đang chạy. Bản có bản sửa và bản `fe755cf` chưa có nó được cài xen kẽ bằng `scripts/dev/install-app.sh --no-build --debug`, mỗi bản 3 lượt. Mỗi lượt gõ " vieetj " 0,5 giây sau khi cài xong, rồi gõ lại 3 giây sau.

- Bản có bản sửa: dòng reconcile ghi `launch=started`. Tiến trình mới chạy 0,07–0,12 giây sau đó, trước khi cài xong. Dấu nhận mọi phím của lần gõ đầu (`activate-first-key` cùng các dòng phím trong log), nên từ ra "việt" mà không có gạch chân tự sửa của macOS (3/3 lượt).
- Bản chưa có bản sửa: tiến trình mới chỉ chạy 0,7–1,5 giây sau khi cài xong, sau phím đầu. Log không có dòng nào cho lần gõ đầu. Từ đó mang gạch chân màu xanh của tính năng tự sửa chính tả. Lần này macOS sửa chữ thô thành "việt", vì ô đã có nhiều chữ "việt" (3/3 lượt).

### 4.6 Cursor trả vị trí theo từ

Hiện tượng: trình soạn thảo Cursor 3.30.14 có lúc tính vị trí từ đầu văn bản, có lúc từ đầu từ ([`docs/internal/research/LateAnswerFixes.md`](LateAnswerFixes.md) mục 2; số đo ở [`docs/internal/history/CompatibilityFixed.md`](../history/CompatibilityFixed.md) mục "Cursor (mục cũ 5.4)").

**Mã VS Code giải thích được** [VS Code; Cursor là bản tách từ VS Code, chưa đối chiếu mã của Cursor]. VS Code có hai cách nhận chữ từ bộ gõ, chọn bằng cài đặt `editor.editContext`:

- **EditContext** (`NativeEditContext._getNewEditContextState`): chữ đưa cho trình duyệt là các dòng có vùng chọn, từ cột 1. Vị trí tính từ đầu dòng. Ở tài liệu một dòng (như ô đo), đầu dòng là đầu văn bản.
- **Ô `textarea` ẩn** (`TextAreaEditContext`, hàm `getScreenReaderContent`):
  - Khi trình soạn thảo coi là không có trình đọc màn hình (`AccessibilitySupport.Disabled`), trên macOS, không có vùng chọn: ô chỉ chứa **từ ngay trước con trỏ** (`_getWordBeforePosition`); không có từ thì một ký tự trước con trỏ. Chú thích trong mã: để giữ phím chọn dấu và gợi ý của Bàn phím trợ năng.
  - Còn lại (chưa biết hoặc có trình đọc màn hình): một trang chữ quanh con trỏ (`SimplePagedScreenReaderStrategy`).
- Chromium trả `selectedRange` và chữ từ bản sao của chính phần tử đó (mục 2.3), nên ở cách thứ hai, khi coi là không có trình đọc màn hình, vị trí tính từ đầu từ. Khớp cả hai quan sát của Dấu: vị trí về 0 sau mỗi dấu cách và lần đọc chỉ thấy phần cuối ("co" ở chỗ đã gõ "ừ co", [`docs/internal/Architecture.md`](../Architecture.md) mục "App trả lời chậm").
- Trạng thái trình đọc màn hình với cài đặt `editor.accessibilitySupport` "auto" đổi theo việc hệ thống báo có công cụ trợ năng đang dùng hay không. Script gõ thử dùng System Events, một client Accessibility, nên có thể làm đổi trạng thái này giữa các lượt [Suy luận]. Chưa rõ vì sao buổi sáng và buổi chiều khác nhau.

**API IMK nào giúp:** không có lời gọi nào cho bộ gõ biết gốc toạ độ của app. `string(from:actualRange:)` cho thấy chỗ bắt đầu của bản sao (mục 2.3) nhưng bản sao ở đây bắt đầu đúng ở đầu từ, nên không phân biệt được với một tài liệu chỉ có một từ. Sửa trong Dấu vẫn là các hướng ở `LateAnswerFixes.md` mục 2.2 (đổi N3 và D11).

**Đo rẻ nhất:**

1. Đọc cài đặt của Cursor (`editor.editContext`, `editor.accessibilitySupport`) trên máy đo. Không cần chạy gì.
2. Một lượt app thật, ô `edit` 5 ms ở trình soạn thảo Cursor, hai cấu hình: `editor.accessibilitySupport` "off" và "on" (cùng `editor.editContext` như đang dùng). Dự đoán theo mã: nếu Cursor dùng ô `textarea`, "off" cho vị trí theo từ (sai như đã đo), "on" cho vị trí theo trang (đúng). Nếu Cursor dùng EditContext, cả hai cấu hình như nhau và giả thuyết sai.
3. Nếu dự đoán đúng: đó là một chế độ của app. Đổi cài đặt của Cursor là việc của người dùng (N4 (Không tự đổi cài đặt hệ thống) chỉ nói cài đặt hệ thống, nhưng Dấu cũng không đổi cài đặt của app khác); hướng dẫn hay sửa trong Dấu là quyết định của người dùng.

## 5. Điều mới so với tài liệu khác

- **Telex của Apple có chế độ thay tại chỗ.** Commit 313286@main của WebKit (14/05/2026) viết rằng Telex đơn giản của Apple và bàn phím tiếng Hàn 2-Set là bộ gõ "không chế độ" (modeless): gõ bằng `insertText` có vùng thay (ví dụ thay "v" bằng "vi"), trong lúc xử lý phím hỏi `selectedRange` để kiểm chữ đã vào chưa và nếu thấy chưa thì chuyển sang chữ đánh dấu tới hết phiên. Commit 315032@main nói AppKit có đường riêng để tắt chế độ này (dùng cho Google Docs).
  - Khác với [`docs/internal/research/WebEditorInput.md`](WebEditorInput.md) mục 6 và bảng tóm tắt ở đó ("Telex của Apple: chữ đánh dấu", theo lời tác giả bộ gõ khác, Dấu chưa đo).
  - Commit nói về Telex **đơn giản**, gọi theo tên (ID nguồn có lẽ là `…VietnameseSimpleTelex`, suy luận). Bộ gõ đối chứng của Dấu là `…VietnameseTelex`; nó có cùng cơ chế không thì chưa rõ.
  - Liên quan D13: cách của Apple là thay tại chỗ, tự lùi về chữ đánh dấu khi app không áp đúng, tức tự bật gạch chân. D13 chọn để người dùng tự bật. Đây là dữ kiện cho người dùng nếu muốn xét lại, không phải đề xuất.

## Nguồn

Apple:

- Header SDK `MacOSX27.2.sdk` (Xcode 27.2, build 27B52): `InputMethodKit.framework/Headers/IMKInputController.h`, `IMKServer.h`; `Carbon.framework/Frameworks/HIToolbox.framework/Headers/IMKInputSession.h`; `AppKit.framework/Headers/NSTextInputClient.h`, `NSTextInputContext.h`, `NSAttributedString.h`; `CoreServices.framework/Frameworks/AE.framework/Headers/AERegistry.h`.
- IMKInputController: https://developer.apple.com/documentation/inputmethodkit/imkinputcontroller
- mark(forStyle:at:): https://developer.apple.com/documentation/inputmethodkit/imkinputcontroller/mark(forstyle:at:)
- updateComposition(): https://developer.apple.com/documentation/inputmethodkit/imkinputcontroller/updatecomposition()
- cancelComposition(): https://developer.apple.com/documentation/inputmethodkit/imkinputcontroller/cancelcomposition()
- init(server:delegate:client:): https://developer.apple.com/documentation/inputmethodkit/imkinputcontroller/init(server:delegate:client:)
- client(): https://developer.apple.com/documentation/inputmethodkit/imkinputcontroller/client()
- IMKServerInput: https://developer.apple.com/documentation/inputmethodkit/imkserverinput
- commitComposition(_:): https://developer.apple.com/documentation/objectivec/nsobject-swift.class/commitcomposition(_:)
- didCommand(by:client:): https://developer.apple.com/documentation/objectivec/nsobject-swift.class/didcommand(by:client:)
- composedString(_:): https://developer.apple.com/documentation/objectivec/nsobject-swift.class/composedstring(_:)
- IMKStateSetting: https://developer.apple.com/documentation/inputmethodkit/imkstatesetting
- IMKServer: https://developer.apple.com/documentation/inputmethodkit/imkserver
- NSTextInputClient: https://developer.apple.com/documentation/appkit/nstextinputclient
- NSTextInputContext.discardMarkedText(): https://developer.apple.com/documentation/appkit/nstextinputcontext/discardmarkedtext()
- NSTextInputContext.invalidateCharacterCoordinates(): https://developer.apple.com/documentation/appkit/nstextinputcontext/invalidatecharactercoordinates()

WebKit (nhánh main, đọc 18/11/2026):

- https://github.com/WebKit/WebKit/blob/main/Source/WebKit/UIProcess/mac/WebViewImpl.mm
- https://github.com/WebKit/WebKit/blob/main/Source/WebKit/WebProcess/WebPage/Cocoa/WebPageCocoa.mm
- https://github.com/WebKit/WebKit/blob/main/Source/WebKit/WebProcess/WebPage/mac/WebPageMac.mm
- https://github.com/WebKit/WebKit/blob/main/Source/WebKit/UIProcess/API/mac/WKWebViewMac.mm
- https://github.com/WebKit/WebKit/blob/main/Source/WebCore/editing/Editor.cpp
- https://github.com/WebKit/WebKit/blob/main/Source/WebCore/rendering/paint/TextBoxPainter.cpp
- https://github.com/WebKit/WebKit/blob/main/Source/WebCore/editing/CompositionHighlight.h
- https://github.com/WebKit/WebKit/blob/main/Source/WebCore/page/QuirkTable.json
- https://github.com/WebKit/WebKit/blob/main/Source/WebCore/page/Quirks.cpp
- https://github.com/WebKit/WebKit/blob/main/Source/WTF/Scripts/Preferences/UnifiedWebPreferences.yaml
- Bật cờ giữ thứ tự mặc định: https://commits.webkit.org/310826@main
- Telex đơn giản và tiếng Hàn trong Mail: https://commits.webkit.org/313286@main
- Telex đơn giản và tiếng Hàn trong Google Docs: https://commits.webkit.org/315032@main
- Tắt cờ giữ thứ tự: https://commits.webkit.org/315228@main

Chromium (nhánh main, đọc 18/11/2026):

- https://chromium.googlesource.com/chromium/src/+/main/content/app_shim_remote_cocoa/render_widget_host_view_cocoa.mm
- https://chromium.googlesource.com/chromium/src/+/main/third_party/blink/renderer/core/editing/ime/input_method_controller.cc
- https://chromium.googlesource.com/chromium/src/+/main/third_party/blink/renderer/core/editing/markers/styleable_marker.cc
- https://chromium.googlesource.com/chromium/src/+/main/third_party/blink/renderer/core/paint/styleable_marker_painter.cc

VS Code (nhánh main, đọc 18/11/2026):

- https://github.com/microsoft/vscode/blob/main/src/vs/editor/browser/controller/editContext/textArea/textAreaEditContext.ts
- https://github.com/microsoft/vscode/blob/main/src/vs/editor/browser/controller/editContext/native/nativeEditContext.ts

Đo offline (mục 3.1): chương trình Swift một file, tạo `IMKInputController(server: nil, delegate: nil, client: nil)`, in `mark(forStyle:at:)` với kiểu 1–9 và `selectionRange()`, `replacementRange()`; biên dịch bằng `xcrun swiftc`, chạy trong terminal. Mã không nằm trong repo; dựng lại theo mô tả này.
