# Ô nào cho bộ gõ thay chữ tại chỗ

Trang này ghi ô nhập của từng bộ công cụ giao diện trả lời bộ gõ ra sao, ô nào thay tại chỗ được và Dấu biết trước điều đó bằng cách nào. Người góp mã đọc trang này khi một app mới bị lặp chữ hay mất dấu, hoặc khi xét lại D43 (Ô bỏ qua vùng thay chữ). Số đo theo app nằm ở [`Compatibility.md`](../Compatibility.md).

## Hiện trạng (26/12/2026)

- **Lỗi người dùng CapCut gặp là lỗi của cả một nhóm app.** Theo mã nguồn, LibreOffice, Tk và mọi app dựng bằng Qt trước bản 6.2 không làm theo vùng thay và luôn báo con trỏ ở vị trí 0 (mục 2). Ghostty và LibreOffice 26.8.4 đã đo đúng như vậy. CapCut 10.0.0 cũng bỏ vùng thay, và báo 0 hay báo cả đoạn từ 0 tới con trỏ là vùng chọn, tuỳ chữ có đang hiện trên khung xem trước không (mục 1). Tk và các app Qt khác thì chưa đo.
- **Ở các ô này, IMK chỉ còn chữ đánh dấu là cách gõ đúng** (mục 3). Cách này đã đo đúng ở CapCut 10.0.0 và LibreOffice 26.8.4.
- **Đề xuất cho bản beta tới: Dấu tự chọn cách gõ ở từng từ.** Ô nào khai là vẽ được chữ đang soạn mà báo vùng chọn bắt đầu ở 0 thì Dấu gõ từ đó bằng chữ đánh dấu, người dùng không phải bật gì. Mọi ô khác giữ nguyên (mục 4).
- **Đề xuất chưa có mã.** Các quyết định phải đổi nằm ở mục 5.

## 1. Lỗi người dùng CapCut gặp

