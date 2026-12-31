# Tương thích ứng dụng

Trang này ghi Dấu gõ đúng hay sai trong từng ứng dụng đã gõ thử, ở điều kiện nào, các giới hạn còn lại và cách thử. Người dùng Dấu đọc mục "Hiện trạng" để biết ứng dụng mình dùng đã gõ thử chưa và kết quả ra sao. Người phát triển Dấu đọc các mục sau khi sửa lỗi gõ ở một ứng dụng, đo lại nó hay đổi nhãn "Đề xuất". Mỗi số đo ghi máy, ngày và phiên bản ứng dụng ngay cạnh nó. Ô nào chưa thử thì ghi "chưa đo". Trang này không phải lời hứa (N5 (Chỉ hứa điều đã kiểm chứng)); trang web chỉ dùng kết quả theo [`Website.md`](Website.md).

## Hiện trạng (29/12/2026)

Dấu đưa chữ vào ứng dụng theo hai cách. Cách mặc định là thay tại chỗ: Dấu thay chữ ngay trong ô gõ và không gạch chân. Cách thứ hai là gạch chân, dành cho ứng dụng mà thay tại chỗ còn sai. Người dùng bật gạch chân cho từng ứng dụng (D5 (Quy tắc theo ứng dụng)). Nhãn "Đề xuất" đánh dấu ứng dụng mà Dấu khuyên bật gạch chân, theo tiêu chí của D13 (Gạch chân là đường lui cuối cùng).

Bảng dưới đây tóm tắt kết quả của từng ứng dụng. "Đúng" nghĩa là chữ cuối cùng khớp đáp án ở mọi lượt đã đo, trừ các lỗi ghi ở cột cuối. Số lượt, nhịp và bản Dấu của từng ô nằm ở mục được dẫn. Ứng dụng không có trong bảng thì chưa gõ thử, trừ Claude, app mới có một phần số đo (mục 3). Cột "Lần đo gần nhất" không tính lượt quét một câu ở 30 ms ngày 21/12/2026 (mục 5.5).

| Ứng dụng | Thay tại chỗ | Gạch chân | "Đề xuất" | Lần đo gần nhất | Lỗi và giới hạn còn lại |
|---|---|---|---|---|---|
| Safari | đúng | đúng | không | 29/12/2026, máy M3 Max, Safari 27.3 | Safari vừa mở có lúc đảo hai phím đầu, cả với Telex của Apple; khi trang bận 300:1000, từ gõ ngay sau Return có lượt ra nguyên phím, là mức 2 của D13, và ⌘Z có lúc xoá cả từ (mục 5.1) |
| Chrome | đúng ở nhịp người gõ, trừ ca ⌘A rồi gõ đè khi trang treo | đúng | không | 30/12/2026, máy M3 Max, Chrome 159.0.8154.113 | Khi trang đứng yên hơn một giây đúng lúc gõ, từ đầu tiên sau khi chuyển về Chrome có từ ra sai, là mức 2 của D13 (mục 5.2, [`Progress.md`](Progress.md)); ⌘A rồi gõ đè khi trang treo từ 600:1000 và lượt thay nhầm chữ ở 1 ms là mức 3 (mục 5.2, 6.11) |
| Edge | đúng | đúng | không | 12/12/2026, máy M3 Max, Edge 158.0.4370.61 | không có (mục 5.2) |
| Firefox | đúng ở nhịp người gõ, trừ hai ca khi trang bận | đúng | không | 30/12/2026, máy M3 Max, Firefox 162.0.2 | Khi trang đứng yên đúng lúc gõ, dấu của từ đầu tiên sau khi chuyển về Firefox vào chữ đứng trước từ đó, và dấu thêm sau ⌫ có lượt vào sai chỗ. Khi trang rảnh, ca đầu đúng 20/20 lượt. Cả hai là mức 2 của D13 (mục 5.2, [`Progress.md`](Progress.md)) |
| Brave | đúng | chưa đo | không | 15/12/2026, máy M3 Max, Brave 159.1.101.63 | không có (mục 5.2) |
| Vivaldi | đúng | chưa đo | không | 15/12/2026, máy M3 Max, Vivaldi 8.3.4191.57 | Ở Lệnh nhanh, từ đầu tiên ngay sau khi mở có lượt sai, cả với Telex của Apple (mục 5.17) |
| Zen | đúng | chưa đo | không | 15/12/2026, máy M3 Max, Zen 1.26b | không có (mục 5.2) |
| VS Code | đúng | đúng | không | 26/12/2026, máy M3 Max, VS Code 1.151.1 | Ở 10 ms, gõ nhiều ca trong một cửa sổ có lượt sai, chưa rõ cơ chế nên là mức 2 của D13 ([`Progress.md`](Progress.md)); khi app bận chưa đo (mục 5.3) |
| Terminal tích hợp của VS Code (xterm.js) | sai | đúng | không (D43) | 03/12/2026, máy M1 Pro, VS Code 1.149.0 | Ô bỏ qua vùng thay (mục 6.8) |
| Terminal tích hợp của Grok Build (xterm.js) | sai | đúng | không (D43) | 23/12/2026, máy M1 Pro, Grok Build 3.35.11 | Ô bỏ qua vùng thay (mục 5.4, 6.8) |
| xterm.js (trang thử trong Chrome) | sai | đúng | không | 03/12/2026, máy M1 Pro, Chrome 158, xterm.js 5.5.0 | Ô bỏ qua vùng thay (mục 6.8) |
| Grok Build | đúng, trừ khi trang khựng và khi gõ nhanh ngay sau ⌘L vào ô chat có sẵn chữ hay phần đính kèm | chưa đo | không | 24/12/2026, máy M1 Pro, Grok Build 3.36.4 | Hai lỗi ở cột "Thay tại chỗ"; các ca hiếm ở ô chỉ giữ từ trước con trỏ (mục 5.4) |
| Zed | đúng | chưa đo | không | 26/12/2026, máy M3 Max, Zed 1.33.0 | Return không tới bộ gõ; Dấu nhận ra ranh giới qua chữ đọc được (mục 5.13) |
| Terminal trong Zed | sai | đúng, nhưng không thêm dấu được cho từ đã chốt | không (D43) | 27/12/2026, máy M3 Max, Zed 1.33.0 | Chữ lặp như ở các terminal khác khi không gạch chân (mục 5.17, 6.8) |
| Sublime Text | đúng | không thêm dấu được cho từ đã chốt | không | 20/12/2026, máy M3 Max, Build 4215 | Tab tới thành lời đòi chốt từ (mục 5.13) |
| Xcode | đúng | chưa đo | không | 12/12/2026, máy M3 Max, Xcode 27.2 | không có (mục 5.11) |
| WebStorm, trình soạn thảo | đúng | đúng | không | 26/12/2026, máy M3 Max, WebStorm 2026.3.2 | Vệt vùng chọn một khung hình (mục 6.10); Return và Tab ngay sau từ cần khôi phục giữ nguyên chữ đang hiện (D4, ý "Ô chọn rồi gõ") |
| WebStorm, terminal | sai | đúng | không (D43) | 17/11/2026, WebStorm 2026.3 | Ô bỏ qua vùng thay (mục 6.8) |
| Terminal | sai sau ⌫ ở mọi nhịp và khi Return chạy ngay một từ cần khôi phục; có lượt sai khi phím dồn từ 30 ms trở xuống | đúng ở 5–20 ms, và ở 120 ms với mọi phím đã đo ngay sau một từ | **có** | 26/12/2026, máy M3 Max, Terminal 2.15 | Khi thay tại chỗ, ⌫, Return và các phím không phải ký tự khác không tới bộ gõ (mục 5.5, 6.5); ở ô Tìm và ô tên thẻ, Return, Tab hay mũi tên ngay sau từ chèn ký tự lạ (mục 5.17) |
| Ghostty | sai | đúng, nhưng Return ngay sau từ bị nuốt | **có** | 02/12/2026, máy M3 Max (cách gửi phím cũ); gạch chân 26/12/2026, máy M3 Max, Ghostty 1.4.0 | Ô bỏ qua vùng thay (mục 5.6, 6.8); ở ô Tìm và bảng lệnh, Return, Tab hay mũi tên ngay sau từ chèn ký tự lạ (mục 5.17) |
| CapCut | sai | đúng | **có** | 27/12/2026, máy M3 Max, CapCut 10.0.0 | Ô chữ bỏ qua vùng thay (mục 6.8) |
| LibreOffice | sai | đúng | **có** | 26/12/2026, máy M3 Max, LibreOffice 26.8.4 | Ô chữ bỏ qua vùng thay (mục 6.8) |
| Notes | đúng | chưa đo | không | 26/12/2026, máy M3 Max, Notes 4.13 | ⌘⇧Z của Notes không trả lại từ (mục 5.8); tự sửa chính tả của macOS (mục 6.1) |
| TextEdit | đúng | chưa đo | không | 29/12/2026, máy M3 Max, TextEdit 1.21 | Tự sửa chính tả của macOS (mục 6.1) |
| Mail | đúng | chưa đo | không | 12/12/2026, máy M3 Max, Mail 16.0 | Tự sửa chính tả của macOS (mục 6.1) |
| Finder | đúng | chưa đo | không | 27/12/2026, máy M3 Max, Finder 27.3 | không có (mục 5.17) |
| Tin nhắn (Messages) | đúng | chưa đo | không | 29/12/2026, máy M3 Max, Messages 26.0 | Tự sửa chính tả của macOS (mục 6.1) |
| Lời nhắc (Reminders) | đúng | chưa đo | không | 27/12/2026, máy M3 Max, Reminders 7.0 | không có (mục 5.17) |
| Lịch (Calendar) | đúng | chưa đo | không | 27/12/2026, máy M3 Max, Calendar 27.0 | không có (mục 5.17) |
| Pages | đúng | chưa đo | không | 27/12/2026, máy M3 Max, Pages 16.0 | không có (mục 5.17) |
| Telegram | đúng | chưa đo | không | 28/11/2026, máy M3 Max | không có (mục 5.8) |
| Zalo | đúng | chưa đo | không | 06/12/2026, máy M3 Max, Zalo 26.11.20 | không có (mục 5.12) |
| Facebook (Chrome, Safari) | đúng | chưa đo | không | 06/12/2026, máy M3 Max, Chrome 158, Safari 27.2 | không có (mục 5.12) |
| Messenger (`messenger.com`, Chrome, Safari) | đúng | chưa đo | không | 06/12/2026, máy M3 Max, Chrome 158, Safari 27.2 | không có (mục 5.12) |
| Discord | đúng | chưa đo | không | 06/12/2026, máy M3 Max, Discord 0.0.425 | không có (mục 5.12) |
| Antigravity | đúng | chưa đo | không | 21/12/2026, máy M1 Pro, Antigravity 2.42.0 | không có (mục 5.11) |
| Obsidian | đúng | chưa đo | không | 26/12/2026, máy M3 Max, Obsidian 1.15.1 | không có (mục 5.11) |
| Notion | đúng | chưa đo | không | 21/12/2026, máy M1 Pro, Notion 7.48.0 | không có (mục 5.11) |
| ChatGPT | đúng | chưa đo | không | 27/12/2026, máy M3 Max, ChatGPT 26.1218.51550 | không có (mục 5.17) |
| Warp | sai: chữ ra nguyên chuỗi phím | đúng, nhưng Return ngay sau từ bị nuốt | **có** | 21/12/2026, máy M1 Pro, Warp 0.2026.12.16 | Ô lệnh luôn báo con trỏ ở `{0,0}` (mục 5.14, 6.8) |
| Figma | sai trên vùng thiết kế; đúng ở ô tên file | đúng trên vùng thiết kế | **có** | 25/12/2026, máy M1 Pro, Figma 126.13.7 | Vùng thiết kế chỉ thêm chữ khi Dấu thay từ hai ký tự (mục 5.15) |
| Spotlight | đúng | chưa đo | không | 27/12/2026, máy M3 Max, macOS 27.3 | Phím dấu gõ ngay sau khi bấm ↓ chọn kết quả không tới bộ gõ (mục 5.16) |
| Word trên web (Chrome) | đúng | mất ký tự đầu khi tài liệu trống vừa bị chọn hết | không | 26/11/2026, máy M1 Pro, Chrome 157.0.8103.79 | không có (mục 5.10) |
| Google Docs (Chrome, Safari) | sai | chữ gõ liền đúng, nhưng không thêm dấu cho từ đã chốt | không | 26/11/2026, máy M1 Pro, Chrome 157.0.8103.79, Safari 27.2 | Giới hạn đã biết: trang chỉ đưa bộ gõ một ký tự (mục 5.10) |

- Nhịp là khoảng nghỉ giữa hai phím khi script tự gõ (`--delay` của `scripts/selftest/typing/run.sh`). Khoảng cách thật lúc phím tới bộ gõ có thể khác nhịp này (mục 4.2). Gửi cả chuỗi một lần (0 ms) không là tiêu chí (D13).
- Arc và các app Electron khác chưa đo, nên chưa có nhãn (D13). Kết quả của Chrome, Edge, VS Code hay Grok Build không suy ra cho chúng, vì kết quả đo ở app này không suy ra cho app kia. Nếu đo mà thấy sai thì gắn nhãn theo D13.
- 38 trong 52 ứng dụng ở mục 3 có số đo (với JetBrains IDE thì chỉ có WebStorm). Claude mới có một phần số đo nên chưa tính vào đó. Danh sách chưa đo nằm ở mục 7.

## 1. Danh sách tương thích

- Danh sách nằm trong bản build, ở `Apps/Dau/Resources/CompatibilityList.json`. Model của danh sách là `CompatibilityList` trong DauShared. Mỗi mục gồm bundle ID, cờ `suggestUnderline` và ghi chú cho người bảo trì. Comment của `CompatibilityList` ghi các trường chỉ trang web đọc. Khi đo lại một ứng dụng, sửa các trường đó cùng lúc với bảng ở mục "Hiện trạng".
- Danh sách đi kèm app và đổi theo bản cập nhật app (D7 (Cập nhật và loại bản dựng), N2 (Bộ gõ không có quyền mạng)).
- Ứng dụng có `suggestUnderline` hiện ở mục "Đề xuất" của trang Ứng dụng (D5, D13). Hành vi của trang nằm ở [`UI.md`](UI.md), mục "Ứng dụng".
- Ứng dụng nào mang nhãn thì theo D13. Bundle ID lấy từ mục 3.

## 2. Vì sao ghi công nghệ giao diện

Ở mỗi phím có thay chữ, Dấu hỏi `selectedRange` một lần rồi gọi `insertText(_:replacementRange:)` (D11 (Kiểm tra ngữ cảnh), N3 (Ít lời gọi vào ứng dụng đích)). Cách này chỉ đúng khi ứng dụng trả đúng vị trí con trỏ lúc Dấu hỏi và thay đúng vùng Dấu gửi. Công nghệ giao diện giúp chọn chỗ cần đo và giải thích kết quả đã đo. Công nghệ không thay cho phép đo, vì kết quả của app này không suy ra cho app khác (D13). Các nhóm đã đo cho kết quả như sau.

- AppKit (Notes) áp phím ngay. Chưa thấy lỗi ở nhóm này.
- WebKit (Safari) giữ các phím đi thẳng trong một hàng riêng khi trang bận hay khi phím dồn. Vì vậy Dấu tự chèn ký tự (N3; mục 5.1, 5.10).
- Chromium và Electron áp phím bất đồng bộ. Khi phím dồn hay app bận, chúng trả vị trí cũ (mục 6.2). Terminal dựng bằng AppKit nhưng cũng làm vậy, nên cùng một công nghệ không cho cùng kết quả.
- Terminal tự vẽ (Ghostty) và xterm.js bỏ qua vùng thay (mục 6.8).
- LibreOffice bỏ qua vùng thay và luôn báo con trỏ ở `{0,0}`, như Ghostty (mục 6.8). Theo mã nguồn, app dựng bằng Qt trước bản 6.2 và Tk cũng vậy nhưng chưa đo. Bảng theo bộ công cụ nằm ở [`InPlaceSupport.md`](research/InPlaceSupport.md) mục 2.
- Client không hỗ trợ TSMDocumentAccess trả `NSNotFound` cho `selectedRange` và bỏ qua vùng thay ([`IMKAPINotes.md`](research/IMKAPINotes.md)). Bộ gõ đếm trường hợp này là `unsupported`. Chưa ứng dụng nào đã đo gặp trường hợp này. Theo mã nguồn, GLFW, Godot và winit trả như vậy. Tài liệu phía ứng dụng nằm ở https://developer.apple.com/documentation/appkit/nstextinputclient/selectedrange() và https://developer.apple.com/documentation/appkit/nstextinputclient/inserttext(_:replacementrange:)
- Gạch chân dùng `setMarkedText(_:selectionRange:replacementRange:)` và không hỏi vị trí, nên không vướng lỗi bất đồng bộ. Đổi lại, chế độ này không có D20 (Thêm dấu cho từ đã gõ).

## 3. Ứng dụng và công nghệ giao diện

Cột công nghệ đọc từ bundle (`Contents/Frameworks`, `otool -L`), không mở app, trên máy M3 Max ngày 15/12/2026. Warp, Lời nhắc, Lịch và ChatGPT đọc ngày 27/12/2026. App không có trên máy đó thì cột dẫn mã nguồn của app, hoặc ghi "chưa đọc". "web" nghĩa là thử trong trình duyệt. Cột cuối ghi kết quả đo (mục 5), kèm phiên bản app lúc đo khi số đo có ghi, hoặc ghi "chưa đo".