[Issue 26](https://github.com/codefastlabs/dau/issues/26) báo ngày 25/12/2026, với CapCut 10.0.7-beta1, macOS 27.3 và Dấu build 12260 (`v0.1.0-beta.6`). Video đính kèm cho thấy "Aos" ra "AoÁo", " daif" gõ tiếp giữ nguyên phím, còn xoá hết rồi gõ lại "Aos" vẫn ra "AoÁo".

Bảng dưới là chữ Dấu gõ ra từ "Aos daif" ở 12 loại ô giả: ba cách báo con trỏ, ô làm theo hay bỏ vùng thay, ô cho đọc chữ hay không. Kết quả giống nhau ở mọi nhịp từ 80 tới 1000 ms, trên mã `cbde80a3` lẫn `v0.1.0-beta.6`. Ô cho đọc chữ hay không cũng không đổi kết quả.

| Ô báo con trỏ | Ô làm theo vùng thay | Chữ ra |
|---|---|---|
| luôn ở 0 | không | "AoÁo daif", đúng như video |
| đúng chỗ | không | "AoÁo daiài" |
| luôn ở 0 | có | "Áo daif" |
| đúng chỗ | có | "Áo dài" |
| không có vị trí | có hay không | "Aos daif" |

Ô chữ của CapCut là loại ô đầu bảng khi chữ không hiện trên khung xem trước, như trong video: con trỏ thời gian ở đó nằm cuối dòng thời gian.

**CapCut 10.0.0** và **LibreOffice 26.8.4**, đo ngày 26/12/2026 trên máy M3 Max, macOS 27.3, bản Debug của `590a783e` và `bbc24e8f`, 130–200 ms một phím. Ở CapCut, ô đo là ô chữ của mục Text:

| Phép đo | Kết quả |
|---|---|
| CapCut, chữ không hiện trên khung xem trước, thay tại chỗ, `Aos daif␣` | "AoÁo daif", đúng như báo lỗi; xoá hết rồi gõ lại "Aos" vẫn ra "AoÁo". Ô báo `{0, 0}` ở mọi lần hỏi. |
| CapCut, chữ đang hiện, thay tại chỗ, `Aos daif␣` | "Aos daif": phím đi nguyên. Ô báo `{0, 2}` ở phím "s" và `{0, 7}` ở phím "f". |
| CapCut, chữ đang hiện, `xinchao`, ← bốn lần, `aos␣` | "xinaos chao": không mất chữ nào. Con trỏ ở 3 thì ô báo `{0, 3}`. |
| LibreOffice, thay tại chỗ, `Aos daif tieengs␣` | "AoÁo daif tieengs". Ô báo `{0, 0}` ở mọi lần hỏi. |
| Gạch chân, ở cả ba trường hợp trên | Chữ đúng, kể cả Return và mũi tên ngay sau từ, và một từ gõ sát trước từ có sẵn. Cả hai app tô nền xanh nhạt lên từ đang gõ; ở CapCut chữ gần như không đọc được. |
| Telex của Apple | Từ đang gõ là chữ đánh dấu, chỉ có gạch chân. |
| CapCut, bản thử: vùng thay cộng thêm độ dài vùng chọn mà ô báo | "AoÁo daiài tieêngs": ô bỏ cả độ dài thay. |
| CapCut, bản thử: chữ đánh dấu gửi bằng `NSAttributedString` | Ô chỉ gạch chân, không tô nền, kể cả khi chuỗi không mang thuộc tính nào. |

- **CapCut 10.0.0 dựng bằng Qt 6.2.2** (`QtCore.framework` trong gói). Ô chuẩn của bản Qt này làm theo vùng thay, nên ô chữ của CapCut có lẽ do app tự viết.
- **Khi chữ đang hiện, vùng chọn `{0, con trỏ}` là vùng chọn giả.** Qt tính `selectedRange` từ con trỏ và điểm neo. Ô không trả lời truy vấn `ImAnchorPosition` thì điểm neo thành 0 (suy ra từ mã). Qt còn trừ độ dài vùng chọn khỏi độ dài thay, nên mọi lần thay chỉ còn là chèn thêm.
- **Ô Qt tự viết báo 0 khi không trả lời truy vấn `ImAbsolutePosition`.** Qt tính `selectedRange` từ truy vấn đó. Thiếu nó thì vị trí không còn đúng và thường là `{0, 0}`.
- **Lỗi này có thể làm mất chữ.** Qt đổi vùng thay sang khoảng tính từ con trỏ, lấy cũng truy vấn đó làm gốc. Khi gốc là 0, vùng `{0, 2}` của Dấu thành "hai ký tự ngay sau con trỏ". Ở cuối câu thì không có gì để xoá. Ở giữa câu, ô nào làm theo độ dài thay sẽ xoá nhầm hai ký tự đứng sau con trỏ (suy ra từ mã). CapCut 10.0.0 không bị, vì ô bỏ cả độ dài thay.

## 2. Ô nhập trả lời bộ gõ thế nào

Bảng dưới đọc từ mã nguồn, trừ ô ghi "đã đo". Cột "Thuộc tính khai" là danh sách mà ô trả cho `validAttributesForMarkedText()`, tức các thuộc tính ô nhận cho chữ đánh dấu.

| Bộ công cụ | Vùng thay | Con trỏ khi không bôi đen | Thuộc tính khai | Thay tại chỗ |
|---|---|---|---|---|
| AppKit (`NSTextView`) | làm theo | đúng chỗ | 12 thuộc tính, có vùng thay và hoàn tác chèn | đúng, đã đo |
| Chromium, Firefox | làm theo | đúng chỗ, có lúc chậm | gạch chân, màu gạch chân, đoạn soạn, vùng thay | đúng, đã đo |
| WebKit | làm theo | đúng chỗ | 7 thuộc tính, có hoàn tác chèn | đúng, đã đo |
| Qt từ 6.2, ô chuẩn | làm theo | đúng chỗ | gạch chân, màu gạch chân, màu chữ, màu nền | đúng theo mã |
| Qt từ 6.2, ô app tự viết | tuỳ app | 0 nếu ô không trả lời `ImAbsolutePosition` | như trên | sai theo mã |
| CapCut 10.0.0 (Qt 6.2.2) | bỏ | luôn 0, hoặc vùng chọn từ 0 tới con trỏ (mục 1) | như trên | sai, đã đo |
| Qt trước 6.2 | bỏ | luôn 0 | gạch chân, màu gạch chân | sai theo mã |
| LibreOffice | bỏ | luôn 0 | gạch chân | sai, đã đo |
| Tk | vị trí 0 thì xoá một ký tự, vị trí khác thì bỏ | luôn 0 | gạch chân, màu gạch chân | sai theo mã |
| GTK 3 | chỉ dùng độ dài, tính lùi từ con trỏ | độ dài của lần chèn trước | gạch chân | sai theo mã |
| Emacs | bỏ | đúng chỗ | không có | sai theo mã |
| Ghostty | bỏ | luôn 0 | không có | sai, đã đo |
| WezTerm | bỏ | luôn 0 | không có | sai theo mã |
| GLFW, Godot, winit | bỏ | không có vị trí | không có; winit khai gạch chân và đoạn soạn | phím đi nguyên, theo mã |

- **Ô khai vùng thay hay hoàn tác chèn thì làm theo vùng thay.** Chiều ngược lại không đúng: ô chuẩn của Qt từ 6.2 không khai mà vẫn làm theo. Vì vậy danh sách này chỉ dùng để loại các ô chắc chắn thay được, còn ô không khai thì phải xem nó báo con trỏ ở đâu. Các ô web tự vẽ như terminal xterm.js và Figma là ngoại lệ: Chromium khai cho cả trang, còn phần vẽ thì không theo.
- **IMK đưa nguyên danh sách này tới bộ gõ**, và thêm `NSDictationHiliteMarkedText` (đo ở CapCut 10.0.0).
- **Vị trí 0 là dấu hiệu đáng tin.** Log của các lượt gõ thật từ ngày 18 tới 25/12/2026 trên máy M3 Max có 12 app, gồm cả trang bận tới 900:1000 và máy tải nặng. Trong 5.971 lần thay chữ khi Dấu đang theo dõi con trỏ, 1.183 lần nằm ở sáu ký tự đầu văn bản và không lần nào app trả `{0, 0}`. Ở phím đầu của từ cũng vậy: 0 trên 72 lần. Chromium còn có lý do trong mã: nó tự dời con trỏ trong bộ đệm sau mỗi lần chèn ([`TerminalAndUnderline.md`](TerminalAndUnderline.md) mục 2), nên câu trả lời khác 0 ngay sau ký tự đầu.
- **Ô trống cũng báo 0.** Ở phím đầu của một ô trống, không phân biệt được ô thường với ô luôn báo 0. Từ thứ hai trở đi thì phân biệt được.
- Ô của JetBrains Runtime ghi ở [`JetBrainsInput.md`](JetBrainsInput.md).

## 3. Vì sao không còn cách thay tại chỗ

Header của Apple (`IMKInputSession.h`) ghi rằng ô không hỗ trợ TSMDocumentAccess thì bỏ qua vùng thay và trả `selectedRange` là `NSNotFound`. Nhiều ô ở mục 2 bỏ vùng thay nhưng không báo như vậy mà trả 0. WezTerm ghi lý do trong mã: trả `NSNotFound` thì tính năng đọc chính tả của macOS không chạy. Muốn sửa chữ đã nằm trong ô, bộ gõ cần một trong ba cách sau.

| Cách | Vì sao không dùng |
|---|---|
| Gửi phím xoá giả | Cách này cần quyền Trợ năng, trái N4 (Không tự đổi cài đặt hệ thống). |
| Gửi ký tự xoá DEL | Chỉ chương trình trong terminal coi DEL là lệnh xoá. Dấu đã loại cách này cả ở terminal (D43). |
| Gửi vùng thay tính từ con trỏ | Cách này chỉ có nghĩa khi ô tự viết của Qt làm theo độ dài thay. CapCut 10.0.0 không làm theo (mục 1). |

Cách còn lại là không để chữ vào hẳn ô cho tới khi gõ xong từ, tức chữ đánh dấu. Đây là đường mà bộ gõ tiếng Trung và tiếng Nhật dùng, nên một app có người dùng ở các nước đó gần như chắc chắn vẽ được (suy luận). Telex của Apple cũng tự chuyển sang chữ đánh dấu khi ô không áp đúng ([`IMKCapabilities.md`](IMKCapabilities.md) mục 5).

Ở nhóm ô này, chữ đánh dấu không lấy mất tính năng nào đang có. D20 (Thêm dấu cho từ đã gõ) cần đọc chữ trước con trỏ, mà LibreOffice, Tk và Qt trước 6.2 không cho đọc chữ ngoài vùng bôi đen.

## 4. Thiết kế

### 4.1 Hai hướng

| | A. Xét ở phím đầu của từ | B. Thay rồi kiểm lại |
|---|---|---|
| Luật | Ô khai gạch chân, không khai vùng thay hay hoàn tác chèn, lại báo vùng chọn bắt đầu ở 0 thì từ đó gõ bằng chữ đánh dấu. Terminal thì không (mục 4.2). | Dấu thay tại chỗ rồi hỏi lại vị trí. Sai thì đổi sang chữ đánh dấu tới hết lần kích hoạt. |
| Từ ra sai | không có | từ đầu của mỗi lần kích hoạt, vì chữ đã nối thêm thì không xoá được |
| Khi nhận nhầm | Một từ gõ bằng chữ đánh dấu, chữ vẫn đúng. | Cả lần kích hoạt mất D20. |
| Ô bắt được | ô luôn báo 0 | mọi ô bỏ vùng thay, kể cả ô báo đúng chỗ như Emacs |
| Lời gọi thêm | một lần `validAttributesForMarkedText()` mỗi lần kích hoạt, một lần `selectedRange` ở phím đầu mỗi từ của ô này | không, vì Dấu đã hỏi ngay sau lần thay (`FieldReplacement`) |

**Đề xuất chọn A**, vì không từ nào ra sai và người dùng không phải biết app của mình thuộc loại nào. B là cách của Telex của Apple. Lượt đo ngày 21/12/2026 cho thấy cái giá của nó: từ đầu ra "Têngs" ở Edge, VS Code, Notion và Antigravity ([`IMKCapabilities.md`](IMKCapabilities.md) mục 5).

Hướng "tự nhận ra ô rồi tự gạch chân ô đó" đã bị loại vì ba lý do ([`TerminalAndUnderline.md`](TerminalAndUnderline.md) mục 2.1 và [`Decisions.md`](../../Decisions.md) mục "Đã cân nhắc và loại bỏ"). A tránh được cả ba:

- Từ đầu sau mỗi lần vào ô vẫn sai. A quyết định trước khi gửi ký tự đầu, nên từ đầu đã đúng.
- Nhận nhầm một ô trống thì ô đó mất D20. A xét lại ở từng từ, còn ô trống thì chưa có từ nào để thêm dấu.
- Người dùng không tắt được. Ở A, quy tắc "Không gạch chân" mà người dùng đặt cho app thắng luật này.

### 4.2 Chỗ A không áp dụng

- **Terminal và ô không khai thuộc tính nào**, như Ghostty, WezTerm và Emacs, giữ D43. App khai vai trò `Shell` trong Info.plist là terminal. Chữ đánh dấu giữ phím lại tới hết từ, nên lệnh một phím của vim hay `less` không tới nơi. Game cũng vậy: SDL không gửi phím cho game khi đang có chữ soạn dở. Ở các ô này, để người dùng tự chọn vẫn hợp hơn.
- **Ô không trả vị trí** (`NSNotFound`) để ngoài. JetBrains Runtime trả như vậy khi không có ô nào nhận chữ. Chữ đánh dấu lúc đó sẽ nuốt phím (suy ra từ mã).
- **GTK 3** báo độ dài của lần chèn trước, nên luật không nhận ra nó từ từ thứ hai.
- **Ô web tự vẽ** giữ nguyên, vì Chromium khai vùng thay cho cả trang.

### 4.3 Giấu nét gạch chân

- Ô chuẩn của Qt chỉ gạch chân khi chuỗi mang thuộc tính gạch chân. Gửi chuỗi không có thuộc tính đó thì chữ đang soạn trông như chữ thường (theo mã).
- LibreOffice thì ngược lại: chuỗi thiếu thuộc tính gạch chân bị tô nền.
- CapCut 10.0.0 luôn gạch chân chữ đang soạn, nên không giấu được. Chuỗi gửi dạng `NSString` bị tô nền, vì Qt lấy thuộc tính mặc định của `NSTextView`. Vì vậy chữ đánh dấu ở nhóm ô này phải gửi bằng `NSAttributedString` có gạch chân.

### 4.4 Cái giá

- Từ đang gõ chỉ vào hẳn ô khi gõ xong. CapCut 10.0.0 vẽ cả từ đang gõ lên bản xem trước, nên người dùng không thấy chậm.
- Ở Qt 5, mũi tên, Tab và Esc nhấn ngay sau từ đang soạn có thể mất, vì `handleKeyEvent` không gửi tiếp phím của một sự kiện đã chèn chữ, trừ Return. Qt từ 6.2 gửi tiếp (theo mã).
- Ở ô chuẩn của Qt từ 6.2, từ đầu của một ô trống cũng gõ bằng chữ đánh dấu, vì ô trống cũng báo 0.

## 5. Quyết định phải đổi nếu làm

- **D13 (Gạch chân là đường lui cuối cùng)** cần một ngoại lệ: ô không thay được chữ mà vẽ được chữ đang soạn thì Dấu tự dùng chữ đánh dấu ở từng từ. Nhãn "Đề xuất" vẫn dành cho Terminal, Ghostty, Warp và Figma.
- **D43 (Ô bỏ qua vùng thay chữ)** không còn đúng với câu "không xử lý riêng các ô này" cho nhóm ô ở mục 4.1.
- **N3 (Ít lời gọi vào ứng dụng đích)** thêm hai lời gọi của hướng A.
- **"Đã cân nhắc và loại bỏ"** cần nói rõ ý "tự nhận ra ô giấu chữ" chỉ còn áp cho Google Docs.

## Giới hạn

- Mục 2 đọc từ nhánh chính của từng dự án. App thật có thể dùng bản khác hay bản vá riêng.
- Log ở mục 2 không có app nào thuộc nhóm luôn báo 0, nên chỉ chứng minh các app thường không bị nhận nhầm.
- Không tìm thấy báo cáo nào về lỗi này ở LibreOffice hay Qt với bộ gõ tiếng Việt (tìm ngày 25/12/2026).
- InDesign và Photoshop, hai app mà một người dùng báo là không gõ được tiếng Việt ([`Progress.md`](../Progress.md), việc mở 5), có thể thuộc nhóm luôn báo 0 hay nhóm không có vị trí (suy luận, chưa kiểm).

## Nguồn

Mã đọc ngày 25 và 26/12/2026. Dấu không chép mã nào từ các dự án này (D10 (Engine tự viết)).

- Qt: `src/plugins/platforms/cocoa/qnsview_complextext.mm` ở các tag v5.15.2, v6.0.4, v6.1.3, v6.2.0, v6.2.2, v6.2.4, v6.5.3, v6.8.0 và nhánh `dev` `9e6872a9`; `qnsview_keys.mm` ở tag v5.15.2 và nhánh 6.8; `qlineedit.cpp`, `qwidgettextcontrol.cpp`, `qquicktextinput.cpp`, `qquicktextcontrol.cpp` ở nhánh 6.8. Bản sửa của Qt là [`bae9aeac`](https://github.com/qt/qtbase/commit/bae9aeacbe) (19/08/2021). https://github.com/qt/qtbase
- LibreOffice: `vcl/osx/salframeview.mm`, `9c540020`. https://github.com/LibreOffice/core
- Tk: `macosx/tkMacOSXKeyEvent.c`, `8532e5c4`. https://github.com/tcltk/tk
- GTK 3: `gdk/quartz/GdkQuartzView.c` và `modules/input/imquartz.c`, nhánh `gtk-3-24`, `15b9e577`. https://github.com/GNOME/gtk
- Emacs: `src/nsterm.m`, `e7d781cd`. https://github.com/emacs-mirror/emacs
- Ghostty: `SurfaceView_AppKit.swift`, `44d45fd8`. https://github.com/ghostty-org/ghostty
- WezTerm: `window/src/os/macos/window.rs`, `5bd1a6af`. https://github.com/wezterm/wezterm
- winit: `winit-appkit/src/view.rs`, `36731014`. https://github.com/rust-windowing/winit
- GLFW: `src/cocoa_window.m`, `92dcf4ce`. https://github.com/glfw/glfw
- Godot: `platform/macos/godot_content_view.mm`, `1d0a6fe9`. https://github.com/godotengine/godot
- SDL: `src/video/cocoa/SDL_cocoakeyboard.m`, `4bfd3751`. https://github.com/libsdl-org/SDL
- Chromium: `content/app_shim_remote_cocoa/render_widget_host_view_cocoa.mm`, `87925095`. https://github.com/chromium/chromium
- WebKit: `Source/WebKit/UIProcess/mac/WebViewImpl.mm`, `d8e21fca`. https://github.com/WebKit/WebKit
- Firefox: `widget/cocoa/TextInputHandler.mm`, `76881a5e`. https://github.com/mozilla-firefox/firefox
- JetBrains Runtime: `AWTView.m`, `381fa08d`. https://github.com/JetBrains/JetBrainsRuntime
- Apple: `IMKInputSession.h` trong SDK macOS 27.3. Danh sách thuộc tính của `NSTextView` đọc bằng cách gọi thẳng `validAttributesForMarkedText()` trên macOS 27.3.