| Nhóm | Ứng dụng | Bundle ID | Công nghệ giao diện | Kết quả |
|---|---|---|---|---|
| Trình duyệt | Safari | `com.apple.Safari` | WebKit | đã đo, mục 5.1 (lúc đo gần nhất: 27.3 ngày 26/12/2026) |
| Trình duyệt | Chrome | `com.google.Chrome` | Chromium | đã đo, mục 5.2 (lúc đo gần nhất: 159.0.8154.113 ngày 29/12/2026) |
| Trình duyệt | Firefox | `org.mozilla.firefox` (Nightly: `org.mozilla.nightly`) | Gecko | đã đo, mục 5.2 (lúc đo gần nhất: 162.0.2 ngày 29/12/2026) |
| Trình duyệt | Edge | `com.microsoft.edgemac` | Chromium (`Microsoft Edge Framework`) | đã đo, mục 5.2 (lúc đo gần nhất: 158.0.4370.61 ngày 12/12/2026) |
| Trình duyệt | Arc | `company.thebrowser.Browser` | chưa đọc | chưa đo |
| Trình duyệt | Brave | `com.brave.Browser` | Chromium (`Brave Browser Framework`) | đã đo, mục 5.2 (lúc đo: 159.1.101.63 ngày 15/12/2026) |
| Trình duyệt | Vivaldi | `com.vivaldi.Vivaldi` | Chromium (`Vivaldi Framework`) | đã đo, mục 5.2 (lúc đo: 8.3.4191.57 ngày 15/12/2026) |
| Trình duyệt | Zen | `app.zen-browser.zen` | Gecko (`XUL`, dựng từ Firefox) | đã đo, mục 5.2 (lúc đo: 1.26b ngày 15/12/2026) |
| Soạn mã | VS Code | `com.microsoft.VSCode` | Electron | đã đo, mục 5.3 (lúc đo gần nhất: 1.151.1 ngày 26/12/2026) |
| Soạn mã | Grok Build | `com.todesktop.230313mzl4w4u92` | Electron (dựng từ VS Code) | đã đo, mục 5.4 (lúc đo gần nhất: 3.36.4 ngày 24/12/2026) |
| Soạn mã | Zed | `dev.zed.Zed` | tự vẽ bằng Metal (GPUI, Rust), vỏ AppKit | đã đo, mục 5.11 và 5.13 (lúc đo gần nhất: 1.33.0 ngày 26/12/2026) |
| Soạn mã | Sublime Text | `com.sublimetext.4` | tự vẽ, vỏ AppKit | đã đo, mục 5.7 (lúc đo: Build 4215) |
| Soạn mã | JetBrains IDE | `com.jetbrains.WebStorm`; khác: `com.jetbrains.intellij`, `com.jetbrains.intellij.ce`, `com.jetbrains.pycharm`, `com.jetbrains.goland`, `com.google.android.studio` | Java (JetBrains Runtime); terminal Reworked dựng trên trình giả lập Ghostty VT | WebStorm đã đo, mục 5.9 (lúc đo gần nhất: 2026.3.2 ngày 26/12/2026) |
| Soạn mã | Xcode | `com.apple.dt.Xcode` | AppKit, trình soạn mã riêng | đã đo trên tệp văn bản và tệp Swift có gợi ý hoàn thành mã, mục 5.11 (lúc đo: 27.2) |
| Trợ lý AI | Antigravity | `com.google.antigravity` | Electron; bản 2.x là app agent, chỉ có ô nhắn tin | đã đo, mục 5.11 (lúc đo gần nhất: 2.42.0 ngày 21/12/2026) |
| Trợ lý AI | ChatGPT | `com.openai.codex` | Chromium 159 | đã đo, mục 5.17 (lúc đo: 26.1218.51550) |
| Trợ lý AI | Claude | `com.anthropic.claudefordesktop` | Electron; terminal trong app dựng bằng xterm.js | chưa đo bằng câu có đáp án. Khi gõ thật hằng ngày (26/11/2026, máy M1 Pro, bản Debug), 1.661 phím thay chữ không lần nào lệch vị trí; 3 phím tới quá sát lần thay trước nên Dấu dựng lại từ (D11). Nhật ký không ghi chữ (D8 (Không telemetry)) nên không cho biết chữ ra đúng hay sai. Terminal trong app chưa đo (mục 6.8) |
| Terminal | Terminal | `com.apple.Terminal` | AppKit, chờ shell in lại chữ | đã đo, mục 5.5 (lúc đo gần nhất: 2.15 ngày 26/12/2026) |
| Terminal | iTerm2 | `com.googlecode.iterm2` | AppKit, ô chữ tự làm ([`PTYTextView`](https://github.com/gnachman/iTerm2/blob/master/sources/TerminalView/PTYTextView.h)) | chưa đo |
| Terminal | Warp | `dev.warp.Warp-Stable` | tự vẽ bằng Metal, viết bằng Rust | đã đo, mục 5.14 (lúc đo: 0.2026.12.16 ngày 21/12/2026) |
| Terminal | Ghostty | `com.mitchellh.ghostty` | AppKit + SwiftUI, vẽ bằng Metal | đã đo, mục 5.6 (lúc đo: 1.4.0) |
| Chat | Zalo | `com.vng.zalo` | Electron | đã đo, mục 5.12 |
| Chat | Messenger | web (`messenger.com`, `facebook.com`) | trình duyệt | đã đo ô soạn tin của `messenger.com` và ô soạn bài viết của `facebook.com` trong Chrome và Safari, mục 5.12. Meta ngừng app Messenger cho Mac từ 15/12/2025 ([TechCrunch](https://techcrunch.com/2025/10/16/meta-to-shut-down-messenger-desktop-apps-for-mac-and-windows/), [AppleInsider](https://appleinsider.com/articles/25/12/15/facebook-messenger-for-macos-departs-the-desktop)) |
| Chat | Telegram | `ru.keepcoder.Telegram` | AppKit, Swift ("Telegram for macOS") | đã đo, mục 5.8 (lúc đo: 13.1.0) |
| Chat | Telegram Desktop | `org.telegram.desktop` | Qt 6 ([README của dự án](https://github.com/telegramdesktop/tdesktop)) | chưa đo |
| Chat | Discord | `com.hnc.Discord` | Electron | đã đo, mục 5.12 (lúc đo: 0.0.425) |
| Chat | Slack | `com.tinyspeck.slackmacgap` | chưa đọc | chưa đo |
| Chat | Microsoft Teams | `com.microsoft.teams2` (bản cũ `com.microsoft.teams`) | chưa đọc | chưa đo |
| Văn phòng | Word | `com.microsoft.Word` | chưa đọc | chưa đo |
| Văn phòng | Excel | `com.microsoft.Excel` | chưa đọc | chưa đo |
| Văn phòng | PowerPoint | `com.microsoft.Powerpoint` | chưa đọc | chưa đo |
| Văn phòng | Pages | `com.apple.Pages` (bản Creator Studio); bản iWork cũ: `com.apple.iWork.Pages` | AppKit, bộ soạn chữ riêng của iWork | đã đo, mục 5.17 (lúc đo: 16.0); quy tắc phải ghi cả hai ID |
| Văn phòng | Numbers | `com.apple.Numbers` (bản Creator Studio); bản iWork cũ: `com.apple.iWork.Numbers` | như Pages | chưa đo; ô bảng tính |
| Văn phòng | Keynote | `com.apple.Keynote` (bản Creator Studio); bản iWork cũ: `com.apple.iWork.Keynote` | như Pages | chưa đo |
| Văn phòng | Google Docs | web | trình duyệt; vẽ bằng canvas từ 2021 ([Google Workspace Updates](https://workspaceupdates.googleblog.com/2021/05/Google-Docs-Canvas-Based-Rendering-Update.html)) | đã đo, mục 5.10: sai khi thay tại chỗ, đúng khi bật gạch chân (lúc đo: Chrome 157.0.8103.79) |
| Văn phòng | Word trên web | web | trình duyệt | đã đo, mục 5.10: đúng (lúc đo gần nhất: Chrome 157.0.8103.79 ngày 26/11/2026) |
| Văn phòng | Google Sheets | web | trình duyệt | chưa đo |
| Văn phòng | Notion | `notion.id` | Electron, trình soạn khối riêng | đã đo, mục 5.11 (lúc đo gần nhất: 7.48.0 ngày 21/12/2026) |
| Văn phòng | Obsidian | `md.obsidian` | Electron, trình soạn thảo CodeMirror | đã đo, mục 5.11 (lúc đo gần nhất: 1.15.1 ngày 26/12/2026) |
| Apple | Ghi chú (Notes) | `com.apple.Notes` | AppKit | đã đo, mục 5.8 (lúc đo gần nhất: 4.13 ngày 26/12/2026) |
| Apple | TextEdit | `com.apple.TextEdit` | AppKit (`NSTextView`) | đã đo, đầu mục 5 (bộ hồi quy; lúc đo gần nhất: 1.21 ngày 26/12/2026) |
| Apple | Mail | `com.apple.mail` | AppKit; khung soạn thư dùng WebKit (lớp `ComposeWebView` của app là `WKWebView`) | đã đo, mục 5.8 (lúc đo: 16.0) |
| Apple | Tin nhắn (Messages) | `com.apple.MobileSMS` | Mac Catalyst | đã đo, mục 5.17 (lúc đo: 26.0) |
| Apple | Lời nhắc (Reminders) | `com.apple.reminders` | AppKit và SwiftUI | đã đo, mục 5.17 (lúc đo: 7.0) |
| Apple | Lịch (Calendar) | `com.apple.iCal` | liên kết AppKit và UIKit | đã đo, mục 5.17 (lúc đo: 27.0) |
| Apple | Spotlight | `com.apple.campo` trên macOS 27.3 | giao diện hệ thống: ⌘Space mở một ô tìm (`AXSearchField`) của `Siri AI.app`, còn `Spotlight.app` (`com.apple.Spotlight`) không chạy (đọc bằng Accessibility ngày 27/12/2026) | đã đo, mục 5.16: đúng |
| Apple | Finder | `com.apple.finder` | AppKit | đã đo, mục 5.17 (lúc đo: 27.3) |
| Khác | Figma | `com.figma.Desktop` | Electron, nội dung vẽ bằng canvas | đã đo, mục 5.15 (lúc đo: 126.13.7) |
| Khác | CapCut | `com.lemon.lvoverseas` | Qt 6.2.2 kèm Chromium nhúng (đọc từ gói 10.0.0) | thay tại chỗ sai, gạch chân đúng: 27/12/2026, máy M3 Max, CapCut 10.0.0 (mục 6.8) |
| Khác | LibreOffice | `org.libreoffice.script` | bộ giao diện riêng (vcl) | thay tại chỗ sai, gạch chân đúng: 26/12/2026, máy M3 Max, LibreOffice 26.8.4 (mục 6.8) |
| Khác | Raycast | `com.raycast.macos` | chưa đọc | chưa đo |
| Khác | Alfred | `com.runningwithcrayons.Alfred` | chưa đọc | chưa đo |

Bundle ID mà bộ gõ thật sự nhận có thể khác cột trên, ví dụ khi ô gõ thuộc một tiến trình con của trình duyệt. Khi thử, đọc ID từ `scripts/perf/perf-report.sh` (mục 4.4) và sửa cột nếu khác.

## 4. Cách thử

### 4.1 Chuẩn bị

1. Thoát các bộ gõ tiếng Việt khác đang chạy (OpenKey, EVKey, GoTiengViet…), kể cả các bộ gõ trong Mục đăng nhập.
2. Đo độ đúng bằng bản Release hay bản Debug đều được, vì hai bản cho cùng chữ ở nhịp 30–2 ms trong Safari, Chrome và VS Code (thang nhịp ở đầu mục 5). Lượt chốt một bản sửa dùng bản Release (`scripts/dev/install-app.sh`), vì người dùng gõ bằng bản đó. Chẩn đoán và đo thời gian (mục 4.4) cần bản Debug (`scripts/dev/install-app.sh --debug`), vì chỉ bản đó có nhật ký từng phím (D8 (Không telemetry)). Thử xong, bộ gõ giữ bản mà lượt thử đã cài. Muốn về bản Release mới nhất của `main` thì chạy `scripts/dev/install-app.sh --main`.
3. Lần đầu trên một máy, mở Dấu trong `/Applications`, bấm "Bật Dấu" rồi bấm Allow (D37 (Cài bộ gõ)). Nếu không bật được thì theo đường lui của D37 là tự thêm Dấu bằng "+" trong danh sách nguồn đầu vào của System Settings. Nếu "+" không có Dấu thì đăng xuất một lần ([`InputMethodInstall.md`](research/InputMethodInstall.md) mục 1.3, 3.2).
4. Giữ U.S. (hoặc một nguồn tiếng Anh khác) trong danh sách nguồn, vì Dấu chỉ có nguồn tiếng Việt (D2 (Chuyển Việt/Anh)).
5. Nếu máy bật "Automatically switch to a document’s input source", mỗi ứng dụng nhớ nguồn riêng, còn Chrome nhớ riêng cho từng tab (`scripts/research/input-source-memory/run.sh`, đo ngày 26/11/2026). Khi đó phải chọn lại Dấu sau khi chuyển sang ứng dụng hay tab cần thử.
6. Nếu bộ gõ không chạy, xem log bằng `/usr/bin/log stream --predicate 'process == "DauInputMethod"'`. Trong zsh, `log` là một lệnh có sẵn khác.
7. Chỉ gõ vào ô nháp, như tài liệu mới không lưu, Saved Messages của Telegram hay ô soạn tin không gửi. Không gửi tin và không lưu tệp khi chưa được phép.
8. Ghi lại ngày, commit của Dấu, phiên bản ứng dụng, phiên bản macOS và chế độ gạch chân của ứng dụng đó.

### 4.2 Gõ

- Phép thử của Dấu là chữ cuối cùng mà app thật giữ sau khi Dấu gõ. Gửi phím thành công hay phím tổng hợp giống phím của bàn phím không phải là phép thử.
- `scripts/selftest/typing/regression.sh` chạy bộ ca hồi quy `scripts/selftest/typing/regression-cases.tsv` trên nhiều app, mỗi ô một lần gọi `run.sh`. Bộ ca gồm gõ liền, đổi dấu, ⌫ và ⌥⌫, gõ nhầm một phím rồi ⌫ trong từ, Return, hoàn tác rồi làm lại, hoàn tác rồi gõ tiếp, thêm dấu cho từ đã gõ sau ⌫ và sau mũi tên, chọn một từ hay chọn hết rồi gõ đè, chuyển app và chuyển nguồn bằng phím tắt của macOS. Bộ ca đó gõ Telex; Telex đơn giản và VNI có bộ ca ngắn riêng, chọn bằng `--method`. Script ghi môi trường vào thư mục bằng chứng, rồi in bảng app × ca. Tệp `environment.txt` của mỗi lượt ghi bản Dấu đã cài, cài đặt gõ, phiên bản macOS và phiên bản từng app. Mỗi ô gõ xong được ghi vào sổ của máy, và `--changed` chỉ gõ lại ô có khoá đổi ([`CONTRIBUTING.md`](../../CONTRIBUTING.md) đoạn "Chỉ gõ lại ô đã đổi").
- Mỗi kết quả ghi theo mức bằng chứng của nó. Các mức là test đơn vị đạt, phím tổng hợp đạt (`check-key-sender.sh`), tích hợp trên app thật đạt (`regression.sh`, `run.sh`), dưới tải đạt (`--busy`, `load/heavy.sh`) và chưa kiểm. Kết quả ở một mức không dùng để kết luận cho mức khác.
- Với ứng dụng có trong `scripts/selftest/typing/run.sh`, script tự gõ. Đầu script ghi các ứng dụng script hỗ trợ, câu mẫu và đáp án, các tuỳ chọn (`--delay`, `--keys`, `--underline`, `--source`, `--busy`…), cách mở và đọc chữ cùng các quyền cần cấp. Script chiếm màn hình, nên chỉ chạy khi người bảo trì đã đồng ý trong chat (CLAUDE.md, mục "Điều phối").
- Một ứng dụng có nhiều ô nhập, như ô soạn, ô tìm và ô đặt tên. Danh mục các ô nằm ở [`scripts/selftest/typing/text-boxes.tsv`](../../scripts/selftest/typing/text-boxes.tsv): ô nào vẽ bằng gì, mở ra sao, đã gõ ngày nào và ra sao. Danh mục chỉ có ô đã gõ, đã thấy trên màn hình hoặc có tên trong tệp hay menu của ứng dụng; cột `seen` ghi bằng chứng đó. Ô có dấu `-` ở cột `typed` thì chưa ai gõ thử. Kết quả "đúng" ở bảng "Hiện trạng" chỉ nói về các ô đã gõ trong danh mục đó: 106 trong 124 ô, ở 35 ứng dụng. `scripts/selftest/typing/boxes.sh` mở từng ô theo danh mục, gõ các câu thử, đọc lại chữ và ghi kết quả vào danh mục (`--record`).
- Với trình duyệt, script chỉ gõ khi ô của trang có focus. Mọi số đo trình duyệt vì vậy là gõ vào ô của trang.
- Bộ hồi quy gõ ở 80 ± 30 ms, nhịp của người gõ nhanh. Một phiên gõ tay tiếng Việt ngày 02/12/2026 trên máy M1 Pro cho 601 khoảng cách giữa hai phím (bỏ các khoảng trên 1 giây), với p10 là 77 ms, p25 là 117 ms và trung vị là 163 ms. Nhịp 120 ms mà một số lượt dưới đây dùng vì vậy vẫn nhanh hơn nhịp gõ thường. Các nhịp từ 30 tới 1 ms dùng để tìm ngưỡng phím dồn, còn `--busy` dựng trang bận.
- Từ ngày 12/12/2026, mọi phím và phím tắt trong lượt gõ thử đi qua `KeySender.swift` bằng CGEvent, kể cả ⌘A, ⌘Z, ⌥⌫, Esc, ⌘⇥ chuyển app và phím tắt chuyển nguồn. Mỗi phím có phím bổ trợ là một lần nhấn riêng: phím bổ trợ xuống, phím xuống, phím lên, rồi phím bổ trợ lên theo thứ tự ngược lại. Thứ tự này theo mô tả của Apple cho `CGEventCreateKeyboardEvent`. Cú bấm chuột trong lượt gõ đi qua `Pointer.swift`. AppleScript và Accessibility chỉ còn dùng để dựng cảnh (mở app, mở cửa sổ, đặt focus) và đọc trạng thái.
- Ô có chữ đọc lại chỉ khác đáp án ở những từ macOS tự đổi sau khi bộ gõ gõ xong tính là đạt, kèm ghi chú, và `regression.sh` đếm riêng các ô này (`pass_system_correction`). Tự đổi gồm viết hoa chữ đầu câu và sửa chính tả tự động. `scripts/selftest/typing/SystemCorrection.swift` hỏi `NSSpellChecker` xem macOS có sửa đúng từ của đáp án thành từ đã đọc lại không. Từ đúng mà macOS để yên không có bản sửa nào, nên một từ Dấu gõ sai vẫn là ô sai (`scripts/tests/system-correction-tests.sh`). Ở Zed không từ nào được tính như vậy, vì trình soạn thảo của Zed không phải ô chữ của AppKit nên macOS không sửa chữ ở đó.
- Khi có `--out`, script ghi khoảng cách lúc gửi vào `<app>.sent`. `scripts/selftest/typing/check-key-sender.sh` ghi lại các sự kiện `KeySender` gửi mà không để chúng tới app nào, rồi kiểm thứ tự, cờ phím bổ trợ, mốc giờ và nhịp.
- Phím gửi bằng CGEvent khác phím của bàn phím ở vài chỗ đã biết (đầu `KeySender.swift`). Không phép thử nào cần so hai loại phím. `scripts/selftest/typing/record-keyboard.sh` là công cụ nghiên cứu tuỳ chọn, dùng khi một lỗi chỉ gặp lúc gõ tay.
- CGEvent gửi được nhịp nhanh nhất là 1 ms. Khi gửi không nghỉ (`--delay 0`), chỉ hai phím đầu tới bộ gõ ở Safari, Chrome, VS Code và Terminal, với cả Dấu lẫn Telex của Apple (02/12/2026, máy M1 Pro). Vì vậy script báo lỗi khi gặp `--delay 0`.
- Số đo trước ngày 12/12/2026 dùng một trong hai cách gửi khác, nên không so thẳng với số đo từ ngày đó. Trước ngày 02/12/2026, mọi phím đi qua System Events. Cách này cộng thêm khoảng 20 ms vào mỗi khoảng nghỉ: ở Safari, nhịp ghi 30, 50 và 100 ms có khoảng cách thật trung bình 50,0, 70,5 và 120,9 ms (02/12/2026, máy M3 Max), còn ở Terminal, nhịp ghi 1 và 5 ms có khoảng cách thật trung bình khoảng 23 ms (01/12/2026, máy M3 Max). Từ ngày 02/12 tới 12/12/2026, phím chữ đi bằng CGEvent nhưng chưa mang cờ phím bổ trợ.
- Đối chứng là Telex của Apple trong cùng điều kiện (`--source`), theo [`scripts/CLAUDE.md`](../../scripts/CLAUDE.md) mục "Đo độ đúng khi gõ".
- Với ứng dụng khác, gõ tay ở tốc độ bình thường rồi gõ nhanh hết sức. Cách thử ghi rõ ở mục 5.

### 4.3 Những gì cần kiểm tra

| Kiểm tra | Cách làm | Mong đợi |
|---|---|---|
| Chữ đúng | So từng ký tự với đáp án. | Chữ khớp hoàn toàn. |
| Gạch chân, nhảy chữ | Nhìn trong lúc gõ. | Ở chế độ thường không có gạch chân; chữ không lặp, không mất, không đảo và con trỏ không nhảy. |
| Backspace (D32 (Backspace)) | Gõ `hoaf` rồi ⌫. | "hoà" rồi "ho". |
| Click reset (D4 (Từ nước ngoài), D11) | Gõ `tooi`, click sau dấu cách hoặc ở đầu dòng, rồi gõ `s`. | Chỉ thêm "s" ở chỗ mới. Nếu click ngay sau một chữ thì D20 có thể đặt dấu vào chữ đó. |
| Mũi tên reset (D4 × D20) | Gõ `tooi`, bấm ←, nghỉ một nhịp, rồi gõ `s`. | Khi D20 bật: "tối" (dấu vào chữ trước con trỏ, "i" giữ nguyên). Khi D20 tắt: "tôsi". |
| Thêm dấu cho từ đã gõ (D20) | Gõ `hoc`, dấu cách, ⌫, rồi `j`. | "học", ở mọi nhịp gõ; ở ứng dụng gạch chân thì ra "hocj". |
| Tự sửa chính tả (D4) | Gõ một câu tiếng Việt rồi `Sunrise carr␣`. | "car". Nếu thành "cả" thì đó là macOS sửa, không phải Dấu, vì Telex của Apple cũng bị (mục 6.1). |

### 4.4 Số đo

- Chạy `scripts/perf/perf-report.sh --last 5m --app <tên app hoặc một phần bundle ID>` ngay sau khi gõ; `typing/run.sh` tự in báo cáo này. Đầu script ghi các cột, cách bật nhật ký từng phím (`DauPerfLog`) và cách tắt nó sau khi đo.
- Ghi lại `selectedRange` p50 / p99 µs, `count_mismatch` (vị trí khác dự đoán) và `count_unsupported` (ứng dụng trả `NSNotFound`).
- Nếu `event_client-changed` tăng theo từng phím hay `event_client-not-text-input` khác 0 thì báo lại ngay.
- Nhật ký của bản Debug không gọi thêm vào app, nên số đo chỉ gồm các lời gọi phím vốn có. Bản Release không ghi gì theo từng phím (D8), nên số đo lấy từ bản Debug. Muốn p99 đáng tin thì gõ thêm vài trăm phím có dấu.

## 5. Số đo theo ứng dụng

Các ý dưới đây không ghi giờ đo. Bản Debug dựng từ thay đổi chưa commit ghi là "bản Debug của bản sửa" hay "bản Debug có …". Số µs là `selectedRange` p50 / p99 ở 30 ms, với phím có thay chữ, trên bản Debug.

### Bài đo chung cho nhiều ứng dụng

**Thang nhịp ngày 13/12/2026.** Trên máy M3 Max, macOS 27.2.1, với cách gửi phím hiện nay, script gõ câu thử khi máy rảnh ở 30, 20, 10, 5, 2 và 1 ms. Bảng có hai nhóm lượt đo cùng ngày. Nhóm thứ nhất dùng bản Debug của `9c3553a`, ba lượt mỗi nhịp. Nhóm thứ hai đo ba bản, mỗi bản ba lượt mỗi nhịp: bản Release `5e4b222`, bản Debug tắt log và bản Debug bật log.

| Ứng dụng | Bản Debug `9c3553a` | Ba bản: Release, Debug tắt log, Debug bật log |
|---|---|---|
| Safari 27.2 | đúng 18/18 ở 30–1 ms | đúng mọi lượt ở 30–1 ms |
| Chrome 158.0.8127.109 | đúng 15/15 ở 30–2 ms; 1 ms ở mục 5.2 | đúng mọi lượt ở 30–2 ms; 1 ms ở mục 5.2 |
| VS Code 1.150.0 | đúng 18/18 ở 30–1 ms | đúng mọi lượt ở 30–1 ms |
| Terminal 2.15 | đúng 3/3 ở 30 và 20 ms, 0/3 ở 10 ms | đúng 9/9 ở 30 ms, 8/9 ở 20 ms, 0/9 ở mỗi nhịp 10, 5, 2 và 1 ms |

**Bài tải nặng.** `scripts/selftest/load/heavy.sh` là bài đo của D42 (Ngưỡng hiệu năng) trước mỗi bản phát hành. Bài này gõ vào Safari, Chrome và VS Code khi cả máy chịu tải, ở 50 ms giữa hai phím. Lượt gần nhất chạy ngày 26/12/2026 trên máy M3 Max, macOS 27.3, với bản Debug của `58a0c10`: 14 ô đạt, không ô nào sai, tải trung bình 1 phút lên tới 89,6. Thời gian thay chữ có p50 cao nhất 1,62 ms và p99 cao nhất 4,17 ms, đều ở Chrome lúc rảnh. Bộ nhớ bộ gõ cao nhất là 37 MB. Mọi số đều trong ngưỡng D42. Ô Safari vừa mở có thể sai ở bài này, với cả Telex của Apple (mục 5.1, đoạn "Safari vừa mở").

Ở các nhịp nhanh hơn, Dấu cũng đúng mọi ô dưới tải. Ngày 13/12/2026, bản Debug của `9c3553a` đúng 14/14 ô ở mỗi nhịp 20, 10, 5, 2 và 1 ms. Cùng ngày, bản Debug bật log chẩn đoán đúng mọi ô ở 30–1 ms, gồm 36 ô trong pha tải. Riêng ở 1 ms, Telex của Apple trong Safari dưới tải ra chữ khác chữ của chính nó lúc rảnh: dấu phẩy sau "không" dời xuống cuối câu. Theo D42 (Ngưỡng hiệu năng), lượt 1 ms đó vì vậy không hợp lệ, và kết quả dưới tải của Dấu chỉ có đối chứng hợp lệ ở 30–2 ms. Mọi số đo dưới tải ở các nhịp này là của bản Debug, vì `heavy.sh` cần số đo theo phím, nên chưa có số đo dưới tải của bản Release. Câu của bài không có ⌫ hay phím di chuyển, nên không phím nào phải chờ.

Số của bản đang cho tải nằm ở `site/src/data/measurements.json`.

**Bộ hồi quy ngày 26/12/2026.** `regression.sh --all --changed` (mục 4.2) chạy trên máy M3 Max, macOS 27.3, với bản Release của `58a0c10`, chế độ Telex, nhịp 80 ± 30 ms, một lượt mỗi ô; năm ô `abbreviations` giữ kết quả của bản Release `61a5113` cùng ngày, vì hai bản có cùng mã sản phẩm. Bài có 20 ca trên TextEdit 1.21, Safari 27.3, Chrome 159.0.8154.113, trang thử TipTap trong Chrome, VS Code 1.151.1, WebStorm 2026.3.2, Zed 1.33.0, Notes 4.13 và Obsidian 1.15.1. Kết quả: 143 ô đạt, 1 ô sai, 36 ô bỏ qua theo cột app của ca. Ô sai là `undo-redo` ở Notes ("Hôm nay trời đ quá "), lỗi đã ghi ở mục 5.8. Ở TextEdit và Notes, macOS tự đổi "coffee" thành "Coffee" (ý dưới), "work" thành "iWork" và "thêm" thành "thèm"; bộ hồi quy nhận ra các lần đó và tính ô là đạt, trừ một lần ở Notes, gõ lại thì đúng. Lượt chạy mất 29 phút.

- Ở TextEdit và Notes, "coffee" gõ bằng U.S. giữa câu tiếng Việt có lượt thành "Coffee". Đây là sửa chính tả tự động của macOS: bộ kiểm chính tả coi câu là tiếng Việt, đánh dấu "coffee" là sai và gợi ý "Coffee", rồi dấu cách nhận gợi ý đó. Ngày 18/12/2026, `NSSpellChecker` nhận câu "Tôi thích coffee " là tiếng Việt và đánh dấu "coffee" là sai chính tả, còn với "I like coffee " gợi ý đầu cho "coffee" là "Coffee". Gợi ý chỉ kịp hiện khi bộ kiểm chạy xong trước dấu cách, nên lỗi lúc có lúc không: chạy riêng ô này ở TextEdit ra "Coffee" 1/60 lượt. Lúc đó nguồn là U.S. Log của Dấu không có phím nào trong khoảng đó, tức Dấu không xử lý phím nào. Ca này cùng loại với "đi" thành "dì" ở mục 6.1. Người dùng tránh bằng cách nhấn Esc hay bấm × trên gợi ý trước dấu cách. Bộ hồi quy tính ô đó là đạt, kèm ghi chú (mục 4.2).

**Gõ nhầm rồi ⌫, ngày 26/12/2026.** Năm ca `word-edits`, `slip-backspace`, `slip-inside`, `english-marks` và `restore-return-slip` của `regression.sh` đúng 25/25 ô ở TextEdit 1.21, Safari 27.3, Chrome 159.0.8154.113, VS Code 1.151.1 (tệp) và Zed 1.33.0, mỗi ô một lượt. Lượt gõ chạy trên máy M3 Max, macOS 27.3, chế độ Telex, nhịp 80 ± 30 ms, với bản Release của `7d1912c`. Ca `slip-backspace` có năm từ gõ nhầm một phím rồi ⌫ ("woq⌫rk", "withq⌫", "serverr⌫", "buafn⌫", "thuowrk⌫"), ca `slip-inside` có tám từ tiếng Anh gõ nhầm giữa từ rồi gõ tiếp ("Wouq⌫ld", "afq⌫ter"), còn ca `english-marks` có mười từ tiếng Anh không gõ nhầm. Từ nào cũng kết thúc theo các phím còn lại (D32, ý "Phím của chữ bị xoá"). Kết quả khi trang bận nằm ở mục 5.1 và 5.2.

**Chữ viết tắt và giá tiền có đ, ngày 26/12/2026.** Ca `abbreviations` của `regression.sh` (D31, D26) gõ một câu có "50.000đ", "VPĐKĐĐ", "ATLĐ", "GDĐT", "HDD" và "SĐT". Ca này đúng 5/5 ô ở TextEdit 1.21, Safari 27.3, Chrome 159.0.8154.113, VS Code 1.151.1 và Zed 1.33.0, và đúng 3/3 lượt ở Chrome khi trang bận (`--busy 300:1000`). Điều kiện là 80 ± 30 ms, bản Release `61a5113`, macOS 27.3, máy M3 Max. Ở TextEdit, macOS tự sửa "thêm" thành "thèm" (mục 6.1).

**Từ vừa gõ đổi mà không qua phím nào, ngày 29/12/2026.** Script gõ "chào em " và một từ, để từ đó bị hoàn tác hay bị chọn, rồi gõ `s `. Chữ cần ra là "chào em s ". Phép đo chạy ở TextEdit 1.21 trên máy M3 Max, macOS 27.3, Telex, 80 ± 30 ms, nghỉ 3,5 giây trước phím `s`, hai lượt mỗi ô.

| Từ vừa gõ đổi thế nào | Release `4a9ddc20`, chưa có luật về loại ô (D11, ý "App trả lời chậm") | Release `fe408af9` |
|---|---|---|
| Edit > Undo Typing bấm bằng chuột xoá cả từ `khong` | 2/2 | 2/2 |
| Một chương trình khác chọn cả từ `hoc` qua Accessibility | 0/2, ra "chào eóc " | 2/2 |

**Phím tắt ⌘ rồi gõ tiếp, ngày 20/12/2026.** Các ca `select-all` (`Hoom nay trowif ddepj{cmd+a}Chucs muwngf `), `select-all-mid-word` (`Banj thaatj gioi{cmd+a}Chucs muwngf `), `undo-redo`, `undo-type` và `undo-type-run` của `regression.sh` chạy trên máy M3 Max, chế độ Telex. Dấu có cách giữ chữ tới bản sao ⌘ (D11 ý "Bản sao phím bổ trợ").

- Ở TextEdit, Notes, Safari và VS Code (tệp), năm ca đúng ở 80 ± 30, 30 và 10 ms (bản Release `7429492`, macOS 27.2.1, một lượt mỗi nhịp), trừ `undo-redo` ở Notes, là cách Notes làm lại chữ (mục 5.8). TextEdit đúng lại 6/6 ô `select-all` và `undo-redo` ở 80 ± 30 và 10 ms với bản Debug `21ea67e` (macOS 27.3).
- Ở TextEdit và Notes, ⌘A là phím tắt của menu nên bộ gõ không thấy nó. Dấu chỉ ra đúng vì dựng lại từ trong loạt phím dồn khi câu trả lời được chứng minh là mới (D11, ý "Dựng lại khi lệch"); nếu không, bộ đệm còn từ cuối của câu cũ và chữ ra "Chucs mừng".
- Ở Chrome 159.0.8154.112 khi trang rảnh, `select-all`, `select-all-mid-word` và `undo-redo` đúng 12/12 ô ở 80 ± 30 và 10 ms (bản Debug `21ea67e`, macOS 27.3, hai lượt mỗi ô). Ca `undo-redo` ở 10 ms sai 6/6 lượt ở bản `9faad69` ("Hôm nay trời đẹpáqua"), và chưa tái hiện sau 4 lượt ở 10 ms (bản `3b5d408` và `21ea67e`). Khi trang bận, kết quả ở mục 5.2.
- Ở Safari, WebStorm, Terminal, VS Code (tệp) và Grok Build, `select-all` đúng 1/1 mỗi app (bản Debug `21ea67e`). Chrome, VS Code và Grok Build đưa bộ gõ bản sao của mỗi sự kiện phím bổ trợ, nên cách giữ chữ chạy ở ba app này. Safari, WebStorm, Terminal và TextEdit không gửi bản sao, nên Dấu không giữ chữ ở đó.
- Ở Chrome, lần hỏi `selectedRange` khi nhả ⌘ (D11, ý "Sau phím tắt") còn ở 1/12 ô khi trang rảnh, sau phím tắt mà bộ gõ đã thấy; lần hỏi đó trả đúng vị trí đang theo dõi và không làm sai ô nào. Bản sao ⌘ nhả không tới lần hỏi này.
- Ở Chrome và VS Code, Telex của Apple ra "Hôm nay trời đẹpChúc mừng" ở `select-all`: ⌘A không có tác dụng khi ô có chữ đánh dấu ([`ChromeShortcutOrder.md`](research/ChromeShortcutOrder.md) mục 1.5).
- Câu "Ddiaj chir address ⌫⌫⌫⌫⌫⌫⌫e⌫ddress nayf " gõ vào TextEdit bằng `run.sh` ra đúng ở 80 ms và ở 10 ms (bản Release `ba63c5e`).

Cơ chế ở Chrome, đọc từ mã nguồn Chromium: Blink không gán ⌘A, ⌘Z, ⌘⇧Z, nên trình duyệt chỉ gửi lệnh SelectAll, Undo hay Redo cho trang khi trang đã trả phím tắt về, và chữ bộ gõ chèn trước lúc đó tới trang trước lệnh. Bản sao ⌘ nhả tới bộ gõ sau lúc lệnh đã gửi, nên Dấu giữ chữ tới bản sao đó ([`ChromeShortcutOrder.md`](research/ChromeShortcutOrder.md) mục 1 và 4; các cách sửa đã đo và bị loại ở mục 3 của tài liệu đó).

Khi trang bận (`--busy 300:1000`), các lỗi của Safari và Chrome ghi ở mục 5.1 và 5.2.

### 5.1 Safari

Safari gõ đúng khi trang rảnh, ở mọi nhịp từ 30 ms xuống 1 ms (Safari 27.2) và ở mọi ca của bộ hồi quy (Safari 27.3; đầu mục 5). Khi trang bận, Safari gõ đúng ở nhịp người gõ nhanh, ở 10 ms và ở ca ⌫ rồi phím dấu. Khi trang bận, ca mũi tên rồi thêm dấu cũng đúng, vì Dấu chờ tới khi trang áp cả loạt phím ← (đoạn "Bộ hồi quy khi trang bận"). Ngay sau khi Safari mở, hai phím đầu có thể tới trang ngược thứ tự, nhưng Telex của Apple cũng gặp ca này. Gạch chân đúng. Safari không có nhãn "Đề xuất".

WebKit giữ các phím đi thẳng trong hàng, còn lần thay của bộ gõ tới trang trước các phím đó; vì vậy Dấu tự chèn ký tự (N3). Cơ chế và các hướng đã xét nằm ở [`LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 5. Lý do Dấu tự chèn cho mọi app, để ⌫ đi thẳng và chờ ⌫ chưa áp nằm ở N3 (ý 2 và đoạn "Vì sao Dấu tự chèn ký tự").

#### Trang rảnh

- Lệnh đo là `scripts/selftest/typing/run.sh` với chuỗi `edit` hoặc `std` lấy từ `scripts/selftest/load/run.sh --text edit|std --print keys|expect`. "Trang bận, nhịp người gõ nhanh" là `--busy 300:1000 --delay 40 --jitter 20 --word-pause 150`, còn "trang bận 10 ms" là `--busy 300:1000 --delay 10`.
- `selectedRange` của Safari là 622 / 1.057 µs. `mismatch` là 0.
- Thang nhịp ngày 13/12/2026 nằm ở đầu mục 5.
- Gạch chân khi gửi cả chuỗi `std` một lần (`--underline`) đúng 2/2 và dấu cách không dời chỗ. Lượt này đo ngày 22/11/2026 trên máy M3 Max, macOS 27.2.x, Safari 27.2, với bản Debug có thay đổi tự chèn.

#### Safari vừa mở

- Đo ngày 06/12/2026 trên máy M3 Max, macOS 27.2.1, Safari 27.2, bản Debug của `0c44efd`. Mỗi lượt thoát Safari rồi mở lại, rồi gõ "Chieeuf nay anh " ở 50 ms.
  - Qua `scripts/selftest/typing/run.sh`, Dấu hỏng 1/4 lượt có kết quả và ra "hCieeuf".
  - Trên trang ghi sự kiện của ô (`scripts/research/safari-first-keys/run.sh`), Dấu hỏng 3/12. Ở cả ba lượt, trang nhận chữ "h" trước chữ "C". Con trỏ không lùi. Bản Release `b712a57` qua cùng script hỏng 1/3.
  - Telex của Apple qua `typing/run.sh --source com.apple.inputmethod.VietnameseIM.VietnameseTelex` hỏng 2/12, cũng ra "hCieeuf".
- Ở mọi lượt hỏng của Dấu, hai phím đầu tới bộ gõ cách nhau dưới 1 ms (0,12–0,95 ms), vì phím đầu bị giữ lại. Ở mọi lượt đạt, khoảng cách đó từ 5 ms trở lên. Bài tải nặng của D42 ngày 06/12/2026 cũng gặp ca này một lần, ở ô Safari đầu tiên. Lượt chạy lại khi Safari đã mở sẵn đúng ở mọi ô.
- Khi Safari đã chạy sẵn, phím dồn dưới 1 ms không đảo thứ tự: từ đầu đúng 6/6 lượt ở 1 ms cùng ngày. Cơ chế và lần đọc mã WebKit nằm ở [`LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 5.5.

#### Trang bận và ⌫

Khi trang bận, ⌫ rồi phím dấu gõ đúng ở Safari. Theo D32 (Backspace), ⌫ xoá chữ cùng mọi dấu trên chữ đó và luôn đi thẳng tới app. Phím đến ngay sau ⌫ chờ ⌫ áp, với hạn 20 ms (N3, ý "Ngoại lệ sau ⌫ chưa áp" và đoạn "Vì sao ngoại lệ sau ⌫ chưa áp"; hằng số nằm trong `InPlaceComposer`).

- Luật ⌫ của D32 đo ngày 30/11/2026 trên máy M3 Max, macOS 27.2.1, với bản Debug dựng từ `e6518d8` kèm luật đó. Ô `hoaf⌫ ` (`--keys "hoaf⌫ " --expect "ho "`, 30 ms) ra "ho" ở cả Safari và Chrome. Chuỗi `edit` khi trang bận, nhịp người gõ nhanh, đúng 3/3 ở Safari và 3/3 ở Chrome. Đoạn sáu lần sửa bằng ⌫ ([`CompetitorComparison.md`](research/CompetitorComparison.md) mục 4.2) ra đúng chữ của luật ở cả hai app, 1/1 mỗi app.
- Chờ ⌫ chưa áp đo ngày 22/11/2026 trên máy M3 Max, với bản Debug có phần chờ. Lệnh như ở đoạn "Trang rảnh", thêm `--out <dir>`. Thời gian chờ đọc từ các trường `bksp`, `bksp_asks` và `bksp_wait_ns` trong log perf của bản Debug.
  - Ở Safari, lần hỏi `selectedRange` đầu tiên bị chặn tới khi trang rảnh (`sel_ns` khoảng 195 ms ở phím đầu khi trang bận). Sau đó ⌫ áp trong khoảng 3 ms. Cả 5 lần chờ ở Safari đều thấy ⌫ áp, mỗi lần 3 ms.
  - Ô trang bận 10 ms, "khoong⌫g", đúng 3/3, với 3 lần chờ đều áp. Nếu không chờ, ô này sai: bản Release cùng commit, không có phần chờ, ra "khôngg kó" hay "khôngg khó" ở 2/3 lượt cùng ngày.
  - Ô trang bận, nhịp người gõ nhanh, đúng 3/3 và không lần chờ nào bật.
  - Ở Chrome, mỗi lần chờ hết hạn sau 21–22 ms và chữ không đổi. Câu trả lời của Chrome không đổi trong lúc bộ gõ chờ, vì bộ đệm của Chrome không cập nhật khi bộ gõ đang chặn. Hạn dài hơn không giúp: với hạn 0,3 s, mọi lần chờ ở Chrome hết hạn sau 402–414 ms, và các phím dồn lại sau lúc đứng làm sai chữ ở từ khác.
- Câu `edit` có "Hoc ⌫j" khi trang bận 10 ms đúng 2/2 (23/11/2026, máy M1 Pro, macOS 27.2.1, Safari 27.2, bản Release của bản sửa "Hocj").
- Ca `slip-backspace` khi trang bận (`--busy 300:1000`, 80 ± 30 ms) ra đúng cả năm từ ở một lượt, trên Safari 27.3, cùng ngày và máy với đoạn "Gõ nhầm rồi ⌫" ở đầu mục 5, với bản Release của `7b55b69`.

#### Bộ hồi quy khi trang bận

- Ngày 29/12/2026, bộ hồi quy chạy khi trang bận trên máy M3 Max, macOS 27.3, Safari 27.3 (`regression.sh --apps safari --busy 300:1000`, 80 ± 30 ms, một lượt mỗi ca). Bản Release `fe408af9` đúng 17/17 ca. Các ca có lượt sai ở lần đo khác ghi ở các ý dưới.
- Ca `arrow-edit` (`Tooi yeeu Ha Nooij←←←←f`) đúng 5/5 lượt khi trang bận và 1/1 khi trang rảnh. Đo ngày 20/12/2026 trên máy M3 Max, macOS 27.3, Telex, bản Debug của `c0cf1df`, Safari 27.3 (`regression.sh --cases arrow-edit --apps safari --busy 300:1000 --runs 5`). Hàng phím của WebKit gửi trang mỗi lần một phím, nên câu trả lời đầu sau loạt ← có thể chỉ có vài phím đầu của loạt. Dấu chờ tới khi câu trả lời là vị trí cuối loạt (N3, ý "Ngoại lệ sau phím di chuyển chưa áp"); ở mỗi lượt, phím `f` chờ một lần, từ 2,4 đến 6,5 ms. Đối chứng là bản Debug của `ac5f876`, chỉ chờ sau đúng một phím di chuyển: cùng ô sai 2/3 lượt ("Tôi yêu Haf Nội", "Tôi yêu Ha Nồi"), với câu trả lời đầu của `f` là 13 hay 12 thay vì 10.
- Ca `restore-return-slip` (`Quans Sunrisr⌫e↩Raats ngon `) có lượt ra "Quán Sunrise⏎Raats ngon". Đo ngày 27/12/2026 trên máy M3 Max, macOS 27.3, Safari 27.3 (`regression.sh --cases undo-redo,restore-return-slip --apps safari --busy 300:1000 --runs 3`): bản Release `4a9ddc20` sai 3/3 lượt, bản Debug của `01ea707c` sai 1/3. Ở lượt sai, phím "R" tới cùng mili giây với Return, khi trang vừa hết bận. Return còn chờ trong hàng phím của WebKit, nên lần đọc của D20 ở phím "R" thấy "Sunrise" đứng ngay trước con trỏ (vị trí 12, ở lượt đúng là 13). Dấu nối "R" vào từ đó và để nguyên các phím sau.
- Ca `undo-redo` (`Hoom nay trowif ddepj{cmd+z}{cmd+shift+z} quas `) đúng 3/3 lượt với mỗi bản ở cùng lần đo. Một lượt khác cùng ngày, với bản Release `01ea707c`, ra "Hôm nay trời đ quá"; bản Release không ghi từng phím nên chưa rõ cơ chế.
- Ca `undo-type` (`Hoom nay ddepj{cmd+z} quas `) có lượt ra "Hôm nay  quá ", vì ⌘Z của Safari khi trang bận xoá cả "đẹp" thay vì chỉ phần vừa thay. Ở mọi lượt, Dấu thay đúng vị trí Safari trả. Neo sau phím tắt không đổi tần suất: trong 15 cặp lượt xen kẽ, bản Debug `cb9ad63` ra như vậy 3 lần, còn bản Debug có neo ra 4 lần.

### 5.2 Chrome, Edge, Firefox, Brave, Vivaldi, Zen

Chrome gõ đúng ở phần lớn ô đã đo, khi trang rảnh lẫn khi trang bận, kể cả trong trình soạn thảo TipTap. Còn hai lỗi. Ở 1 ms khi trang rảnh, bản Release có lượt thay nhầm chữ ở đầu câu. Khi trang bận 600:1000 trở lên, ca ⌘A rồi gõ đè có lượt sai ở từ đang gõ hay từ sau nó. Cả hai chỉ gặp ở điều kiện dựng ra và là lỗi mức 3 của D13 (mục 6.11). Edge, Firefox, Brave, Vivaldi và Zen gõ đúng ở mọi ô đã đo. Không trình duyệt nào mang nhãn "Đề xuất".

Cơ chế Chrome trả lời chậm, phép chứng minh app chậm và các bản sửa nằm ở [`LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 1 và 3. [`Architecture.md`](Architecture.md) mục "App trả lời chậm" cũng tả cơ chế đó.

#### Chrome khi trang rảnh

- **Bấm chuột rồi sửa chữ đúng 13/13 câu ở Chrome và 13/13 ở Firefox.** Đo ngày 30/12/2026, máy M3 Max, macOS 27.3, Chrome 159.0.8154.113, Firefox 162.0.2, bản Release `26153d99`, 90 ± 25 ms một phím, mỗi câu một lượt, một ô `textarea` và một ô `contenteditable`. Các câu gồm bấm lại vào một từ để thêm dấu ("Các con chuc mẹ vui", bấm sau "chuc", "s"), xoá chữ dư ở chỗ vừa bấm, chèn một từ, chọn từ cuối rồi xoá hay gõ đè, và lấy lại một Return bằng ⌫. Chrome không báo cú bấm cho bộ gõ, nên Dấu đếm cú bấm của macOS (D11, ý "Cú bấm không báo"). Cùng điều kiện, bản `5abd741f` chưa đếm cú bấm sai cả 3 câu có bấm chuột đã gõ ở Chrome: "Các con chuc mẹ vui" ra "Cacs con chúi mẹ vui".
- Gạch chân đúng ở Chrome, Edge và Firefox khi gửi phím không nghỉ qua System Events (mục 4.2).
- `selectedRange` của Chrome là 415 / 694, của Edge là 369 / 6.828 và của Firefox là 265 / 1.174 µs.
- Thang nhịp ngày 13/12/2026 nằm ở đầu mục 5. Ở 1 ms, Chrome chưa đúng ổn định. Bản Debug `9c3553a` đúng 2/3. Ở nhóm 10 lượt mỗi bản cùng ngày, bản Release `5e4b222` sai 2/10, bản Debug tắt log sai 0/10 và bản Debug bật log sai 0/10. Số lượt này chưa đủ để nói các bản khác nhau. Lượt sai thay nhầm chữ ở đầu câu, cùng dạng với lượt sai đã chẩn đoán ở [`ChromeStaleAnswerPastEditLimit.md`](research/ChromeStaleAnswerPastEditLimit.md). Cơ chế chưa kiểm trên các lượt sai này, vì không lượt nào có log.
- Ca mũi tên rồi thêm dấu (`arrow-edit` của bộ hồi quy) đúng khi trang rảnh (26/12/2026, đầu mục 5).
- Chữ ngay sau Return trong TipTap (ca `return` của bộ hồi quy, `Hoom nay vui lawms↩Chucs muwngf `) ra "Hôm nay vui lắm", xuống dòng, rồi "Chúc mừng " (26/12/2026, đầu mục 5).

#### Chrome khi trang bận

- **Từ đầu tiên sau khi chuyển về Chrome sai khi trang đứng yên hơn một giây.** Đo ngày 30/12/2026, máy M3 Max, macOS 27.3, Chrome 159.0.8154.113, Telex, 80 ± 30 ms, bằng `run.sh --apps chrome --word-pause 250 --busy <độ bận>`. Bản đo là Release `e45bb58` và Release `v0.1.0-beta.7`.

  | Phím | Trang | `e45bb58` | `v0.1.0-beta.7` |
  |---|---|---|---|
  | `Em mong{appswitch} dduwowcj nghir ` | 1200:3600 | 0/3, ra "Em mongđduwowcj nghỉ" | 0/3, ra "Em mong đuwowcj nghỉ" |
  | cùng câu | 300:1000 | 3/3 | 3/3 |
  | cùng câu | rảnh | 2/2 | chưa đo |
  | `Hoom nay banj{appswitch} ddax vui ` | 1200:3600 | 3/3 | chưa đo |

  Một lượt trên bản Debug của cùng mã ở 1200:3600 ra "Em mong đuwowcj nghỉ". Log cho thấy phím thay chữ thứ hai của từ nhận câu trả lời thiếu ba thao tác và phép chứng minh không qua (`reject=typed`), cùng cơ chế với Firefox ([`LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 3.5). Vì sao bản Release mất cả dấu cách đứng trước từ thì chưa rõ, vì bản đó không ghi log từng phím.
- Câu có "một" ở từ thứ ba của văn bản đo ngày 23/11/2026 trên máy M3 Max, Chrome 158.0.8127.37, với bản Debug lấy vị trí neo đầu tiên làm một mốc như câu trả lời đúng lúc ([`LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 3.3). Khi trang bận, Chrome đúng 6/6 ở nhịp người gõ nhanh và 3/3 ở 10 ms. Nếu không có mốc đó, "một" ra "mọot". Telex của Apple trong cùng điều kiện ra đúng chữ của nó ("mêting", "Hocj"). Thời gian phím có thay chữ ở Chrome có p50 0,77 ms và p99 1,8 ms.
- Lần đọc của D20 sau ⌫ khi Chrome trả lời chậm đo ngày 23/11/2026 trên máy M1 Pro, macOS 27.2.1, Chrome 157.0.8103.79, với tải trung bình 1 phút 10–35. Câu `edit` gõ ở 10 ms khi trang bận (`--busy 300:1000`). Bản Debug của bản sửa đúng 10/10. Bản Release trước bản sửa, chạy xen kẽ, đúng 1/4, và ba lượt sai đều ra "Hocj tiếng".
  - Ở 2 trong 10 lượt, lần đọc của D20 trả vị trí chậm 6 và 7 thao tác. Dấu chứng minh được các câu trả lời đó ở dạng bộ đệm Chromium và từ được gieo. Ở 8 lượt còn lại, vị trí trả trùng vị trí Dấu theo dõi.
- Câu `edit` có "Hoc ⌫j" đo ngày 23/11/2026 trên máy M1 Pro, macOS 27.2.1, với bản Release của bản sửa "Hocj", Chrome 157.0.8103.79, Edge 157.0.4341.60 và Firefox 160.0.1. Khi trang bận (`--busy 300:1000`), Chrome đúng 3/3 ở 10 ms, 2/2 ở 5 ms và 2/2 ở 10 ms khi máy thêm 8 tiến trình chiếm CPU. Edge đúng 2/2 ở 10 ms. Firefox đúng 3/3 ở 10 ms và 1/1 ở nhịp người gõ nhanh. Khi trang rảnh ở 10 ms, Firefox đúng 1/1. Ô `tiptap` 10 ms đúng 1/1.
- Câu `edit` khi trang bận 10 ms đúng 2/2 với Chrome 158.0.8127.88 (01/12/2026, máy M1 Pro, macOS 27.2.1, bản Debug có bản sửa cho câu trả lời là vùng thay còn chọn của [`MonacoInput.md`](research/MonacoInput.md) mục 6.7). Không lượt nào gặp câu trả lời là vùng thay còn chọn.
- Luật ⌫ của D32 và chuỗi `edit` khi trang bận, nhịp người gõ nhanh, đo ở Chrome ngày 30/11/2026 (mục 5.1, đoạn "Trang bận và ⌫"). Chờ ⌫ chưa áp của N3 hết hạn sau 21–22 ms ở Chrome và không đổi chữ (cùng đoạn).
- Ba ca `slip-backspace`, `slip-inside` và `english-marks` khi trang bận (`--busy 300:1000`, 80 ± 30 ms) đúng 3/3 lượt mỗi ca, tức cả 69 từ, trên Chrome 159.0.8154.113, cùng ngày, máy và bản với đoạn "Gõ nhầm rồi ⌫" ở đầu mục 5. Kết quả đó dựa vào hai luật của D11 (ý "⌫ trong từ" và "Từ đã hết hợp lệ"). Bản Debug của `36fb0ce`, chưa có hai luật này, ra sai 9 trong 40 từ ở tám lượt `slip-backspace`, và log cho thấy ba cơ chế.
  - Bốn từ ("sẻver", "buà", "thưở" hai lần): ở phím kết thúc từ, câu trả lời của Chrome chỉ thiếu ⌫. Phím kế tiếp, sau đó 314–359 ms, đã thấy ⌫ được áp.
  - Ba từ ("ươrk"): ở phím ngay sau ⌫, câu trả lời thiếu bốn thao tác và vẫn là vị trí của phím ngay trước ⌫.
  - Hai từ ("sẻver"): không do ⌫. Ở chữ "e" thứ hai, phép kiểm từ đã hết hợp lệ dựng lại từ từ chữ cũ của Chrome, nên D4 không còn phím để khôi phục.
- Ở thanh địa chỉ của Chrome 159.0.8154.113, "gi", ⌫, "f" và dấu cách ra "gì" (1/1): ⌫ chỉ xoá gợi ý mà Chrome chọn sẵn sau từ, nên từ giữ nguyên (D11, ý "⌫ trong từ"). Đo ngày 26/12/2026 trên máy M3 Max, macOS 27.3, Telex, 120 ± 20 ms, bản Release của `7d1912c`.
- Ca ⌘A rồi gõ đè khi trang bận đo ngày 20/12/2026 trên máy M3 Max, macOS 27.3, Chrome 159.0.8154.112, 80 ± 30 ms, ba lượt mỗi ô (`regression.sh --cases select-all,select-all-mid-word,undo-redo --apps chrome --runs 3 --busy <độ bận>`). Bản Debug `21ea67e` và `42c7290` có cách giữ chữ tới bản sao ⌘; hai bản chỉ khác nhau ở cách nhận lần nhấn ⌘ của ⌘⇧Z. Đối chứng là bản Release `3b5d408`, chưa có cách giữ chữ, chạy xen ở cùng giờ.

  | Ca, độ bận | `3b5d408` | Bản giữ chữ |
  |---|---|---|
  | `select-all`, 900:1000 | 0/3: "cs mừng", " ưungf", "s mừng" | 0/6: "Chúc mưngf" năm lượt, "Chúư mùng" |
  | `select-all-mid-word`, 900:1000 | 0/3: "ưngf", "Chucs mừng", "húc mừng" | 5/6: lượt sai "Chucs mừng" |
  | `undo-redo`, 900:1000 | 3/3 | 6/6 |
  | `select-all`, 600:1000 | chưa đo | 2/3: lượt sai "Chucs mừng" |
  | `select-all`, 300:1000 | chưa đo | 3/3 |

  - Với cách giữ chữ, phần đầu từ sau ⌘A không còn mất: chữ gõ trong lúc trang chưa trả ⌘A được giữ rồi chèn sau lệnh. Từ còn sai vì sau phím tắt Dấu chỉ cho câu trả lời chậm tối đa hai thao tác so với vị trí neo (D11 ý "Sau phím tắt"), còn trang bận 900:1000 chậm tới bốn thao tác (`reject=limit` ở phím dấu bị bỏ). Lượt sai của `select-all-mid-word` và của `select-all` ở 600:1000 không có lần giữ nào, nên giới hạn đó không do cách giữ chữ.
  - Ở bản `3b5d408`, chữ mất là phần đầu từ ("C", "Ch", "Chu"): Chrome áp ⌘A sau khi đã chèn vài chữ gõ sau nó, rồi phím kế tiếp gõ đè vùng chọn ([`ChromeShortcutOrder.md`](research/ChromeShortcutOrder.md) mục 2).
  - Telex của Apple ra "Hôm nay trời đẹpChúc mừng": chữ cũ còn nguyên vì ⌘A không có tác dụng khi ô có chữ đánh dấu.
- Ngày 29/12/2026, trên máy M3 Max, macOS 27.3, với bản Release `fe408af9`, Chrome 159.0.8154.113 và Firefox 162.0.2 khi trang bận cho kết quả sau. Cách Dấu nhận ra câu trả lời chậm ở ba kiểu gõ cuối nằm ở [`LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 1.2 và 4.

  | Kiểu gõ | Trang bận | Chrome | Firefox |
  |---|---|---|---|
  | Bộ hồi quy (`regression.sh`), 80 ± 30 ms, một lượt mỗi ca | 300:1000 | 17/17 ca | 12/13 ca, sai ca `app-switch` |
  | Ca `app-switch` gõ lại, 80 ± 30 ms, nghỉ thêm 250 ms sau mỗi từ | 300:1000 | chưa gõ lại | 24/24 lượt |
  | Cùng ca | trang rảnh | chưa gõ lại | 20/20 lượt |
  | Cùng ca | 1800:3600 | chưa gõ | 0/4 lượt |
  | 30 từ tiếng Anh mỗi lượt, 80 ± 30 ms, nghỉ thêm 250 ms sau mỗi từ | 300:1000 | 120/120 từ | 120/120 từ |
  | Lùi qua dấu cách để thêm hay đổi dấu ("hoc ⌫j"), bảy chỗ mỗi lượt, 80 ± 30 ms | 300:1000 | 4/4 lượt | 4/4 lượt |
  | Cùng câu, 120 ± 30 ms, nghỉ 320 ms trước mỗi ⌫ | 1000:2200 | 2/2 lượt | 7/13 lượt |

  - Trong các lượt Firefox của hai câu dưới đây, 48 lượt gõ bằng bản Debug của `67c7920` (cùng mã sản phẩm với `fe408af9`) có thêm phần ghi mọi câu trả lời của app; ba loại lượt của ca `app-switch` và câu lùi qua dấu cách gõ xen kẽ nhau. Trong 48 lượt đó, Firefox trả vị trí đúng lúc 427 lần và trả chữ cũ 65 lần, không lần nào thiếu vị trí. Phát lại đúng các câu trả lời đó qua mã của `388ccc80` và của `v0.1.0-beta.7` thì mọi lần sửa chữ trùng với lượt gõ thật, kể cả ở sáu lượt sai.
  - Ca `app-switch` (`Hoom nay{appswitch} trowif ddepj{appswitch} quas `) sai cả bốn lượt khi trang dừng 1,8 giây, đều ra "Hôm này đẹá  quai tro". Sau khi trở lại, câu trả lời ở dấu cách đúng lúc, còn ở dấu đầu tiên của từ Firefox trả chữ cũ bốn thao tác. Dấu không tin chữ đó là chữ cũ và thay ngay ở vị trí ấy, nên dấu vào chữ cuối của từ đứng trước ("đẹp" thành "đẹá"). Cơ chế nằm ở [`LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 3.5. Khi trang dừng 300 ms mỗi giây, câu trả lời đó thiếu nhiều nhất hai thao tác trong 36 lần có log và chữ ra đúng.
  - Ca đó còn sai một lượt ở 300:1000 trong bộ hồi quy, ra "Hôm nay trời đẹp qá a", bằng bản Release nên không có log (D8). Chữ này khác chữ sai ở trên và chưa tái hiện sau 24 lượt cùng điều kiện. Trên ô giả, "qá a" chỉ ra khi câu trả lời ở dấu cách không có hoặc cũ từ hai thao tác trở lên, trong khi ở 84 lần trở lại Firefox có log, câu trả lời đó luôn đúng lúc. Cơ chế chưa rõ.
  - Khi trang dừng một giây, cả sáu lượt sai của Firefox đều ở "boonf ⌫s muaf": "bốn mùa" ra "bố mùa n" (hai lượt) hay "bó mùa n" (bốn lượt). Ở hai lượt sai có log, phím "s" nhận chữ cũ năm thao tác, trong khi lần đọc này chỉ nhận chữ cũ tới hai thao tác ([`LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 1.2). Bản Release `388ccc80` sai 4 trong 5 lượt ở cùng câu: hai lượt ở cùng chỗ ("bố mùa n") và hai lượt ở "maif ⌫s aams" ("má ấm bốn mùa i").
- Bộ hồi quy khi trang bận chạy ngày 13/12/2026 trên máy M3 Max, macOS 27.2.1, Chrome 158.0.8127.109 và Safari 27.2, với bản Release của `5c52b8b` (`regression.sh --all --busy 300:1000`). Kết quả của Safari nằm ở mục 5.1. Ca ⌘A rồi gõ đè ở Chrome đo lại ngày 20/12/2026 (ý trên).
  - Ca `undo-redo` (⌘Z, ⌘⇧Z, rồi gõ " quas") đúng 11/11 lượt với bản Debug có neo của D11 ý "Sau phím tắt": Dấu neo vị trí theo dõi tại câu trả lời ở dấu cách. Ở một lượt, Chrome trả 18 trong khi chữ thật dài 20, và phép chứng minh app chậm vẫn thay đúng chỗ. Nếu không neo, Dấu không theo dõi vị trí con trỏ sau ⌘Z ⌘⇧Z, nên câu trả lời 18 ở phím `s` làm Dấu thay "q" thành "á" ("Hôm nay trời đẹp qáa "; bản Release `5c52b8b` sai 1 trong 7 lượt).
  - Ca `undo-type` (⌘Z rồi gõ tiếp) đúng 11/11 lượt với bản có neo. Bản không neo có lượt ra "Hôm nay đẹpquá ", mất dấu cách (3 trong 12 lượt). Log không đủ để biết neo có liên quan tới chỗ khác nhau này hay không.

#### Edge, Firefox, Brave, Vivaldi và Zen

- Edge đúng ở 5 ms, 20 ms và 20 ms khi trang bận (28/11/2026, máy M3 Max, Edge 158.0.4370.45, bản phát hành 0.0.1 (7510)).
- Firefox 161.0 đo ngày 03/12/2026 trên máy M1 Pro, macOS 27.2.1, với bản Debug của `b845cb8`, ba lượt mỗi ô. Luật thử của [`UnseenEdits.md`](research/UnseenEdits.md) mục 3 tắt trong lượt này. Câu `std` ở 120 ms khi trang bận (`--busy 300:1000`) đúng 3/3. Cùng câu có ⌫ ở từ thứ hai đúng 3/3. Câu `std` khi trang rảnh ở 80 ± 30 ms, nghỉ 250 ms sau dấu cách, đúng 3/3. Khi trang rảnh, một lượt có 3 phím mà Firefox trả lời chậm (kind `late`), nên Firefox có lúc chậm cả ở nhịp người trên trang rảnh. Phép chứng minh app chậm xử lý đúng các phím đó.
- Ngày 12/12/2026, trên máy M3 Max với bản Debug, Edge 158.0.4370.61 và Firefox 162.0 đúng 1/1 với câu mẫu mặc định và 1/1 với câu Return sau từ khôi phục (mục 5.13).
- Brave, Vivaldi và Zen đo ngày 15/12/2026 trên máy M3 Max, macOS 27.2.1, với bản Release của `3e12d4f`, chế độ Telex, 80 ± 30 ms và một lượt mỗi ô (`regression.sh --apps brave,vivaldi,zen`). Mỗi trình duyệt đúng 11/11 ca áp dụng, kể cả ca `arrow-edit`. Ca hoàn tác rồi gõ tiếp chỉ chạy ở app đã biết chữ mà lần hoàn tác để lại. Ô `zen` nạp trang thử trong cửa sổ chính của Zen; lý do ghi ở `open_zen_tab` trong `scripts/selftest/typing/run.sh`.

### 5.3 VS Code

VS Code gõ đúng ở mọi nhịp từ 30 ms xuống 1 ms ngày 13/12/2026, khi máy rảnh lẫn khi cả máy chịu tải, và đúng mọi ca của bộ hồi quy ngày 26/12/2026 (VS Code 1.151.1; đầu mục 5). Câu `edit` có "Hoc ⌫j", nên các lượt này kiểm cả ⌫ (D32) lẫn thêm dấu cho từ đã gõ (D20). Gạch chân đúng khi gửi phím không nghỉ qua System Events (mục 4.2). VS Code không có nhãn "Đề xuất". Terminal tích hợp (xterm.js) bỏ qua vùng thay, nên thay tại chỗ ở đó sai (D43 (Ô bỏ qua vùng thay chữ); mục 6.8). VS Code khi app bận chưa đo.

Trình soạn thảo của VS Code nhận chữ qua EditContext, nên kiểu vị trí không đi theo chế độ hỗ trợ trình đọc màn hình như ở Grok Build ([`MonacoInput.md`](research/MonacoInput.md) mục 1).

- Các lượt ngày 13/12/2026 đo VS Code 1.150.0 trên máy M3 Max, với bản Release `5e4b222`, bản Debug tắt log và bản Debug bật log, ba lượt mỗi nhịp mỗi bản.
- Ô `vscodefile` với câu `edit` ở 10 ms đúng 1/1 (23/11/2026, máy M1 Pro, macOS 27.2.1, bản Release của bản sửa "Hocj").
- Ở 120 ms, ⌫ và thêm dấu cho từ đã gõ đều đúng. `selectedRange` là 230 / 885 µs.

### 5.4 Grok Build

Ở khung agent và ô nhập Agents của Grok Build, Dấu gõ đúng ở nhịp gõ thật, trừ hai lỗi: khi trang bị dừng, và khi gõ nhanh ngay sau ⌘L vào ô chat có sẵn chữ hay phần đính kèm (các lượt đo ở dưới). Trình soạn thảo gõ đúng ở nhịp gõ thật, với cả cài đặt `editor.accessibilitySupport` là `on` lẫn mặc định `auto` (05/12/2026, Grok Build 3.33.23). Ở đầu một tệp trống, trước Return đầu tiên từ khi Dấu khởi động, " as ", "(ddaay ", "\"oo " và ⌘S rồi " as " ra " á ", "(đây )", "\"ô " và " á " (đúng 1/1 mỗi câu; dấu ")" có trong ô mà lượt gõ không gửi; 23/12/2026, máy M1 Pro, Grok Build 3.35.11, Telex, 80 ± 30 ms, cài đặt mặc định `auto`, vì tệp cài đặt không có mục này). Ở câu ⌘S, thanh trạng thái không có mục "Screen Reader Optimized". Kiểu vị trí Grok Build trả đi theo cài đặt đó. Dấu gõ đúng ở cả ba cài đặt đã đo (cơ chế ở [`MonacoInput.md`](research/MonacoInput.md) mục 2 và 5). Khi ô chỉ giữ từ trước con trỏ còn một ca hiếm chưa sửa là thế hoà ở đầu văn bản. Các ô ghi "chưa đo" ở bảng dưới thì chưa đo. Gạch chân mới đo ở terminal tích hợp. Grok Build không có nhãn "Đề xuất".

Grok Build là một app với một bundle ID nhưng có hai kiểu cửa sổ. Cửa sổ Agents mở khi chạy app và có ô nhập ở giữa; cửa sổ này cũng mở được tệp, terminal và trình duyệt ở khung bên. Cửa sổ IDE có giao diện kiểu VS Code, gồm trình soạn thảo và khung agent (mở bằng ⌘L). Ở cửa sổ IDE, ⌘L trong trình soạn thảo đưa con trỏ sang ô chat, kèm phần đính kèm (như `@ghi-chu.md:1`) nằm ngay trong ô khi đang chọn chữ; ⌘L trong ô chat đóng khung agent. Ở cửa sổ Agents, ⌘L từ một tệp không chọn chữ chỉ đưa con trỏ sang ô chat (3.36.4, 24/12/2026). Ngoài app còn Grok Build TUI (lệnh `grok`), chạy trong một app terminal ([tài liệu của Grok Build](https://docs.grok.com/build/agents-window/agent/agents-window)). Tới bản 3.32, app tên là Cursor. Từ bản 3.33, gói app là `Grok Build.app` (cask Homebrew `grok-build-app`), còn bundle ID và tên tiến trình (`Cursor`) không đổi, nên `typing/run.sh` tìm app theo bundle ID.

#### Các ô nhập

Bảng lập ngày 23/12/2026 từ gói Grok Build 3.35.11 và tài liệu của Grok Build. Cột "Dựng bằng" đọc từ mã trong gói; "chưa đọc" là chưa biết ô dựng bằng gì.

| Nhóm ô | Dựng bằng | Đã gõ thử |
|---|---|---|
| Trình soạn thảo ở cửa sổ IDE | Monaco | đúng, trên tệp trống không tên và trên tệp đã có chữ; chưa đo khi có gợi ý mờ của Tab hay khung gợi ý mã |
| Trình soạn thảo mở trong cửa sổ Agents | chưa đọc | đúng, trên tệp `.txt`; tệp Markdown mở ở chế độ xem trước, còn con trỏ nằm ở ô nhập của agent |
| Ô nhập của khung agent (IDE) và của cửa sổ Agents | Lexical ở khung agent (`aislash-editor-input` trong gói); cửa sổ Agents chưa rõ là Lexical hay ProseMirror | có; chưa đo menu `@` và `/`, xuống dòng, Return để gửi |
| Sửa tin đã gửi hay đang chờ, chat phụ (`/side`), ô trả lời câu hỏi của agent, bình luận trên khác biệt | chưa đọc | chưa đo |
| Trình sửa kế hoạch, rule và skill | chưa đọc | chưa đo |
| Ghi chú của Design Mode | chưa rõ | chưa đo |
| Lời commit ở IDE | chưa đọc | đúng |
| Bình luận mã, ô gõ của Debug Console ở IDE | chưa đọc | chưa đo |
| Tìm trong tệp (⌘F), tìm trong dự án (⌘⇧F), mở tệp (⌘P) ở IDE | chưa đọc | đúng |
| Ô thay, bảng lệnh, ô lọc, đổi tên, mô tả pull request, ô trong cài đặt | chưa đọc | chưa đo |
| Terminal tích hợp, kể cả TUI chạy trong đó | xterm.js 6.1.0-beta.304 | thay tại chỗ sai, gạch chân đúng (mục 6.8); chưa đo TUI |
| Trang web trong trình duyệt tích hợp | theo từng trang | chưa đo |

Bảy ô mới đo cùng một điều kiện: 23/12/2026, máy M1 Pro, macOS 27.3.1, Grok Build 3.35.11, bản Debug của mã `7729d04`, Telex, 80 ± 30 ms, cài đặt `auto`. Lệnh là `scripts/selftest/typing/run.sh --apps grokbuildfile,grokbuildagentsfile,grokbuildcommit,grokbuildfind,grokbuildsearch,grokbuildopen,grokbuildterm`.

- Sáu ô ngoài terminal ra đúng "Hôm nay trời đẹp, mình viết code rất vui. " 1/1 khi trang rảnh và 1/1 khi trang bị dừng 300 ms trong mỗi giây (`--busy 300:1000`). Riêng lượt rảnh của ô mở tệp chạy khi chế độ hỗ trợ trình đọc màn hình đang bật.
- Sáu ô đó cũng ra đúng 1/1 câu có ⌫, thêm dấu cho từ đã gõ, đổi dấu, gõ "đ" ở cuối từ và từ tiếng Anh, khi trang bị dừng như trên ("Hoc ⌫j tieengs Vieetj vowis banj thaatj vui, depdj vaf laisj hay, code windows chayj toots. ").
- Khi trang bị dừng, 22 lần đặt dấu nhận câu trả lời khác vị trí Dấu theo dõi và cả 22 lần ra đúng chữ. Khi trang rảnh, không lần nào như vậy ở sáu ô đó. Ô mở tệp không gặp lần nào ở câu thứ hai.
- Ở terminal, thay tại chỗ ra "Hoôom nay troơwiìf dđdepj, minhìnhf vieêets code raâast vui. ". Gạch chân ra đúng 1/1. Telex của Apple cũng đúng trừ từ đầu ("HHooom").

#### Trình soạn thảo

- Với cài đặt `on`, hoặc `off` kèm `editor.experimentalEditContextEnabled`, Grok Build tính vị trí từ đầu văn bản (log ngày 23/11/2026, Grok Build 3.31.15). Với `off` kèm `editor.experimentalEditContextEnabled`, câu `edit` đúng 2/2 ngày đó. Số đo mới nhất với `on` nằm ở ý Grok Build 3.33.23 dưới đây.
- Với cài đặt `off`, ô chỉ giữ từ trước con trỏ. Dấu tính vị trí theo ý "Ô chỉ giữ từ trước con trỏ" của D11. Đo ngày 01/12/2026 trên máy M1 Pro, macOS 27.2.1, Grok Build 3.32.10, với bản Debug có bản sửa cho câu trả lời là vùng thay còn chọn ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7).
  - Câu `edit` ở 5 ms đúng 10/10. Trong cả 10 lượt, Dấu ở hệ ô giữ và nhận ra loại ô ở từ đầu tiên có câu trả lời khác vị trí theo dõi. Không phím nào lệch. Không lượt nào gặp câu trả lời là vùng thay còn chọn (`mid_replace=1`: 0) hay ca "đeeuf".
  - Đối chứng Telex của Apple ở 10 ms (1 lượt) chỉ khác đáp án ở "mêting" và "Hocj", tức D4 và D20 mà nó không có, nên ô đo hợp lệ.
  - Lượt "5 ms" này gửi qua System Events, nên nhịp thật khoảng 23 ms (mục 4.2).
- Với cài đặt `auto` (mặc định), ngày 02/12/2026 trên máy M1 Pro, trình soạn thảo của Grok Build 3.32.24 là ô chỉ giữ từ trước con trỏ. Với bản có sửa của D11 và phím chữ gửi bằng CGEvent chưa mang cờ phím bổ trợ (mục 4.2), câu `edit` sai 1 từ ở 10 ms và sai 13–32 từ ở 5 ms (4/4 lượt). Ở 5 ms, các phím dồn ngay từ đầu văn bản trống, nên Dấu không nhận ra loại ô. Ca 5 ms này cần 200 phím mỗi giây đều đặn từ đầu một văn bản trống, nhịp mà người gõ thật không tạo ra (mục 4.2), nên là lỗi mức 3 (mục 6.11).
- Khi cài đặt là `auto`, một app đặt `AXManualAccessibility` của Grok Build thành true thì chế độ hỗ trợ trình đọc màn hình bật ở các cửa sổ mở sau đó, cho tới khi thuộc tính đó về false (23/12/2026, Grok Build 3.35.11, theo mục "Screen Reader Optimized" trên thanh trạng thái). Điều gì bật chế độ này trên máy người dùng thì chưa rõ. Ở các lượt buổi sáng ngày 17/11/2026 (Grok Build 3.30.14, cài đặt `auto`), Grok Build cũng tính vị trí từ đầu văn bản.
- Grok Build 3.33.23 đo ngày 05/12/2026 trên máy M3 Max, macOS 27.2.1, với bộ gõ bản Release `b712a57` và câu `edit` gửi bằng CGEvent. Với cài đặt `"editor.accessibilitySupport": "on"`, câu đúng 3/3 ở 30 ms và 2/2 ở 20 ms. Với mặc định `auto`, câu cũng đúng 3/3 ở 30 ms và 2/2 ở 20 ms. Bản Release không ghi log theo phím (D8), nên lượt này không cho biết Grok Build trả vị trí theo kiểu nào. Lệnh là `scripts/selftest/typing/run.sh --delay 30 --keys "$(scripts/selftest/load/run.sh --text edit --print keys)" --expect "$(scripts/selftest/load/run.sh --text edit --print expect)" --apps grokbuild`, với `--delay 20` cho nhịp 20 ms.

- Khi trang khựng: Grok Build 3.35.11 đo ngày 23/12/2026 trên máy M1 Pro, macOS 27.3.1, cài đặt `auto`, bản Debug, Telex, 80 ± 30 ms, câu `edit`, tiến trình vẽ trang bị dừng 300 ms trong mỗi giây. Trước bản sửa cho câu trả lời cũ của ô giữ từ ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7), 1/3 lượt sai ("laji" ra "lai"). Với bản sửa, câu đúng 6/6, và 2/2 khi không dừng trang. Các câu trả lời chậm tới 5 thao tác. Mỗi bên quá ít lượt để nói về tỉ lệ; bằng chứng chính là log của bản sửa có câu trả lời ở trạng thái từng gây lỗi và phím đó ra đúng.
- Từ trình soạn thảo sang khung agent bằng ⌘L trong cùng cửa sổ, cùng máy, ngày và nhịp: "ddi-banj moiws vieetj as nhes " đúng 1/1, và 2/2 khi dừng trang. Trong hai lượt dừng trang không phím nào ở khung agent gặp câu trả lời chậm, nên lượt này chưa kiểm ca đó.
- Từ trình soạn thảo bấm ⌘L rồi gõ ngay vào ô chat trống (ô `grokbuildeditorchat`) đúng 9/9 lượt ở ba ca dưới đây. Đo ngày 23/12/2026 trên máy M1 Pro, Grok Build 3.35.11, Telex, 80 ± 30 ms, bản Debug `924178a`. "Trang bận" là trang bị dừng 300 ms trong mỗi 600 ms.

  | Trong tệp trước ⌘L | Gõ ở ô chat | Trang rảnh | Trang bận | Khi không có luật "Sau phím tắt đổi ô" (D20) |
  |---|---|---|---|---|
  | "chiều này học bài " | "đi-bạn mới viết code rất vui, …" | 1/1 | 3/3 | bản Debug `6b817f1`: 4/4 khi rảnh, 0/3 khi bận ("di-bạn … đ") |
  | "chiều này học bài" | "sáng nay trời đẹp, …" | 2/2 | 2/2 | bản Release `7729d04`: 0/1 khi rảnh ("áiangs nay …") |
  | như trên | "(đi dạo biển …)" | 1/1 | chưa đo | chưa đo |

  Ở cả ba lượt bận của ca đầu, phím đặt dấu gặp câu trả lời còn tính dấu cách của trình soạn thảo (2 thay vì 1). Ở hai lượt bận của ca thứ hai, lần thay đầu tiên gặp câu trả lời đúng giờ, nên ca đó chưa đo với câu trả lời chậm.
- Phím tắt khi trang khựng: Grok Build 3.36.4, đo ngày 23/12/2026 trên máy M1 Pro, tệp mới, cài đặt `auto`, Telex, 80 ± 30 ms, bản Debug.

  | Trang bị dừng | ⌘S giữa câu trong tệp | ⌘L sang ô chat trống |
  |---|---|---|
  | không dừng | đúng 2/2 | đúng 1/1, gõ sau ⌘L 1,5 giây |
  | 300 ms trong mỗi 600 ms | đúng 1/3 ("êhieuf"; "dẹp, caả") | đúng 3/3, gõ sau ⌘L 1,5 giây |
  | 700 ms trong mỗi 900 ms | đúng 0/3 ("ùhieu" ở cả ba lượt, thêm "ơuoif râts" và "rats") | đúng 1/3, gõ sau ⌘L 0,3 giây ("-bạn mới…"; "đạn mớết code…") |

- Từ đầu của tệp mới khi trang bị dừng 300 ms trong mỗi giây: "chieeuf nayf hocj baif " đúng 7/7 (24/12/2026, cùng máy, bản Grok Build và nhịp).
- Ô chat có sẵn "-" hay "/", gõ trong tệp, ⌘L rồi "ddi choiw " khi trang không dừng (24/12/2026, như trên): ra "đi chơi d", mất ký tự có sẵn, khi hai phím "d" cách nhau 29 và 39 ms; đúng khi cách nhau 54 ms (mỗi khoảng cách một lượt).
- Chọn "học bài" trong tệp, ⌘L rồi "ddi choiw " khi trang không dừng (24/12/2026, cùng máy và bản Grok Build, bản Release `9ad7407`): sai 2/2 khi hai phím "d" gửi cách nhau 31 và 33 ms, ra "đi chơi  d" và mất phần đính kèm; đúng 2/2 khi cách nhau 72 và 79 ms.
- "(ddi daoj bieenr) " ngay sau "bài" và ⌘L, cùng điều kiện, 80 ± 30 ms: đúng 3/3.

#### Các ca hiếm ở ô chỉ giữ từ trước con trỏ

- Thế hoà ở đầu văn bản làm một từ thiếu dấu ("mot"). Ca này gặp 2 lần trong 49 lượt `edit` ở 5 ms trên Grok Build 3.31.15 ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7).
- Ca "đeeuf" gặp 1 lần trong 10 lượt trên Grok Build 3.31.15 và không gặp lại trong 10 lượt trên Grok Build 3.32.10. Hai cơ chế dựng lại được bằng logic của Dấu đã sửa; lượt gốc thuộc cơ chế nào thì chưa biết.
- Ca câu trả lời là vùng thay còn chọn ("trươcs") chưa tái hiện sau 10 lượt trên Grok Build 3.32.10 với bản có cách xử lý của [`MonacoInput.md`](research/MonacoInput.md) mục 6.7.
- Khi đổi chế độ giữa câu ở 100 ms, đổi từ `on` sang `off` có 1/2 lượt thiếu dấu một từ ở lúc đổi. Với bản có cách tính cho ô chỉ giữ từ trước con trỏ (23/11/2026), "Hoc ⌫j" ra "Học" ở mọi lượt.

#### Khung agent và ô nhập Agents

| Chuỗi, nhịp | `grokbuildchat` | `grokbuildagents` | Ngày, bản Grok Build, điều kiện |
|---|---|---|---|
| câu mẫu mặc định, 5 ms | đúng | đúng | 17/11/2026, 3.30.14, máy M1 Pro, macOS 27.2, bản Debug fa5ce8f+; nguồn chuyển bằng phím tắt hệ thống, có xác nhận bộ gõ trong ô |
| `std`, 5 ms | đúng 1/1 | đúng 1/1 | như trên |
| `edit`, 100 ± 30 ms | đúng 1/1 | đúng 1/1 | như trên |
| `edit`, 5 ms | đúng 1/1 (17/11/2026, 3.30.14) | đúng 1/1 (22/11/2026, máy M3 Max, trang rảnh) | bản Debug của mã lúc đo |
| `edit`, 10 ms | đúng cả câu 2/2 | đúng cả câu 2/2 | 23/11/2026, máy M1 Pro, 3.31.15, bản Release `179b3b6` |
| không ghi | đúng 1/1 | đúng 1/1 | 23/11/2026, máy M1 Pro, 3.31.15, bản Debug của bản sửa cho ô chỉ giữ từ trước con trỏ |

- Ngày 17/11/2026 (Grok Build 3.30.14), khung agent và ô nhập Agents luôn trả vị trí tính từ đầu văn bản. Vị trí đó bằng vị trí Dấu theo dõi, hoặc chậm 1–4 thao tác kiểu bộ đệm Chromium (`kind=late`). Chữ vẫn đúng.
- Gạch chân chưa đo trên Grok Build 3.30.14 và các bản sau. Riêng terminal tích hợp gõ gạch chân đúng (mục "Các ô nhập", 6.8).

### 5.5 Terminal

Terminal mang nhãn "Đề xuất" (D13), vì ở nhịp người gõ thay tại chỗ còn sai sau ⌫ và khi Return chạy ngay một từ cần khôi phục (mục 6.5). Terminal không đưa hai phím đó cho bộ gõ, nên Dấu không có lúc nào để sửa từ trước khi lệnh chạy. Gạch chân đúng với một câu thường ở 5, 10 và 20 ms, và đúng ở 120 ms với mọi phím đã đo ngay sau một từ (mục 6.5). Khi thay tại chỗ, ngày 13/12/2026, Dấu gõ đúng mọi lượt ở 30 ms, đúng 8/9 lượt ở 20 ms và sai mọi lượt từ 10 ms trở xuống (đầu mục 5); ngày 21/12/2026 trên máy khác, ở 30 ms đúng 2/3 lượt (cuối mục này). Telex của Apple cũng sai từ 10 ms trở xuống, còn ở 20 ms nó đúng chữ của nó. Thêm dấu cho từ đã gõ sau ⌫ (D20) ra "hocj" và chữ đã xoá có thể hiện lại (mục 6.5). Terminal áp phím bất đồng bộ (mục 6.2).

- Thang nhịp ngày 13/12/2026 (máy M3 Max, Terminal 2.15, cách gửi phím hiện nay) nằm ở bảng đầu mục 5. Telex của Apple, một lượt mỗi nhịp, ở 20 ms chỉ khác đáp án ở "mêting", tức đúng chữ của nó. Ở 10, 5, 2 và 1 ms, nó cũng sai và sai nhiều từ hơn Dấu. Phép đo chưa tách được phần do Terminal và phần do macOS.
- Gạch chân ở 0 ms sai. Chữ chốt đúng, nhưng Terminal còn vẽ marked text cũ tới phím sau. Ở 5, 10 và 20 ms thì gạch chân đúng (3/3 ngày 17/11/2026). 0 ms không phải tiêu chí (D13).
- `selectedRange` của Terminal là 408 / 637 µs.
- Ngày 03/12/2026, trên máy M1 Pro, macOS 27.2.1, Terminal 2.15, với Dấu bản Release `495145b` (phần bộ gõ khớp `main`), một lượt mỗi câu. Ở 120 ms, ⌫ vẫn không tới bộ gõ. `tooi dungf windows ddeer hoaf⌫f hats vowis banj ` ra "hoaf" thay cho "hò". Câu `hoom nay tooi ddi hoc ⌫j vui ver ` ra "hocj" thay cho "học" (mục 6.5). Telex của Apple ở hai câu này ra "hof" và "hocj". Telex của Apple không có D20, nên "hocj" là chữ của chính nó.
- Ngày 21/12/2026, trên máy M1 Pro, macOS 27.2.1, Terminal 2.15, Dấu bản Release `1313fa3`, ở 30 ms, câu mặc định của `run.sh` đúng 2/3 lượt. Lượt sai ra "cảar" thay cho "car": từ "carr" không được khôi phục (D4). Cùng lượt quét đó, 17 app khác đều đúng câu này ở 30 ms.

### 5.6 Ghostty

Ghostty bỏ qua vùng thay và luôn báo `selectedRange` là `{0,0}`. Vì vậy thay tại chỗ sai ở mọi nhịp đã đo, còn gạch chân đúng ngay từ từ đầu, kể cả trong shell thật của người dùng. Dấu không xử lý riêng Ghostty (D43). Ghostty mang nhãn "Đề xuất" (D13). Return nhấn ngay sau từ đang gạch chân bị nuốt, với cả Dấu lẫn Telex của Apple. Đây là lỗi của Ghostty (mục 6.8). Gửi `\r` cùng chữ chốt thì Return tới được shell (đo một lượt ngày 25/12/2026, Ghostty 1.4.0), nhưng Dấu không gửi như vậy ở Ghostty, vì câu trả lời của nó không khác Warp ([`TerminalAndUnderline.md`](research/TerminalAndUnderline.md) mục 3).

Khi thay tại chỗ, kiểu chữ sai đi theo nhịp thật. Ở nhịp nhanh, phần thay bị nối thêm ("toôi yeêu"). Ở nhịp chậm hơn, chữ ra nguyên phím ("carr tooi yeeu"). Ngày 02/12/2026 trên máy M3 Max, macOS 27.2.1, với bản Debug của `40f050b` và câu mẫu mặc định của `typing/run.sh`, phím gửi bằng CGEvent ở 30 ms ra "toôi yeêu", còn ở 50 ms ra "carr tooi yeeu" (3/3 lượt). Cơ chế, các bộ gõ khác trong Ghostty, bản sửa phía Ghostty và các hướng để Ghostty gõ đúng nằm ở [`GhosttyInput.md`](research/GhosttyInput.md).

- Ghostty 1.4.0 đo ngày 11/11/2026 bằng `scripts/research/terminal-underline/run.sh` và `typing/run.sh` (`ghostty`, `ghosttyvim`), ở dấu nhắc của trình sửa dòng zsh và trong vim, có đối chứng Telex của Apple. Thay tại chỗ sai ở 120 ms (`dd` → "dđ", `toois` → "toôis", `vieetj` → "vieetj"). `selectedRange` luôn là `{0,0}`. Telex của Apple thì đúng.
- Ngày 12/11/2026, gạch chân cho chữ đúng, kể cả trong shell thật của người dùng ngay từ từ đầu. Return ngay sau từ đang gạch chân bị nuốt, kể cả với Telex của Apple (mục 6.8).

### 5.7 Sublime Text

Sublime Text gõ đúng, kể cả thêm dấu cho từ đã gõ sau ⌫ và sau ←. ⌫ cũng tới bộ gõ (mục 5.11). Tab gõ ngay sau một từ cần khôi phục cũng khôi phục từ đó: Sublime không đưa Tab cho bộ gõ mà đòi bộ gõ chốt từ, và Dấu kết thúc từ ở lời đòi đó (D4, ý "Khi app đòi chốt từ"; mục 5.13). Gạch chân không thêm dấu được cho từ đã chốt, giống Telex của Apple (mục 6.8). Vì vậy ở Sublime Text không nên bật gạch chân. Sublime Text không có nhãn "Đề xuất".

- Build 4215 đo ngày 11/11/2026 ở 120 ms (`scripts/research/terminal-underline/run.sh`). Thay tại chỗ đúng, kể cả thêm dấu cho từ đã gõ sau ⌫ và sau ←.
- Build 4215 đo ngày 23/11/2026 trên máy M3 Max ở 30 ms (cách đo ở mục 5.11). Câu `edit` và `hoaf⌫` đều đúng 1/1.
- Khi gõ tay ngày 29/10/2026, `selectedRange` là 334 / 3.718 µs (n=35, sơ bộ).

### 5.8 Notes, Mail, Telegram

Notes, Mail và Telegram gõ đúng ở mọi ô đã đo. Notes đúng mọi ca của bộ hồi quy ngày 26/12/2026 trừ `undo-redo` (đầu mục 5). Các ca sai ở Notes và Mail khi gõ hằng ngày (11/11/2026) là do tự sửa chính tả của macOS, mà mọi bộ gõ đều gặp (mục 6.1). Ở Notes, ⌘⇧Z không trả lại từ vừa hoàn tác, với cả Telex của Apple. Gạch chân chưa đo ở ba app này. Cả ba không có nhãn "Đề xuất".

- Notes đúng, Mail đúng và Telegram đúng ở 5 và 30 ms với chuỗi chuẩn (28/11/2026, máy M3 Max, bản phát hành 0.0.1 (7510)).
- Ở Notes, câu `edit` có "Hoc ⌫j" ở 10 ms đúng 1/1 (23/11/2026, máy M1 Pro, macOS 27.2.1, bản Release của bản sửa "Hocj").
- Notes 4.13 gõ ở 30 ms (30/10/2026): `mismatch` là 0 và Notes không tự sửa "car". `selectedRange` là 330 / 1.135 µs. `insertText` cao nhất trong các app đã đo (3.799 / 10.207 µs).
- Mail 16.0 gõ ở 30 ms (30/10/2026): `selectedRange` là 375 / 1.245 µs. Các kiểm tra khác của mục 4.3 ở Mail chưa thử. Số đo tự sửa chính tả của macOS ở Mail là ngày 11/11/2026 (120 ms) và 12/11/2026 (30 ms), ở mục 6.1.
- Telegram 13.1.0 gõ trong Saved Messages, không gửi (30/10/2026): `selectedRange` là 240 / 1.670 µs. Ô `telegram` của `typing/run.sh` là ô soạn tin của Saved Messages. Ở ô đó, câu `edit` đúng 1/1 ở 100 ± 30 ms (17/11/2026, máy M1 Pro, bản Debug của `8d3e93a`, chuyển nguồn bằng phím tắt hệ thống và có xác nhận trong ô).
- Notes 4.13, ⌘Z rồi ⌘⇧Z ngay sau một từ có dấu, đo ngày 13/12/2026 trên máy M3 Max, macOS 27.2.1, với bản Release của `5c52b8b` (ca `undo-redo` của `regression.sh`, 80 ± 30 ms). ⌘⇧Z không trả lại từ vừa hoàn tác. Dấu ra "Hôm nay trời đ quá " ở 4/4 lượt, còn Telex của Apple ra "Hôm nay trời  quá " ở 3/3 lượt. Cùng ca đúng ở TextEdit (Dấu 4/4, Telex của Apple 3/3) và ở 7 app khác của bộ hồi quy. Vậy đây là cách Notes làm lại chữ do bộ gõ đưa vào, không riêng Dấu. Cơ chế trong Notes chưa đọc. Bộ hồi quy ngày 26/12/2026 (Notes 4.13, macOS 27.3) vẫn ra "Hôm nay trời đ quá " (đầu mục 5).

### 5.9 WebStorm

Trong trình soạn thảo của WebStorm, Dấu gõ đúng ở 80 ± 30 ms và 30 ms, kể cả khôi phục từ tiếng Anh (D4). Trình soạn thảo này là ô chọn rồi gõ (D4, ý "Ô chọn rồi gõ"), nên Return và Tab ngay sau một từ cần khôi phục để nguyên chữ đang hiện mà không mất từ. Ca từ đầu tiên từ lúc kích hoạt cũng giữ chữ đang hiện, vì Dấu dò loại ô ở phím chữ đầu tiên mà sau nó từ sẽ đổi nếu kết thúc ngay (N3 (Ít lời gọi vào ứng dụng đích), ý "Ngoại lệ dò loại ô"). Terminal Reworked bỏ qua vùng thay, nên thay tại chỗ ở đó sai (mục 6.8), còn gạch chân đúng ở cả hai ô. WebStorm không có nhãn "Đề xuất" (D43).

Khi gõ nhanh, vùng sắp thay đôi khi hiện như vùng chọn trong một khung hình, còn chữ vẫn đúng (mục 6.10). Cơ chế và chẩn đoán nằm ở [`JetBrainsInput.md`](research/JetBrainsInput.md).

- Terminal Reworked (ô `webstormterm`, terminal mặc định của WebStorm 2026.3) đo ngày 17/11/2026 bằng `typing/run.sh`, với WebStorm 2026.3 (WS-263.7307.202, JetBrains Runtime 25.0.4.1 b635.79), câu mẫu mặc định, 80 ± 30 ms một phím, nghỉ 250 ms sau mỗi từ, một lượt mỗi ô, có đối chứng Telex của Apple. Cùng lượt đo cả trình soạn thảo (ô `webstorm`, tệp `.txt` trong một dự án tạm).
  - Ở terminal, thay tại chỗ ra "ưindows caảr toôi yeêu tieêngs Vieêtj, Sunủnise". Byte gửi xuống shell giống hệt chữ đó và không có ký tự xoá, nên đây là ô bỏ qua vùng thay (mục 6.8).
  - Gạch chân đúng ở cả hai ô. Telex của Apple ra "ưindows car tôi yêu tiếng Việt, Sủnise" ở cả hai ô, vì nó không khôi phục từ tiếng Anh.
- Trình soạn thảo đo ngày 01/12/2026 trên máy M1 Pro, macOS 27.2.1, WebStorm 2026.3 bản WS-263.7307.348 đang mở một dự án khác, với bản Debug có ghi `commitComposition` và `deactivateServer`, cùng câu mẫu mặc định. Dấu đúng 2/2 ở 80 ± 30 ms (nghỉ 250 ms sau mỗi từ) và 1/1 ở 30 ms, ra "windows car tôi yêu tiếng Việt, Sunrise". Trong lúc gõ không có reset nào. Chỉ phím đầu có lần đọc của D20. Log không có dòng `name=commit-composition` nào. Telex của Apple ra "ưindows car tôi yêu tiếng Việt, Sủnise" (1/1).
- Ô chọn rồi gõ (D4, ý "Ô chọn rồi gõ") đo ngày 12/12/2026 trên máy M3 Max, macOS 27.2.1, WebStorm 2026.3.1, 80 ± 30 ms, ba lượt mỗi câu, với bản Debug có bản sửa. Chế độ gõ đọc từ cài đặt trong App Group, trước và sau mỗi nhóm. Ở mọi lượt, lần hỏi `selectedRange` ngay sau lần thay đầu tiên trả đúng vùng vừa thay, nên Dấu nhận ô là ô chọn rồi gõ.
  - Ở Telex đơn giản, "Sunrise↩carr " ra "Sủnise↩car ", "Sunrise⇥carr " ra "Sủnise", Tab, "car " và "windows↩carr " ra "windows↩car " (3/3 mỗi câu). Dấu nhận ra ô ở phím "r" của "Sunrise", trước Return và Tab. "windows" không đổi khi gõ, nên Return đi thẳng (`pass`).
  - Ở Telex, "Sunrise↩carr " ra "Sủnise↩car ", "Chaof Sunrise↩carr " ra "Chào Sủnise↩car ", "Sunrise⇥carr " ra "Sủnise", Tab, "car " và "Chaof windows↩carr " ra "Chào ưindows↩car " (3/3 mỗi câu). Từ không mất. Return và Tab vẫn tới WebStorm, còn từ đứng trước chúng giữ chữ đang hiện. "Sunrise carr " ra "Sunrise car " (3/3), vì dấu cách vẫn khôi phục. Câu `edit` của `scripts/selftest/load/run.sh` ra đúng (1/1).
  - Ở Telex, "windows↩carr " gõ ngay sau lúc kích hoạt ra "ưindows↩car " (3/3). Đo ngày 20/12/2026 trên máy M3 Max, macOS 27.3, Telex, bản Debug của `c0cf1df`, WebStorm 2026.3.2. Telex đổi "w" đầu từ thành "ư", nên Return sẽ khôi phục "windows", và nếu đó là lần thay đầu tiên từ lúc kích hoạt thì Dấu chưa biết loại ô. Lần dò loại ô sớm (N3, ý "Ngoại lệ dò loại ô") chạy ở phím "n": log ghi `probe=S`, nên ô đã là ô chọn rồi gõ trước Return. Đối chứng là bản Debug của `ac5f876`, chưa có lần dò sớm: cùng câu ra "↩car " (3/3). Lần dò sớm cũng chạy ở Safari 27.3, Chrome 159, TextEdit và VS Code (tệp): mỗi app ghi `probe=A` và ra "windows↩car " (1/1 mỗi app; TextEdit tự viết hoa thành "Windows").
  - Lệnh: `scripts/selftest/typing/run.sh --delay 80 --jitter 30 --keys 'Sunrise⇥carr ' --apps webstorm` (đọc lại, không có đáp án).
- Bộ hồi quy ngày 26/12/2026 (đầu mục 5) đúng mọi ca ở WebStorm 2026.3.2.
- ⌘Z ngay sau một từ có dấu rồi gõ tiếp đo ngày 13/12/2026 trên máy M3 Max, macOS 27.2.1, WebStorm 2026.3.1, 80 ± 30 ms, với chuỗi `Hoom nay ddepj{cmd+z} quas `. ⌘Z có lúc hoàn tác cả lượt gõ và ra " quá ", có lúc chỉ hoàn tác "đẹp" và ra "Hôm nay  quá ". Bản Release `5c52b8b` và bản Debug có neo sau phím tắt đều ra mỗi kiểu 1 trong 2 lượt. Dấu thay đúng chỗ theo chữ WebStorm giữ ở mọi lượt. Vì chữ hoàn tác để lại không cố định, ca `undo-type-run` của bộ hồi quy không chạy ở WebStorm.

### 5.10 Google Docs, Word trên web

Word trên web (Chrome) gõ đúng ở 80 ± 30 ms một phím, kể cả thêm dấu cho từ đã gõ ở cả bốn chỗ D20 của câu thử. Gõ đè lên chữ đã chọn cũng đúng 3/3. Khi tài liệu trống vừa bị chọn hết ngay trước khi gõ, Word bỏ lần soạn chữ đánh dấu đầu tiên, nên Telex của Apple và gạch chân của Dấu đều mất chữ đầu. Người dùng bấm vào tài liệu rồi gõ không gặp điều kiện này. Word trên web không mang nhãn "Đề xuất".

Khi thay tại chỗ, Google Docs gõ sai ở cả Chrome và Safari, ở mọi lượt đã đo. Google Docs luôn báo vị trí con trỏ là `(1, 0)` và chỉ đưa bộ gõ đúng một ký tự trước con trỏ, nên Dấu chỉ thay được một ký tự. Lần thay một ký tự áp đúng chỗ ("hojc" ra "học"), còn mọi lần thay hai, ba ký tự (dấu thanh trên vần "inh", "ơi"…) không gửi đi được. Vì vậy từ có phím dấu ở cuối từ thì sai ("minhf", "buôỉ") và D20 không thêm dấu được cho từ đã gõ. Khi phím dấu đứng ngay sau nguyên âm, Dấu chỉ cần thay một ký tự ("mifnh", "vowsi"), trừ từ có "ươ" vẫn cần thay hai ("nguwowfi", "dduwowjc"). Telex của Apple gõ đúng chữ gõ liền ở cùng ô.

Khi bật gạch chân, chữ gõ liền ở Google Docs đúng 5/5 trên Chrome (23/11/2026) và 5/5 trên Safari (26/11/2026, [`WebEditorInput.md`](research/WebEditorInput.md) mục 10.7), nhưng Dấu không thêm dấu cho từ đã chốt (mục 6.8). Vì vậy trang web xếp Google Docs vào nhóm cần bật gạch chân (`underlineCorrect` trong `CompatibilityList.json`). Gạch chân áp theo app (D5 (Quy tắc theo ứng dụng)), nên bật cho Chrome thì áp cho mọi trang trong Chrome, và app không gắn nhãn "Đề xuất" cho trình duyệt. Thay tại chỗ gõ sai ở đây là giới hạn đã biết (D13). Các cách sửa đã loại nằm ở [`docs/Decisions.md`](../Decisions.md) mục "Đã cân nhắc và loại bỏ". Cơ chế và các đường đã xét nằm ở [`WebEditorInput.md`](research/WebEditorInput.md) mục 8 và 10.

Google Docs trên Safari áp sai ký tự mà bộ gõ chèn khi ô có vùng chọn. Vì vậy phím gõ đè lên vùng chọn đi thẳng để app tự thay (N3, ý "Ngoại lệ gõ đè vùng chọn"). Với bản sửa đó, chữ đầu gõ đè giữ được 3/3 lượt (26/11/2026). Ở Safari khi trang bận, phím gõ ngay sau ⇧⌥← chờ trang áp phím di chuyển (N3, ý "Ngoại lệ sau phím di chuyển chưa áp"). Với ngoại lệ này và luật "Chỉ chờ khi có ích" của N3, Safari trang bận đúng 3/3 (01/12/2026).

#### Google Docs, thay tại chỗ

- Script là `scripts/selftest/typing/typed-word-docs.sh` (ô `gdocs` và `wordweb` của `typing/run.sh`), gõ vào một tài liệu trống, tài khoản đã đăng nhập sẵn. Nhịp là 80 ± 30 ms một phím, nghỉ 250 ms sau mỗi từ, có đối chứng Telex của Apple. Câu thử có bốn lần ⌫ qua dấu cách rồi thêm dấu cho từ vừa gõ (D20) và một ⌫ trong từ tiếng Anh. Chuỗi phím và đáp án nằm ở đầu script.
- Ngày 23/11/2026, trên máy M3 Max, macOS 27.2.1, Chrome 158.0.8127.37, với bộ gõ Release `eae4d28` (`typed-word-docs.sh --apps gdocs`, giao diện Google Docs tiếng Việt), script gõ một chuỗi đánh dấu mở đầu bằng chữ số ("1qkpb ") trước câu thử. Dấu ra "Homo nay minhf hocj tiengé Vietẹ voiws banj, buôỉ học online râts vui." 3/3. D20 không đặt dấu ở cả bốn chỗ, và chữ gõ liền cũng sai ("minhf", "voiws banj", "buôỉ", "râts"). Telex của Apple ra "Homo nay mình hocj tiengé Vietẹ với bạn, buổi học online rất vui." 1/1, tức gõ đúng các từ gõ liền. Lượt ngày 17/11/2026 (Chrome 157.0.8103.79, bộ gõ Release `0b1a42d`, không chuỗi đánh dấu) ra cùng chữ 3/3.
- Số đo của lượt chẩn đoán ngày 17/11/2026 (bản Debug `34644a3`, cả Chrome và Safari) và của lượt dò ngày 22/11/2026 nằm ở [`WebEditorInput.md`](research/WebEditorInput.md) mục 10.8.
- Google Docs trên Chrome có thể ra một kiểu sai thứ hai: chữ mất dấu từ từ thứ hai, ví dụ "Hôm nay minhf hoc tiengs Viet voi ban, buoi hoc online rat vui." Điều gì quyết định kiểu sai nào thì chưa rõ. Các lượt dưới đây đo ngày 26/11/2026 trên máy M1 Pro, Chrome 157.0.8103.79, gõ thẳng vào tài liệu Google Docs trống.
  - Kiểu mất dấu gặp ở 9/9 lượt liền nhau, có hay không bấm chuột, có hay không ⌘A trước khi gõ. Telex của Apple ra đúng cả câu (2/2) trong cùng điều kiện.
  - Kiểu sai thứ nhất ("Hôm nay minhf học tiêngs Viêtj…") gặp ở một lượt trước đó trên tài liệu trống, không chuỗi đánh dấu, có ⌘A ⌘C rồi → trước khi gõ. Google Docs trên Safari cùng ngày cũng ra kiểu này. Vì vậy chuỗi đánh dấu và cách đặt focus không quyết định kiểu sai.
  - Trên một tài liệu mới do script tạo, lần gõ đầu ra kiểu sai ở ý trên ("Homo nay minhf hocj…"). Hai lần gõ sau vào chính tài liệu đó ra kiểu mất dấu.
  - Các giả thuyết còn mở là trạng thái của tài liệu sau nhiều lần xoá, một thay đổi của Google phía máy chủ và trạng thái của Chrome hay của tiến trình bộ gõ. Chưa có lượt nào phân định chúng, nên nguyên nhân chưa rõ.

#### Google Docs, gạch chân

- Gạch chân ở Google Docs trên Chrome đo ngày 23/11/2026 trên máy M3 Max, Chrome 158.0.8127.37. Bộ gõ là bản Debug của `064249e`, ép gạch chân bằng `typing/run.sh --underline`. Nhật ký có `underline-on` ở từng lượt. Câu không có ⌫ và có nhịp như lượt thay tại chỗ ở trên. Script gõ câu đó sau chuỗi đánh dấu.
  - Dấu đúng 5/5 ("Hôm nay mình học tiếng Việt với bạn, buổi học online rất vui."). Thay tại chỗ ở cùng ô và cùng giờ sai 1/1 ("minhf", "tiêngs", "buôỉ"). Gạch chân không hỏi vị trí, nên không vướng vị trí `(1, 0)` của Google Docs.
  - Câu của `typed-word-docs.sh` ra "Homo nay mình hocj tiengé Vietẹ với bạn, buổi học online rất vui." 1/1. Gạch chân không thêm dấu cho từ đã chốt (mục 6.8), giống Telex của Apple.

#### Word trên web

- Word trên web đo ngày 22/11/2026 trên máy M3 Max, Chrome 158.0.8127.37, cùng câu và nhịp của `typed-word-docs.sh`. Dấu đúng 9/9 ở cả bốn chỗ D20: 3 lượt với bộ gõ Release `fde2fe5` và 6 lượt với bản Debug của cùng mã. Telex của Apple ra "Homo nay mình hocj tiengé Vietẹ với bạn, buổi học online rất vui.", nên ô hợp lệ.
- Ô tài liệu web của `typing/run.sh` bấm vào tài liệu rồi gõ câu thử ngay, không chọn hay gõ gì trước đó, như người dùng làm. Điều kiện đo này quan trọng. Khi tài liệu Word trên web còn trống và vừa bị chọn hết (⌘A) ngay trước khi gõ, Word bỏ lần soạn chữ đánh dấu (marked text) đầu tiên. Telex của Apple khi đó ra "kpb" cho "qkpb" và "om nay" cho "Hom nay". Dấu ở chế độ gạch chân cũng mất chữ như vậy (22/11/2026, máy M3 Max, Chrome 158.0.8127.37).
- Ngày 26/11/2026 (máy M1 Pro, Chrome 157.0.8103.79, Telex của Apple, 3 lượt mỗi cách, xen kẽ), bấm vào tài liệu rồi gõ ngay thì đúng 3/3. Có ⌘A ⌘C trước khi gõ thì mất chữ đầu 3/3, kể cả khi bấm chuột lại sau đó. Với cách bấm vào tài liệu rồi gõ ngay, cùng ngày, Dấu và Telex của Apple đều đúng 3/3 (xen kẽ).
- Word trên web tự viết hoa chữ đầu câu và chữ sau dấu chấm cùng một dấu cách khi Dấu gõ (3/3, câu bắt đầu bằng chữ thường). Khi Telex của Apple gõ bằng chữ đánh dấu, Word không tự viết hoa (3/3, ra "hôm nay").

#### Gõ đè vùng chọn và phím ngay sau ⇧⌥←

- Gõ đè vùng chọn (N3, ý "Ngoại lệ gõ đè vùng chọn") đo ngày 26/11/2026 trên máy M1 Pro, macOS 27.2.1, Safari 27.2, Chrome 157.0.8103.79, với bản Debug có ngoại lệ đó. Lệnh là `scripts/selftest/typing/run.sh --delay 80 --jitter 30 --word-pause 250 --keys "Xem⇱Xin chaof banj " --expect "Xin chào bạn "`, mỗi lượt một tài liệu mới. ⇱ là ⇧⌥←, chọn từ "Xem" vừa gõ.
  - Ở `gdocssafari`, "Xin" giữ được ký tự đầu 3/3 lượt (kind `overtype` trong log). Phần sau sai theo giới hạn đã biết của Google Docs: cả ba lượt ra "Xin chaof bạn", như đối chứng cùng phím không có ⇱ (1/1).
  - Ở `gdocs`, 3/3 lượt ra "Xin chaò bạn", giống đối chứng không có ⇱ (3/3).
  - Ở `wordweb`, Dấu đúng 3/3.
- Phím gõ ngay sau ⇧⌥← ở Safari khi trang bận (N3, ý "Ngoại lệ sau phím di chuyển chưa áp") đo ngày 01/12/2026 trên máy M1 Pro, macOS 27.2.1, Safari 27.2, Chrome 158.0.8127.88. Lệnh là `scripts/selftest/typing/run.sh --busy 300:1000 --delay 10 --keys "Xem⇱Xin chaof banj, hoom nay raats vui " --expect "Xin chào bạn, hôm nay rất vui " --apps safari`.
  - Với bản Debug có ngoại lệ đó và luật "Chỉ chờ khi có ích", trừ bước cuối của luật, Safari trang bận đúng 3/3 với câu trên và 2/2 với câu `edit` (có ⌫). Mỗi lần chờ một lần hỏi, 2,7–4,8 ms. Không lần nào hết hạn. Chrome trang bận đúng 2/2 với câu trên và 2/2 với câu `edit`, và không phím nào phải chờ, nên lượt này chưa lần nào kích hoạt luật đó trên Chrome thật. Test đơn vị `MoveKeyTests` kiểm luật đó.
  - Bước cuối của luật là lần chờ sau phím di chuyển hết hạn thì không tính. Bước đó chỉ đổi kết quả khi một lần chờ hết hạn, mà lượt này không có lần nào.
  - Phím "X" sau ⇧⌥← luôn thấy vùng chọn `(0, 3)` và đi thẳng để Safari gõ đè (kind `overtype`). Câu trả lời đầu của "X" có lúc còn là vị trí trước ⇧⌥← (3/6 lượt với bản có ngoại lệ, chưa có luật "Chỉ chờ khi có ích"); khi đó "X" chờ một lần hỏi, 3,1–6,0 ms. Nếu không chờ, Safari ra "XemXin chào bạn, hôm nay rất vui" (bản Debug `99a52a3`, sai 2/3).
  - Ở nhịp người gõ (`--delay 80 --jitter 30 --word-pause 250`, trang bận), bản có ngoại lệ đúng 2/2 và không phím nào phải chờ.
  - Đối chứng Telex của Apple, trang bận, nhịp 10 ms, đúng 1/1, nên ô đo hợp lệ.

### 5.11 Zed, Xcode, Antigravity, Obsidian, Notion

Năm app này được đo để biết ngoài Terminal (mục 6.5) còn app nào không đưa ⌫ cho bộ gõ. Ở cả năm app, ⌫ tới bộ gõ và chữ đúng. Dấu gõ đúng ở 30 ms, kể cả ⌫ giữa từ và thêm dấu cho từ đã gõ (23/11/2026). Gạch chân chưa đo ở năm app này. Không app nào có nhãn "Đề xuất". Zed và Obsidian cũng đúng mọi ca của bộ hồi quy ngày 20/12/2026 (đầu mục 5).

Phép đo ngày 23/11/2026 chạy trên máy M3 Max với bộ gõ Release của `db57e09`, 30 ms một phím. Chuỗi thứ nhất là câu `edit` (`scripts/selftest/load/run.sh --text edit --print keys|expect`), có ⌫ giữa từ ("khoong⌫g") và ⌫ qua dấu cách rồi thêm dấu (D20, "Hoc ⌫j"). Chuỗi thứ hai là `--keys "hoaf⌫ " --expect "hò "`, theo luật D32 lúc đo; luật hiện nay ra "ho ". Kết luận ⌫ tới bộ gõ không phụ thuộc chữ gõ ra. Lệnh là `scripts/selftest/typing/run.sh` với ô `zed`, `xcode`, `antigravity`, `obsidian` hay `notion`; đầu script ghi ô nào gõ vào đâu. Bản Release không ghi nhật ký từng phím (D8), nên phép đo này không có số đo thời gian.

| Ứng dụng | Ô gõ | Câu `edit` | `hoaf⌫` |
|---|---|---|---|
| Zed 1.29.2 | trình soạn thảo, tệp văn bản trống | đúng 1/1 | đúng 2/2 |
| Xcode 27.2 | trình soạn mã, tệp văn bản trống mở bằng `xed` | đúng 1/1 | đúng 1/1 |
| Antigravity 2.33.0 | ô nhắn tin của app agent, không gửi | đúng 1/1 | đúng 1/1 |
| Obsidian 1.15.1 | ghi chú trong một kho tạm | đúng 1/1 | đúng 1/1 |
| Notion 7.44.1 | thân một trang riêng tư mới, đưa vào Trash sau khi đo | đúng 1/1 | đúng 1/1 |

- Sublime Text cũng đo trong phép đo này (mục 5.7).
- Xcode 27.2 trên tệp Swift, nơi Xcode gợi ý hoàn thành mã, đo ngày 05/12/2026 trên máy M3 Max, macOS 27.2.1, với bộ gõ bản Release `b712a57`, 30 ms, CGEvent. Ô `xcodeswift` mở một tệp `.swift` trống bằng `xed`. Câu `edit` sau `// ` (trong comment) đúng 3/3. Dòng mã `--keys 'let greeting = "Chucs banj mootj ngayf vui ver"' --expect 'let greeting = "Chúc bạn một ngày vui vẻ"'` đúng 3/3. Cùng dòng trong tệp văn bản (ô `xcode`) đúng 1/1. Lượt này không có ô đối chứng Telex của Apple dùng được.
- Notion 7.43.2, giao diện tiếng Việt, đo ngày 26/11/2026 trên máy M1 Pro với bản Debug của `cf1a29a`. Câu là câu thêm dấu cho từ đã gõ của `scripts/selftest/typing/typed-word-docs.sh` ("Hom ⌫o nay minhf hoc ⌫j tieng ⌫es Viet ⌫ej voiws banj, buooir hojc onlinr⌫e raats vui. "), gõ bằng `typing/run.sh --delay 80 --jitter 30 --word-pause 250 --apps notion`. Dấu đúng 3/3, cả bốn chỗ D20 và ⌫ giữa từ. Telex của Apple ra "Hm Ho nay mình hoc hoj tieng tiené Viet Vieẹ với bạn, buổi học online rất vui.", nên ô hợp lệ. Telex của Apple không có D20.

- Notion 7.48.0 và Antigravity 2.42.0, đo ngày 21/12/2026 trên máy M1 Pro, macOS 27.2.1, bộ gõ Release `1313fa3`, 120 ms, `--keys 'Tieengs Vieetj' --expect 'Tiếng Việt'`: đúng 1/1 ở mỗi app. Telex của Apple cùng phím ra "Têngs Việt" ở Notion và "Têngs Viêt" ở Antigravity, có gạch chân ([`IMKCapabilities.md`](research/IMKCapabilities.md) mục 5).

### 5.12 Zalo, Discord, Facebook, Messenger

Dấu gõ đúng ở mọi ô đã đo trong ô soạn tin của Zalo và Discord, ô soạn bài viết của Facebook và ô soạn tin của Messenger, trên cả Chrome và Safari. Các ô này gồm cả ⌫ giữa từ, thêm dấu cho từ đã gõ và từ tiếng Anh xen giữa câu. Các ô cần đăng nhập, nên script gõ bằng ô `focused` của `scripts/selftest/typing/run.sh`. Với ô này, ô gõ đã mở và có focus từ trước. Script không mở, không gửi và không đóng gì, rồi xoá trống ô sau khi đọc chữ. Gạch chân chưa đo. Không app nào có nhãn "Đề xuất".

Phép đo chạy ngày 06/12/2026 trên máy M3 Max, macOS 27.2.1, với bộ gõ bản Release `6e7d616`, gửi phím bằng CGEvent. Không tin nào được gửi và không bài nào được đăng.

- Zalo 26.11.20: ô soạn tin của My Documents (tên cũ "Cloud của tôi").
- Facebook: ô soạn bài viết của `facebook.com/post/create`, trên Chrome 158.0.8127.108 và Safari 27.2.
- Messenger: ô soạn tin của cuộc chat với chính tài khoản đang đăng nhập trên `messenger.com`, trên Chrome và Safari 27.2.
- Discord 0.0.425: ô soạn tin của một kênh thuộc chính tài khoản đang đăng nhập.

| Ô | Facebook (Chrome) | Facebook (Safari) | Messenger (Chrome) | Messenger (Safari) | Zalo | Discord |
|---|---|---|---|---|---|---|
| Câu `edit`, 80 ± 30 ms, nghỉ thêm 250 ms sau dấu cách | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 |
| Câu `edit`, 30 ms | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 |
| Câu `edit`, 10 ms | đúng 2/2 | đúng 2/2 | đúng 2/2 | đúng 2/2 | đúng 2/2 | đúng 2/2 |
| Chuỗi chuẩn "Hoom nay tooi vieets baif…", 80 ± 30 ms | đúng 1/1 | đúng 1/1 | đúng 1/1 | đúng 1/1 | đúng 1/1 | đúng 1/1 |
| Chuỗi chuẩn, Telex của Apple | đúng 1/1 | đúng 1/1 | đúng 1/1 | đúng 1/1 | sai 1/1: từ đầu ra "Hom" thay cho "Hôm" | đúng 1/1 |

- Câu `edit` là `EDIT_KEYS` của `scripts/selftest/load/run.sh`.
- Ở ô Telex của Apple trong Zalo, các từ sau từ đầu đều đúng, nên Telex có tác dụng và ô đo hợp lệ. Lỗi ở từ đầu của ô trống chỉ gặp 1 lượt và chưa đo thêm.
- Bản Release không ghi nhật ký từng phím (D8), nên phép đo này không có số đo thời gian.

### 5.13 Return ngay sau một từ khôi phục

Khi Return gõ ngay sau một từ cần khôi phục (D4), Dấu thay từ đó rồi để Return đi tiếp tới app (`InPlaceComposer`, nhánh `endWord`). Ở mọi app gõ đúng, chữ thay của Dấu áp trước khi app xử lý Return. Hai app gõ sai có hai cơ chế riêng, nên đây không phải lỗi chung của đường thay rồi để phím đi. Zed không đưa Return cho bộ gõ. Dấu nhận ra ranh giới đó qua chữ đọc được (D4, ý "Ranh giới từ không tới bộ gõ"). Sublime Text không đưa Tab cho bộ gõ mà đòi bộ gõ chốt từ (`commitComposition`), và Dấu kết thúc từ ở lời đòi đó (D4, ý "Khi app đòi chốt từ"). Với hai bản sửa đó, cả hai app gõ đúng (đoạn dưới bảng).

Phép đo chạy ngày 12/12/2026 trên máy M3 Max, macOS 27.2.1, với bản Debug của cây làm việc trên `feedaf5`, Telex đơn giản và 80 ± 30 ms. Câu thử là "Sunrise↩carr ". Đáp án là "Sunrise", xuống dòng, rồi "car ". Lệnh là `scripts/selftest/typing/run.sh --delay 80 --jitter 30 --keys 'Sunrise↩carr ' --expect $'Sunrise\ncar ' --apps <app>`.

| Ứng dụng | Kết quả | Ghi chú |
|---|---|---|
| Safari 27.2, Chrome 158.0.8127.109, Edge 158.0.4370.61, Firefox 162.0 (trang thử) | đúng 1/1 mỗi app | |
| VS Code 1.149.0 (`vscode`, `vscodefile`), Grok Build, Sublime Text 4215, Xcode 27.2, Obsidian 1.15.1 | đúng 1/1 mỗi ô | |
| Notes 4.13, Mail 16.0 | đúng 1/1 mỗi app | macOS tự viết hoa chữ đầu dòng mới ("Car"); Dấu không viết chữ đó. |
| WebStorm 2026.3.1 | "Sủnise↩car " 3/3 | Ở ô này, Return không khôi phục (D4, ý "Ô chọn rồi gõ"; mục 5.9). Nếu Dấu khôi phục ở Return (`replace`), JBR chọn vùng thay, rồi action Enter chạy trên vùng đó và bỏ chữ thay, nên chữ ra "S↩car " (3/3 với bản không nhận ra ô chọn rồi gõ). |
| Zed | đoạn dưới bảng | Return không tới bộ gõ; log có đủ mọi phím trừ Return. |

Ca `restore-return` của bộ hồi quy ("Quans Sunrise↩Raats ngon ", Telex) đúng ở Safari 27.3, Chrome 159.0.8154.113, VS Code 1.151.1 (tệp), Zed 1.33.0, Notes 4.13, TextEdit 1.21 và Obsidian 1.15.1 ngày 26/12/2026 (đầu mục 5).

Ca `restore-return-slip` là cùng câu đó, thêm một phím gõ nhầm rồi ⌫ trong từ ngay trước Return ("Quans Sunrisr⌫e↩Raats ngon "). Ca này đúng 1/1 ở TextEdit, Safari, Chrome, VS Code (tệp) và Zed ngày 26/12/2026 (đầu mục 5, đoạn "Gõ nhầm rồi ⌫"). Cùng ngày, với bản Release của `7b55b69`, Zed đúng 1/1 ở hai câu có ⌫ đứng sát Return. "withq⌫↩tooi " ra "with", xuống dòng, rồi "tôi". "mwoif↩⌫d " ra "mườid": ⌫ xoá dấu xuống dòng của Return mà Zed tự chạy, nên từ "mười" còn nguyên (D11, ý "⌫ trong từ").

Return bấm nhầm rồi ⌫ xoá đi, đo ngày 31/12/2026 trên máy M1 Pro, macOS 27.3.1, Zed 1.33.0, 80 ± 30 ms. Trước bản sửa, "to↩⌫is " ra "tí i" và "tooi ↩⌫⌫s " ra "tố i", sai 3/3 lượt mỗi câu (Telex đơn giản, bản Debug). Sau bản sửa, hai câu ra "tói" và "tối", đúng 3/3 lượt mỗi câu ở Telex đơn giản (bản Release) và ở Telex (bản Debug); "po↩⌫wer " ra "power" 2/2 lượt ở Telex. Cùng bản Release, Chrome 159.0.8154.113 ra "Tói tối" với hai câu đó gõ liền (macOS tự viết hoa chữ đầu). Trong tệp văn bản thường, sau dòng thụt bốn dấu cách, một ⌫ của Zed xoá cả bốn dấu cách mà nó tự thêm, và chữ gõ tiếp đứng ở đầu dòng mới.

Hai bản sửa đo ngày 20/12/2026 trên máy M3 Max, macOS 27.3, Telex, 80 ± 30 ms (nghỉ 250 ms sau mỗi từ), bản Debug của `c0cf1df`. Ở Zed 1.33.0, "Quans Sunrise↩Raats ngon " ra "Quán Sunrise", xuống dòng, rồi "Rất ngon " (đúng 3/3); log ghi `unseen_word_end` ở cả ba lượt. Ở Sublime Text 4215, "Sunrise⇥carr " ra "Sunrise", hai dấu cách, rồi "car " (đúng 3/3; Sublime đổi Tab thành dấu cách theo cài đặt thụt dòng của nó); log ghi `commit-restore-whitespace` khoảng 39 ms sau `commitComposition`. Đối chứng là bản Debug của `ac5f876`, chưa có hai bản sửa: cùng hai câu ra "Quán Sủnise", xuống dòng, "Rất ngon " và "Sủnise", hai dấu cách, "car " (sai 3/3 mỗi app), còn câu dùng dấu cách thay cho Return hay Tab ra đúng ở cả hai app (1/1). Ca hồi quy `restore-return` (`scripts/selftest/typing/regression-cases.tsv`) chạy cả trên Zed, cùng ca đối chứng `restore-space`. Ô đó cũng chạy riêng được bằng `scripts/selftest/typing/run.sh --apps zed --delay 80 --jitter 30 --word-pause 250`, với chuỗi phím và đáp án của ca đó.

Mã nguồn của Zed 1.32.0 cho thấy vì sao Return không tới bộ gõ (`crates/gpui_macos/src/window.rs`, hàm `handle_key_event`). Khi ô không có chữ đánh dấu, Zed đưa phím có ký tự cho bảng phím tắt của nó trước. Return mang ký tự "\n", và trong trình soạn thảo Return gắn với `editor::Newline` (`assets/keymaps/default-macos.json`), nên Zed tự xuống dòng và không gửi phím cho bộ gõ. Zed chỉ gửi phím cho bộ gõ trước bảng phím tắt khi ô đang có chữ đánh dấu, khi phím không mang ký tự (mũi tên, Esc), hoặc khi nguồn đầu vào là chế độ nhập không gõ được chữ ASCII và phím không mang ký tự điều khiển. Return và Tab mang ký tự điều khiển, nên đổi khai báo ASCII của Dấu không đưa hai phím này tới bộ gõ. Phím không có phím tắt nào nhận, như chữ cái và dấu cách, đi tiếp tới bộ gõ. Bảng phím tắt JetBrains (`base_keymap`) không gán lại Return trong trình soạn thảo. Tab mang ký tự "\t" và đi cùng đường với Return.

Log của lượt sai thứ nhất ngày 20/12/2026 cho thấy chỗ Dấu thấy được ranh giới. Phím "R" sau Return được chèn nguyên và không hỏi gì. Ở phím "a" kế tiếp, câu trả lời là 13 trong khi Dấu theo dõi 12, và Dấu đọc 13 đơn vị, tức "Quán Sủnise", xuống dòng và "R". Chữ đó đủ để thấy dòng mới nằm ngay sau "Sủnise" và ngay trước chữ "R" Dấu vừa gõ. Theo D4 (ý "Ranh giới từ không tới bộ gõ"), ở lần đọc đó Dấu khôi phục "Sunrise" và bắt đầu "Ra" trong cùng một lần thay. Với "windows↩carr ", lần đọc có ở phím "c", nơi từ dài quá 7 chữ cái (D33); Dấu khôi phục "windows" và bắt đầu "c" ở đó. Hai ca này đúng trong `UnseenWordEndTests`; ca "Sunrise" đúng trên Zed (đoạn trên). Dấu không chờ các lần đọc vốn có đó: ở app chưa đưa Return cho bộ gõ, Dấu hỏi ở mọi phím mà Return đó có thể làm đổi chữ ([`UnseenEdits.md`](research/UnseenEdits.md) mục 4). Khi sau Return là mũi tên hay phím tắt thì Dấu hỏi và đọc riêng ở phím đó hoặc lúc ⌘ nhấn xuống. Đo ngày 22/12/2026 trên máy M1 Pro, macOS 27.3.1, Zed 1.33.0, Telex, 80 ± 30 ms (nghỉ 250 ms sau mỗi từ), bản Release `b39c76b`: "Quans Sunrise↩←" và "Quans Sunrise↩" rồi ⌘S đều ra "Quán Sunrise" (đúng 3/3 mỗi câu, ca hồi quy `return-arrow` và `return-save`). Đối chứng là bản Release `8bfbfd9`, chưa có bản sửa: hai câu đầu ra "Quán Sủnise" (sai 3/3 mỗi câu). Zed gửi cho bộ gõ sự kiện ⌘ nhấn và nhả nhưng không gửi phím S. Zed gửi cho bộ gõ cả sự kiện ⌃ nhấn và cú bấm chuột, trước khi dời con trỏ (bảng dưới).

Đo ngày 23/12/2026 cùng máy và nhịp gõ, bản Release `1472ff1`, D20 bật, đúng 1/1 mỗi câu trên Zed: "program↩tooi " ra "program", "tôi"; "cha↩w " ra "cha", "ư", kể cả khi dòng thụt 16 dấu cách; "anh↩anh↩quas " ra "anh", "anh", "quá"; "nh↩em↩Raats " ra "nh", "em", "Rất"; "- xin↩xin " và "ban↩worry " giữ nguyên chữ. Các ca `restore-return`, `return-arrow`, `return-save` và `undo-redo` cũng đúng 1/1 trên Zed; `restore-return`, `arrow-edit`, `undo-redo` và `select-all-mid-word` đúng 1/1 mỗi ô ở TextEdit, Safari, Chrome và VS Code (tệp). Với D20 tắt, bản `1472ff1` đúng 10/10 câu cùng loại (Return rồi gõ tiếp, dòng thụt, mũi tên, ⌘S), và câu đối chứng "Tooi yeeu Ha ←f" xác nhận D20 đang tắt.

Bốn nhóm thao tác ngay sau Return từng sai trên Zed, đo ngày 23/12/2026 cùng máy và nhịp gõ, mỗi ô 1 lượt. "Chưa sửa" là bản Release `1472ff1` với D20 bật. "Đã sửa" là bản Release có mã của `c4bd529` với D20 bật và D20 tắt; hai câu có dấu * chỉ đo với D20 bật và xét bằng ảnh chụp trước khi đọc lại chữ, vì ⌘A của lần đọc lại cũng làm Dấu khôi phục từ.

| Thao tác | Câu thử | Chưa sửa | Đã sửa |
|---|---|---|---|
| Zed tự thêm "// " (tệp Rust) hay "- " (tệp Markdown) vào dòng mới | "// program↩tooi " | "// tooi" | "// tôi" |
| | "- Sunrise↩w " | "- Sủnise", "- w" | "- Sunrise", "- ư" |
| ⌫ sau Return | "address↩xin⌫d↩ddi " | dòng cuối "ddi" | "đi" |
| | "law↩n⌫nh↩ddi " | chưa đo | "law", "nh", "đi" |
| Bấm chuột vào dòng 1 | "Quans Sunrise↩", bấm * | "Quán Sủnise" | "Quán Sunrise" |
| | "Quans Sunrise↩", bấm, " nhes " | "Quán Sủnise nhé" | "Quán Sunrise nhé" |
| ⌃E | "Quans Sunrise↩⌃E" * | "Quán Sủnise" | "Quán Sunrise" |

Bản đó cũng đúng 1/1 ở mọi câu của đoạn trên trừ "- xin↩xin " và `undo-redo` (chưa đo lại), và ở các câu sau, D20 bật: ⌃E hay ⌃B rồi gõ tiếp, bấm chuột vào dòng 2 rồi gõ tiếp, "- xin↩tooi ddi ", "ban⌫n↩tooi ". Return là phím cuối cùng thì từ trước nó vẫn hiện như khi đang gõ ("Sủnise") tới thao tác kế tiếp. Các ca `word-edits`, `undo-redo`, `arrow-edit` và `restore-return` cũng đúng 1/1 mỗi ô với bản đó ở TextEdit, Safari, Chrome và VS Code (tệp), ngay sau khi Dấu khởi động lại; chưa đo cú bấm chuột ở bốn app đó.

Cách nhận ra ô chọn rồi gõ (D4, ý "Ô chọn rồi gõ") đo cùng ngày, cùng máy, với bản Debug của bản sửa, ở Telex. Bảng trên đo ở Telex đơn giản. Các câu thử không có "w", nên ra cùng chữ ở hai chế độ.

- Ở mọi ô trong bảng trừ WebStorm, lần hỏi `selectedRange` ngay sau lần thay đầu tiên trả vị trí con trỏ ngay sau chữ mới. Dấu nhận ô là ô áp chữ ngay, nên Return vẫn khôi phục như trên. "Chaof Sunrise↩carr " cho kết quả như bảng ở 3/3 lượt mỗi ô. "Sunrise↩carr " cho kết quả như bảng ở 1/1 lượt mỗi ô (không chạy lại Zed).
- Câu `edit` của `scripts/selftest/load/run.sh` gõ 5 ms một phím ra đúng ở Grok Build, VS Code, Chrome và Safari. Grok Build và VS Code đúng 6/6 lượt mỗi app, còn Chrome và Safari đúng 3/3. Ở Grok Build và VS Code, các lần hỏi phần lớn không trả câu nào rõ loại. Không lần nào trả vùng vừa thay.
- Không ô nào ngoài WebStorm được nhận là ô chọn rồi gõ.
- Tab ngay sau "Sunrise" (`'Sunrise⇥carr '`, đọc lại không có đáp án, Telex, bản sửa, 1/1 mỗi ô): VS Code, Grok Build và Xcode ra "Sunrise", Tab, "car ". Ở Sublime Text 4215, log không có bản ghi phím nào cho Tab; ở chỗ của Tab, Dấu nhận `commitComposition`, còn lượt đối chứng với dấu cách không có lời gọi đó. Dấu kết thúc từ ở lời đòi đó (D4, ý "Khi app đòi chốt từ"), nên chữ ra "Sunrise" (đoạn trên). Keymap mặc định của Sublime gán Tab cho lệnh `insert` mà không kèm điều kiện, còn Return chỉ có các gán kèm điều kiện. Vì sao Sublime không đưa Tab cho bộ gõ thì chưa rõ.
- Lời đòi chốt từ cũng đến khi đổi ô nhập, ứng dụng hay nguồn đầu vào, và khi đó con trỏ vẫn ngay sau từ. Log Debug trên máy M3 Max, gồm các lượt hồi quy và đo tải từ ngày 18 đến 20/12/2026, có 166 lần `commitComposition` có `deactivateServer` theo ngay sau. Khoảng cách giữa hai lời gọi lâu nhất là 13,7 ms. Những lần có từ đang gõ đều thuộc ca đổi nguồn đầu vào (`source-switch`) ở chín ô của bộ hồi quy; những lần còn lại đến ngay sau `activateServer`, lúc chưa có từ. Ở ba lượt Tab của Sublime Text, không có `deactivateServer` nào theo sau, và phím kế tiếp tới sau 56 đến 109 ms. Vì vậy D4 chờ 30 ms trước khi xét lời đòi chốt từ.

### 5.14 Warp

Ô `warp` của `scripts/selftest/typing/run.sh` mở một cửa sổ Warp trên thư mục của lượt chạy bằng URI `warp://action/new_window`; focus nằm ở ô lệnh (`AXTextArea` "text entry area"). Cửa sổ mà URI mở trong một Warp vừa khởi động thì mất phím của bộ gõ: ngày 21/12/2026, ở 6/7 lượt không phím nào tới ô lệnh hoặc phím dừng giữa câu, cả với Dấu lẫn Telex của Apple, trong khi phím của bố cục U.S. vẫn tới. Khi Warp đã chạy vài giây, ô đọc đủ chữ ở 8/8 lượt, nên ô mở Warp trước và chờ 8 giây rồi mới mở cửa sổ. Người dùng mở Warp như bình thường thì không gặp lỗi này: mở bằng `open -a Warp` (Warp không nằm trên Dock của máy đo) rồi gõ ngay khi cửa sổ của Warp hiện ra, sau 0,6–0,9 giây, cả câu "banh mi ngon " tới đủ ở 3/3 lượt với Dấu, 1/1 với Telex của Apple và 1/1 với bố cục U.S. Đo ngày 21/12/2026 trên máy M1 Pro, macOS 27.2.1, Warp 0.2026.12.16, 120 ms, `--keys 'Tieengs Vieetj' --expect 'Tiếng Việt'`, mỗi ô 1 lượt:

| Ô | Kết quả |
|---|---|
| Dấu Release `1313fa3`, thay tại chỗ | sai: nguyên chuỗi phím "Tieengs Vieetj" |
| Dấu Debug cùng mã, thay tại chỗ | sai: nguyên chuỗi phím; nhật ký ghi `sel=0,0` ở mọi lần hỏi và `kind=mismatch` ở bốn phím đặt dấu |
| Dấu Debug, gạch chân (`--underline`) | đúng "Tiếng Việt" theo ảnh chụp; nhật ký ghi `kind=mark` rồi `kind=commit` ở mỗi từ |
| Telex của Apple | đúng "Tiếng Việt" bằng chữ đánh dấu, theo ảnh chụp |

Ô lệnh của Warp nhận phím qua bộ gõ nhưng luôn báo con trỏ ở `{0,0}`, khớp ghi chú thiết kế của XKeyIM ([`WebEditorInput.md`](research/WebEditorInput.md) mục 2). Chữ đọc được không khớp chữ Dấu vừa gõ, nên Dấu không thay mà để phím đi nguyên. Với chữ đánh dấu, ⌘A không chọn được chữ đang soạn nên script không đọc lại được chữ; ảnh chụp là bằng chứng. Warp mang nhãn "Đề xuất" (D13, D43).

Return ngay sau từ gạch chân bị nuốt, như ở Ghostty. Cùng ngày, máy và bản Debug, `--keys 'echo Vieetj > out.txt↩' --expect 'Việt'`: ô `warp` chạy dòng lệnh trong thư mục của lượt chạy và đọc chữ từ `out.txt`. Không có file thì dòng còn nằm trong ô lệnh và script đọc dòng đó.

| Ô | Kết quả |
|---|---|
| Dấu, gạch chân | Return bị nuốt 3/3: dòng "echo Việt > out.txt" còn trong ô lệnh |
| Telex của Apple | Return bị nuốt 1/1, như Dấu |
| Dấu, gạch chân, dấu cách trước Return (`… out.txt ↩`) | đúng "Việt" 1/1 |
| Dấu, thay tại chỗ | Return chạy dòng, file ghi "Vieetj" 1/1 (chữ sai như trên) |

### 5.15 Figma

Figma có hai loại ô: lớp chữ trên vùng thiết kế (công cụ Text) và ô nhập thường, như ô tên file. Đo ngày 25/12/2026 trên máy M1 Pro, macOS 27.3.1, Figma 126.13.7, bản Debug `d07947e`, 120 ms giữa hai phím, trong một file nháp trống. Mỗi ca gõ vào một lớp chữ mới. Trừ lượt thay tại chỗ đầu tiên, lớp được tạo bằng bố cục U.S. rồi mới đổi sang bộ gõ cần đo. Chữ đọc lại bằng ⌘A ⌘C, và với câu gõ bằng U.S. thì chữ đọc lại khớp ảnh chụp.

| Ô | "Hoom nay troiwf ddepj quas " | "hoc ⌫j " |
|---|---|---|
| Vùng thiết kế, thay tại chỗ | sai 3/3: "Hôm nay troiơiời đepẹp quá" (một lượt ở 80 ± 30 ms) | sai 2/2: "hocọc" |
| Vùng thiết kế, gạch chân | đúng 3/3 (một lượt ở 80 ± 30 ms) | "hocj" 1/1, vì gạch chân không có D20 (mục 6.8) |
| Vùng thiết kế, Telex của Apple | đúng 2/2 | chưa đo |
| Ô tên file, thay tại chỗ | đúng 1/1 | đúng 1/1: "học" |

- Trên vùng thiết kế, lần thay một ký tự ra đúng ("ô", "đ", "á"), còn lần thay hai ký tự chỉ thêm chữ mới mà không xoá chữ cũ ("oi" thành "oiơi").
- Vị trí con trỏ mà Figma trả lời ở vùng thiết kế giống hệt ở ô tên file, ở cả bảy lần thay của hai chuỗi phím. Vì vậy Dấu không phân biệt được hai loại ô bằng `selectedRange`. Lỗi nằm ở phía Figma: ô ẩn nhận phím thay đúng, còn phần vẽ lên vùng thiết kế không xoá chữ cũ. Cơ chế và ba cách gửi khác đã thử, đều sai, nằm ở [`FigmaInput.md`](research/FigmaInput.md).
- Khi phím đầu tới ngay sau lúc đổi nguồn đầu vào từ Dấu, Telex của Apple ra "HHoom" ở từ đầu một lần. Lỗi này chưa tái hiện sau 2 lượt có chờ 0,6 giây.
- Figma mang nhãn "Đề xuất" (D13). Gạch chân áp cho cả app, nên các ô nhập thường cũng mất D20 khi bật; gạch chân ở các ô đó chưa đo.

### 5.16 Spotlight

Trên macOS 27.3, ⌘Space mở ô tìm của `Siri AI.app` (`com.apple.campo`), một ô chữ của AppKit. Dấu gõ đúng ở ô này, kể cả khi gõ nhầm rồi ⌫ giữa từ. Spotlight vẽ một gợi ý ngay sau từ mà không báo cho bộ gõ, và dùng lần ⌫, ⌥⌫ hay ⌘⌫ đầu tiên để bỏ gợi ý đó, nên chữ còn nguyên cho tới lần bấm sau. Dấu biết lần ⌫ đó không xoá gì khi con trỏ và từ ngay trước nó còn nguyên (D11 (Kiểm tra ngữ cảnh), ý "⌫ trong từ").

Phép đo ngày 27/12/2026 chạy trên máy M3 Max, macOS 27.3, Telex. `scripts/selftest/typing/boxes.sh --sentences` gõ các câu của [`spotlight-sentences.tsv`](../../scripts/selftest/typing/spotlight-sentences.tsv), một lượt mỗi câu ở mỗi nhịp. Bộ câu đi theo điều người ta làm ở ô tìm: gõ thẳng, dừng rồi mới bỏ dấu, xoá rồi gõ lại, xoá cả từ hay cả câu, đưa con trỏ về giữa, chọn kết quả, hoàn tác, đóng rồi mở lại. ⌫ gõ như người nhìn ô, tức là bấm lại khi chữ chưa mất, trừ các câu xoá theo nhịp mà không nhìn.

| Bộ gõ | Ô | Nhịp | Câu đúng | Câu có xoá | Lần xoá đầu ô giữ lại |
|---|---|---|---|---|---|
| Release `58a0c10`, chưa có luật ở D11 | Spotlight | 80 ± 30 ms | 22/34 | 22/34 | 27 |
| Release `5a94fcf6` | Spotlight | 80 ± 30 ms | 59/61 | 36/36 | 29 |
| Release `5a94fcf6` | Spotlight | 45 ± 16 ms | 59/59 | 36/36 | 24 |
| Release `1ffd69f8` | Spotlight | 80 ± 30 ms | 36/36 | 36/36 | 29 |
| Release `5a94fcf6`, đối chứng | Sublime Text 4215 | 80 ± 30 ms | 54/54 | 35/35 | 0 |
| Release `5a94fcf6`, đối chứng | TextEdit 1.21 | 20 ± 7 ms | 32/34 | 32/34 | 0 |

Bản `1ffd69f8` chỉ khác bản `5a94fcf6` ở phím ngay sau ⌫ và ở phím bổ trợ nhấn riêng ngay sau ⌫, nên ở bản đó chỉ các câu có xoá được gõ lại.

- **Hai câu sai ở Spotlight là gõ tiếp ngay sau khi bấm ↓.** ↓, → và Tab đưa focus sang danh sách kết quả. Phím đầu tiên gõ ở đó do Spotlight tự chèn vào ô, nên phím dấu ra chữ cái ("nhac", ↓, "j vui" ra "nhacj vui") và dấu cách mất ("thowif tieets", ↓, "␣Ddaf Latj" ra "thời tiếtDdaf Lạt"). Từ mới gõ ở đó vẫn đúng ("thowif tieets␣", ↓, "Ddaf Latj" ra "thời tiết Đà Lạt").
- **Người xoá theo nhịp mà không nhìn thấy thừa một chữ**, vì ô giữ lại lần ⌫ đầu ("ngol⌫n" ra "ngoln"). Chữ gõ sau đó đúng theo chữ đang hiện.
- **Gõ tên ứng dụng rồi bấm Return ngay thì ứng dụng vẫn mở đúng.** Có tên chỉ hiện đúng ở Return, vì tới lúc đó Dấu mới trả lại các phím (D4 (Từ nước ngoài)): "textedit" hiện "tễtdit", "font book" hiện "font bôk", và Spotlight tìm theo chữ dở đó trong lúc gõ. `scripts/selftest/typing/spotlight-open-app.sh` gõ hai tên này ở 80 ± 30 ms: 6/6 lượt bấm Return ngay sau chữ cuối mở đúng TextEdit và Font Book, sau 0,3–1,1 giây.
- **Hai câu sai ở TextEdit** là lỗi khi macOS vừa sửa từ trước (mục 6.1), không phải do ⌫.
- Chưa đo Spotlight của macOS cũ hơn 27.3, bấm chuột vào giữa chữ trong ô và chế độ gạch chân.

### 5.17 Từng ô của 24 ứng dụng

`scripts/selftest/typing/boxes.sh` gõ vào từng ô của danh mục [`text-boxes.tsv`](../../scripts/selftest/typing/text-boxes.tsv) ngày 27/12/2026, trên máy M3 Max, macOS 27.3, Telex, bộ gõ bản Release `58a0c10`. Phím gửi ở 80 ± 30 ms. Ô chính gõ năm hay sáu câu; ô phụ gõ một câu, sai thì gõ thêm các câu còn lại. Các câu gồm gõ nhầm rồi ⌫, thêm dấu cho từ đã gõ, từ tiếng Anh, ⌘A rồi gõ đè và nghỉ 0,9 giây giữa từ. Mỗi câu gõ một lượt, nên bảng này chưa loại được lỗi chập chờn. Terminal, Ghostty và LibreOffice gõ khi bật gạch chân, như nhãn "Đề xuất" của chúng khuyên. Spotlight nằm ở mục 5.16.

| Ứng dụng | Ô đúng ở mọi câu | Ô có câu sai |
|---|---|---|
| Finder 27.3 | đổi tên tệp, đổi tên hàng loạt, tên trong cửa sổ Thông tin, thẻ, nhận xét, ô tìm, Đi tới thư mục, Kết nối máy chủ | |
| Lời nhắc 7.0 | tên việc, ghi chú, thẻ, ngày, tên danh sách, tên mẫu, ô tìm | |
| Lịch 27.0 | tạo sự kiện nhanh, ô tìm | |
| Tin nhắn 26.0 | ô soạn tin, người nhận, ô tìm | |
| Mail 16.0 | tiêu đề, người nhận, ô tìm, tên hộp thư | |
| Ghi chú 4.13 | ô tìm, tên thư mục | |
| TextEdit 1.21 | tên tệp khi lưu, đổi tên tệp, ô tìm | |
| Pages 16.0 | thân bài, nhận xét, ô tìm | |
| Safari 27.3 | thanh địa chỉ, ô trong trang, tìm trong trang, tìm thẻ, tên dấu trang | |
| Chrome 159.0.8154.113 | thanh địa chỉ, ô trong trang, tìm trong trang | |
| Firefox 162.0.2 | thanh địa chỉ, tìm trong trang | |
| Edge 159.0.4402.72, Brave 159.1.101.68, Zen 1.28b | thanh địa chỉ | |
| Vivaldi 8.3.4191.64 | thanh địa chỉ | Lệnh nhanh |
| ChatGPT 26.1218.51550 | ô nhắn, tìm trong trang | |
| Telegram 13.3.0 | ô tìm | |
| VS Code 1.151.1 | ô nhắn Copilot, lời commit, bảng lệnh, tìm trong tệp, tìm trong dự án | |
| Zed 1.33.0 | khung trợ lý, lời commit, bảng lệnh, tìm trong tệp | terminal |
| Sublime Text 4215 | tìm trong tệp, bảng lệnh | |
| Xcode 27.3 | tìm trong tệp | |
| Terminal 2.15 | | ô Tìm, tên thẻ |
| Ghostty 1.4.0 | | ô Tìm, bảng lệnh |
| LibreOffice 26.8.4.1 | | ô bảng tính, ô Tìm |

Các chỗ sai:

- **Terminal và Ghostty, các ô không phải màn hình lệnh.** Khi gạch chân, phím bấm ngay sau một từ để lại ký tự của nó trong ô thay vì làm việc của nó. Sau "thời tiết" trong ô Tìm của cả hai app, Return để lại U+000D, Tab để lại U+0009 và → để lại "OC". ← để lại "OD" ở cả bốn ô. Ở Terminal, ô Tìm sau Return trông trống trơn, vì ô cuộn sang dòng thứ hai. Tắt gạch chân thì cả bốn ô đúng, kể cả thêm dấu cho từ đã gõ; ở hai ô Tìm, mũi tên và Return cũng làm đúng việc của chúng. Luật của D13 cho màn hình terminal gửi ký tự của phím cùng chữ chốt, và nhận ra màn hình đó khi con trỏ đứng ngay sau từ đang gạch chân (`MarkedComposer.isTerminalView`). Các ô này cũng trả con trỏ ở đúng chỗ đó.
- **Thêm dấu cho từ đã gõ khi gạch chân** ("me ⌫j" ra "mej") không có ở Terminal, Ghostty và LibreOffice, vì chế độ gạch chân không có D20 (mục 2).
- **Terminal trong Zed** lặp chữ khi không gạch chân ("Tooi yeeu" ra "Toôi yeeu"). Bật gạch chân thì đúng ở các câu không thêm dấu cho từ đã gõ.
- **Lệnh nhanh của Vivaldi** giữ "thowif" ở từ đầu tiên trong 1 trên 2 lượt, 0,8 giây sau khi mở. Telex của Apple ở cùng ô ra "tời". Các từ sau đều đúng.

#### Ô nào thì ra sao

Bảng này xếp 106 ô đã gõ của danh mục theo thứ vẽ ra ô. "Đúng tại chỗ" là đúng khi không gạch chân; bốn ô phụ của Terminal và Ghostty tính theo lượt tắt gạch chân.

| Ô do ai vẽ | Số ô | Đúng tại chỗ | Cần gạch chân | Còn sai |
|---|---|---|---|---|
| macOS: ô chuẩn của hệ thống, cả trong app khác như Telegram và Ghostty | 46 | 46 | 0 | 0 |
| Trang web, kể cả app dựng bằng Electron | 30 | 29 | 0 | 1 (Lệnh nhanh của Vivaldi) |
| Ứng dụng tự vẽ | 23 | 18 | 5 (LibreOffice ba ô, CapCut, Figma) | 0 |
| Khung terminal, ở bảy ứng dụng | 7 | 0 | 7 | 0 |

- **Kết quả đi theo thứ vẽ ra ô, không theo ứng dụng hay công dụng của ô.** Có 23 nhóm từ hai ô trở lên cùng ứng dụng và cùng loại, gồm 79 ô; 22 nhóm cho cùng một kết quả ở mọi ô. Nhóm khác duy nhất là trang web trong Vivaldi.
- **Khung terminal luôn cần gạch chân**, kể cả khi nó nằm trong một trình soạn mã có mọi ô khác đúng tại chỗ (VS Code, Grok Build, Zed, WebStorm).
- **Gạch chân bật theo ứng dụng, còn nhu cầu là của từng ô.** Bốn ô phụ của Terminal và Ghostty đúng tại chỗ và chỉ sai vì gạch chân của cả ứng dụng.
- **Gợi ý tự điền chỉ gây hại khi ô giấu nó với bộ gõ.** Spotlight giữ ⌫ đầu tiên cho một gợi ý mà bộ gõ không thấy, nên ô này cần luật riêng của D11 (mục 5.16). Thanh địa chỉ của bảy trình duyệt gõ đúng cùng câu đó mà không cần luật ấy.
- **Từ đầu tiên ngay sau khi ô vừa mở là chỗ dễ hỏng**, với cả Telex của Apple: Lệnh nhanh của Vivaldi và Safari vừa mở (mục 5.1).

Một ứng dụng mới vì vậy cần gõ ở một ô cho mỗi loại, thêm khung terminal nếu có. Với 106 ô này thì 50 ô là đủ để gặp mọi kết quả, trừ Lệnh nhanh của Vivaldi.

## 6. Giới hạn đã biết

### 6.1 Tự sửa chính tả của macOS đè lên chữ đã giữ

- Ở ứng dụng bật tự sửa chính tả, khi phía trước là một câu tiếng Việt, macOS 27.2 có thể sửa chữ tiếng Anh vừa gõ thành chữ tiếng Việt ("…Sunrise car␣" → "cả"). Dấu và Telex của Apple đều gặp. Log của Dấu chỉ có `pass`. Hiện tượng hết khi tắt "Correct Spelling Automatically". Với bàn phím U.S. thì chưa kiểm. macOS sửa chữ sau khi Dấu đã trả đúng chữ, nên bản sửa đè lên kết quả gõ đúp ("carr" → "car").
- Chữ cái đứng một mình cũng bị đổi ("Mình chọn phương án d." → "Mình chọn phương án Đ.").
- Từ quên dấu có thể bị sửa thành một từ khác ý người gõ ("Bé xây lâu đài cat␣" → "cắt"). Nếu người gõ quay lại thêm dấu lúc đó, Dấu tính trên chữ đang hiện ("cắt" + ⌫s → "căts"). Dấu không đoán từ người gõ định viết.
- Tự sửa cũng sửa các từ mà D4 trả về chuỗi phím (12/11/2026, `typing/run.sh --keys`, 30 ms, một lượt mỗi câu). Mail sửa "ddep" → "đẹp", "vieet" → "việt", "ddungsg" → "đúng". Notes sửa "vieet" → "việt", "ddungsg" → "đúng", nhưng "ddep" → "đé". Ở hai app này, với ba từ thử và một lượt mỗi câu, tự sửa che phần lớn nhóm lỗi K1 ([`EditingTypedText.md`](research/EditingTypedText.md) mục 3). Số đo này chưa đủ để nói cho các app khác có tự sửa. Ở ứng dụng không có tự sửa (Chrome, trình soạn thảo mã), nhóm lỗi này vẫn còn.
- Các ca đã thấy đều là chữ còn thiếu dấu lúc bấm dấu cách. Từ đã gõ dấu ngay trong từ không bị sửa ở lần đo nào ("Bé xây lâu đài cats␣" → "cát", gõ tay).
- Có một ngoại lệ. Ngày 23/11/2026 (máy M3 Max, macOS 27.2.1), Notes sửa "mình đi" thành "mình dì" trong chuỗi `std` ở 30 ms, với cả Dấu (3/3) lẫn Telex của Apple (1/1). Log của Dấu cho thấy "đ" được thay đúng chỗ và không còn phép thay nào ở từ đó. Ngày 22/11, cùng ô vẫn ra "đi". Ngày 13/12/2026 (máy M3 Max, macOS 27.2.1, bộ hồi quy với bản Release của `5c52b8b`), TextEdit cũng sửa "đi" thành "dì", với cả Telex của Apple. Ngày 29/12/2026 (macOS 27.3), TextEdit, Safari và Tin nhắn cũng sửa như vậy ở "chạy nhanh đi con", nhưng để nguyên "đi" ở "chúc em đi học vui"; cả ba còn sửa "ông" thành "ổng" ở "hè sauu ông về". Vì sao hệ thống bắt đầu sửa từ này thì chưa rõ.
- **Một chữ gõ thừa ở cuối từ trước.** Ở từ không dấu, macOS bỏ chữ thừa ngay sau dấu cách ("Trangg" thành "Trang", "xinhh" thành "xinh"), nên con trỏ lùi một chữ so với chỗ Dấu theo dõi. Dấu đi theo chữ của app (D11 (Kiểm tra ngữ cảnh), ý "App trả lời chậm"), nên từ sau ra đúng, kể cả khi bấm ⌫ quay lại từ macOS vừa sửa rồi gõ tiếp. Chữ macOS tự sửa không tính là sai, kể cả khi macOS sửa một từ đúng (ý trên): trong 87 câu của bản `fe408af9` dưới đây, 9 câu có "đi" thành "dì" và 4 câu có "ông" thành "ổng", theo bộ kiểm chính tả của máy (`SystemCorrection.swift`). Phép đo ngày 27 và 29/12/2026 chạy trên máy M3 Max, macOS 27.3, Telex: `scripts/selftest/typing/boxes.sh --sentences` gõ một lượt mỗi câu của [`correction-sentences.tsv`](../../scripts/selftest/typing/correction-sentences.tsv).

  | Bộ gõ | Nhịp | TextEdit 1.21 | Safari 27.3, ô một dòng trong trang | Tin nhắn 26.0, ô soạn tin |
  |---|---|---|---|---|
  | Release `4a9ddc20`, chưa có ý đó ở D11 (27/12) | 80 ± 30 ms | 9/19, sai như "chúc em dđi học vui" | chưa gõ | chưa gõ |
  | Release `fe408af9` (29/12) | 80 ± 30 ms | 24/24 | 24/24 | 24/24 |
  | Release `fe408af9`, năm câu `fast-` (29/12) | 25 ± 9 ms | 5/5 | 5/5 | 5/5 |

  Có câu chưa thử được gì vì macOS để nguyên chữ thừa: ở 80 ± 30 ms là "Trangg", "vuii", "anhh", "sauu", "ngoann" và "minhh" ở cả ba ứng dụng; ở 25 ± 9 ms là "mangg" ở cả ba và "khii" ở Tin nhắn.
- Từ tiếng Anh viết sai không bị sửa ở lượt đo ngày 26/12/2026 (máy M3 Max, macOS 27.3, TextEdit 1.21 và Notes 4.13, bản Debug của `590a783e`, 120 ms): "untill", "usefull" và "carefull" còn nguyên ở cả 8 ô, dù `NSSpellChecker` có chữ sửa cho "usefull" và "carefull".
- **Tự viết hoa đầu câu của macOS bỏ sót phần lớn từ tiếng Việt, với cả Dấu lẫn Telex của Apple.** Đo ngày 28/12/2026 (máy M1 Pro, macOS 27.3.1, bản Release `4a9ddc2`, 80 ± 30 ms, nghỉ thêm 250 ms sau mỗi dấu cách) bằng hai đoạn gõ toàn chữ thường: `hoom nay vui lawms. mej naaus phowr ngon. anh veef sowms! cos banhs mif nuwax? mai ddi chowi nhes.↩tooi thichs lawms.↩nos khen hay↩chij cuwowif tuwowi. ` và `mej vuwaf khoer laij. trowif ddepj quas! bef⌫es cuwowif vui? ddi chowi thooi. windows chayj toots. uwowcs mow bay xa... nghe hay lawms.↩banj tooi towis.↩↩cuoocj hopj xong sowms↩hoom sau laij gawpj. `.
  - Ở TextEdit 1.21 (2 lượt), Notes 4.13 và Mail 16.0 (1 lượt mỗi app), từ đầu câu có phím cuối chỉ thêm chữ (`hoom`, `anh`, `mai`, `tooi`, `ddi`) được viết hoa 24/24. Từ có phím cuối làm đổi chữ (`mej`, `cos`, `nos`, `chij`, `trowif`, `banj`…) được viết hoa 0/40. Hai bộ gõ cho cùng số. Ranh giới câu (`.`, `!`, `?`, xuống dòng) không đổi kết quả. "windows" ở đầu câu lúc được viết hoa, lúc không.
  - Tắt "Correct Spelling Automatically" của TextEdit thì không từ nào được viết hoa (0/17 mỗi bộ gõ), dù "Capitalize words automatically" vẫn bật.
  - Ở ô `textarea` của trang thử trên Safari và Chrome, không từ nào được viết hoa (0/17 mỗi bộ gõ, mỗi trình duyệt). Trang thử đặt `spellcheck="false"`.
  - `NSSpellChecker.requestCandidates` có đề xuất chữ hoa cho cả hai loại từ. Vì sao app không áp đề xuất sau một lần thay chữ thì chưa rõ.
- **Tuỳ chọn "Tự viết hoa đầu câu" của Dấu (D46 (Viết hoa đầu câu)) viết hoa đúng mọi từ đầu câu đã đo.** Đo ngày 28/12/2026 (máy M1 Pro, macOS 27.3.1, bản Release `278ab9b1`, Telex, 80 ± 30 ms, một lượt mỗi ô, tuỳ chọn bật) bằng hai đoạn văn của gạch đầu dòng trên.
  - TextEdit 1.21, Notes 4.13, Mail 16.0 và ô `textarea` trên Safari và Chrome đúng 17/17 từ đầu câu mỗi app. Trình soạn thảo TipTap trong Chrome đúng 8/8 từ của đoạn thứ nhất. "nghe" sau `...` vẫn là chữ thường.
  - Ở Safari và Chrome, `i⌫iphone` và `i⌫ipad` ở đầu câu giữ chữ thường (4/4). "chaop" xoá bằng ⌥⌫ rồi gõ lại `chaof` ra "Chào" (2/2). Ở ba app AppKit, macOS tự sửa hai từ đó thành "iPhone" và "iPad".
  - Ở VS Code (tệp) và Terminal, chữ đầu câu giữ nguyên chữ thường ("tôi đi. iphone đẹp quá.").
  - Từ macOS vừa sửa không làm sai chữ hoa: `vuowfn nhieefu hoa lann. ddepj lawms. nhows mangg ddoof awn. mej naaus phowr  banj awn nhes.` viết hoa đúng cả năm đầu câu ở TextEdit và ô một dòng trong Safari (1/1 mỗi ô; 29/12/2026, máy M3 Max, macOS 27.3, bản Release `fe408af9`, 80 ± 30 ms).
- **Bàn phím U.S. của macOS viết hoa đủ mọi đầu câu ở app AppKit.** Đo ngày 28/12/2026 (máy M1 Pro, macOS 27.3.1, 90 ± 20 ms, một lượt mỗi ô) với `we are done. she is here! they left? it works.↩thanks for coming  see you soon. `. TextEdit, Notes và Mail viết hoa đúng 6/6 đầu câu mỗi app. Câu tiếng Anh đó không có phím nào làm đổi chữ đứng trước, khác với các từ tiếng Việt bị bỏ sót ở gạch đầu dòng về tự viết hoa của macOS. Ở ô `textarea` không đặt `spellcheck` trên Safari và Chrome, bàn phím U.S. viết hoa 0/6 đầu câu mỗi trình duyệt.
- **Hai dấu cách liền nhau thành dấu chấm khi gõ bằng Dấu (D47 (Hai dấu cách thành dấu chấm)).** Đo ngày 28/12/2026 (cùng máy, bản Release `e4fa13e2`, Telex, 90 ± 20 ms, "Add period with double-space" của macOS đang bật) với `mej naaus phowr  banj awn nhes  vui lawms. `, một lượt mỗi ô.
  - TextEdit 1.21, Notes 4.13, Mail 16.0, Safari 27.3.1 và Chrome 159 thành dấu chấm ở cả 9 ô (18/18 chỗ), gồm hai ô bật "Tự viết hoa đầu câu" (TextEdit, Chrome) và hai ô `textarea` không đặt `spellcheck` (Safari, Chrome). Khi tuỳ chọn đó tắt, macOS tự viết hoa "vui" ở ba app AppKit và bỏ sót "mẹ", "bạn".
  - VS Code 1.151 và Terminal 2.15 giữ nguyên hai dấu cách (1/1 mỗi app).
  - Khi macOS vừa sửa từ ở dấu cách đầu, dấu chấm đứng sau từ đã sửa: `vuowfn nhieefu hoa lann  ddepj lawms` ra "vườn nhiều hoa lan. đẹp lắm" ở TextEdit, ô một dòng trong Safari và ô soạn tin của Tin nhắn (1/1 mỗi ô; 29/12/2026, máy M3 Max, macOS 27.3, bản Release `fe408af9`, 80 ± 30 ms).
  - Ở Chrome khi trang bận (`--busy 300:1000`), hai dấu cách gõ sau ← không thay nhầm chỗ (`anh em x←  banj ` và `anh em x←⌫,  banj `, 2/2 mỗi chuỗi).
- **Gạch ngang và ngoặc kép:** `--` thành "—" ở TextEdit và Notes với cả Dấu lẫn bàn phím U.S., và ở TextEdit với Telex của Apple. Ngoặc kép giữ dạng thẳng ở mọi ô đó. Đo cùng ngày, một lượt mỗi ô.
- **Thay thế văn bản của macOS (Text Replacement) chạy khi gõ bằng Dấu.** Đo ngày 28/12/2026 (cùng máy và cùng bản), một lượt mỗi ô. Từ viết tắt không có phím dấu được thay đúng ở TextEdit và Notes với Dấu, và ở TextEdit với Telex của Apple và bàn phím U.S. Khi từ viết tắt có phím dấu, chữ trong ô phải trùng mục đã khai: `omw` gõ bằng Telex ra "ơm" nên không được thay, còn `omww` ra "omw" và thành "On my way!" (Dấu ở TextEdit và Notes, Telex của Apple ở TextEdit). Từ gõ tiếp vẫn có dấu đúng chỗ: `omww ddi chowi ` ra "On my way! Đi chơi" (TextEdit, 29/12/2026, máy M3 Max, bản Release `fe408af9`, 80 ± 30 ms). Mục viết tắt có chữ tiếng Việt, như "vđ", thì chưa đo.
- Hệ thống hiện chữ định sửa trong một bong bóng dưới từ khi người gõ dừng sau từ đó. Dấu cách chấp nhận chữ trong bong bóng.
- Giới hạn và cách Dấu xử lý nằm ở D4 (đoạn "Giới hạn đã biết") và D20 (ý "Từ hệ thống vừa sửa"). Người dùng hoàn tác bằng ⌘Z hoặc bấm vào chữ bị sửa.
- Tự sửa là thuộc tính của từng ô, do ứng dụng quyết định (ví dụ `NSTextView.isAutomaticSpellingCorrectionEnabled`, https://developer.apple.com/documentation/appkit/nstextview/isautomaticspellingcorrectionenabled).
- Câu mẫu của `typing/run.sh` đặt "carr" trước câu tiếng Việt để né hiện tượng này (chú thích đầu script).

### 6.2 Ứng dụng áp phím bất đồng bộ

- Chromium, Electron và Terminal áp phím bất đồng bộ. Khi phím đến dồn hay app bận, `selectedRange` trả vị trí cũ. Ảnh chụp cũ này không cập nhật trong lúc `handle` đang chạy: hỏi lại 10 lần, cách nhau 2 ms, vẫn y nguyên.
- Ngày 03/12/2026, trên máy M1 Pro, Dấu hỏi lại mỗi 2 ms trong 20 ms ngay sau lần đọc của phép chứng minh app chậm. Câu trả lời không đổi lần nào ở Terminal 2.15 khi phím dồn 10 ms (0/53, trong đó 33 lần app chậm thật), ở Chrome 158 (0/3) và ở Firefox 161 (0/19) khi trang bận ([`UnseenEdits.md`](research/UnseenEdits.md) mục 2).
- Nguyên nhân không phải do thiếu quyền Trợ năng. Bộ gõ không có quyền đó mà vẫn đúng khi phím không dồn, như Terminal đúng 9/9 ở 30 ms (13/12/2026, mục 5.5).
- Dấu xử lý theo D11 ý "App trả lời chậm" (cơ chế ở [`Architecture.md`](Architecture.md) mục "App trả lời chậm"). Dấu vẫn hỏi `selectedRange` ở phím có thay chữ và tự theo dõi vị trí con trỏ. Khi vị trí app trả khác, Dấu đọc chữ trước con trỏ một lần để chứng minh app chỉ chưa áp các thao tác vừa gõ, rồi thay ở vị trí tự theo dõi. Nếu không chứng minh được thì Dấu dựng lại hoặc reset.
- Ở các app đã đo, chữ tiếng Việt đúng, trừ app bỏ qua vùng thay (mục 6.8), vùng thiết kế của Figma (mục 5.15), Google Docs (mục 5.10) và Terminal. Ở Terminal, ⌫ và Return ngay sau một từ cần khôi phục làm Dấu ra sai chữ cả ở 120 ms, vì Terminal không đưa các phím đó cho bộ gõ (mục 6.5). Khi phím dồn từ 30 ms trở xuống, Terminal còn có lượt sai (mục 5.5).
- Dấu không dùng ba hướng sau. Hướng thứ nhất tự cộng dồn vị trí từ một vị trí gốc thay vì hỏi, nhưng vị trí gốc cũng là ảnh chụp cũ. VS Code còn đổi gốc toạ độ. Hướng thứ hai chờ ứng dụng rồi hỏi lại. Hướng thứ ba so chữ trước con trỏ bằng `attributedSubstring` làm phép thay, nhưng Safari trả chữ cũ, nên cách này hỏng cả Safari.
- Dữ liệu công khai không cho biết người gõ tay có khi nào gõ hai phím cách nhau dưới 10 ms hay không ([`CompetitorComparison.md`](research/CompetitorComparison.md) mục 3). Một người gõ tiếng Việt trong một phiên (02/12/2026, máy M1 Pro) có 4 trong 601 khoảng cách dưới 10 ms. Lúc tới bộ gõ, không khoảng nào dưới 2 ms.

### 6.3 Ô mật khẩu

Ở ô nhập bảo mật, ví dụ ô mật khẩu trong Safari, macOS giữ bàn phím `com.apple.keylayout.US` (nguồn mà TIS báo). Dấu không nhận phím nào. Đây là hành vi của hệ thống, không phải lỗi (gõ thử trên máy thật ngày 30/10/2026).

### 6.5 Terminal không gửi ⌫ và các phím không phải ký tự cho bộ gõ

Terminal xử lý ⌫ mà không đưa phím cho bộ gõ, nên Dấu không biết chữ đã bị xoá. Chữ ngay sau ⌫ vẫn như D32, vì Terminal cũng xoá chữ cuối cùng mọi dấu trên chữ đó. Nhưng phím gõ tiếp tính trên từ cũ ("tooi⌫s" ra "tôs"). D20 sau ⌫ cũng không chạy ("hocj"). Lỗi còn ở Terminal 2.15 ngày 03/12/2026 (120 ms, mục 5.5): "hoaf⌫f" ra "hoaf", "hoc ⌫j" ra "hocj". Ngày 12/11/2026 (`hoaf⌫` trong câu, 120 và 30 ms), Terminal ra "ho". Ở các app khác đã đo `hoaf⌫` (mục 5), ⌫ đều tới bộ gõ, kể cả các app có trình soạn thảo riêng như Zed, Xcode, Obsidian và Notion (mục 5.11).

Lỗi này còn làm chữ đã xoá hiện lại. Sau một ⌫ mà Dấu không thấy, chữ còn lại trong Terminal trùng một trạng thái cũ trong lịch sử thao tác của Dấu. Phép chứng minh app trả lời chậm (D11, ý "App trả lời chậm") coi đó là Terminal chưa áp các thao tác vừa gõ. Dấu vì thế thay ở vị trí nó theo dõi và đưa lại chữ đã bị xoá. Phép chứng minh đó giả định app áp đúng các thao tác Dấu gửi theo đúng thứ tự. Phép chứng minh không tính tới thao tác Dấu không thấy.

- Gõ `ha⌫as⌫as⌫as⌫` ở 120 ms (03/12/2026, máy M1 Pro, Terminal 2.15, Dấu bản Release `495145b`, mỗi đoạn đầu một lượt). Sau `ha⌫a`, chữ ra "hâ" thay cho "ha". Sau `ha⌫as`, chữ ra "hấ" thay cho "há". Sau `ha⌫as⌫as`, chữ ra đúng "há". Sau `ha⌫as⌫as⌫as`, chữ ra "hâs" thay cho "há". Cuối chuỗi, chữ ra "hâ" thay cho "h". Telex của Apple ra đúng "há" và "h" ở hai đoạn cuối.
- Bản Debug của `e19c903` ra "hâ" ở cả ba lượt của chuỗi đầy đủ. Log của ba lượt giống nhau. Ở phím a sau ⌫ thứ nhất và thứ ba, Dấu chứng minh được app chậm (kind `late`) và thay ở vị trí nó theo dõi. Ở phím a sau ⌫ thứ hai, phép chứng minh không qua, nên Dấu dựng lại từ chữ của Terminal (kind `resync_pass`) và ra đúng. Lệnh: `scripts/selftest/typing/run.sh --delay 120 --keys "ha⌫as⌫as⌫as⌫" --out DIR --apps terminal`.
- **Các phím khác khi thay tại chỗ.** Terminal tự chạy ⌃W, ⌃U, ←, →, ↑, ⇥ (03/12/2026, máy M1 Pro), Return và ⌥⌫ (25/12/2026, máy M3 Max, macOS 27.3) mà không đưa phím nào cho bộ gõ: log perf của bản Debug không có dòng nào cho chúng. Hai lượt đều ở Terminal 2.15, 120 ms, zsh không plugin. Terminal có đưa ⌃ và ⌥ nhấn xuống rồi nhả ra; ở ⌥⌫, lúc ⌥ nhả ra thì `selectedRange` đã là vị trí sau khi phím chạy.
  - Ở ⌃W, ⌃U và ⌥⌫, Dấu hỏi vị trí khi phím bổ trợ nhả ra (D11, ý "Sau phím tắt"). Không hỏi thì chữ gõ tiếp sai: "chào ânh" thay cho "chào anh" (⌃W), "nh" thay cho "anh" (⌃U) và "chào bậnnh" thay cho "chào bạanh" (⌥⌫ rồi "anh"), một lượt mỗi phím. Có lần hỏi đó, bản Release đúng 3/3 ở ⌃W và ⌃U, 1/1 ở ⌥⌫ và ⌥← (26/12/2026, máy M3 Max). ⌃ hay ⌥ nhấn rồi thả giữa từ thì từ gõ tiếp như thường ("Vie⌃ejt" ra "Việt", 1/1 ở Terminal, TextEdit và Chrome).
  - Return chạy dòng lệnh khi từ còn hiện như đang gõ, nên từ cần khôi phục (D4) chạy sai: "cd windows↩" ra "cd ưindows" (1/1). Return ngay sau một từ tiếng Việt thì đúng ("chaof banj↩", 1/1).
  - Ở ←, Dấu ra đúng "chào" dù phép chứng minh app chậm cũng qua sai, vì Terminal áp vùng thay theo chữ nó giữ. Ở →, ↑ và ⇥, chữ đúng, vì chữ các phím này để lại không trùng trạng thái cũ nào.
  - Ở mọi lần phép chứng minh qua sai, chữ trước câu trả lời là phần đầu của chữ Dấu đã gõ (5/5), y như chữ Firefox trả khi trang bận. Cơ chế và các tín hiệu đã thử nằm ở [`UnseenEdits.md`](research/UnseenEdits.md).
- **Gạch chân sau ⌫** đúng 6/6 ngày 25/12/2026 (máy M1 Pro, macOS 27.3.1, Terminal 2.15, 120 ms, bản Debug `5aada15`): "ha⌫as⌫as⌫as⌫" ra "h", và "hoaf⌫f" trong một câu ra "hò". Khi có từ đang gạch chân, Terminal đưa ⌫ cho bộ gõ. Lệnh: `scripts/research/terminal-unseen-keys/run.sh --cases bksp,sentence --runs 3 --underline`.
- **Gạch chân với các phím khác.** Khi có từ đang gạch chân, Terminal đưa cả các phím này cho bộ gõ nhưng bỏ phím mà bộ gõ trả lại trong cùng sự kiện với lần chốt từ. Nó cũng bỏ ký tự của phím khi ký tự đó đi bằng một lần chèn thứ hai (1/1). ⌘V là ngoại lệ: Terminal dán mà không đưa phím cho bộ gõ, nên chữ dán đứng trước từ chưa chốt ("chào xinbạn"). Vì vậy Dấu chốt từ khi ⌘, ⌃ hay ⌥ nhấn xuống, và gửi Return, ⇥, Esc, mũi tên dưới dạng ký tự cùng chữ chốt (D13). Đo ngày 25 và 26/12/2026 trên máy M3 Max, macOS 27.3, Terminal 2.15, 120 ms, zsh với `/etc/zshrc` của macOS; cột cuối là bản Release, có mã của `945bae2` ở Return, ⇥, Esc, ← và ↑, có mã của `e0ac664` ở các phím còn lại:

  | Phím ngay sau từ gạch chân | Khi Dấu trả phím lại | Theo D13 |
  |---|---|---|
  | ⌃W, ⌃U | mất 3/3 | đúng 5/5 mỗi phím |
  | Return | mất 3/3; nhấn lần nữa thì chạy | đúng 3/3; "cd windows↩" chạy đúng "cd windows" 3/3 |
  | ⇥ | mất 3/3 | đúng 3/3 |
  | ⌥⌫ | mất 1/1 | đúng 5/5 |
  | Esc, ←, ↑ | mất 1/1 mỗi phím | đúng 1/1 mỗi phím |
  | ⌥← | mất 1/1 | đúng 1/1 |
  | ⌘V | chữ dán đứng trước từ, 1/1 | đúng 1/1 |

  - Trước lần chốt, con trỏ trong Terminal đứng ngay sau từ gạch chân (12/12 ô; `markedRange` là `{292,3}` thì `selectedRange` là `{295,0}`), và Dấu nhận ra màn hình terminal theo đó (D13). TextEdit 1.21 và Chrome 159 trả cả từ là vùng chọn (`{5,3}`, 1/1 mỗi app), còn Ghostty 1.4.0 trả `{0,0}` (2/2 ô).
  - Return trong thanh tìm kiếm của Terminal vẫn tìm chữ vừa gõ (1/1). Return vẫn tới shell khi cửa sổ đang có chữ bôi đen, kể cả đoạn dài đúng bằng từ vừa gõ (1/1 mỗi ca).
  - ↑ và ↓ ở vài chương trình chạy trong Terminal còn sai ([`TerminalAndUnderline.md`](research/TerminalAndUnderline.md) mục 3).
  - ⌥⌫ xoá một ký tự như ⌫ khi hồ sơ của Terminal không bật "Use Option as Meta Key".
  - Lệnh: `scripts/research/terminal-unseen-keys/run.sh --all --underline`.

### 6.8 Terminal bỏ qua vùng thay; gạch chân không sửa được từ đã chốt

- Cơ chế (đọc từ mã) và các hướng đã xét nằm ở [`GhosttyInput.md`](research/GhosttyInput.md) cho Ghostty và [`TerminalAndUnderline.md`](research/TerminalAndUnderline.md) cho xterm.js. Chuỗi phím và đáp án nằm ở `scripts/research/terminal-underline/run.sh`. Quyết định là D43.
- Ghostty 1.4.0 không thay theo `replacementRange` và báo `selectedRange` là `{0,0}`. Đây không phải trường hợp app trả lời chậm (mục 6.2), nên hỏi lại bao lâu cũng không đúng. Dấu không xử lý riêng (D43): thay tại chỗ sai và gạch chân đúng. Ghostty mang nhãn "Đề xuất". Số đo nằm ở mục 5.6.
- Terminal Reworked của WebStorm 2026.3 cùng loại. Thay tại chỗ ở đó sai, còn gạch chân đúng (mục 5.9). Terminal này không gắn nhãn (D43).
- Terminal dựng bằng xterm.js cho thay tại chỗ sai và gạch chân đúng, kể cả ở trình soạn thảo cùng cửa sổ khi chuyển ô. Số đo nằm ở mục 2 của `TerminalAndUnderline.md`. Terminal tích hợp của VS Code và của Grok Build thuộc loại này (Grok Build: mục 5.4). App Claude dùng cùng cơ chế nhưng chưa đo. Các app này không gắn nhãn (D43).
- Ô lệnh của Warp 0.2026.12.16 cũng báo `selectedRange` là `{0,0}`. Ở đó Dấu không thay mà để phím đi nguyên, còn gạch chân đúng. Warp mang nhãn "Đề xuất" và cũng nuốt Return ngay sau từ gạch chân (mục 5.14).
- Ô chữ của CapCut 10.0.0 và LibreOffice 26.8.4 bỏ vùng thay (26 và 27/12/2026, máy M3 Max, macOS 27.3). LibreOffice luôn báo con trỏ ở `{0,0}`, còn CapCut báo khác nhau theo lần chạy, nên "Aos daif" ra "AoÁo daif" như một người dùng CapCut 10.0.7-beta1 báo ([issue 26](https://github.com/codefastlabs/dau/issues/26)), ra nguyên phím hay ra chữ đảo thứ tự. Gạch chân gõ đúng ở cả hai app và ở mọi trạng thái đã thử của CapCut ([`InPlaceSupport.md`](research/InPlaceSupport.md) mục 1), nên hai app mang nhãn "Đề xuất" (D13).
- Ghostty nuốt Return ngay sau khi chốt chữ gạch chân, với Dấu và với Telex của Apple. Đây là lỗi của Ghostty. Tình trạng bản sửa của Ghostty nằm ở [`GhosttyInput.md`](research/GhosttyInput.md) mục 4.
- Gạch chân (D13) không có D20. Khi ⌫ về từ đã chốt hay ← vào giữa từ rồi gõ dấu, chữ ra là chữ gốc ("baj", "tôsi"). Telex của Apple cũng vậy. Ứng dụng thay tại chỗ đúng (như Sublime Text) không nên bật gạch chân.

### 6.10 WebStorm vẽ vùng thay như vùng chọn trong một khung hình

- Trong trình soạn thảo của WebStorm, vùng chữ Dấu sắp thay đôi khi hiện nền xanh của vùng chọn trong một khung hình hiển thị (khoảng 16 ms). Khung kế tiếp đã có chữ mới. Chữ cuối cùng luôn đúng. Vùng xanh trùng đúng vùng thay, như "ơi" trước khi thành "ời" ở phím `f` của "trowif" và "ep" trước khi thành "ẹp" ở phím `j` của "ddepj". Nền editor, các ký tự khác và con trỏ không đổi. Màn hình cũng không có gạch chân của chữ đang soạn.
- Đo ngày 12/12/2026 trên máy M3 Max, macOS 27.2.1, WebStorm 2026.3.1 (WS-263.8311.213, JetBrains Runtime 25.0.5.1 b635.102), với bản Release `5c52b8b` ở chế độ Telex. Phép đo quay màn hình ở 60 hay 120 khung một giây, rồi dò từng khung của dòng chữ tìm màu vùng chọn. Bộ dò bắt được vùng chọn ⌘A lúc script đọc lại chữ ở mọi khung.
  - Khi gõ nhanh, 50 ± 20 ms một phím, câu "Hoom nay trowif ddepj, chungs tooi cungf nhau hocj tieengs Vieejt vaf vieets max nguoonf mowr. " gõ hai lần vào tệp `.txt` trống của một dự án đã tin cậy. 2 trong khoảng 38 lần thay hiện vùng chọn. Cả hai rơi vào phím dấu giữa từ, ở lần thay thứ ba và thứ tư của lượt.
  - Khi gõ chậm, 400 ms một phím, câu "Tooi yeeu tieengs Vieejt " trong tệp `.txt` của dự án tạm và câu "Tooi yeeu tieengs Vieejt nhaats " trong tệp `.ts` của dự án đã tin cậy cho 0 trong 14 lần thay. Số lần còn ít, nên chưa nói được gõ chậm thì không bao giờ hiện.
  - Telex đơn giản chưa đo.
- Cơ chế nằm ở [`JetBrainsInput.md`](research/JetBrainsInput.md) mục 1.2. JetBrains Runtime làm vùng thay bằng hai bước, chọn vùng rồi gõ chữ mới. Giữa hai bước có một lúc vùng thay đang được chọn. WebStorm đôi khi vẽ đúng lúc đó lên màn hình. Mọi bộ gõ gửi vùng thay vào WebStorm đều qua hai bước này. Ứng dụng áp vùng thay ngay (như VS Code) không có bước chọn.
- Dấu không xử lý riêng, vì chữ luôn đúng và vệt chỉ dài một khung hình. Mọi cách đổi ở phía Dấu đều đổi cơ chế đã chốt. Gạch chân (D13) hiện suốt lúc gõ. Vùng thay ngắn hơn vẫn phải chọn ít nhất một ký tự. Giả lập ⌫ thì trái với thay tại chỗ. Muốn hết vệt thì JetBrains Runtime phải chọn và gõ chữ trong cùng một việc trên luồng giao diện.
- Lệnh dựng lại: mở một tệp `.txt` trống trong WebStorm, quay màn hình chứa cửa sổ đó (ví dụ `ffmpeg -f avfoundation -framerate 120 -pixel_format nv12 -i "<số màn hình>:none" -c:v h264_videotoolbox -b:v 60M build/flash.mp4`), rồi chạy `scripts/selftest/typing/run.sh --delay 50 --jitter 20 --keys '<câu trên, hai lần>' --apps focused`.

### 6.11 Lỗi gõ chỉ gặp ở điều kiện dựng ra (mức 3 của D13)

Các lỗi dưới đây chỉ gặp ở điều kiện vượt mức dùng thật, nên theo D13 ý "Mức của lỗi gõ" chúng không chặn mốc hay bản phát hành. Mỗi lỗi ghi điều kiện sai, ranh giới mà Dấu đúng và cơ chế. Lỗi nào gặp ở điều kiện nhẹ hơn ranh giới hay có người dùng báo thì lên mức và thành việc mở ở [`Progress.md`](Progress.md).

- **Chrome, ⌘A rồi gõ đè khi trang treo.** Ở `--busy 900:1000`, hai ca ⌘A sai 7/12 lượt ("Chúc mưngf", "Chucs mừng"); ở 600:1000, `select-all` sai 1/3. Ranh giới: ở 300:1000 đúng 3/3, khi trang rảnh đúng 8/8. Cơ chế: sau phím tắt, Dấu chỉ cho câu trả lời chậm tối đa hai thao tác so với vị trí neo (D11 ý "Sau phím tắt"), còn trang treo chậm tới bốn thao tác. Telex của Apple ở cùng điều kiện mất ⌘A. Số đo ở mục 5.2.
- **Chrome ở 1 ms khi trang rảnh.** Bản Release có lượt thay nhầm chữ ở đầu câu (sai 2/10). Ranh giới: đúng mọi lượt ở 30–2 ms. Cơ chế: câu trả lời cũ kéo dài quá số thao tác Dấu nhớ, nên phép chứng minh app chậm không còn đủ thao tác ([`ChromeStaleAnswerPastEditLimit.md`](research/ChromeStaleAnswerPastEditLimit.md) mục 4, từ log của một lượt sai ở bản Debug; hai lượt sai của bản Release chưa có log). Số đo ở mục 5.2.
- **Chrome ở 10 ms, ⌘Z, ⌘⇧Z rồi gõ (`undo-redo`).** Sai 6/6 lượt ở bản `9faad69` ("Hôm nay trời đẹpáqua"), chưa tái hiện sau 4 lượt ở 10 ms, trong đó hai lượt chạy trước khi Dấu giữ chữ tới bản sao ⌘, nên chưa kết luận được việc giữ chữ đã sửa lỗi này. Ranh giới: đúng ở 80 ± 30 ms, khi trang rảnh lẫn khi trang bận 900:1000. Cơ chế: Chrome áp Undo, Redo sau các chữ gõ tiếp và không báo vùng chọn mới sau đó ([`ChromeShortcutOrder.md`](research/ChromeShortcutOrder.md) mục 1.4). Số đo ở đầu mục 5, đoạn "Phím tắt ⌘ rồi gõ tiếp".
- **Grok Build ở 5 ms, từ đầu một văn bản trống (câu `edit`, cài đặt `auto`).** Sai 13–32 từ ở 4/4 lượt ngày 02/12/2026, còn đúng 6/6 ngày 12/12/2026 trên máy khác (mục 5.4 và 5.13). Ranh giới: đúng ở 80 ± 30 ms. Cơ chế: phím dồn từ đầu văn bản nên Dấu chưa nhận ra ô chỉ giữ từ trước con trỏ.

## 7. Còn mở

Mục này là danh sách duy nhất các việc còn mở của trang. Lỗi của Dấu đang sửa trong M11 dẫn tới [`Progress.md`](Progress.md) mục "Việc mở". Lỗi gõ mức 3 của D13 nằm ở mục 6.11. Các việc còn lại chưa gắn mốc. Người thử báo lỗi thay vì đo trước ([`Roadmap.md`](Roadmap.md) mục "Tồn đọng chưa gắn mốc").

Lỗi của Dấu trong M11:

- Ở vùng thiết kế của Figma, thay tại chỗ sai ở nhịp người gõ. Lỗi nằm ở phía Figma và chưa có cách gửi nào Figma áp đúng (mục 5.15).
- Ở app bật tự sửa chính tả, từ bắt đầu bằng "dd" ra "dđ…" khi macOS vừa bỏ một chữ gõ thừa ở từ trước (mục 6.1).
- Ở ô Tìm, ô tên thẻ và bảng lệnh của Terminal và Ghostty có gạch chân, Return, Tab hay mũi tên ngay sau một từ để lại ký tự lạ (mục 5.17).
- Ở Grok Build còn thế hoà ở đầu văn bản, lượt sai khi trang khựng và chữ hay phần đính kèm có sẵn trong ô chat bị ghi đè khi gõ nhanh ngay sau ⌘L (mục 5.4).

Chưa gắn mốc:

- Ở Chrome, lần hỏi khi ⌘ nhả ra (D11, ý "Sau phím tắt") còn chạy sau phím tắt mà bộ gõ đã thấy ở 1/12 ô khi trang rảnh; chữ không sai, nên đây là lời gọi thừa theo N3 chứ không phải lỗi gõ (đầu mục 5, đoạn "Phím tắt ⌘ rồi gõ tiếp").
- Với Google Docs (Chrome và Safari), thay tại chỗ gõ sai là giới hạn đã biết, vì bộ gõ chỉ thấy một ký tự trước con trỏ (mục 5.10). Các đường đã xét nằm ở [`WebEditorInput.md`](research/WebEditorInput.md) mục 10. Sửa nhiều bước và gửi thẳng vùng thay rộng hơn đều đã đo và không được (mục 10.6 của file đó).
- Các ứng dụng chưa đo (mục 3) là Arc, JetBrains IDE trừ WebStorm, iTerm2, Telegram Desktop, Slack, Microsoft Teams, Word, Excel, PowerPoint, Numbers, Keynote, Google Sheets, Raycast, Alfred và Claude.
- Các ứng dụng sau chưa đo và chưa có dòng ở mục 3. Công nghệ đọc từ bundle ngày 27/12/2026, không mở app.
  - Ứng dụng đi kèm macOS gồm Danh bạ (Contacts), Freeform, Giấy ghi chú (Stickies), Nhật ký (Journal), Phím tắt (Shortcuts), Ghi âm (Voice Memos) và ô tìm của Bản đồ (Maps), Nhạc (Music), Ảnh (Photos), Podcast, Sách (Books), App Store.
  - Trợ lý AI gồm Gemini (`com.google.GeminiMacOS`, AppKit và SwiftUI) và LM Studio (`ai.elementlabs.lmstudio`, Electron).
  - Ứng dụng ghi chú và công việc gồm Bear (`net.shinyfrog.bear`) và MindNode (`com.ideasoncanvas.mindnode`), dựng bằng AppKit và SwiftUI, cùng GitHub Desktop (`com.github.GitHubClient`) và Postman (`com.postmanlabs.mac`), dựng bằng Electron. Zoom (`us.zoom.xos`) chưa đọc bundle.
  - Ứng dụng nghe nhạc và mạng xã hội gồm Spotify (`com.spotify.client`, nhúng Chromium) và X (`com.atebits.Tweetie2`, app iPad chạy trên Mac).
  - Ứng dụng dựng phim, vẽ và làm nhạc gồm Final Cut Pro, Motion, iMovie, Pixelmator Pro, Logic Pro và GarageBand, đều dùng AppKit.
- VS Code khi app bận chưa đo.
- Cú bấm chuột giữa một từ mới đo ở Zed ngày 23/12/2026 (mục 5.13), chưa đo ở các app khác. Mũi tên rồi thêm dấu (D4 × D20) là ca `arrow-edit` của bộ hồi quy, đã đo ở 9 ô ngày 26/12/2026 và ở Brave, Vivaldi, Zen ngày 15/12/2026 (đầu mục 5, mục 5.1, 5.2).
- Ở tab mới của Chrome, "vieetj" giữ nguyên một lần khi gõ tay (02/11/2026, phiên bản Chrome không ghi). Lỗi chưa tái hiện ở các lượt thử lại cùng ngày, nhịp 150 tới 15 ms, có và không có ⌘L.
- Với tự sửa chính tả của macOS (mục 6.1), còn phải biết ứng dụng nào bật nó và từ nào bị sửa.
