# Nhật ký sổ quyết định

Nhật ký thay đổi của `docs/Decisions.md`, đọc khi cần biết một luật đổi ngày nào và vì sao, cách nói trước đó là gì và phép đo nào dẫn tới thay đổi. Mọi thay đổi của sổ quyết định do người bảo trì quyết định, hoặc do người bảo trì giao cho agent điều phối quyết định; mục nào được giao thì ghi rõ như vậy. Mỗi mục có dạng "DD/MM/YYYY: điều đã đổi và lý do", kèm số đo và cách nói cũ khi có. Tài liệu này ghi lại quá khứ, không sửa cho khớp hiện trạng; luật hiện hành chỉ đọc ở `docs/Decisions.md`. Các mục chuyển nguyên văn từ sổ quyết định khi viết lại sổ theo dạng tên – luật – vì sao (09/11/2026), nên còn giữ mã nội bộ của thời đó (E1–E9 là câu hỏi trong `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9.8; câu hỏi A/B, cách A/B là hỏi vị trí con trỏ ở mỗi phím hay tự cộng dồn vị trí; K1, T4, vòng E, vòng U là bước đo trong `docs/research/M5-INSTALL.md`). Lần đổi sau: thêm một dòng có ngày dưới đúng mục.

## Đầu sổ

- Lời dẫn đầu sổ trước 09/11/2026: "Muốn đổi một quyết định: sửa ở đây, ghi lý do và ngày, trong cùng commit với thay đổi mã."
- 09/11/2026: viết lại sổ theo dạng tên – luật – vì sao; ngày, người quyết và bản trước chuyển sang file này. Nghĩa của mọi nguyên tắc và quyết định giữ nguyên.

- 11/11/2026: sổ viết lại dạng tra cứu (theo rà soát tài liệu): mục lục có bảng số – tên – luật một dòng, mỗi N và D là một tiêu đề riêng (có liên kết trên GitHub), mỗi quyết định gồm luật, hệ quả đã chấp nhận, vì sao, xem thêm. Thuật toán, hằng số và cách mã làm chuyển sang `docs/internal/Architecture.md`; ngày, số lượt đo và bảng số đo chuyển vào file này (các mục ghi "chuyển khỏi sổ 11/11/2026" bên dưới). Mục "Câu hỏi đã trả lời" bỏ: luật vào N3, N4, D24; số đo vào mục cùng tên cuối file này. Số và tên mọi N, D giữ nguyên; luật không đổi, trừ D7, D13, D14 (ghi ở từng mục).

- 12/11/2026 (sau ba lượt kiểm toán tài liệu so với mã): sửa câu cho khớp mã, không đổi hành vi, ở N3 (khi nào hỏi vị trí; "Vì sao" không còn đọc thành trái D11), D20 (chỉ ô đang nhận ký tự xoá; app không trả chữ thì không đọc lại tới lần kích hoạt sau), D21 (VNI thêm w), D30 (công tắc cũng điều khiển khôi phục giữa từ, D33), D37 (tìm bản chủ theo bundle ID), D42 (lời gọi chẩn đoán nằm ngoài thời gian đo), D43 (Ghostty sai một, hai từ đầu; D20 chỉ tắt ở ô đang nhận ký tự xoá; thêm cặp D13 × D43 với gạch chân thắng); thêm hàng `[ ]` thành ơ ư (D27) vào "Đã biết nhưng không làm". Bản trước của từng câu: lịch sử git của `docs/Decisions.md` (commit này). D8 giữ nguyên; mã đổi theo D8.

- 13/11/2026: thu phạm vi trước bản thử đầu, gồm năm việc của danh sách cắt giảm (nhánh `slim/cut-list`). Bản trước, nguyên văn:
  - N2: "Mọi kết nối nằm ở app chủ (cập nhật, danh sách tương thích)."
  - D1: chưa có ý "Đã kiểm chỉ trên macOS 27 và Apple silicon…".
  - D5: "…trang Ứng dụng chỉ dẫn tới tuỳ chọn đó." Hàng "Nhớ nguồn đầu vào theo từng cửa sổ" đã bỏ khỏi Cài đặt.
  - D6: "GPLv3. DMG ký Developer ID + notarize trên GitHub Releases, Homebrew cask (khai báo `auto_updates true`). Không có Mac App Store."
  - D7: "Sparkle 2 nằm trong app chủ, appcast ký EdDSA, kênh Ổn định/Beta, có phát hành theo đợt."; "Danh sách ứng dụng tương thích là file JSON có chữ ký, cập nhật riêng (N2 (Bộ gõ không có quyền mạng))."; "Kênh: Ổn định hoặc Beta, chỉ có ở bản chính thức."; "Phát hành theo đợt và quay về bản trước (D19 (Quay về bản trước)) dùng lại bản ổn định."
  - D9: "thanh công cụ có cụm Lùi/Tiến như System Settings (lịch sử các mục đã xem)".
  - D16: "App có "Quay về bản trước" và "Gỡ cài đặt" (…)".
  - D19: chưa có ý "Chưa làm ở bản thử đầu".
  - D37: "Cách chặn là cài bộ gõ vào thư mục chỉ quản trị viên ghi được (câu hỏi mở "Cài cho riêng mình hay cho cả máy")."; "Trong onboarding (D14 (Onboarding)), bước 2 hiện thông báo đó và nút "Cài lại" thay cho "Bật Dấu"" (màn riêng "bộ gõ đã bị thay" gộp vào màn lỗi cài).
  - D41: "Cài đặt có một hàng "Ngôn ngữ" chỉ đọc: hiện ngôn ngữ Dấu đang dùng và nút "Đổi…" mở trang Language & Region, cùng kiểu hàng "Nhớ nguồn đầu vào theo từng cửa sổ" (tên mục của macOS theo D38)."; "Đổi ngôn ngữ mà chưa mở lại Dấu thì hàng ghi ngôn ngữ của lần mở sau và có nút "Mở lại Dấu" (Dấu tự thoát rồi mở lại, không ghi cài đặt)."; ở "Vì sao": "…nên cần nút "Mở lại Dấu"."
  - Câu hỏi mở "Bộ gõ trong mục ngôn ngữ riêng từng ứng dụng" bỏ câu cuối: "Không được thì hàng "Ngôn ngữ" trong Cài đặt nói rõ menu bộ gõ theo ngôn ngữ hệ thống, nếu cần." Câu hỏi "Loại bản dựng" bỏ ý: "artboard "Cập nhật & hỗ trợ (bản phát triển)" hiện vẫn vẽ phần Cập nhật như bản chính thức".

- 13/11/2026 (nhánh `slim/cut-list`): D9 thêm ý thanh công cụ cao như nhau trên mọi trang và hệ quả đã chấp nhận trên macOS 14–25. Lý do: bỏ cụm Lùi/Tiến làm thanh co lại ở ba trang không có nút (đo trên macOS 27.2, nút đóng từ 18,18 xuống 8,8, tiêu đề nhỏ), cửa sổ đổi dáng khi chuyển trang. Bốn cách đã đo cùng một lượt, kèm một lần không cách nào để đối chứng: `toolbar(.visible, for: .windowToolbar)` và `.unified(showsTitle: true)` không có tác dụng; `ToolbarSpacer` (macOS 26+) và một mục trong suốt tự làm giữ được thanh; chọn `ToolbarSpacer` vì là mục của hệ thống, không phải view giả. Bản trước, nguyên văn: "**Vỏ cửa sổ Cài đặt:** không có cụm Lùi/Tiến (bốn trang, sidebar luôn hiện); tiêu đề trang là `navigationTitle` của hệ thống; không tự vẽ tiêu đề, không ẩn tiêu đề cửa sổ bằng cách với vào `NSWindow`."; "**Hệ quả đã chấp nhận:** ô tìm sidebar dùng lề chuẩn của sidebar nên ô tìm và hàng đầu lệch System Settings 1–2 pt; không chỉnh lề cho khớp pixel."

- 16/11/2026 (thống nhất thuật ngữ; luật ở `docs/internal/Glossary.md` mục "Từ dễ hiểu hai nghĩa"): đổi tên D28 và D37 (ghi dưới từng mục), "bỏ dấu" nghĩa xoá thành "xoá dấu", "cài đặt" làm động từ thành "cài", "phím dấu" nghĩa hẹp thành "phím dấu thanh", "nguồn nhập liệu" thành "nguồn đầu vào". Luật không đổi. Bản trước của từng câu: lịch sử git của `docs/Decisions.md` (0ea31f3).

- 22/11/2026 (dọn dẹp sau khi N3 đổi sang Dấu tự chèn ký tự): sửa câu cho khớp mã, không đổi hành vi. N3 thêm ba loại phím đi thẳng mà mã đã để đi thẳng nhưng sổ chưa nêu: phím chết, sự kiện mang nhiều ký tự và phím đến trong lúc đang xử lý phím trước (D18). D20, D26, D30, D33, D36 và câu hỏi mở "Từ tiếng Anh gõ nhầm rồi ⌫ trong từ" đổi "đi thẳng" thành "chèn nguyên" ở các chỗ nói về ký tự engine để nguyên, vì từ 22/11 "đi thẳng" trong N3 chỉ còn nghĩa là phím để app tự xử lý. D22 trích đúng nhãn giao diện "Cho phép phụ âm z, f, w, j" thay cho "Cho phép z, f, w, j". Bản trước của từng câu: lịch sử git của `docs/Decisions.md` (commit này).

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - **Cách đọc:** tra số ở mục lục. Mỗi quyết định gồm luật, hệ quả đã chấp nhận (nếu có), **Vì sao** và **Xem thêm**. Sổ chỉ ghi luật và lý do. Cách mã làm nằm ở [`docs/internal/Architecture.md`](../Architecture.md), còn số đo theo ngày nằm ở nhật ký.


## Nguyên tắc

### N3. Ít lời gọi vào ứng dụng đích

- Tên cũ: "Tối thiểu lời gọi vào ứng dụng đích khi đang gõ."
- 29/10/2026: "Sửa 29/10/2026 theo số đo M2, xem câu hỏi A/B; bản trước: 'Không hỏi ngược ứng dụng đích khi đang gõ liên tục'."
- 30/10/2026: bổ sung ngoại lệ của "Thêm dấu cho từ đã gõ" (D20) ở phím dấu/biến đổi đầu tiên khi bộ đệm trống ("bổ sung 30/10/2026").
- 02/11/2026: bổ sung ngoại lệ đọc chữ trước con trỏ khi lệch vị trí ở phím có thay chữ và ở phím dấu/biến đổi đầu tiên trong một từ đã hết hợp lệ (D11) ("bổ sung 02/11/2026").
- 05/11/2026: bổ sung phím chữ cái vào ngoại lệ của D20 ("bổ sung 05/11/2026, E8").
- 10/11/2026: ngoại lệ đọc chữ khi lệch vị trí nay tính cả lần thay đầu của một từ, so với vị trí Dấu tự theo dõi (D11); số lời gọi tối đa mỗi phím không đổi.

- 11/11/2026: thêm ngoại lệ của D43: một lần đọc chữ trước con trỏ khi sắp nhận ra ô, tối đa một lần mỗi lần kích hoạt (rà soát bảo mật).

- 11/11/2026 (sổ viết lại): ba ngoại lệ đọc chữ (D11, D20, D43) gộp thành một ý dẫn số, chi tiết ở từng quyết định; thêm luật đã chốt trong "Câu hỏi đã trả lời" (vị trí thay chữ) là hỏi `selectedRange` ở mỗi phím có thay chữ, không tự cộng dồn vị trí. Lý do cũ dẫn tới mục "Câu hỏi đã trả lời" nay dẫn tới file này.

- 23/11/2026 (cùng thay đổi của D11 "Ô chỉ giữ từ trước con trỏ"): ý hỏi vị trí thêm câu về ô chỉ giữ từ trước con trỏ; ý "Ngoại lệ sau ⌫ chưa áp" tính vị trí chờ theo hệ vị trí đang dùng; "Vì sao" nói vị trí trong chữ ô nhận đang giữ thay cho vị trí tuyệt đối. Bản trước, nguyên văn: "Nếu `selectedRange` đầu tiên trả đúng vị trí Dấu theo dõi cộng số đơn vị ⌫ xoá, nghĩa là app chưa áp ⌫,"; "**Vì sao:** `insertText(_:replacementRange:)` cần vị trí tuyệt đối của từ đang gõ. Chỉ cộng dồn từ một vị trí gốc thì không biết lúc app tự sửa chữ hay con trỏ đi chỗ khác. VS Code đổi gốc toạ độ. Vị trí Dấu tự theo dõi chỉ dùng khi chữ đọc được chứng minh app trả lời chậm (D11, ý "App trả lời chậm")." Bằng chứng: `docs/internal/research/MonacoInput.md` mục 5 và 6, `docs/internal/Compatibility.md` mục 5.4.

- 26/11/2026: thêm ý "Ngoại lệ gõ đè vùng chọn" và đoạn "Vì sao" của nó; danh sách phím đi thẳng nêu thêm phím gõ đè vùng chọn. Trước đó mọi ký tự engine để nguyên đều do Dấu chèn, kể cả khi ô có vùng chọn. Bằng chứng: `docs/internal/Compatibility.md` mục 5.10.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Khi đang gõ, Dấu gọi vào ứng dụng đích ít nhất có thể.
>
> - Ở mọi app, ký tự mà engine để nguyên (chữ, số, dấu câu, dấu cách, phím không kèm ⌘, ⌃, ⌥) do Dấu chèn bằng `insertText` tại con trỏ (`NSNotFound`), không để phím đi thẳng. Nhờ vậy mọi thao tác chữ tới app qua cùng một đường. Phím đi thẳng chỉ còn ⌫ (D32 (Backspace)), Return, Tab, Esc, mũi tên, phím chức năng và phím có ⌘, ⌃, ⌥, cùng phím gõ đè vùng chọn (ý "Ngoại lệ gõ đè vùng chọn" bên dưới). Ba loại phím khác cũng đi thẳng. Phím chết là phím không cho ký tự, như dấu ´ của bàn phím quốc tế. Phím chết không có ký tự nào để Dấu chèn, nên app tự ghép nó với phím sau. Sự kiện mang nhiều ký tự một lúc đi thẳng vì engine chỉ nhận một ký tự mỗi phím. Phím đến trong lúc Dấu còn đang xử lý phím trước đi thẳng vì engine đang bận. Từ đang gõ kết thúc khi phím trước xong (D18 (Phòng thủ với IMK)). Không có ngoại lệ theo app (D5 (Quy tắc theo ứng dụng)).
> - Dấu hỏi vị trí con trỏ (`selectedRange`) ở mỗi phím có thay chữ, không tự cộng dồn vị trí từ một vị trí gốc. Ở ô chỉ giữ từ trước con trỏ (D11, ý "Ô chỉ giữ từ trước con trỏ"), Dấu tự tính vị trí trong từ đó từ chữ chính nó đã gửi và dùng câu trả lời để kiểm vị trí đó. Chế độ gạch chân là ngoại lệ (D13 (Gạch chân là đường lui cuối cùng)). Phím Dấu tự chèn và phím đi thẳng không hỏi, trừ lần đọc của D20 (Thêm dấu cho từ đã gõ) và lần đọc của D11 (Kiểm tra ngữ cảnh) ở từ đã hết hợp lệ.
> - Dấu chỉ đọc chữ trước con trỏ trong các trường hợp một quyết định cho phép. Mỗi trường hợp đọc một lần. Các trường hợp đó là lệch vị trí và từ đã hết hợp lệ (D11 (Kiểm tra ngữ cảnh)), cùng phím đầu khi chưa biết chữ trước con trỏ (D20).
> - **Ngoại lệ sau ⌫ chưa áp:** phím đến trong hạn chờ ngay sau một ⌫ đi thẳng mà Dấu biết chữ bị xoá thì hỏi `selectedRange`. Trong trường hợp này, phím Dấu tự chèn cũng hỏi một lần. Nếu `selectedRange` đầu tiên trả đúng vị trí của con trỏ trước khi ⌫ áp, theo hệ vị trí đang dùng (D11), nghĩa là app chưa áp ⌫, thì Dấu hỏi lại `selectedRange` tới khi app áp xong ⌫ hoặc hết một hạn chờ. Sau đó Dấu xử lý phím như thường, kể cả một lần đọc chữ lại nếu đường đó cần. Hết hạn thì Dấu xử lý như khi không chờ. Không có ngoại lệ theo app.
> - **Ngoại lệ gõ đè vùng chọn:** khi lần hỏi `selectedRange` của D20 cho thấy ô đang có vùng chọn (độ dài lớn hơn 0) và engine để nguyên phím, phím đó đi thẳng để app tự thay vùng chọn. Nếu phím kế tiếp đến trong hạn chờ, nó hỏi `selectedRange` và chờ app áp phím đó, như ở ngoại lệ sau ⌫ chưa áp. Mọi phím khác vẫn như trên. Không có ngoại lệ theo app.
>
> **Vì sao:** `insertText(_:replacementRange:)` cần vị trí của từ đang gõ trong chữ mà ô nhận đang giữ (tài liệu Apple của `NSTextInputClient`). Chỉ cộng dồn từ một vị trí gốc thì không biết lúc app tự sửa chữ hay con trỏ đi chỗ khác. VS Code đổi gốc toạ độ. Vị trí Dấu tự theo dõi chỉ dùng khi câu trả lời trùng nó hoặc khi chữ đọc được chứng minh app trả lời chậm (D11, ý "App trả lời chậm"). Ở ô chỉ giữ từ trước con trỏ, chữ ô giữ đổi ở mỗi từ, nên câu trả lời cũ tính trong một từ đã không còn. Chỉ vị trí Dấu tự tính từ chữ nó đã gửi mới đúng lúc app áp lời gọi (trình soạn thảo Cursor 3.31.15, [`docs/internal/research/MonacoInput.md`](../research/MonacoInput.md)).
>
> **Vì sao Dấu tự chèn ký tự:** Safari (WebKit) giữ phím bộ gõ để đi thẳng trong một hàng riêng, chỉ gửi trang phím sau khi trang xử lý xong phím trước, còn mọi lời gọi của bộ gõ tới trang ngay (đọc mã WebKit). Khi trang bận hay phím dồn, lần thay chữ của Dấu tới trang trước các phím đang chờ và chữ bị xáo (Safari 27.2 trang bận, nhịp người gõ nhanh, sai 3/3 lượt; 18/11/2026). Mọi lời gọi của bộ gõ đi cùng một đường theo đúng thứ tự gọi, nên khi mọi ký tự đều do bộ gõ gửi thì thứ tự đúng ở mọi app mà không cần biết app là gì. IMK không có API nào khác giữ được thứ tự này. ⌫ vẫn đi thẳng: ứng dụng Chromium tự chạy lệnh xoá cho ⌫ dù bộ gõ đã nhận phím (D32), còn Safari thì không, nên tự xoá cho mọi app sẽ xoá hai lần ở Chromium.
>
> **Vì sao ngoại lệ sau ⌫ chưa áp:** WebKit giữ cả ⌫ đi thẳng trong hàng phím, nên khi trang bận, phím dấu hay phím tự chèn ngay sau ⌫ có thể tới trước lúc trang áp ⌫ (Safari 27.2, máy M3 Max, 22/11/2026, trước ngoại lệ: "Hoc ⌫j" ra "Hocj" 1/3 lượt ở nhịp người gõ nhanh, "khoong⌫g" ra "khôngg kó" hay "khôngg khó" 2/3 ở trang bận 10 ms). Không có vùng thay nào đúng cho cả hai app. Chrome với bộ đệm cũ đã đúng nhờ phép chứng minh app chậm của D11, còn Safari cần ⌫ đã áp. Ở Safari, lần hỏi `selectedRange` đầu chặn tới khi trang rảnh, rồi ⌫ áp trong khoảng 3 ms (5 lần chờ, đều áp). Ở Chrome, câu trả lời không đổi trong lúc bộ gõ chặn, vì bộ đệm không cập nhật. Với hạn 0,3 s, mọi lần chờ hết hạn sau 402–414 ms. Chữ sai ở từ khác do các phím dồn sau lúc đứng. Vì vậy hạn chờ là 20 ms (ngưỡng p99 của D42). Với hạn đó, mỗi lần chờ hết hạn sau 21–22 ms và chữ không đổi. Với ngoại lệ, Safari trang bận đúng 3/3 ở cả hai ô trên. Số đo: [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.1.
>
> **Vì sao ngoại lệ gõ đè vùng chọn:** Google Docs trên Safari áp sai `insertText(…, NSNotFound)` của bộ gõ khi đang có vùng chọn: ký tự vào tài liệu nhưng vẫn ở trạng thái được chọn, nên phím sau gõ đè lên nó. Dấu mất ký tự đầu 4/4 lượt, còn Telex của Apple đúng 3/3. Chèn với vùng thay là chính vùng chọn vẫn sai 3/3; cho phím đó đi thẳng thì đúng 3/3 (Safari 27.2, máy M3 Max, 22/11/2026). Phím đi thẳng nằm trong hàng phím của WebKit, nên phím kế tiếp chờ nó áp như sau ⌫, để thứ tự đúng khi trang bận. Với ngoại lệ, Google Docs trên Safari giữ ký tự đầu 3/3 lượt, Safari trang bận đúng 3/3 lượt có vùng chọn, Word trên web đúng 3/3, còn Google Docs trên Chrome cho cùng chữ như khi không có vùng chọn (máy M1 Pro, 26/11/2026). Khi tắt D20, Dấu không hỏi nên không biết có vùng chọn; phím đầu mà engine đổi chữ (Telex "w" thành "ư") vẫn do Dấu chèn. Số đo: [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10.
>
> **Xem thêm:** bảng phím nào hỏi gì ở [`docs/internal/Architecture.md`](../Architecture.md) mục "Vị trí thay chữ"; chi phí đo được của `selectedRange` ở [`docs/internal/history/DecisionsLog.md`](#nhật-ký-sổ-quyết-định) mục "Vị trí thay chữ".

- 01/12/2026: thêm ý "Ngoại lệ sau phím di chuyển chưa áp" và ý "Chỉ chờ khi có ích", mỗi ý một đoạn "Vì sao"; người bảo trì chọn mở rộng ngoại lệ chờ sang phím di chuyển và chọn chữ, với điều kiện không chờ ở app có câu trả lời không đổi trong lúc bộ gõ chặn. Lý do: ở Safari trang bận, nhịp 10 ms, câu "Xem⇱Xin chaof banj, hoom nay raats vui " ra "XemXin…" 2/3 lượt với bản `99a52a3` (26/11: 3/6 ở nhịp 10 ms và 1/3 ở nhịp người gõ). Bản có ngoại lệ đúng 6/6, rồi 3/3 với luật "chỉ chờ khi có ích"; mỗi lần chờ một lần hỏi, 2,7–6,0 ms. Chrome trang bận đúng 4/4 và không phải chờ. Ở Chrome, mọi lần chờ ⌫ đo ngày 22/11 đều hết hạn, nên luật "chỉ chờ khi có ích" áp cho cả ba ngoại lệ chờ. Số đo ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10.

- 12/12/2026 (người bảo trì chọn phương án trong chat, cùng thay đổi của D4 ý "Ô chọn rồi gõ"): ý hỏi vị trí thêm một lần hỏi ngay sau `insertText` có vùng thay để nhận ra ô chọn rồi gõ, tối đa ba lần mỗi lần kích hoạt. Bản trước, nguyên văn: "Dấu hỏi vị trí con trỏ (`selectedRange`) ở mỗi phím có thay chữ, không tự cộng dồn từ một vị trí gốc. Chế độ gạch chân là ngoại lệ (D13 (Gạch chân là đường lui cuối cùng)). Ở ô chỉ giữ từ trước con trỏ (D11, ý "Ô chỉ giữ từ trước con trỏ"), Dấu tự tính vị trí từ chữ nó đã gửi và chỉ dùng câu trả lời để kiểm. Phím Dấu tự chèn và phím đi thẳng không hỏi, trừ lần đọc của D20 (Thêm dấu cho từ đã gõ) và của D11 (Kiểm tra ngữ cảnh) ở từ đã hết hợp lệ." Lý do và số đo: `docs/internal/Compatibility.md` mục 5.13.
- 13/12/2026 (người bảo trì giao việc sửa lỗi gõ sau phím tắt ở Chrome khi bận): thêm lần hỏi `selectedRange` ở ký tự Dấu tự chèn đầu tiên sau phím tắt, cùng ý "Sau phím tắt" của D11. Bản trước: "Phím Dấu tự chèn và phím đi thẳng không hỏi, trừ lần đọc của D20 (Thêm dấu cho từ đã gõ) và của D11 (Kiểm tra ngữ cảnh) ở từ đã hết hợp lệ."
- 20/12/2026: ý hỏi vị trí thêm lần hỏi khi ⌘ nhả ra mà không phím hay cú bấm kèm ⌘ nào tới bộ gõ kể từ lần nhả ⌘ trước, cùng ý "Sau phím tắt" của D11. Bản trước của đoạn liệt kê: "trừ lần đọc của D20 (Thêm dấu cho từ đã gõ), lần đọc của D11 (Kiểm tra ngữ cảnh) ở từ đã hết hợp lệ và lần hỏi ở ký tự Dấu tự chèn đầu tiên sau phím tắt (D11, ý "Sau phím tắt")."

### N4. Không tự đổi cài đặt hệ thống

- Tên cũ: "Không tự ý đổi cài đặt hệ thống của người dùng."
- 30/10/2026: "Sửa 30/10/2026, M5; bản trước: 'Chỉ hướng dẫn hoặc mở đúng màn hình Cài đặt'."
- 04/11/2026: nút "Bật Dấu"/"Bật lại" xoá bộ đệm danh sách nguồn nhập liệu và thoát System Settings ("người dùng chốt 04/11/2026; thêm bộ đệm của từng app cùng ngày").

- 11/11/2026 (sổ viết lại): hai ý về "Bật Dấu" và "Gỡ cài đặt" gộp thành một ý dẫn D37, D16; thêm "Dấu không xin quyền Trợ năng", chuyển từ câu hỏi đã trả lời "Chrome/Terminal có cần quyền Accessibility không".
- 16/11/2026 (sau kiểm toán M6): "đã bỏ Dấu bằng "–"" viết đủ "đã bỏ Dấu khỏi nguồn đầu vào bằng "–"" (`docs/internal/Glossary.md` mục "Từ dễ hiểu hai nghĩa"). Luật không đổi.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Dấu chỉ đổi cài đặt hệ thống khi người dùng bấm đúng nút làm việc đó ("Bật Dấu", "Gỡ cài đặt"). Việc đổi luôn có Hoàn tác hoặc xác nhận. Dấu không bao giờ tự làm. Việc bật vẫn do người dùng xác nhận trong hộp thoại của macOS.
>
> - Sau khi bật, Dấu phải đọc lại trạng thái thật trước khi báo thành công (N5 (Chỉ hứa điều đã kiểm chứng)).
> - Các việc đi kèm hai nút đó do quyết định nêu. "Bật Dấu" và "Bật lại" xoá bộ đệm danh sách nguồn và thoát System Settings (D37 (Cài bộ gõ)). "Gỡ cài đặt" xoá bộ đệm của System Settings sau khi người dùng đã bỏ Dấu khỏi nguồn đầu vào bằng "–" (D16 (Bảo trì và gỡ cài đặt)).


## Quyết định

### D1. Nền tảng

- 23/11/2026 (người bảo trì giao agent điều phối ghi): Dấu chạy được trên máy Intel. Bản Release universal của commit `2ab6cd5`, ký Apple Development, cài từ DMG trên một máy Intel Core i5 chạy macOS 15.8.1 (24H32); onboarding, bật và gõ thử đều đạt, không cần đăng xuất. Bản trước, nguyên văn: "Dấu mới được kiểm trên macOS 27 và Apple silicon. Beta đầu tiên nói rõ điều đó và không hứa macOS 14–26 hay máy Intel tới khi kiểm (N5 (Chỉ hứa điều đã kiểm chứng))."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Dấu chỉ chạy trên macOS, tối thiểu macOS 14 và là binary universal (Apple silicon và Intel). Dấu viết bằng Swift trong Xcode. Dấu không làm bản cho Windows, Linux hay web.
>
> - Dấu mới được kiểm trên macOS 27 với máy Apple silicon và trên macOS 15 với máy Intel. Trên máy Intel, phép kiểm gồm cài từ DMG, bật và gõ thử. Beta đầu tiên nói rõ điều đó và không hứa macOS 14 hay macOS 26 tới khi kiểm (N5 (Chỉ hứa điều đã kiểm chứng)).

- 14/12/2026 (người bảo trì nêu lý do): thêm đoạn "Vì sao"; luật không đổi. Bản trước không ghi lý do chỉ làm cho macOS.


### D2. Chuyển Việt/Anh

- 30/10/2026: "Sửa 30/10/2026; bản trước: hai input mode 'Tiếng Việt'/'Tiếng Anh' trong Dấu. Lý do: chế độ Anh chỉ cho phím đi thẳng, trùng bàn phím tiếng Anh của macOS (N1); nằm ở nhóm 'Tiếng Anh' trong danh sách thêm nguồn nên người dùng không tìm thấy; làm mất các tiện ích chỉ nguồn của macOS có, như dùng Caps Lock để chuyển sang/về bàn phím tiếng Anh. Từ tiếng Anh lẫn trong câu Việt đã có D4 lo."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Người dùng gõ tiếng Anh bằng nguồn đầu vào tiếng Anh sẵn có của macOS, như U.S. (bàn phím mặc định) hay ABC và chuyển nguồn bằng phím tắt nguồn đầu vào của macOS.
>
> **Vì sao:** một chế độ tiếng Anh trong Dấu chỉ cho phím đi thẳng, nên trùng với bàn phím tiếng Anh của macOS (N1). Chế độ đó nằm ở nhóm "Tiếng Anh" trong danh sách thêm nguồn, nên người dùng không tìm thấy. Chế độ này còn làm mất các tiện ích mà chỉ nguồn của macOS có, như dùng Caps Lock để chuyển sang hoặc về bàn phím tiếng Anh.


### D4. Từ nước ngoài

- 29/10/2026: "Sửa ngày 29/10/2026; bản trước dùng danh sách từ tiếng Anh nhúng sẵn."
- 29/10/2026: "Bổ sung 29/10/2026: Architecture.md ghi 'Space/dấu câu' trong khi D4 chỉ ghi Space; thống nhất theo cách này." (Ranh giới từ.)
- 29/10/2026: "Mốc khôi phục" thêm vào D4.
- 30/10/2026: "Cũng chỉ reset, không khôi phục (bổ sung 30/10/2026, khớp mã M2): đổi cài đặt, đổi nguồn nhập liệu, đổi ô nhập hoặc ứng dụng giữa chừng một từ."
- 30/10/2026: "Giới hạn đã biết — tự sửa chính tả của macOS" ghi ngày 30/10/2026, kèm việc cần làm: "Ghi vào ma trận tương thích ở M3."

- 11/11/2026: giới hạn "tự sửa chính tả của macOS" mở rộng sau lần chạy /dogfood và chẩn đoán (nhật ký Progress 11/11): tự sửa chạy với mọi bộ gõ (Telex của Apple, bản thử chèn bằng `insertText`), đổi cả chữ cái đứng một mình ("d" → "Đ") và nối sang ý mới của D20. Bản trước bắt đầu: "từ macOS 27.2, ở app bật tự sửa chính tả, hệ thống có thể sửa chữ tiếng Anh vừa gõ thành chữ tiếng Việt khi phía trước là câu tiếng Việt".
- 11/11/2026: thêm ca từ quên dấu bị sửa thành từ khác ("cat" → "cắt") và bong bóng gợi ý, sau khi đo ở nhịp giống người (tự sửa ở dấu cách không phụ thuộc nhịp); ghi thành giới hạn thay vì mở rộng ý D20 "Từ hệ thống vừa sửa" (áp phím lên từ Dấu đã trả).
- 11/11/2026: "Vì sao" của phần chỉ reset viết lại. Bản trước: "Mũi tên, Esc, click và tổ hợp phím chỉ reset vì lúc đó con trỏ có thể đã đi chỗ khác, ghi lại chữ dễ thay sai vùng." Câu đó trái với D20, nơi phím sau reset vẫn sửa chữ trước con trỏ; nay nói rõ lý do là không khôi phục theo chuỗi phím cũ và D20 chỉ sửa chữ đọc lại được (rà soát bảo mật).

- 11/11/2026 (sổ viết lại): đoạn "Giới hạn đã biết — tự sửa chính tả của macOS" rút còn luật. Phần chuyển khỏi sổ, nguyên văn: "Nó có thể sửa chữ tiếng Anh thành chữ tiếng Việt khi phía trước là câu tiếng Việt ('…Sunrise car␣' → 'cả'), kể cả khi gõ bằng bàn phím U.S. Việc này xảy ra sau khi Dấu đã trả đúng 'car' nên đè lên kết quả gõ đúp ('carr' → 'car'). Chữ cái đứng một mình cũng bị đổi ('Mình chọn phương án d.' → 'Mình chọn phương án Đ.'). … Từ quên dấu có thể bị sửa thành từ khác ý người gõ ('Bé xây lâu đài cat␣' → 'cắt'); quay lại thêm dấu lúc đó tính trên chữ đang hiện ('cắt' + ⌫s → 'căts'), Dấu không đoán từ người gõ định viết. Các ca đã thấy đều là chữ còn thiếu dấu lúc bấm dấu cách; từ đã gõ dấu ngay trong từ không bị sửa ở lần đo nào ('Bé xây lâu đài cats␣' → 'cát', gõ tay). Hệ thống hiện chữ định sửa trong một bong bóng dưới từ khi người gõ dừng sau từ; dấu cách chấp nhận."

- 17/11/2026 (sau kiểm toán số đo; luật không đổi): "từ macOS 27.2" thành "trên macOS 27.2 (bản đã đo)", vì chưa đo bản trước.
- 17/12/2026 (người bảo trì chốt): "Mốc khôi phục" thêm ý bỏ mốc gõ đúp khi chữ khôi phục từ mốc đó còn dấu tiếng Việt. Lượt quét 100.000 từ tiếng Anh cho thấy 476 từ ra chữ vừa không phải tiếng Việt vừa không phải chữ gốc ("monsoon" → "mónon", "necessary" → "nêcsary"; [`external-test-inputs/README.md`](../research/external-test-inputs/README.md) mục 7). Khôi phục thẳng về phím gốc đã bị loại vì "tesst" sẽ không còn ra "test" (D26).

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Dấu dùng một quy tắc duy nhất cho từ nước ngoài.
>
> - Khi kết thúc từ, từ không phải âm tiết tiếng Việt hợp lệ (D31 (Âm tiết tiếng Việt hợp lệ)) được khôi phục đúng như phím đã gõ (windows, Sunrise).
> - Từ vừa là tiếng Anh vừa là tiếng Việt hợp lệ thì tiếng Việt thắng (car → cả, sex → sẽ, as → á). Muốn giữ chữ gốc thì gõ đúp phím dấu theo chuẩn Telex (carr → car).
>
> - **Ranh giới từ:** mọi ký tự kết thúc từ có in ra (Space, Enter, Tab và **mọi** dấu câu, ký hiệu, kể cả `! ? ( ) "`) kích hoạt kiểm tra và khôi phục như nhau ("windows," → "windows,", "Sunrise!" → "Sunrise!").
> - Một số sự kiện chỉ reset bộ đệm mà **không** khôi phục. Đó là mũi tên, Esc, click chuột và tổ hợp có ⌘, ⌃ hoặc ⌥, cùng việc đổi cài đặt, đổi nguồn đầu vào, đổi ô nhập hoặc đổi ứng dụng giữa chừng một từ.
> - **Mốc khôi phục:** "đúng như phím đã gõ" tính từ mốc gần nhất. Mặc định mốc là đầu từ. Sau gõ đúp (D26 (Gõ đúp phím dấu)), sau Backspace (D32 (Backspace)) hoặc khi từ được đọc từ ứng dụng (D20), mốc là chữ đang hiển thị lúc đó, cộng các phím gõ sau ("carr␣" → "car␣", "tesst␣" → "test␣", "nha" + f + k␣ → "nhafk␣").
>
> **Giới hạn đã biết — tự sửa chính tả của macOS:** trên macOS 27.2 (bản đã đo), ở app bật tự sửa chính tả, hệ thống có thể sửa chữ vừa gõ sau dấu cách, với mọi bộ gõ, kể cả chữ Dấu đã trả đúng ("carr" → "car" rồi thành "cả") và chữ cái đứng một mình. Dấu không tắt tự sửa (N4 (Không tự đổi cài đặt hệ thống)) và không chặn hệ thống thêm dấu cho từ gõ không dấu. Người gõ quay lại thêm dấu thì tính trên chữ đang hiện (D20, ý "Từ hệ thống vừa sửa"); Dấu không đoán từ người gõ định viết. Người dùng hoàn tác bằng ⌘Z hoặc bấm vào chữ bị sửa.
>
> **Vì sao:** từ điển tiếng Anh chỉ có tác dụng ở đúng nhóm từ trùng. Ở đó từ điển làm hỏng các từ tiếng Việt rất phổ biến như "cả", "sẽ". Mũi tên, Esc, click và tổ hợp phím không khôi phục vì lúc đó con trỏ có thể đã đi chỗ khác. Chuỗi phím trong bộ đệm khi ấy không còn ứng với chữ ở vị trí mới. Khôi phục theo chuỗi đó dễ thay sai vùng. Vì vậy bộ đệm bị xoá. Phím sau đó chỉ sửa chữ ngay trước con trỏ khi đọc lại được chính chữ đó từ app (D20).
>
> **Xem thêm:** các ca tự sửa đã thấy ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 6.1.

- 12/12/2026 (người bảo trì chọn phương án 1 trong ba phương án nêu trong chat): thêm ý "Ô chọn rồi gõ" và một câu vào "Vì sao"; ý "Ranh giới từ" thêm vế "trừ Enter và Tab ở ô chọn rồi gõ". Bản trước của vế đó, nguyên văn: "kể cả `! ? ( ) "`) kích hoạt kiểm tra và khôi phục như nhau." Lý do: trong trình soạn thảo WebStorm 2026.3.1, Return ngay sau một từ khôi phục xoá từ đó ("Sunrise↩" ra "S↩", 3/3), vì JetBrains Runtime chọn vùng thay rồi chạy lệnh Enter trên vùng chọn trước khi gõ chữ thay. Hai phương án bị loại: khôi phục rồi nuốt Return (người gõ phải nhấn lại) và giữ nguyên, báo lỗi cho JetBrains. Bằng chứng: `docs/internal/Compatibility.md` mục 5.9 và 5.13, `docs/internal/research/JetBrainsInput.md` mục 3.3.

### D5. Quy tắc theo ứng dụng

- 30/10/2026: "Sửa 30/10/2026 cùng D2; bản trước: quy tắc có 'chế độ khi mở app' và tuỳ chọn nhớ chế độ theo app. Lý do: khi bỏ chế độ Anh, đổi sang U.S. phải gọi `TISSelectInputSource` từ bộ gõ; đo 30/10/2026: lệnh đổi được nguồn nhưng bước macOS báo cho app đang gõ bị sandbox chặn (`deny mach-lookup com.apple.tsm.portname`, per-pid), thêm temporary-exception không gỡ được; còn khi U.S. đang bật thì Dấu không nhận sự kiện nào để đổi lại. Thêm một tiến trình chạy nền chỉ để đổi nguồn là không đáng."

- 17/11/2026 (sau kiểm toán các phép đo trước `0bf8d3f`): câu "Đo được" trong "Vì sao" sửa cho đúng điều đã đo; luật không đổi. Bản trước, nguyên văn: "Đo được: lệnh đổi được nguồn nhưng bước macOS báo cho app đang gõ bị sandbox chặn (`deny mach-lookup com.apple.tsm.portname`, per-pid), thêm temporary-exception không gỡ được;"

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Quy tắc riêng của một app chỉ có một nội dung: có hay không gạch chân khi gõ trong app đó (D13 (Gạch chân là đường lui cuối cùng)). Quy tắc này luôn áp dụng.
>
> - Nhớ nguồn đầu vào theo từng cửa sổ thuộc về tuỳ chọn "Tự động chuyển sang nguồn đầu vào của tài liệu" của macOS (Cài đặt Bàn phím › Nguồn đầu vào, N1). Cài đặt của Dấu không hiện tuỳ chọn đó.
>
> **Vì sao:** Dấu chỉ có một input mode (D2 (Chuyển Việt/Anh)), nên muốn đổi sang U.S. thì bộ gõ phải gọi `TISSelectInputSource`. Lượt đo cho thấy TIS báo nguồn đã đổi. Lượt đó không kiểm ô gõ có đổi bộ gõ hay không; khi gọi từ tiến trình khác thì ô gõ giữ bộ gõ cũ (`0bf8d3f`). Nhật ký sandbox có `deny mach-lookup com.apple.tsm.portname` (per-pid). Thêm temporary-exception không gỡ được lời từ chối đó, nhưng chưa chứng minh nó là nguyên nhân. Ngoài ra, khi U.S. đang bật thì Dấu không nhận sự kiện nào để đổi lại. Thêm một tiến trình chạy nền chỉ để đổi nguồn là không đáng.


### D6. Phát hành

- 17/11/2026: cask Homebrew nằm trong tap riêng `codefastlabs/homebrew-tap`, chuyển vào `homebrew/cask` khi repo đạt ngưỡng nổi bật. Lý do: tra ngày 17/11/2026 thấy tên `dau` còn trống trong `homebrew/cask` (không cask, không formula nào trùng), nhưng repo 0 sao, dưới ngưỡng nhận gói. Bản trước, nguyên văn: "GPLv3. DMG ký Developer ID + notarize trên GitHub Releases. Homebrew cask (khai báo `auto_updates true`) sau bản thử đầu. Không có Mac App Store."
- 18/11/2026 (khi rà kịch bản phát hành): "sau bản thử đầu" đổi thành "từ bản thử đầu", ở thân và mục lục, cho khớp phần lý do và Roadmap M7 (bản thử đầu cài được bằng `brew`); luật không đổi. Thêm ý "Cask theo bản nào" (trước đó chỉ ghi trong `docs/internal/Releasing.md`).

- 18/11/2026 (theo D7 cùng ngày): cask và nút "Tải về" trên trang web theo giai đoạn như kênh mặc định. Bản trước, nguyên văn: "khi chỉ có một kênh (D7 (Cập nhật và loại bản dựng)), cask trỏ vào bản mới nhất đã công bố, kể cả beta; khi có kênh Beta, cask chỉ trỏ vào bản ổn định."

- 28/11/2026: beta đầu tiên ra trước khi có Developer ID, ký Personal Team và không notarize; bản chính thức đầu tiên chờ một beta ký Developer ID. Bản trước, nguyên văn: "Bản phát hành là DMG ký Developer ID và notarize, đăng trên GitHub Releases."; mục lục: "Dấu phát hành theo GPLv3 dưới dạng DMG đã ký và notarize."

- 29/11/2026: "Vì sao" viết lại theo giọng dự án, nêu lý do beta đầu tiên chưa notarize và việc notarize khi đủ tiền đăng ký tài khoản Apple Developer (99 USD/năm); luật không đổi.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Dấu phát hành theo giấy phép GPLv3. Bản phát hành là DMG đăng trên GitHub Releases. Dấu không có trên Mac App Store.
>
>   - Tới khi codefastlabs có tài khoản Apple Developer Program, bản phát hành ký bằng chứng chỉ Apple Development của Personal Team `M58DANM3ZP` và không notarize. Lần mở đầu tiên, Gatekeeper chặn app và người cài tự cho phép mở một lần trong System Settings. Trang tải về và trang bản phát hành trên GitHub ghi cách làm bằng đúng nhãn đã đo.
>
>   - **Điều kiện chuyển sang Developer ID:** đã có chứng chỉ Developer ID Application và khoá notarize trong secret của GitHub. Đường chuyển (D7, ý "Chuyển danh tính ký") cũng đã có test. Việc chuyển diễn ra ở một beta, không ở bước quảng bá. Bản chính thức đầu tiên chỉ quảng bá từ một beta ký Developer ID và đã notarize.
> - **Homebrew:** từ beta đầu tiên, cask `dau` (khai báo `auto_updates true`) nằm trong tap riêng `codefastlabs/homebrew-tap`. Lệnh cài là `brew install --cask codefastlabs/tap/dau`.
> - **Cask và nút "Tải về" theo bản nào:** cả hai theo giai đoạn, như kênh mặc định (D7 (Cập nhật và loại bản dựng)). Khi chưa có bản chính thức, cask và nút "Tải về" trên trang web trỏ vào beta mới nhất đã công bố. Khi đã có, chúng chỉ trỏ vào bản chính thức. Cask chỉ quyết định bản cài lần đầu: vì có `auto_updates true` nên `brew upgrade` không nâng bản, mà Sparkle nâng.
> - Khi repo đạt ngưỡng nổi bật của Homebrew, cask được gửi vào `homebrew/cask` và giữ tên `dau`. Tap riêng khi đó xoá cask và khai nó trong `tap_migrations.json`, theo [cách Homebrew chuyển gói giữa các tap](https://docs.brew.sh/Migrating-A-Formula-To-A-Tap).
>
> **Hệ quả đã chấp nhận:** trong giai đoạn Personal Team, người cài phải qua một bước Gatekeeper lần đầu. Chữ ký mang tên tài khoản Apple cá nhân của người bảo trì chứ không mang tên codefastlabs.
>
> **Vì sao:** beta đầu tiên ra trước khi có Developer ID để Dấu tới tay người dùng sớm (chủ dự án chốt ngày 28/11/2026). Chứng chỉ Apple Development của Personal Team miễn phí đã đủ cho App Group (D24 (Tên và định danh)) và cho kiểm chữ ký bộ gõ (D37 (Cài bộ gõ)). Sparkle tin bản cập nhật nhờ chữ ký EdDSA, không cần notarize. Bản chính thức là tệp của beta cuối (D7), nên beta cuối trước bản chính thức đầu tiên phải ký Developer ID: bản chính thức tới cả người cài không quen bước Gatekeeper. Apple không hỗ trợ phân phối input method qua Mac App Store. `homebrew/cask` chỉ nhận repo đạt [ngưỡng nổi bật](https://docs.brew.sh/Package-Acceptance-Policy#notability); khi chủ repo tự gửi, ngưỡng là 225 sao, 90 fork hoặc 90 người theo dõi. Repo có 0 sao (17/11/2026), nên lúc phát hành beta đầu tiên chỉ tap riêng làm được. Tap nằm trong tổ chức `codefastlabs` nên không ai giành được tên. Lệnh cài ghi đủ tên tap vì từ Homebrew 6.0 tap không chính thức phải được [tin rõ ràng](https://docs.brew.sh/Tap-Trust). Cài bằng tên đủ thì chỉ tin đúng cask đó. Tên repo `homebrew-tap` để lệnh cài không lặp chữ và để công cụ khác của codefastlabs dùng chung tap. Cask và nút "Tải về" theo giai đoạn để khớp kênh mặc định: người cài bằng `brew` hay từ trang web nhận đúng bản của kênh mà app sẽ ghi cho họ.

- 10/12/2026: tài khoản Apple Developer Program đăng ký dưới dạng cá nhân (người bảo trì chốt khi chuẩn bị đăng ký). codefastlabs là tên mà người bảo trì dùng cho các dự án của mình, không phải một tổ chức riêng. Lý do: đăng ký cá nhân không cần pháp nhân hay mã D-U-N-S, và tiền ủng hộ trả phí tài khoản cũng đến tay cá nhân (D39 (Ủng hộ dự án)). Bản trước, nguyên văn: "Tới khi codefastlabs có tài khoản Apple Developer Program"; hệ quả: "Chữ ký mang tên tài khoản Apple cá nhân của người bảo trì chứ không mang tên codefastlabs."

- 10/12/2026 (người bảo trì chốt, sau khi `v0.1.0-beta.4` ký Developer ID và notarize ra): quy trình chỉ còn dựng bản ký Developer ID, chế độ "Ký Personal Team" của `build-release.sh` bỏ. Ý "Ký", hệ quả và "Vì sao" viết lại; dòng mục lục đổi theo. Bản trước, nguyên văn:
  > - **Ký:** bản phát hành có một danh tính ký tại mỗi thời điểm, cùng một quy trình trên CI.
  >   - Tới khi người bảo trì có tài khoản Apple Developer Program, bản phát hành ký bằng chứng chỉ Apple Development của Personal Team `M58DANM3ZP` và không notarize. Người cài tự cho phép mở một lần trong System Settings khi Gatekeeper chặn; trang tải về và trang bản phát hành ghi cách làm bằng đúng nhãn đã đo.
  >   - Từ khi có tài khoản, bản phát hành ký Developer ID và notarize. Tài khoản đăng ký dưới dạng cá nhân. codefastlabs là tên mà người bảo trì dùng cho các dự án của mình, không phải một tổ chức riêng.
  >   - **Điều kiện chuyển sang Developer ID:** chứng chỉ Developer ID Application và khoá notarize đã nằm trong secret của GitHub. Đường chuyển (D7, ý "Chuyển danh tính ký") cũng đã có test. Việc chuyển diễn ra ở một beta, không ở bước quảng bá. Bản chính thức đầu tiên chỉ quảng bá từ một beta ký Developer ID và đã notarize.
  >
  > **Hệ quả đã chấp nhận:** trong giai đoạn Personal Team, người cài qua một bước Gatekeeper lần đầu. Chữ ký, cả trước và sau khi chuyển sang Developer ID, mang họ tên của người bảo trì chứ không mang tên codefastlabs, vì Apple chỉ cho chữ ký mang tên tổ chức khi tài khoản đăng ký dạng tổ chức (cần pháp nhân và mã D-U-N-S).
  >
  > **Vì sao:** beta đầu tiên của Dấu ra trước khi có tài khoản Apple Developer, để người dùng thử sớm. Bản này chưa được Apple notarize, nên lần mở đầu cần cho phép trong Cài đặt hệ thống. Khi đủ tiền đăng ký tài khoản (99 USD/năm), các bản sau sẽ được notarize và mở được ngay. Personal Team miễn phí đã đủ cho App Group (D24 (Tên và định danh)) và kiểm chữ ký bộ gõ (D37), còn Sparkle tin bản cập nhật nhờ chữ ký EdDSA. Apple không phân phối input method qua Mac App Store. `homebrew/cask` chỉ nhận repo đạt [ngưỡng nổi bật](https://docs.brew.sh/Package-Acceptance-Policy#notability).

  Dòng mục lục cũ: "Dấu phát hành theo GPLv3 dưới dạng DMG, ký Personal Team và không notarize cho tới khi có Developer ID."

### D7. Cập nhật và loại bản dựng

- Tên cũ: "Cập nhật".
- 05/11/2026: "Loại bản dựng (người dùng chốt 05/11/2026)."
- 09/11/2026: câu "`dau-version.sh` cũng trả lời được" (cấu hình build và commit) sửa thành "cho biết commit của từng bản đã cài": script không in cấu hình build; luật không đổi.

- 11/11/2026: thêm ý "Thay bộ gõ đã cài" ở D37 và dẫn sang từ ý "Cài bản mới lúc người dùng không gõ"; ghi điều mã đã làm mà sổ chưa nói (`docs/internal/research/InputMethodInstall.md` mục 6.2), agent điều phối chốt. Số hiển thị ví dụ đổi từ "1.3 beta 2" thành "1.3.0 beta 2" (tag `v1.3.0-beta.2`) cho khớp dạng ba số của D25 và mã; luật không đổi.

- 17/11/2026 (khi lập kế hoạch M7): thêm URL appcast `https://dau.codefastlabs.com/appcast.xml` (chọn thay cho GitHub Pages, buộc URL vào GitHub và `releases/latest/download`, không tính bản prerelease); chỉ bản chính thức có URL appcast; kênh Beta bật trong app, không có cask riêng; bản thử đầu "0.1.0 beta 1". Ba ý về loại bản lấy từ câu hỏi mở "Loại bản dựng".
- 17/11/2026: cửa sổ chuẩn của Sparkle thay cho thẻ cập nhật sáu trạng thái và thông báo tự vẽ (artboard "Trạng thái thẻ cập nhật", "Thông báo cập nhật" bỏ khỏi canvas); chỉ kiểm tra lúc Dấu mở; không cài ngầm. Bản trước, nguyên văn: "Cài bản mới lúc người dùng không gõ, sau đó dừng tiến trình bộ gõ cũ để hệ thống nạp bản mới; cách thay bộ gõ đã cài ở D37, ý "Thay bộ gõ đã cài"." Phương án đã loại: giữ bản tự vẽ (cần user driver riêng); thêm kiểm tra khi Dấu không mở (tiến trình nền, để sau bản thử đầu).
- 18/11/2026 (từ so sánh với cách Apple đánh số phiên bản): số hiển thị luôn là ba số nguyên, chữ beta chỉ ở tag, GitHub và appcast; bản ổn định là tệp nhị phân của beta cuối, không dựng lại; bản thử đầu là tag `v0.1.0-beta.1`, số hiển thị "0.1.0". Bản trước, nguyên văn: "**Số phiên bản:** `CFBundleVersion` là số build tăng dần, Sparkle so sánh bằng số này; số hiển thị dạng "1.3.0 beta 2", tag git dạng `v1.3.0-beta.2`; bản ổn định dựng lại từ cùng commit với bản beta cuối, số hiển thị không có chữ beta. Bản thử đầu là "0.1.0 beta 1" (tag `v0.1.0-beta.1`)." Phương án đã loại: giữ chữ beta trong số hiển thị (bản ổn định phải dựng lại, thành tệp chưa ai chạy).
- 17/11/2026 (người bảo trì đồng ý đề xuất của agent điều phối khi nối Sparkle): thêm "Hệ quả đã chấp nhận" về ⌘Q giữa lúc cài (Sparkle cài lúc thoát mà không mở lại Dấu); phát hiện khi đọc `SPUUserDriver.h` lúc nối Sparkle. Phương án đã loại: thêm mã ép mở lại Dấu sau khi cài.

- 18/11/2026: hai kênh Beta và Chính thức từ beta đầu tiên, người dùng chọn trong app; kênh mặc định theo giai đoạn lúc cài, tức chưa có bản chính thức thì Beta, đã có thì Chính thức, sau đó chỉ người dùng đổi; lựa chọn Chính thức hiện nhưng tắt khi appcast chưa có bản chính thức. Đổi từ ngữ cho ba trục loại bản: "bản chính thức" (bản CI ký) thành "bản phát hành", "bản ổn định" thành "bản chính thức", "bản thử đầu" thành "beta đầu tiên". Phương án đã loại: giữ một kênh tới khi có tín hiệu cần kênh Beta; nhịp phát hành cố định. Bản trước, nguyên văn: "Sparkle 2 nằm trong app chủ, appcast ký EdDSA, một kênh. Kênh Beta và phát hành theo đợt để sau bản thử đầu."; "Khi có kênh Beta, người dùng bật kênh đó trong app; không có cask Homebrew riêng cho Beta (D6 (Phát hành))."; "Kênh: một kênh; Ổn định/Beta khi có kênh Beta, chỉ ở bản chính thức."; các câu khác: lịch sử git của `docs/Decisions.md` (commit này).

- 28/11/2026 (cùng D6): bản phát hành định nghĩa theo quy trình dựng và danh tính phát hành của D6; thêm ý "Chuyển danh tính ký". Bản trước, nguyên văn: "Theo người ký, **bản phát hành** là bản ký Developer ID của codefastlabs, đã notarize và chỉ dựng bằng quy trình phát hành trên CI. Mọi bản khác (ký Personal Team, bản người khác tự build hay bản fork) là **bản phát triển**."; "Bản phát triển không bao giờ bị Sparkle thay bằng một bản khác Team ID."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Sparkle 2 nằm trong app chủ, appcast ký EdDSA và có hai kênh là Beta và Chính thức. Phát hành theo đợt để sau beta đầu tiên.
> - Appcast nằm ở `https://dau.codefastlabs.com/appcast.xml`. Chỉ bản phát hành có URL appcast và khoá công khai EdDSA, nên chỉ bản phát hành kiểm tra và cài bản mới. Sparkle không chạy trong bản phát triển, nên không bao giờ thay bản phát triển bằng bản phát hành.
>
>   - Kênh mặc định theo giai đoạn lúc cài. Khi appcast chưa có bản chính thức thì kênh mặc định là Beta, khi đã có thì là Chính thức. App ghi kênh này ở lần tải appcast thành công đầu tiên. Sau đó chỉ người dùng đổi được kênh. Bản chính thức ra đời không chuyển kênh của ai.
>   - Khi appcast chưa có bản chính thức, lựa chọn Chính thức hiện nhưng bị tắt, kèm dòng giải thích. App biết đã có bản chính thức bằng cách đọc appcast lúc chạy, không bằng cờ build, vì bản chính thức là tệp của beta cuối (ý "Số phiên bản"), dựng lúc chưa có bản chính thức nào.
>   - Trong appcast, mục beta gắn kênh `beta` của Sparkle. Mục không gắn kênh là bản chính thức. Kênh nào cũng thấy. Quảng bá beta cuối thành bản chính thức nghĩa là bỏ thẻ kênh khỏi mục của nó.
>
> - Danh sách ứng dụng tương thích đi kèm app và đổi theo bản cập nhật app. Danh sách không tải riêng.
> - **Cửa sổ của Sparkle:** việc thông báo, tải và cài bản mới dùng cửa sổ chuẩn của Sparkle, vốn có tiếng Việt và tiếng Anh (D41 (Ngôn ngữ giao diện)). Trang Cập nhật & hỗ trợ chỉ có nút "Kiểm tra bản mới…", giờ kiểm tra lần cuối và công tắc "Tự động kiểm tra bản mới".
> - **Khi nào kiểm tra:** Dấu.app thoát khi đóng cửa sổ cuối, nên app chỉ kiểm tra lúc Dấu đang mở, cụ thể là khi mở Dấu, tối đa mỗi ngày một lần. Kiểm tra cả khi Dấu không mở để sau beta đầu tiên.
> - **Không cài ngầm:** app luôn hỏi người dùng trước khi cài. Cài xong, Sparkle mở lại Dấu. Bản chủ vừa mở thay bộ gõ đã cài. Lúc đó người dùng đang ở Dấu chứ không gõ ở app khác (D37, ý "Thay bộ gõ đã cài").
> - **Loại bản dựng:** bản dựng phân loại theo ba trục độc lập và không có loại thứ tư.
>   - Theo cấu hình build, bản dựng là **bản Debug** hoặc **bản Release** (D8 (Không telemetry) nói hai bản khác nhau ở đâu). Bản Debug chỉ có trên máy người dựng từ mã nguồn.
>   - Theo người dựng, **bản phát hành** là bản quy trình phát hành trên CI dựng với cờ build chính thức, ký bằng danh tính phát hành của D6 (Phát hành) và công bố trên GitHub Releases. Mọi bản khác (bản người bảo trì tự build, bản người khác tự build hay bản fork) là **bản phát triển**. Khi bản phát hành còn ký Personal Team, chữ ký của nó giống bản phát triển của người bảo trì. Khi đó cờ build (biểu tượng, URL appcast, D25) và SHA-256 trên trang tải về phân biệt hai loại.
>
>   - Số hiển thị (`CFBundleShortVersionString`) luôn gồm ba số nguyên như "1.3.0", không có chữ beta. Mọi beta của một phiên bản và bản chính thức của nó có cùng một số hiển thị.
>
>   - Chữ "beta" chỉ nằm ngoài tệp nhị phân, ở tag git `v1.3.0-beta.2`, bản pre-release trên GitHub và appcast. Trong app và cửa sổ của Sparkle, các beta phân biệt bằng số build trong ngoặc sau số hiển thị (D25 (Nhận diện)).
>
>   - Beta đầu tiên là tag `v0.1.0-beta.1`, với số hiển thị "0.1.0".
> - Bản dựng theo từng commit (Nightly), nếu làm, là bản phát triển. CI dựng bản đó và chỉ phát qua GitHub, không qua Sparkle.
> - Tính năng mới có thể nằm sau công tắc "Thử nghiệm" ngay trong bản chính thức, như một cài đặt cục bộ. Tính năng đó được kiểm chéo với các tính năng cùng tác động lên một đầu vào như mọi tính năng khác.
> - Dấu không phát hành dần theo số liệu và không có cờ tính năng điều khiển từ xa. Dấu không dùng TestFlight.
> - Cách nhận diện từng loại bản nằm ở D25 (Nhận diện).
>
> **Hệ quả đã chấp nhận:** nếu người dùng đã chọn cài rồi thoát Dấu (⌘Q) trước khi cài xong, Sparkle cài lúc thoát mà không mở lại Dấu (`SPUUserDriver.h`, Sparkle 2.10.1). Bộ gõ cũ chạy tiếp tới lần mở Dấu sau. Lúc đó bản chủ thay nó (D37). Dấu không thêm mã cho trường hợp này.
>
> **Vì sao:** phát hành dần theo số liệu và cờ tính năng điều khiển từ xa đều cần số liệu từ máy người dùng (D8), nên Dấu dựa vào người dùng Beta và báo lỗi. Có hai kênh từ beta đầu tiên để người dùng tự chọn giữa bản mới nhất và bản đã chín. Kênh mặc định theo giai đoạn lúc cài, nên người cài để dùng thử vẫn ở Beta khi bản chính thức ra đời, còn người cài sau đó nhận bản chính thức. Danh sách tương thích đi kèm app vì beta đầu tiên cần tới tay người dùng sớm, còn phát theo đợt và file danh sách ký riêng là hạ tầng cho lúc đã có nhiều người dùng. Cửa sổ của Sparkle thay cho thẻ trạng thái và thông báo tự vẽ, vì Sparkle đã có bản tiếng Việt và tự kiểm chữ ký trước khi cài. Bản tự vẽ cần một user driver riêng và từng hứa điều chưa có, như quay về bản trước hay chữ ký "đã xác minh" trước khi tải (N5). Dấu không cài ngầm vì Sparkle cài ngầm lúc app thoát mà không mở lại app, nên bộ gõ cũ chạy tiếp tới lần mở Dấu sau. TestFlight chỉ dành cho app phân phối qua App Store (D6 (Phát hành)). Số phiên bản theo Apple: tài liệu `CFBundleShortVersionString` quy định ba số nguyên ngăn bằng dấu chấm. Apple đánh dấu bản beta bằng số build và kênh, không bằng số hiển thị. Phát nguyên bản beta cuối làm bản chính thức (như bản RC của Apple) thì bản tới tay mọi người là tệp người dùng Beta đã chạy, còn dựng lại từ cùng commit chưa chắc ra cùng tệp (máy CI, Xcode, gói phụ thuộc có thể đã khác) và người dùng Beta không phải tải lại một bản không đổi gì. Bản sửa gấp dựng từ nhánh cũ hơn `main` có số build nhỏ hơn beta đang chạy, nên không kéo người dùng Beta về bản cũ.

- 10/12/2026 (người bảo trì chốt): tài khoản Apple Developer Program mang Team ID `M58DANM3ZP`, trùng Personal Team, nên ý "Chuyển danh tính ký" bỏ phần về App Group và bộ gõ của danh tính phát hành trước. Bản trước, nguyên văn: "App Group đổi theo Team ID (D24 (Tên và định danh)), nên app chủ mang cài đặt sang group mới. Bản chủ thay bộ gõ mang chữ ký của danh tính phát hành trước mà không hiện banner "Cài lại" (D37 (Cài bộ gõ)). Kênh và giờ kiểm tra lần cuối nằm trong cài đặt riêng của app chủ, theo bundle ID, nên không đổi."
- 10/12/2026 (đo ở beta chuyển đổi): ý "Chuyển danh tính ký" thêm câu "macOS giữ trạng thái bật và chọn của bộ gõ khi chứng chỉ đổi từ Apple Development sang Developer ID, và bản ký Developer ID dùng App Group không có hộp thoại." Bằng chứng: Sparkle cập nhật `v0.1.0-beta.3` (9340, Apple Development) lên `v0.1.0-beta.4` (9800, Developer ID, notarize) trên máy M3 Max, macOS 27.2.1; [`LogOutsideMilestones.md`](LogOutsideMilestones.md) mục 10/12.
- 11/12/2026 (người bảo trì chốt): ý "Loại bản dựng" viết lại thành bốn loại có thật, vì ba trục không độc lập: CI không dựng bản Debug và chỉ bản phát hành có kênh. Câu phân biệt bản phát hành với bản phát triển nay dựa vào chữ ký Developer ID, vì từ `v0.1.0-beta.4` bản phát hành ký Developer ID. Ý riêng về bản Nightly gộp vào loại bản phát triển Release. Luật không đổi. Bản trước, nguyên văn: "**Loại bản dựng:** bản dựng phân loại theo ba trục độc lập, không có loại thứ tư."; "Theo người dựng, … Khi bản phát hành còn ký Personal Team, cờ build (biểu tượng, URL appcast, D25) và SHA-256 trên trang tải về phân biệt hai loại."; "Bản Nightly, nếu làm, là bản phát triển do CI dựng và chỉ phát qua GitHub, không qua Sparkle."

- 16/12/2026 (người bảo trì đồng ý đề xuất): các mốc "sau beta đầu tiên" đã qua viết lại theo Roadmap: phát hành theo đợt và quay về bản trước làm sau bản chính thức đầu tiên; kiểm tra khi Dấu không mở là việc chưa gắn mốc. Ý "Chuyển danh tính ký" tả lần chuyển đã xong ở `v0.1.0-beta.4` nên đổi thành luật "Đổi chứng chỉ ký"; luật không đổi. Bản trước, nguyên văn:

> - Sparkle 2 nằm trong app chủ, appcast ký EdDSA ở `https://dau.codefastlabs.com/appcast.xml`, với hai kênh Beta và Chính thức. Phát hành theo đợt để sau beta đầu tiên.
> - **Kênh:** người dùng chọn kênh ở trang Cập nhật & hỗ trợ, có từ beta đầu tiên. Không có cask Homebrew riêng cho Beta (D6 (Phát hành)).
> - … Kiểm tra cả khi Dấu không mở để sau beta đầu tiên.
> - **Chuyển danh tính ký** (D6): bản ký Developer ID đầu tiên tới máy đã cài bản Personal Team qua Sparkle như mọi bản cập nhật, vì chữ ký EdDSA không đổi. Tài khoản Developer ID mang cùng Team ID với Personal Team (D24 (Tên và định danh)), nên App Group, cài đặt và phép kiểm chữ ký bộ gõ (D37 (Cài bộ gõ)) không đổi qua lần chuyển. macOS giữ trạng thái bật và chọn của bộ gõ khi chứng chỉ đổi từ Apple Development sang Developer ID, và bản ký Developer ID dùng App Group không có hộp thoại.
> - Quay về bản trước (D19 (Quay về bản trước)) để sau beta đầu tiên.


### D8. Không telemetry

- 02/11/2026: nhật ký từng phím chỉ ở bản Debug, bật bằng `DauPerfLog` ("người dùng chốt 02/11/2026").

- 11/11/2026: thêm ý log bộ gõ ở bản phát hành không ghi app đích hay thời điểm theo từng lần kích hoạt (hai dòng log Release từng ghi bundle ID ở mức công khai; rà soát bảo mật).

- 17/11/2026: bỏ đường email, chỉ còn GitHub issue điền sẵn; nút "Sao chép nội dung" bỏ khỏi sheet báo lỗi. Bản trước, nguyên văn: "Không telemetry. Báo lỗi qua GitHub issue điền sẵn hoặc "Sao chép nội dung" để gửi email." Lý do: repo chưa có địa chỉ email nhận báo lỗi.

- 18/11/2026 (theo D7 cùng ngày, đổi từ ngữ): "bản phát hành" ở D8 nghĩa là cấu hình Release, viết lại thành "bản Release"; luật không đổi.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Dấu không có telemetry. Báo lỗi chỉ đi qua GitHub issue điền sẵn. Người dùng xem lại trước khi gửi. Không có đường email, vì Dấu chưa có địa chỉ nhận báo lỗi.
>
> - Bản Release không ghi gì theo từng phím, kể cả bản ghi không có chữ.
> - Nhật ký từng phím chỉ có ở bản Debug và chỉ bật bằng khoá `DauPerfLog`.
> - Log của bộ gõ ở bản Release cũng không ghi app nào đang gõ hay gõ lúc nào. Log không có bundle ID của app đích, kể cả theo từng lần kích hoạt. Đường dẫn ghi ở mức riêng tư. Log chỉ ghi sự kiện của chính Dấu (khởi chạy, thoát, nạp cài đặt, mở app chủ).
>
> **Vì sao:** giờ và app của từng phím là siêu dữ liệu về cách gõ. Ai chạy được lệnh dưới tài khoản người dùng có thể bật rồi đọc mà không cần quyền Theo dõi đầu vào. Lý do đó áp cho cả app và giờ của từng lần kích hoạt (lúc người dùng đưa focus vào app nào), không chỉ từng phím.


- 11/12/2026 (người bảo trì giao cho agent điều phối quyết): xét lại việc ghi bundle ID của app đang gõ ở mức `.private` trong bản Release, và giữ luật không ghi. Đo trên macOS 27.2.1 ([`DiagnosticLogging.md`](../research/DiagnosticLogging.md) mục 1): mức riêng tư che được tên app, nhưng giờ của mỗi dòng log vẫn đọc được, và giá trị công khai thì tiến trình nào chạy dưới tài khoản admin cũng đọc được. Câu "ai chạy được lệnh … cũng bật rồi đọc được" trong "Vì sao" đổi theo số đo đó. Cùng lúc thêm ý lỗi của chính Dấu ghi ở bản Release, mỗi lỗi lặp lại ghi một lần mỗi tiến trình, khớp mã đã có. Bản trước, nguyên văn: "Log chỉ ghi sự kiện của chính Dấu (khởi chạy, thoát, nạp cài đặt, mở app chủ)."; "**Vì sao:** giờ và app của từng phím hay từng lần kích hoạt là siêu dữ liệu về cách gõ, mà ai chạy được lệnh dưới tài khoản người dùng cũng bật rồi đọc được, không cần quyền Theo dõi đầu vào."

### D9. Giao diện

- 29/10/2026: bản trước của chuẩn đối chiếu: "Bố cục, chữ, khoảng cách theo mockup; riêng hình dáng control do macOS vẽ", chốt 29/10/2026.
- 29/10/2026: "Màu (chốt 29/10/2026)".
- 02/11/2026: "Chuẩn đối chiếu (sửa 02/11/2026)"; canvas trước, người bảo trì duyệt, rồi mới sửa mã ("người dùng chốt 02/11/2026"). "Lý do: app dựng bằng UI thuần nhưng lại chỉnh thông số cho khớp mockup (ví dụ lề hàng sidebar), vừa trái N1 vừa dễ vỡ khi macOS đổi; người dùng chốt 02/11/2026."
- 02/11/2026: nút mở/thu "Nâng cao": "đo macOS 27.2, 02/11/2026; lý do cũ 'thụt lề sai bố cục' không còn đúng".
- 05/11/2026: "Vỏ cửa sổ Cài đặt (người dùng chốt 05/11/2026; `docs/internal/research/SwiftUIWindowAPI.md`, đo bằng app thử)".
- 05/11/2026: ngoại lệ "theo HIG" cho sidebar (sidebar kéo thu được); cách đã loại cùng ngày: "duyệt cây view tìm `NSSplitView` mà `NavigationSplitView` dựng, phủ view lên đường chia".
- 06/11/2026: "Sidebar cố định như System Settings (người dùng chốt 06/11/2026, thay ngoại lệ 'theo HIG' ngày 05/11/2026: kéo thu sidebar bị giật và System Settings không cho thu)."

- 11/11/2026 (sổ viết lại): bỏ chi tiết dựng `NSSplitViewController` (`canCollapse = false`, `canCollapseFromWindowResize = false`, độ dày tối thiểu bằng tối đa, `NSHostingController`, `sceneBridgingOptions`, `NSSearchField` `controlSize = .large`) và số "sidebar rộng 232"; cách dựng ở `docs/internal/Architecture.md` mục "Cửa sổ Cài đặt", số đo ở `docs/internal/research/SystemSettingsReference.md`. Luật không đổi.
- 24/11/2026: glyph của ô icon sidebar đổi từ nét sang trắng đặc, Dấu vẫn tự vẽ glyph thay vì dùng SF Symbols. Lý do: glyph nét 1 pt chiếm 10–11 pt của ô 20 trông nhỏ hơn icon System Settings (12–15 pt, đo trên macOS 27.2). Bản trước, nguyên văn: "Ô icon sidebar dùng `systemBlue/systemPurple/systemOrange/systemGreen` (glyph nét theo mockup)."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - **Chuẩn đối chiếu:** app dùng thành phần của macOS với thông số mặc định. Khi mockup và macOS khác nhau về bố cục, khoảng cách, cỡ chữ hay hình dáng control thì theo **System Settings của macOS hiện hành**.
> - Mockup quy định nội dung, gồm có mục nào, chữ gì, thứ tự, icon và màu hệ thống.
> - App không chỉnh thông số của thành phần hệ thống để khớp pixel mockup.
> - Mọi thay đổi giao diện sửa artboard trên canvas trước. Người dùng duyệt artboard rồi mới sửa mã. Mã xong thì đối chiếu lại với artboard.
> - **Màu:** app chỉ dùng màu hệ thống, không dùng mã hex, không có ngoại lệ. Ô icon sidebar dùng `systemBlue/systemPurple/systemOrange/systemGreen`, glyph trắng đặc theo mockup. Nhãn "Mới" có nền `accentColor`. Banner "Dấu chưa được bật" dùng cam hệ thống như mockup.
>
> - **Vỏ cửa sổ Cài đặt:** cửa sổ không có cụm Lùi/Tiến, vì chỉ có bốn trang và sidebar luôn hiện. Thanh công cụ cao như nhau trên mọi trang, kể cả trang không có nút, để cửa sổ không đổi dáng khi chuyển trang. Tiêu đề trang là `navigationTitle` của hệ thống. App không tự vẽ tiêu đề và không ẩn tiêu đề cửa sổ bằng cách với vào `NSWindow`.
> - **Sidebar cố định như System Settings:** sidebar có độ rộng cố định, không kéo rộng hẹp và không thu gọn được. Con trỏ ở đường chia là mũi tên thường. Không có lệnh "Show/Hide Sidebar" (⌃⌘S). Sidebar dựng bằng `NSSplitViewController` của chính app, chỉ dùng thuộc tính có tài liệu Apple và không với vào cấu trúc bên trong của SwiftUI.
>
> - Ô tìm sidebar dùng lề chuẩn của sidebar, nên ô tìm và hàng đầu lệch System Settings 1–2 pt. App không chỉnh lề cho khớp pixel.
> - Trang không có nút giữ chiều cao thanh công cụ bằng mục khoảng trống của hệ thống, mà mục này chỉ có từ macOS 26. Trên macOS 14–25, thanh co lại ở các trang đó (chưa kiểm, D1). App không thêm view giả để che các bản đó.
>
> **Vì sao:**
>
> - Chỉnh thông số cho khớp mockup (ví dụ lề hàng sidebar) trong khi app dựng bằng UI thuần vừa trái N1 vừa dễ vỡ khi macOS đổi.
> - Nút "Nâng cao" tự ghép vì System Settings không có hàng mở/thu nào, còn `DisclosureGroup` trong Form không có vạch ngăn dưới hàng mở và không có AXPress cho trợ năng (đo trên macOS 27.2).
> - Sidebar cố định vì kéo thu sidebar bị giật và System Settings không cho thu. SwiftUI không có API khoá sidebar của `NavigationSplitView`, nên app dùng `NSSplitViewController` của chính nó. Hai cách đã loại là duyệt cây view tìm `NSSplitView` mà `NavigationSplitView` dựng và phủ view lên đường chia.
> - Glyph sidebar đặc vì glyph nét mảnh khoảng 1 pt trong ô 20 trông nhỏ và nhẹ hơn hẳn icon của System Settings, mà glyph trắng chiếm 12–15 pt của ô và phần lớn là hình đặc (số đo ở `docs/internal/research/SystemSettingsReference.md`).
>
> **Xem thêm:** số đo của System Settings ở [`docs/internal/research/SystemSettingsReference.md`](../research/SystemSettingsReference.md) và `scripts/selftest/settings-window/Reference.swift`; API cửa sổ ở [`docs/internal/research/SwiftUIWindowAPI.md`](../research/SwiftUIWindowAPI.md) (số đo trên app thử ở mục 1); cách dựng ở [`docs/internal/Architecture.md`](../Architecture.md) mục "Cửa sổ Cài đặt".


### D11. Kiểm tra ngữ cảnh

- 30/10/2026: "Sửa 30/10/2026 theo chốt A/B; bản trước: 'chỉ đọc lại khi có dấu hiệu lệch', vị trí tuyệt đối để ngỏ." Bản viết lúc đó: "hỏi `selectedRange` một lần để lấy vị trí tuyệt đối (cách A, N3)".
- 02/11/2026: gợi ý tự hoàn thành ("người dùng chốt 02/11/2026; trước đó mọi vùng bôi đen đều tính là lệch, 'gox' trong thanh địa chỉ Chrome").
- 02/11/2026: dựng lại khi lệch ("người dùng chốt 02/11/2026: bấm chuột vào thanh địa chỉ Chrome không được báo cho bộ gõ, 'tieemf' thành 'tieemf'").
- 02/11/2026: từ đã hết hợp lệ ("người dùng chốt 02/11/2026: ⌘A trong thanh địa chỉ Chrome là phím tắt menu, không tới bộ gõ, 'tốt', ⌘A, 'toots' ra 'toots' và hỏng tới dấu cách").
- 10/11/2026: thêm ý "App trả lời chậm" (thay ở vị trí Dấu tự theo dõi khi `selectedRange` lùi tối đa 2 chữ). Bản trước: "Vị trí khác dự đoán (app tự sửa chữ, con trỏ đã đi chỗ khác) thì reset bộ đệm, không thay chữ." Câu trong "Câu hỏi đã trả lời" (vị trí thay chữ) trước đó: "Tự cộng dồn vị trí cũng không cứu được (vị trí gốc cũng là ảnh chụp cũ; VS Code đổi gốc toạ độ). Hướng cho app bất đồng bộ: gạch chân theo D13".
- 10/11/2026: ý "App trả lời chậm" viết lại theo mã (50b67ec và bản sửa ca đầu văn bản): chạy ở mọi tốc độ gõ; giới hạn chậm là 2 thao tác cộng số thao tác của loạt phím dồn; vùng thay luôn kết thúc ở vị trí Dấu theo dõi; ở đầu văn bản, trong cùng loạt phím dồn, không cần chữ của app để so. Bản trước: "Khi kiểm: `selectedRange` lùi sau vị trí đó tối đa 2 chữ và phím trước cách ít nhất 50 ms"; "Phím dồn dưới 50 ms: chưa áp dụng (M6)". Câu trong "Câu hỏi đã trả lời" (vị trí thay chữ) trước đó: "App chậm mà phím cách từ 50 ms: Dấu dùng vị trí tự theo dõi, kiểm bằng chữ đọc được (D11, M6). Phím dồn dưới 50 ms: chưa có cách, đang làm ở M6".
- 10/11/2026 (rà soát tài liệu): bỏ dòng "Chỉ đọc chữ từ ứng dụng (`attributedSubstring`) cho tính năng \"Thêm dấu cho từ đã gõ\" (D20)", trái với ba chỗ đọc chữ khác của chính D11. "Vì sao": "Telex của Apple cùng điều kiện ra chữ 2/3 lượt" thành 2 ô đo hợp lệ, ô thứ ba là đo hỏng do cách script chuyển nguồn; số đo phím dồn chỉ còn ghi ở D13.

- 11/11/2026 (sổ viết lại): ý "App trả lời chậm" rút còn luật và bất biến; giới hạn chậm (`lateLimit` 2 thao tác cộng loạt phím dồn dưới 50 ms) và điều kiện so chữ khi chậm quá giới hạn chỉ còn ở `docs/internal/Architecture.md` mục "App trả lời chậm". Số đo chuyển khỏi sổ, nguyên văn từ "Vì sao": "Thay theo vị trí đó sai 3/3 lượt, thay theo vị trí Dấu tự theo dõi đúng 3/3; Telex của Apple cùng điều kiện ra chữ ở cả 2 ô đo hợp lệ, ô thứ ba là đo hỏng do cách script chuyển nguồn (M6, 09–10/11/2026)"; "sau khi sửa, ca đó đúng mọi lần nó xảy ra (10/11/2026)" (ca đầu văn bản trong VS Code).
- 16/11/2026 (sau kiểm toán M6): ý "App trả lời chậm" thêm câu nói rằng cùng phép chứng minh dùng cho lần đọc chữ của D20 và của ý "Từ đã hết hợp lệ" (mã đã làm vậy trong M6, trước chỉ ghi ở `docs/internal/Architecture.md`). "Vì sao": câu cũ "Telex của Apple cùng điều kiện ra đúng" nói mạnh hơn số đo (Apple ra chữ của chính nó, có "Hocj", "mêting"), nay là "ra cùng chữ như khi trang rảnh (2 ô đo hợp lệ)".

- 17/11/2026 (sau kiểm toán các phép đo trước `0bf8d3f`): số ô đối chứng Telex của Apple ghi đủ. Bản trước: "(2 ô đo hợp lệ)".

- 17/11/2026 (sau kiểm toán số đo; luật không đổi): "Vì sao" thêm câu log VS Code 10/11 khớp mô hình giữ con trỏ sau chữ hơn, luật đúng với cả hai mô hình.

- 23/11/2026 (chọn sửa từ gốc cho trình soạn thảo Cursor): thêm ý "Ô chỉ giữ từ trước con trỏ" và dòng "Vì sao" của nó; ý đầu nói vị trí con trỏ trong chữ ô nhận đang giữ; bất biến vùng thay tính theo hệ vị trí đang dùng; mục lục thêm câu về ô chỉ giữ từ trước con trỏ. Bản trước, nguyên văn: "Ở mỗi phím có thay chữ, Dấu hỏi `selectedRange` một lần để lấy vị trí tuyệt đối (N3 (Ít lời gọi vào ứng dụng đích))."; "Vùng thay luôn kết thúc ở vị trí Dấu theo dõi." Lý do: trình soạn thảo Cursor 3.31.15 nhận chữ qua ô textarea ẩn của Monaco, ô chỉ giữ từ trước con trỏ khi chế độ hỗ trợ trình đọc màn hình tắt (mặc định), và câu trả lời cũ của Chromium tính trong một từ đã không còn ("Hocj", "dđược", "meting"). Bản vá trước đó cho riêng lần đọc của D20 (`CursorTracker.wordFromWordStart`, commit `0208bdd`) bị bỏ. Bằng chứng: `docs/internal/research/MonacoInput.md` mục 5 và 6, `docs/internal/Compatibility.md` mục 5.4.

- 23/11/2026 (sau khi đo hai phương án trên trình soạn thảo Cursor): ý "Ô chỉ giữ từ trước con trỏ" nhận cả câu trả lời là chữ ô giữ một đơn vị ở dạng bộ đệm, và câu trả lời một chữ cái của một trạng thái đã chậm trong từ đang gõ. Bản trước, nguyên văn: "Câu trả lời phải cho thấy toàn bộ chữ app giữ. Chữ đó phải là chữ ô giữ ở một trạng thái gần đây, tính từ chữ Dấu đã gửi, dài ít nhất hai đơn vị, và không trùng trạng thái nào của văn bản Dấu theo dõi tính từ đầu văn bản." "Vì sao", nguyên văn: "Điều kiện "ít nhất hai đơn vị" loại Google Docs, nơi app luôn trả một ký tự." Phương án chỉ đòi câu trả lời dài ít nhất hai đơn vị (Cursor câu `edit` 5 ms đúng 5/7) không chọn, vì nó còn sai khi câu trả lời là chữ cái đầu của từ. Google Docs chưa đo với luật mới.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Engine tự theo dõi trạng thái trong bộ nhớ. Ở mỗi phím có thay chữ, Dấu hỏi `selectedRange` một lần để lấy vị trí con trỏ trong chữ mà ô nhận đang giữ (N3 (Ít lời gọi vào ứng dụng đích)). Ở hầu hết app, vị trí đó tính từ đầu văn bản hay đầu dòng.
>
> - **Gợi ý tự hoàn thành:** khi Dấu đang giữ một từ, vùng bôi đen bắt đầu đúng chỗ con trỏ là gợi ý tự hoàn thành của app (thanh địa chỉ trình duyệt, Spotlight). Dấu thay cả từ lẫn phần gợi ý, như phím thường gõ đè vùng chọn.
> - **Dựng lại khi lệch:** khi lệch, nếu phím trước cách ít nhất 50 ms và app cho đọc chữ, Dấu đọc từ ngay trước con trỏ, dựng lại bộ đệm từ chữ thật rồi xử lý phím đó. Mốc 50 ms là biên an toàn khi gõ dồn, vì app áp phím bất đồng bộ có thể trả chữ từ ảnh chụp cũ. Không đọc được hoặc không có từ thì Dấu reset.
> - **App trả lời chậm:** Dấu tự theo dõi vị trí con trỏ qua các từ, cùng các thao tác và các chữ chính nó vừa gõ. Ở phím có thay chữ mà `selectedRange` khác vị trí đó, ở mọi tốc độ gõ, Dấu đọc chữ trước con trỏ một lần. Nếu chữ đọc được chứng minh app chỉ chưa áp vài thao tác vừa gõ (số thao tác được chậm có giới hạn), Dấu thay ở vị trí nó theo dõi. Lần đọc chữ của D20 (Thêm dấu cho từ đã gõ) và của ý "Từ đã hết hợp lệ" bên dưới dùng cùng phép chứng minh này. Chứng minh được app chậm thì Dấu dùng vị trí nó theo dõi, thay vì tin chữ cũ app trả (Chrome trang bận, "Hoc␣⌫j" ra "Học", không ra "Hocj"). Các bất biến như sau:
>   - Vùng thay luôn kết thúc ở vị trí Dấu theo dõi, tính theo hệ vị trí đang dùng.
>
>   - Khi không chứng minh được và đang ở giữa từ, Dấu làm như "Dựng lại khi lệch". Ở lần thay đầu của một từ, khi app chậm trong giới hạn và trước vị trí app trả không có đủ cả từ, Dấu vẫn thay ở vị trí nó theo dõi.
>   - Ở đầu văn bản, khi mọi chữ trước con trỏ là chữ Dấu vừa gõ và phím đang xử lý thuộc cùng loạt phím dồn, Dấu coi là app chậm mà không cần chữ của app để so. Sau một quãng nghỉ thì luật này không áp dụng.
> - **Ô chỉ giữ từ trước con trỏ:** có ô chỉ đưa bộ gõ từ ngay trước con trỏ, hoặc một ký tự khi không có từ, và áp vùng thay trong chữ đó lúc nhận lời gọi. Trình soạn thảo Cursor khi chế độ hỗ trợ trình đọc màn hình của Monaco tắt là loại ô này. Dấu nhận ra loại ô này từ câu trả lời, không theo tên app (D5 (Quy tắc theo ứng dụng)).
>   - Dấu chỉ xét ở lần đọc chữ vốn có của ý "App trả lời chậm" và của D20, khi phép chứng minh app chậm không qua. Câu trả lời phải cho thấy toàn bộ chữ app giữ và khớp chữ ô giữ ở một trạng thái gần đây, tính từ chữ Dấu đã gửi, kể cả dạng bộ đệm (trạng thái đó cộng ký tự Dấu chèn sau nó). Câu trả lời chỉ một đơn vị chỉ được tính khi đó là một chữ cái, khớp một trạng thái của từ đang gõ đã chậm ít nhất một thao tác và không khớp trạng thái hiện tại. Câu trả lời không trùng trạng thái nào của văn bản Dấu theo dõi tính từ đầu văn bản.
>   - Ở loại ô này, Dấu tự tính chữ ô giữ sau mọi thao tác nó đã gửi, theo luật ngăn từ của Monaco, và thay k đơn vị cuối của chữ đó. Câu trả lời chỉ dùng để kiểm. Trùng vị trí Dấu tính thì app đúng giờ. Khớp chữ ô giữ ở một trạng thái gần đây thì app chậm. Không khớp thì Dấu xử lý như lệch.
>   - Câu trả lời cho thấy chữ ngoài từ trước con trỏ thì Dấu về cách tính từ đầu văn bản. Đổi client thì Dấu bắt đầu lại từ cách tính từ đầu văn bản.
> - **Ô bỏ qua vùng thay chữ** (như terminal): Dấu không xử lý riêng, theo D43 (Ô bỏ qua vùng thay chữ).
>
> **Vì sao:**
>
> - Gợi ý tự hoàn thành: mọi cách người dùng tự chọn chữ (chuột, ⇧ + mũi tên, ⌘A) đều đã reset bộ đệm trước đó, nên vùng bôi đen như vậy chỉ có thể là gợi ý của app.
> - Dựng lại khi lệch: bấm chuột vào thanh địa chỉ Chrome không được báo cho bộ gõ, nên "tieemf" từng ra "tieemf".
> - Từ đã hết hợp lệ: ⌘A trong thanh địa chỉ Chrome là phím tắt menu và không tới bộ gõ. Chuỗi "tốt", ⌘A, "toots" từng ra "toots" và hỏng tới dấu cách.
> - App trả lời chậm: khi trang bận, Chrome trả vị trí và chữ từ bộ đệm của trình duyệt, thường thiếu phím vừa gõ. Thay theo vị trí đó thì sai, còn thay theo vị trí Dấu tự theo dõi thì đúng. Telex của Apple khi trang bận ra cùng chữ như khi trang rảnh (trang rảnh 1/1; trang bận 2 ô hợp lệ trên 3, ô còn lại ra nguyên chuỗi phím nên là đo hỏng).
> - Vùng thay kết thúc ở vị trí Dấu theo dõi vì, theo mã nguồn, VS Code (EditContext) và Firefox đưa con trỏ về cuối vùng vừa thay. Vùng kết thúc trước con trỏ sẽ làm phím sau rơi vào giữa từ. Log VS Code ngày 10/11/2026 khớp hơn với mô hình giữ con trỏ sau chữ. Luật này đúng với cả hai mô hình.
> - Phép chứng minh app chậm coi app áp mọi thao tác theo thứ tự Dấu gửi. Giả định đó đúng với Chromium và Firefox theo mã nguồn. Ở Safari, giả định đó chỉ đúng khi mọi ký tự đều do Dấu chèn, hoặc phím sau chờ phím đi thẳng áp xong (N3 (Ít lời gọi vào ứng dụng đích), ý "Vì sao Dấu tự chèn ký tự" và ý "Ngoại lệ gõ đè vùng chọn"), vì WebKit cho lời gọi của bộ gõ vượt các phím đi thẳng đang chờ.
> - Đầu văn bản: ở từ đầu tiên của tài liệu mới trong VS Code, "Chieeuf" từng ra "êhieuf" khi VS Code chưa báo phím nào của loạt phím dồn.
> - Ô chỉ giữ từ trước con trỏ: ô textarea ẩn của Monaco được viết lại sau mỗi chữ, còn Chromium trả lời bộ gõ từ một bản sao cập nhật chậm. Câu trả lời cũ vì vậy tính trong một từ đã không còn, và vùng thay theo câu trả lời đó bị bỏ hoặc rơi lệch chỗ ("Hocj", "dđược", "meting"). Với cùng câu `edit` 10 ms, Cursor 3.31.15 sai 2/2 lượt khi chế độ đó tắt và đúng 2/2 khi bật hay khi dùng EditContext (máy M1 Pro, 23/11/2026). Trang áp lời gọi theo thứ tự Dấu gửi, nên chữ ô giữ lúc đó tính được từ chữ Dấu đã gửi. Google Docs luôn trả một ký tự, là ký tự ngay trước con trỏ (`docs/internal/Compatibility.md` mục 5.10), nên luật cho câu trả lời một đơn vị loại ký tự trùng trạng thái hiện tại, dấu cách và chữ cái của một từ đã qua ranh giới. Google Docs chỉ còn bị nhận nhầm khi chữ cái cuối của từ trùng chữ cái đầu của chính từ đó, và ca này chưa đo. Khi phím dồn, câu trả lời đầu tiên của Cursor khác vị trí theo dõi thường là chữ ô giữ một đơn vị: dấu cách cộng chữ cái Dấu vừa chèn, hoặc chữ cái đầu của từ. Với câu `edit` 5 ms, Cursor 3.31.15 đúng 13/20 lượt khi Dấu chỉ nhận trạng thái dài ít nhất hai đơn vị, và đúng 9/10 khi nhận cả hai loại câu trả lời này (máy M1 Pro, 23/11/2026). Điều kiện "không trùng trạng thái tính từ đầu văn bản" loại câu trả lời chậm của app tính từ đầu văn bản ở đầu tài liệu.
>
> **Xem thêm:** cơ chế và giới hạn ở [`docs/internal/Architecture.md`](../Architecture.md) mục "App trả lời chậm"; số lượt đo ở [`docs/internal/history/DecisionsLog.md`](#nhật-ký-sổ-quyết-định) mục D11; ô chỉ giữ từ trước con trỏ ở [`docs/internal/research/MonacoInput.md`](../research/MonacoInput.md) mục 6.


- 02/12/2026 (người bảo trì duyệt; sửa từ gốc lỗi khi app tụt xa trong loạt phím dồn): ý "App trả lời chậm" thêm bất biến "Trong một loạt phím dồn, khi Dấu đã quên bớt các thao tác cũ…". Bản trước không có ý này: chứng minh không qua thì Dấu tin câu trả lời của app ở đầu từ và làm như "Dựng lại khi lệch" ở giữa từ, kể cả khi app tụt quá `FollowedText.editLimit` (256) thao tác. Ở Chrome và VS Code, khi phím gửi bằng CGEvent cách nhau 1–2 ms, app trả cùng một vị trí cũ gần đầu văn bản suốt loạt phím; quá 256 thao tác Dấu thay gần đầu văn bản ("Sáng" ra "éáng"). Số đo ở `docs/internal/Compatibility.md` mục 5.2 và 5.3, chẩn đoán ở `docs/internal/history/LogM11.md` ngày 02/12. Hai cách đã loại nằm ở mục "Đã cân nhắc và loại bỏ" cuối nhật ký này.
- 03/12/2026 (người bảo trì chốt): D11 giữ nguyên. Ý "App trả lời chậm" thêm hệ quả đã chấp nhận: ở app tự xử lý ⌫, ⌃W, ⌃U hay ← mà không đưa phím đó cho bộ gõ, chữ đã xoá có thể hiện lại. Ở Terminal 2.15, `ha⌫as⌫as⌫as⌫` ra "hâ" thay cho "h" (`docs/internal/Compatibility.md` mục 6.5). Luật thay thế đã đo nằm ở mục "Đã cân nhắc và loại bỏ" cuối nhật ký này.
- 03/12/2026 (người bảo trì duyệt; sửa câu chữ, hành vi không đổi): thêm ý "Vùng thay còn chọn", trước đó chỉ có ở `docs/internal/Architecture.md`, kèm thứ tự xét trước ý "Gợi ý tự hoàn thành" và ý "Ngoại lệ gõ đè vùng chọn" của N3, đúng thứ tự trong mã (`InPlaceComposer.currentAnswer`). Ba câu khác của ý "App trả lời chậm" và "Vì sao" sửa cho khớp mã và hệ quả về Terminal:
  - Bản trước: "Lần đọc của D20 … dùng cùng phép chứng minh." Mã dùng cùng phép chứng minh với giới hạn chậm riêng cho từng lần đọc.
  - Bản trước: "…câu trả lời của app vẫn đứng, như ở Terminal." Terminal là ví dụ của hệ quả ngược lại (phép chứng minh qua nhầm), nên ví dụ đổi thành ô bỏ qua vùng thay (D43).
  - Bản trước: "Trong loạt phím dồn, người dùng không kịp làm thao tác nào mà bộ gõ không thấy…". Câu đó sai ở app tự xử lý phím mà không đưa cho bộ gõ, như Terminal, nên tiền đề thu về app đưa cho bộ gõ mọi phím sửa chữ hay dời con trỏ.

- 13/12/2026 (người bảo trì giao việc sửa lỗi gõ sau phím tắt ở Chrome khi bận): thêm ý "Sau phím tắt". Bản trước không có ý này: sau ⌘Z ⌘⇧Z rồi dấu cách, Dấu không theo dõi vị trí con trỏ, nên ở phím có thay chữ kế tiếp câu trả lời cũ của Chrome đứng và Dấu thay nhầm chữ ("áua" thay cho "quá"). Lỗi ⌘A rồi gõ đè ở Chrome khi bận không thuộc ý này: Chrome áp ⌘A sau vài chữ đã gõ và tự xoá chúng, điều bộ gõ không sửa được. Số đo ở [nhật ký M11](LogM11.md) mục 13/12/2026.
- 18/12/2026: ý "Từ đã hết hợp lệ" thêm câu coi chữ đọc được ở đúng vị trí theo dõi mà chỉ thiếu các phép thay cùng độ dài vừa gửi là app trả lời chậm, kèm hệ quả đã chấp nhận. Lý do: ở VS Code 1.149, "wwork " ra "ưork " 2/2 lượt (80 ± 30 ms), vì câu trả lời mang chữ "ư" trước phép thay "ư" → "w" làm Dấu dựng lại từ. Bản trước không có câu này.
- 19/12/2026: ý "Dựng lại khi lệch" và ý "Từ đã hết hợp lệ" dựng lại từ ở mọi nhịp gõ khi câu trả lời có mọi ký tự Dấu chèn tại con trỏ từ lần app trả lời trước, tối thiểu hai ký tự; "Vì sao" thêm câu về điều đó. Ý "Từ đã hết hợp lệ" coi chữ đọc được là khớp bộ đệm khi từ trước con trỏ kết thúc bằng từ trong bộ đệm. Bản trước, nguyên văn: "**Dựng lại khi lệch:** nếu phím trước cách ít nhất 50 ms và app cho đọc chữ, Dấu đọc từ ngay trước con trỏ, dựng lại bộ đệm từ chữ thật rồi xử lý phím. Không đọc được hoặc không có từ thì Dấu reset." và, ở ý "Từ đã hết hợp lệ", "Nếu chữ đó khác bộ đệm, Dấu dựng lại từ chữ thật rồi xử lý phím, với cùng điều kiện 50 ms."
  - Lý do: ở TextEdit và Notes, ⌘A là phím tắt menu nên bộ gõ không thấy nó. Với ca `select-all` (`Hoom nay trowif ddepj{cmd+a}Chucs muwngf `), Dấu ra "Chucs mừng " 12/12 ô ở 30 ms và 10 ms, còn ở 80 ± 30 ms ra "Chúc mừng ". Telex của Apple ra "Chúc mừng " ở 30 ms và 10 ms ở cả hai app (bản Release `7ea5da2`, máy M3 Max, macOS 27.2.1, ngày 19/12/2026). Bộ đệm còn giữ "đẹp", nên ở phím `s` vị trí lệch và ngưỡng 50 ms làm phím đó vào như chữ cái.
  - Ngưỡng 50 ms chặn câu trả lời từ chữ cũ của app áp phím bất đồng bộ. Luật mới giữ ngưỡng cho mọi câu trả lời khác. App áp thao tác theo thứ tự Dấu gửi (D11, "Vì sao"), nên câu trả lời có ký tự Dấu chèn sau cùng là chữ hiện tại. Bộ đệm Chromium trả chữ cũ cộng đúng một ký tự chèn sau cùng (dạng (b) của phép chứng minh app chậm), nên luật cần hai ký tự.
  - Đầu ra đổi sau ⌘A mà bộ gõ không thấy, đo bằng `InPlaceSession` (app đúng giờ) ở 1, 10 và 30 ms; ở 80 ms các ca này không đổi. Sau ⌘A mà bộ gõ không thấy, chen giữa "Hoom nay trowif ddepj" và chuỗi sau: "Chucs muwngf " từ "Chucs mừng " thành "Chúc mừng "; "Banj " từ "Banj " thành "Bạn "; "Tooi " từ "Tooi " thành "Tôi "; "Vieetj Nam " từ "Vieetj Nam " thành "Việt Nam "; "nawm mowis " từ "nawm mới " thành "năm mới "; "Chuwcs " từ "Chuwcs " thành "Chức "; "thuwj " từ "thuwj " thành "thự "; "windows " từ "windớ " thành "windows "; "coffee " từ "coffê " thành "cofee " (như mọi nhịp, D26). Chen giữa "xin chaof" và "Cows hooij ": từ "Cows hội " thành "Cớ hội ". Chen giữa "Hoom nay dd" và "ems ": từ "ems " thành "ém ". Chen giữa "ddepj" và chuỗi sau: "tieengs Vieetj " từ "tieengs Việt " thành "tiếng Việt "; "Chucs⌫⌫cs " từ "Chúc " thành "Chcs ", đúng các phím đã gõ. Mọi đầu ra mới trùng đầu ra ở 80 ms.
  - Ý "Từ đã hết hợp lệ" trước đây dựng lại từ khi từ trước con trỏ khác bộ đệm, kể cả khi D20 đã cho phím bắt đầu từ mới ngay sau vài chữ cái có sẵn. Khi đó D4 mất các phím của từ mới: ở 80 ms, "africa␣⌫⌫⌫⌫⌫⌫erica␣" ra "aẻica", "interest␣⌫⌫⌫⌫⌫⌫⌫eerest␣" ra "inẻest", "address␣⌫⌫⌫⌫⌫⌫⌫e⌫ddress␣" ra "ađress", trong khi gõ dồn ra đúng vì phép kiểm không chạy. Luật dựng lại ở mọi nhịp làm ca "address" gõ dồn cũng ra "ađress", nên hai thay đổi đi cùng nhau. Nay cả ba ra "aerica ", "ineerest ", "address " ở 1, 10, 30 và 80 ms, như mô hình IMK của TypistSim.
  - Các ca khác không đổi ở cả hai phía: "Tooi hoc␣⌫j baif ", "express␣⌫⌫s ", "their␣⌫⌫⌫ir ", "windows coffee access success ", "nhaamff␣⌫⌫f ", "defender␣⌫⌫⌫er ", "iPhone mowis ", "ba␣⌫nj ", "anh emx ", "the quick brown fox jumps over the lazy dog " và các câu khác ở 1, 10, 30, 80 ms, khi app đúng giờ và khi app chậm 20 ms. Hai ca vẫn sai như trước ở mọi nhịp: "goossens␣⌫⌫sx⌫␣" ra "gôsens" (D4 ý "Mốc khôi phục", `docs/internal/Progress.md` việc mở 6) và "Hoom nay hu", ⌘A, "ongs " ra "ongs ". Ở ca thứ hai, lần thay đầu của từ tin vị trí app trả mà bộ đệm vẫn giữ "huong", đúng ý "App trả lời chậm" (câu trả lời mà chữ trái với các thao tác Dấu đã gửi vẫn đứng). Khi app chậm 20 ms ở 1 và 10 ms, "africa…" và "address…" vẫn ra "aẻica", "ađress" như trước.
- 20/12/2026: ý "Sau phím tắt" thêm lần hỏi khi ⌘ nhả ra mà không phím hay cú bấm kèm ⌘ nào tới bộ gõ kể từ lần nhả ⌘ trước. Câu trả lời là một vị trí không có vùng chọn, đúng vị trí đang theo dõi hoặc khi chưa theo dõi vị trí nào, thì từ giữ nguyên; câu trả lời khác thì Dấu xử lý như sau phím tắt. Thêm hệ quả đã chấp nhận ở app trả lời chậm. Lời cũ của ý đó giữ nguyên, phần mới là các câu thêm vào cuối.
  - Lý do: ở TextEdit và Notes, ⌘A là phím tắt menu nên bộ gõ không thấy nó, và bộ đệm còn chữ của từ cũ. Luật dựng lại từ khi gõ nhanh (19/12) chỉ bắt được ca mà chữ app trả có đủ các ký tự gõ từ lần app trả lời trước. Ca ⌘A giữa từ thì không: "Banj thaatj gioi{⌘A}Chucs muwngf " ra "Chucs mừng " ở cả 10, 30 và 80 ms, và "Hoom nay hu{⌘A}ongs " ra "ongs ". Trong một phím, chữ app trả sau ⌘A giống câu trả lời chậm của Chrome, nên không phép chứng minh nào tách được hai ca (`docs/internal/research/UnseenEdits.md` mục 2). Bộ gõ nhận thêm `flagsChanged` để thấy chính lần nhả ⌘.
  - Phương án đã đo và bỏ: mọi phím hay cú bấm tới giữa lần nhấn và lần nhả ⌘ đều tính là phím tắt đã tới bộ gõ. Đo bằng bản Debug ngày 20/12/2026 ở Chrome 159, nhịp 10 ms: cách đó vẫn hỏi sau phím ⌘Z mà bộ gõ đã thấy, 5 lần ở 4/6 ô, đều giữ từ. Luật đã chọn chỉ tính phím hay cú bấm kèm ⌘, kể từ lần nhả ⌘ trước. Bản Debug `4abeb93` có luật này vẫn hỏi 7 lần ở 4/9 ô Chrome cùng nhịp, cũng đều giữ từ; vì sao Chrome còn lần nhả ⌘ không đi kèm phím ⌘ nào thì chưa rõ, và giả thuyết Chrome đưa sự kiện ⌘ lệch thứ tự chưa kiểm.
  - Phương án đã đo và bỏ: reset ngay khi ⌘ nhả ra, không hỏi. Cách đó làm hỏng ca nhấn riêng ⌘ giữa từ: "express⌘␣" ra "êps " và "windo⌘ws " ra "ưindows ", thay vì "express " và "windows ". Lần hỏi giữ đúng các ca đó ở app trả lời đúng giờ.
  - Phương án đã đo và bỏ: giữ từ cả khi câu trả lời lùi sau vị trí theo dõi, như một câu trả lời chậm. Với ⌘Z mà bộ gõ không thấy, đưa chữ về một trạng thái cũ, cách đó ra "Chaof " thay cho "Chào " ("Chao", ⌘Z về "Ch", rồi "aof "), và ở "Hoom nay vieet", ⌘Z về "Hôm nay vi", rồi "eetj " thì gửi vùng thay vượt cuối văn bản. Luật đã chọn đúng cả năm ca ⌘Z đã đo ở 10 và 200 ms. Vì vậy ở app trả lời chậm, câu trả lời thiếu phím cuối khi chỉ nhấn riêng ⌘ làm từ kết thúc như sau phím tắt: với `LateSession`, "express⌘␣" ra "êps " (`UnseenSelectAllTests.commandAloneLateAnswer`).
  - Đầu ra đổi, app đúng giờ: "Banj thaatj gioi{⌘A}Chucs muwngf " từ "Chucs mừng " thành "Chúc mừng ", "Hoom nay hu{⌘A}ongs " từ "ongs " thành "óng " và "hu{⌘A}aj " từ "aụa " thành "ạ ", ở 10, 30, 80 và 200 ms; "dd{⌘A}oong " từ "oông " thành "ông " và "nguoiw{⌘A}ngs " từ "nguoiwngs " thành "ngs ", chỉ ở 10 và 30 ms. Ở các nhịp đó, ba ca sau gửi vùng thay vượt cuối văn bản, nên đầu ra trước của chúng đo bằng một client giả kẹp vùng thay vào văn bản. Lượt quét 13 câu trước ⌘A × 12 câu sau × 4 nhịp trên client đó: trước 176/624 đường ra khác câu sau gõ riêng và 46 đường gửi vùng thay vượt, sau 0 và 0. `UnseenSelectAllTests.sweep` giữ lượt quét này, thêm câu `select-all-mid-word`. Ca nhấn riêng ⌘ ở app đúng giờ không đổi ở cả hai phía: "express⌘␣", "windo⌘ws ", "Vieet⌘j ", "chaof⌘ banj ", và khi tắt D20 "tha⌘f " ra "thà ".
- 20/12/2026: vị trí neo ngay sau phím tắt thành vị trí tạm; chữ đọc được ở lần thay sau đó dời nó tới vị trí app thật có, và viết lại cả từ khi ⌘A tới muộn gõ đè phần đầu từ đang gõ. Cơ chế đọc từ mã nguồn Chromium (`RenderWidgetHostViewCocoa`, `RenderWidgetHostImpl::OnKeyboardEventAck`, `editing_behavior.cc`): trên macOS Blink không gán ⌘A, ⌘Z, ⌘⇧Z; trang trả phím chưa xử lý về trình duyệt, trình duyệt mới chạy mục menu và gửi lệnh SelectAll, Undo, Redo cho trang. Ký tự gõ trước khi phím đó quay về tới trang trước lệnh, với mọi nguồn đầu vào. Hệ quả cũ "câu trả lời của app đứng" thay nhầm chỗ ở Chrome 10 ms (`undo-redo` 3/3 lượt bản Debug). Đầu ra đổi, đo bằng test offline theo câu trả lời trong log (`LateShortcutTests`): Chrome áp ⌘Z sau câu trả lời ở dấu cách, "…đẹp⌘Z⌘⇧Z quas" từ "Hôm nay trời đ áua" thành "Hôm nay trời đ quá"; Chrome áp ⌘A sau "C", "…đẹp⌘AChucs muwngf" từ "húc mừng" thành "Chúc mừng". Cùng đổi, từ sai thành đúng: các biến thể ⌫ và thứ tự dấu của hai ca đó ("huc⌫cs", "Chusc", "qua⌫as"), từ có lần thay đầu ngay ở đơn vị thứ hai sau dấu cách khi ⌘Z tới muộn (" ddi" ra "đi", " ow" ra "ơ", trước đó vùng thay vượt cuối văn bản) và từ gõ liền sau "đ" không có dấu cách. Ở app áp phím tắt đúng giờ, ở ô bỏ qua vùng thay (D43) và ô chỉ giữ từ trước con trỏ, các ca đã thử không đổi đầu ra; engine không đổi. Phần đầu từ không viết lại được khi app chỉ còn một đơn vị của từ (⌘A sau "Chu" vẫn ra "cs mừng") hay khi chữ gõ từ lúc neo có cả dấu cách. Phương án đã xét: không neo sau phím tắt (ca 13/12 ra "qáa"); chờ app áp phím tắt (IMK giữ luồng chính của Chrome trong lúc bộ gõ xử lý phím, nên phím không thể quay về trong lúc chờ); tin câu trả lời của app (thay nhầm như trên). Lần ⌘⇧Z mà Chrome chạy sau dấu cách không làm lại gì vì gõ chữ đã xoá lịch sử làm lại; bộ gõ không dựng lại được chữ đó.

### D12. Ưu tiên tiến trình

- 10/11/2026: thêm ý "Số đo" từ bài tải nặng của M6. Lời quyết định không đổi.
- 10/11/2026 (rà soát tài liệu): ý "Số đo" ghi ô cao hơn lúc rảnh (p99 của Chrome) và cách đo; câu "Chưa có dấu hiệu App Nap hay bị xếp vào nhân tiết kiệm điện" thành "chưa đo trực tiếp". Lời quyết định không đổi.

- 11/11/2026 (sổ viết lại): ý "Số đo" chuyển khỏi sổ. Nguyên văn: "Số đo (M6, 10/11/2026): dưới tải nặng (mọi nhân bận, bộ nhớ trống còn khoảng 40%), Dấu đúng chữ ở Safari, Chrome, VS Code và thời gian mỗi phím không cao hơn lúc rảnh, trừ p99 của phím có thay chữ ở Chrome (6,0 lên 6,7 ms). Mới đo một nhóm cho mỗi điều kiện, nhóm rảnh chạy trước nhóm tải. App Nap và việc bị xếp vào nhân tiết kiệm điện chưa đo trực tiếp; số đo trên không cho thấy cần bật gì thêm." Luật không đổi.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> **Vì sao:** dưới tải nặng ở M6, Dấu đúng chữ ở Safari, Chrome, VS Code và thời gian mỗi phím gần như không đổi so với lúc rảnh; số đo đó không cho thấy cần bật gì. App Nap và việc bị xếp vào nhân tiết kiệm điện chưa đo trực tiếp.
>
> **Xem thêm:** số đo ở [`docs/internal/history/DecisionsLog.md`](#nhật-ký-sổ-quyết-định) mục D12.


### D13. Gạch chân là đường lui cuối cùng

- Tên cũ: "Ứng dụng không hỗ trợ thay chữ tại chỗ".
- 30/10/2026: mặc định mọi app không gạch chân, danh sách chỉ gắn nhãn "Đề xuất" ("chốt 30/10/2026").
- 30/10/2026: Firefox vào danh sách đề xuất ban đầu ("thêm theo số đo: thay tại chỗ sai ở 0 và 5 ms, gạch chân đúng ở 0 ms; người dùng duyệt 30/10/2026").
- 09/11/2026: câu "từ 10 ms đều đúng" trong lý do viết lại cho khớp số đo: VS Code ở 10 ms sai một lần ở lượt M2 với câu mẫu cũ; luật không đổi.
- 10/11/2026: đổi tên thành "Gạch chân là đường lui cuối cùng". Thay tại chỗ là cách gõ của Dấu, gõ sai ở một app là lỗi phải sửa; nhãn "Đề xuất" chỉ giữ cho app mà thay tại chỗ còn sai ở tốc độ gõ thật. Bản trước: "Gạch chân (marked text) là đường lui, bật theo quy tắc riêng của từng app"; "Danh sách đề xuất ban đầu: VS Code, các app Electron/Chromium và Firefox". Số đo M6: Chrome trang bận sai 3/3 khi thay theo vị trí của app, đúng 3/3 khi thay theo vị trí Dấu tự theo dõi.
- 10/11/2026: Chrome, Firefox và VS Code bỏ nhãn "Đề xuất": đo ở nhịp 5, 10, 20 ms sau các lần sửa ở M6 (`docs/internal/history/LogM6.md`, nhật ký 10/11). Bản trước: "Hiện còn nhãn: VS Code, các app Electron/Chromium và Firefox (sai khi phím dồn, M3)".
- 10/11/2026 (rà soát tài liệu): danh sách còn nhãn ghi số đo lại của Edge và thêm Cursor. Bản trước: "Edge, Brave, Arc và các app Electron khác (sai khi phím dồn ở M3 hoặc xếp theo công nghệ giao diện; chưa đo lại sau lần sửa ở M6)". "Vì sao (nhãn đã bỏ)" ghi nhịp 5, 10, 20 ms là nhịp danh nghĩa và số lượt mỗi app.
- 10/11/2026: Edge bỏ nhãn "Đề xuất", theo số đo lại cùng ngày; hàng mẫu Edge trên các artboard SettingsApps* đổi thành Cursor (canvas phiên bản 148). Bản trước: "Hiện còn nhãn: Edge (đo lại 10/11/2026 …; bỏ nhãn sau khi đổi hàng mẫu trên artboard), Cursor…".

- 11/11/2026: Brave, Arc và các app Electron khác bỏ nhãn "Đề xuất"; chỉ Cursor còn nhãn. Theo luật của chính D13: nhãn chỉ gắn theo số đo. Các app này mang nhãn theo công nghệ giao diện, chưa đo; nhãn chỉ gắn khi số đo cho thấy sai. Kết quả đo ở app này không suy ra cho app kia (Cursor cũng là Electron mà còn sai), nên chưa nhãn cho tới khi đo. Thêm câu "Không gắn nhãn theo công nghệ giao diện khi chưa đo". Bản trước: "Hiện còn nhãn: Cursor (…), Brave, Arc và các app Electron khác (xếp theo công nghệ giao diện, chưa đo sau lần sửa ở M6)". `Apps/Dau/Resources/CompatibilityList.json` sửa theo trong cùng thay đổi.
- 11/11/2026: "Vì sao (nhãn hiện có)" bỏ (số đo M3 của các app nay không còn nhãn). Nguyên văn: "đo ở M3 (độ tin cậy) bằng câu mẫu `scripts/selftest/typing/run.sh`: thay tại chỗ chỉ sai khi phím cách nhau dưới 10 ms (Chrome, Terminal sai ở 0 ms; VS Code ở 0 và 5 ms), từ 10 ms đúng ở lượt đo M3; riêng VS Code ở 10 ms đã sai một lần ở lượt đo M2 với câu mẫu cũ, từ 20 ms đúng ở mọi lượt (`docs/internal/Compatibility.md` mục 6.2); gạch chân sửa được Chrome và VS Code ở 0 ms, Terminal ở 0 ms vẫn lỗi (còn vẽ marked text cũ). Firefox vào danh sách theo số đo: thay tại chỗ sai ở 0 và 5 ms, gạch chân đúng ở 0 ms."
- 11/11/2026: số lượt của "Vì sao (nhãn đã bỏ)" chuyển khỏi sổ, nguyên văn: "đo 10/11/2026, app rảnh, ở nhịp danh nghĩa 5, 10, 20 ms (khoảng cách phím thật phần lớn 10–20 ms; dưới 10 ms chưa đo được bằng script này): Chrome và Firefox đúng 7/7 lượt mỗi app, Edge 9/9 lượt và 3/3 lượt khi trang bận; VS Code đúng 14/15 lượt, lượt sai không phải lỗi vị trí thay chữ (vài phím đầu không tới bộ gõ, nguyên nhân chưa rõ)."
- 12/11/2026 (cùng thay đổi của D43): thêm ngoại lệ ô bỏ qua vùng thay chữ (gạch chân là cách gõ đúng ở đó) và nhãn Ghostty. Bản trước: "Hiện chỉ Cursor có nhãn. Terminal không đề xuất."

- 17/11/2026 (đo lại Cursor 3.30.14; luật không đổi): Cursor bỏ nhãn theo luật sẵn có của D13, là nhãn chỉ cho app đo thấy sai. Bản trước, nguyên văn: "Hiện Cursor và Ghostty có nhãn."; "Cursor: trình soạn thảo còn sai ở nhịp danh nghĩa 5 ms và ở một ca gõ dồn 20 ms; gạch chân đúng."; "(Cursor cũng là Electron mà còn sai)".

- 17/11/2026 (sau kiểm toán số đo; luật không đổi): lý do không đề xuất Terminal viết theo số đo ở nhịp người. Bản trước, nguyên văn: "Terminal của macOS: gạch chân cũng không sửa được lỗi khi phím dồn ở đó (còn vẽ marked text cũ)."

- 17/11/2026 (theo luật sẵn có của D13 sau khi đo Terminal 2.15): Terminal có nhãn. Bản trước, nguyên văn: "Ghostty là app có nhãn. Terminal của macOS không đề xuất."; "Terminal của macOS: thay tại chỗ đúng ở 30 và 120 ms; gạch chân không làm tốt hơn (cả hai chỉ sai khi phím gửi một lượt, 0 ms, không phải tiêu chí), nên không đề xuất."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Thay tại chỗ là cách gõ của Dấu. Gõ sai ở một app là lỗi của Dấu và phải sửa, không giải quyết bằng gạch chân. Gạch chân (marked text) là cách bộ gõ mặc định của macOS hiện chữ. Dấu muốn làm tốt hơn cách đó. Ngoại lệ là ô bỏ qua vùng thay chữ (terminal như Ghostty, xterm.js): ở đó gạch chân là cách gõ đúng. Dấu không xử lý riêng (D43 (Ô bỏ qua vùng thay chữ)).
> - Gạch chân chỉ còn là đường lui cho app mà thay tại chỗ chưa sửa được. Người dùng tự bật theo từng app (D5 (Quy tắc theo ứng dụng)). **Mặc định mọi app không gạch chân.**
> - Nhãn "Đề xuất" trong danh sách tương thích chỉ gắn cho app mà số đo cho thấy thay tại chỗ còn sai ở tốc độ gõ thật. Sửa được ở app nào thì bỏ nhãn của app đó. Dấu không gắn nhãn theo công nghệ giao diện khi chưa đo.
> - Gửi cả chuỗi một lần (0 ms) không phải tốc độ gõ thật, nên không dùng làm tiêu chí.
> - Ở chế độ gạch chân, ký tự chốt chữ (dấu cách, dấu câu) gửi cùng chữ chốt trong một `insertText`, không đi thẳng, cùng lý do với N3 (Ít lời gọi vào ứng dụng đích). Khi phím dồn, Safari từng dời dấu cách sang sau chữ kế.
>
> **Vì sao:**
>
> - Cursor 3.30.14 (17/11/2026) thay tại chỗ đúng ở trình soạn thảo, khung agent và ô nhập Agents, nên không có nhãn.
> - Ở Ghostty, thay tại chỗ sai ở mọi nhịp vì app bỏ qua vùng thay (D43), còn gạch chân thì đúng.
> - Chrome, Edge, Firefox và VS Code đúng ở nhịp danh nghĩa 5, 10, 20 ms (khoảng cách phím thật phần lớn 10–20 ms).
> - Brave, Arc và các app Electron khác chưa đo, nên không có nhãn. Nhãn chỉ gắn khi số đo cho thấy sai (luật trên). Kết quả đo ở app này không suy ra cho app kia.
> - Ở Terminal của macOS, thay tại chỗ sai khi phím dồn dưới 30 ms (5 ms 0/2, 10 và 20 ms 1/2) và đúng từ 30 ms, còn gạch chân đúng ở 5, 10, 20 ms (17/11/2026).
>
> **Xem thêm:** [`docs/internal/Compatibility.md`](../Compatibility.md) mục 6.2; số lượt đo theo app ở [`docs/internal/history/DecisionsLog.md`](#nhật-ký-sổ-quyết-định) mục D13.


- 06/12/2026 (luật không đổi): bỏ hướng gạch chân mặc định cho Ghostty ([`GhosttyInput.md`](../research/GhosttyInput.md) mục 5, hướng 2). Hướng này được chọn ngày 02/12/2026 rồi dừng trước khi sửa artboard "Ứng dụng". Ghostty giữ nhãn "Đề xuất" và người dùng tự bật gạch chân (hướng 1). Người bảo trì chốt, vì mặc định theo bundle ID là mã Dấu phải giữ, trong khi không phải người dùng nào cũng cài Ghostty.

### D14. Onboarding

- 11/11/2026: ghi điều mã đã làm mà sổ chưa nói (`docs/internal/research/InputMethodInstall.md` mục 5 và 6.2; agent điều phối chốt): bước 1 chỉ hiện khi một bộ gõ chặn phím trong `KnownInputMethods` đang chạy (đã cài mà không chạy thì không chặn); nguồn tiếng Việt kiểu IMK khác đang bật chỉ nhắc nhẹ ở bước 2. Thêm hai dòng dẫn D37 (bước 2 "Cài lại" khi chữ ký sai; màn chuyển vào Applications). Bản trước của bước 1: "Bước 1 phát hiện bộ gõ cũ đang chạy (OpenKey, EVKey, GoTiengViet…) qua `NSWorkspace` và hướng dẫn tắt (N4)."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - **Bước 1** chỉ hiện khi một bộ gõ chặn phím (OpenKey, EVKey, GoTiengViet…) đang chạy trong phiên người dùng. App phát hiện bộ gõ đó qua `NSWorkspace` theo bundle ID, hướng dẫn tắt nó và không tự thoát app đó (N4 (Không tự đổi cài đặt hệ thống)). Bộ gõ đó đã cài mà không chạy thì không chặn bước nào.
> - Một nguồn tiếng Việt kiểu IMK khác đang bật (Telex hay VNI của Apple, XKeyIM) không phải xung đột. App chỉ nhắc nhẹ về nó ở bước 2 và không chặn bước nào.
> - **Bước 2** bật Dấu, một nguồn đầu vào duy nhất (D2 (Chuyển Việt/Anh)). Nếu bộ gõ đã cài có chữ ký sai, bước này yêu cầu cài lại trước (D37 (Cài bộ gõ)).
>
> **Vì sao:** bộ gõ chặn phím bằng event tap biến đổi phím bất kể nguồn nào đang chọn, nên gõ chồng với Dấu. Bộ gõ IMK chỉ xử lý phím khi chính nó đang được chọn, nên không gõ chồng.
>
> **Xem thêm:** danh sách bộ gõ và cách tắt ở [`docs/internal/research/InputMethodInstall.md`](../research/InputMethodInstall.md) mục 8; mã ở [`docs/internal/Architecture.md`](../Architecture.md) mục "Danh sách tương thích, bộ gõ cũ".


### D16. Bảo trì và gỡ cài đặt

- Tên cũ: "Bảo trì".
- 04/11/2026: "Gỡ cài đặt cần người dùng bấm '–' (người dùng chốt 04/11/2026)".
- 04/11/2026: app không tự chuyển bàn phím ("người dùng chốt 04/11/2026: trên macOS 27.2 nút '–' bấm được cả khi Dấu đang được chọn và macOS tự chuyển sang nguồn khác, đo bằng Dấu thật").
- 04/11/2026: gỡ tự động không cần "–" bị loại: "đo bằng bản thử ở mục 8.1b vòng U … cài lại thì macOS bật Dấu ngay không hỏi (K1); người dùng chọn máy sạch và việc gỡ do chính họ xác nhận bằng '–'."
- 05/11/2026: "Dấu đã cài nhưng không có trong nguồn đầu vào (người dùng chốt 05/11/2026, từ kiểm toán M5) … (trước đây sheet nháy lên rồi gỡ ngay)."

- 11/11/2026 (sổ viết lại): ba ý "Quy tắc kèm theo khi gỡ" (huỷ hay lỗi không xoá gì; không đụng container riêng của bộ gõ; app không tự xoá chính nó) chuyển từ `docs/internal/Architecture.md` vào sổ; luật không đổi.
- 16/11/2026 (sau kiểm toán M6): dòng mục lục "Gỡ chỉ chạy sau khi người dùng bỏ Dấu bằng "–"." viết đủ "bỏ Dấu khỏi nguồn đầu vào". Luật không đổi.
- 23/11/2026: gỡ trọn cả app. Lý do: gỡ Dấu trên một máy Intel xong thì Dấu.app vẫn còn trong Applications, dù alert xác nhận hỏi "Gỡ Dấu khỏi máy?". Bản trước, nguyên văn: "App không tự xoá chính nó, chỉ hướng dẫn rồi thoát." Dòng mục lục trước: "App chỉ gỡ bộ gõ sau khi người dùng bỏ Dấu khỏi nguồn đầu vào bằng nút "–"." Artboard mới: UninstallDone.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - App có nút "Gỡ cài đặt", vì bộ gõ nằm trong `~/Library/Input Methods` và không gỡ được bằng cách kéo vào Thùng rác. "Quay về bản trước" (D19) để sau beta đầu tiên (D7).
>
>   - App không tự chuyển bàn phím. Nếu Dấu đang được chọn, sheet nhắc chọn bàn phím khác khi nút "–" bị mờ, để phòng các bản macOS khác chưa đo.
>   - App tự nhận ra khi Dấu ra khỏi `com.apple.inputsources`. Chỉ khi đó app mới chuyển bộ gõ vào Thùng rác, dừng nó và xoá bộ đệm danh sách nguồn của System Settings, để "+" không còn dòng không tên.
>   - Người dùng không bấm "–" thì app không gỡ gì.
> - **Dấu đã cài nhưng không có trong nguồn đầu vào:** khi đó không có mục nào để bỏ, nên app gỡ luôn sau alert xác nhận. App không mở System Settings và không hiện sheet bấm "–".
>
> - App không đụng container riêng của bộ gõ (`~/Library/Containers/com.codefastlabs.dau.inputmethod.Dau`).
> - **Gỡ trọn cả app:** sau khi bộ gõ đã ra khỏi máy, app chuyển chính nó (bản đang chạy) vào Thùng rác rồi thoát. Nếu app không chuyển được chính nó, chẳng hạn khi thiếu quyền ghi hay khi chạy từ ảnh đĩa, alert cuối có nút "Hiển thị trong Finder". Nút này mở Finder, chọn sẵn app để người dùng tự kéo vào Thùng rác, rồi app thoát.
>
> **Vì sao:**
>
> - Chỉ System Settings ghi được danh sách nguồn đang bật, nên app không tự bỏ được.
> - App không tự chuyển bàn phím vì trên macOS 27.2 nút "–" bấm được cả khi Dấu đang được chọn. Khi đó macOS tự chuyển sang nguồn khác (đo bằng Dấu thật).
> - App không đụng container riêng của bộ gõ vì một app khác đụng vào container có thể làm macOS hỏi quyền.
> - Phương án gỡ tự động không cần "–" (xoá bộ gõ và bộ đệm, đo bằng bản thử) đã được cân nhắc và loại. Với phương án đó, mọi chỗ người dùng thấy đều sạch, nhưng mục "đã bật" của Dấu còn ẩn trong `com.apple.inputsources`. Khi cài lại thì macOS bật Dấu ngay mà không hỏi. Dấu chọn để máy sạch và để việc gỡ do chính người dùng xác nhận bằng "–".
> - App tự chuyển chính nó vào Thùng rác vì alert xác nhận hỏi "Gỡ Dấu khỏi máy?". Người bấm "Gỡ cài đặt" chờ Dấu biến khỏi máy, không chờ phải tự tìm app trong Finder sau đó. Đồ trong Thùng rác vẫn lấy lại được, nên bấm nhầm không làm mất gì.
>
> **Xem thêm:** [`docs/internal/research/InputMethodInstall.md`](../research/InputMethodInstall.md) mục 5.

- 16/12/2026 (người bảo trì đồng ý đề xuất): thời điểm của "Quay về bản trước" theo Roadmap. Bản trước, nguyên văn:

> "Quay về bản trước" (D19) để sau beta đầu tiên.


### D17. Trợ năng

- 30/10/2026: "Sửa 30/10/2026 cùng D2; bản trước: Dấu thông báo khi đổi chế độ Việt/Anh của mình."
- 30/10/2026: hệ thống có đọc khi chuyển nguồn, đo ở M3 (`docs/internal/history/LogM3.md` ngày 30/10/2026).

- 11/11/2026 (sổ viết lại): "đọc đúng tên 'Dấu – Tiếng Việt' chưa xác nhận, kiểm ở M7 (phát hành)" chuyển thành câu hỏi mở.

- 28/11/2026 (đo khi chuẩn bị M7): VoiceOver đọc đúng "Dấu – Vietnamese" trên macOS để tiếng Anh; câu hỏi mở thu lại về macOS để tiếng Việt; thêm ý ⌃⌥Space trùng phím bổ trợ của VoiceOver. Bản trước, nguyên văn: "Lượt kiểm bằng VoiceOver cho thấy hệ thống có đọc khi chuyển nguồn (`docs/internal/history/LogM0ToM4.md`). VoiceOver có đọc đúng tên "Dấu – Tiếng Việt" hay không vẫn là câu hỏi mở."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Chuyển Việt/Anh là chuyển nguồn đầu vào của hệ thống, nên VoiceOver tự đọc tên nguồn (N1 (Không làm lại việc hệ thống đã có)). Dấu không tự thông báo thêm.
> - Trên macOS 27.2.1 để tiếng Anh, VoiceOver đọc đúng tên "Dấu – Vietnamese" khi người dùng chọn Dấu trong menu nguồn đầu vào (28/11/2026). Với macOS để tiếng Việt, tên "Dấu – Tiếng Việt" chưa nghe thử.
> - Khi VoiceOver bật, phím tắt ⌃⌥Space không chuyển nguồn, vì ⌃⌥ là phím bổ trợ của VoiceOver. Người dùng VoiceOver chuyển nguồn bằng menu nguồn đầu vào, đường mà onboarding cũng chỉ.


### D18. Phòng thủ với IMK

- 11/11/2026: thêm kiểm biên số do app trả, hoãn lời gọi lồng, thông báo từ tiến trình khác chỉ là gợi ý và test fuzz bắt buộc, vì rà soát bảo mật tìm ra hai đường crash do tràn số.

- 11/11/2026 (sổ viết lại): "rà soát ngày 11/11/2026" trong "Vì sao" bỏ ngày; thêm "yêu cầu thoát" vào danh sách thông báo từ tiến trình khác. Bộ gõ chỉ thoát khi bundle trên đĩa đã đổi (`InputMethodLifecycle.shouldQuit`).

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Dấu coi mọi tham số từ IMK là có thể nil hoặc bất thường (ví dụ bảng Emoji từng truyền NSEvent rỗng). Dấu không bao giờ crash vì đầu vào.
>
> - Số do app trả (`selectedRange` và các vùng khác) kiểm biên ở một chỗ trước khi dùng. Số âm, `NSNotFound` hay vượt trần thì coi như app không cho dùng vị trí. Dấu không thay chữ theo nó.
>
> - Thông báo từ tiến trình khác (đổi nguồn, đổi cài đặt, yêu cầu thoát) chỉ là gợi ý để đọc lại trạng thái thật. Bản thân thông báo đó không làm reset hay đổi hành vi.
> - **Kiểm bằng fuzz:** engine có test fuzz với seed cố định trong `swift test`, chạy mọi cấu hình với đầu vào thù địch. Khi sửa engine hay đường xử lý đầu vào, người sửa giữ test đó xanh và thêm loại đầu vào mới vào nó.
>
> **Vì sao:** một lần rà soát tìm ra hai đường crash vì tràn số (vị trí rất lớn từ app, số đếm rất lớn ở engine) mà test theo ca không chạm tới; fuzz trên engine và đồ giả tái hiện được cả hai.


### D19. Quay về bản trước

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Tính năng này chưa làm ở beta đầu tiên (D7 (Cập nhật và loại bản dựng)).
> - Bản cũ đặt vào chỗ bản chủ, nên bộ gõ lùi theo ở lần mở kế tiếp (D37 (Cài bộ gõ)).

- 16/12/2026 (người bảo trì đồng ý đề xuất): thời điểm theo Roadmap. Bản trước, nguyên văn: "Tính năng này chưa làm ở beta đầu tiên (D7)."

### D20. Thêm dấu cho từ đã gõ

- 29/10/2026: phần "Chi tiết (29/10/2026)": áp dụng cho cả phím dấu thanh lẫn phím biến đổi; không tự thêm biến đổi khác; "hợp lệ" theo mức tiền tố của D30; gõ đúp trên từ đọc lại; không giữ "lịch sử từ".
- 30/10/2026: "Phạm vi (chốt 30/10/2026, M3)".
- 30/10/2026: "D4 × D20 (chốt 30/10/2026)": sự kiện reset của D4 chỉ xoá bộ đệm, không chặn D20.
- Trước 05/11/2026, D20 chỉ đọc chữ trước con trỏ ở phím dấu/biến đổi; chữ cái thường gõ sau reset hay sau Backspace bắt đầu từ mới ("q" có sẵn + "uer" → "qủe").
- 05/11/2026: "Chữ cái gõ sát chữ có sẵn (chốt 05/11/2026, câu hỏi E8)", "ngược lại chữ đó bắt đầu từ mới như trước". Chọn giữa ba phương án bằng mô phỏng: chỉ đọc ở phím dấu ("cách cũ"), luôn nối và chỉ nối khi từ ghép còn là tiền tố hợp lệ (`docs/research/EXTERNAL-TEST-INPUTS.md` mục 9.8).
- 05/11/2026: "Ba ngoại lệ (chốt 05/11/2026, sau mô phỏng)". Ở ngoại lệ (a), "hoc" + "J" → "học" ghi "như trước".

- 11/11/2026: thêm ý "Từ hệ thống vừa sửa" sau khi đo "Tôi hoc␣⌫j bài" ra "hocj" khi tự sửa của macOS bật. Phản ví dụ "cat" → "cát" rồi ⌫ s không chặn ý này, vì D20 không có tự sửa cũng cho "cát". Ý này có ngoại lệ cho từ đã bỏ dấu bằng gõ đúp (D26) hoặc D4 đã khôi phục.

- 11/11/2026 (sổ viết lại): "đo ở 0–30 ms chưa thấy hỏng" thay bằng dẫn tới dòng "D20 không chờ" của `docs/internal/history/LogM3.md`. Chi phí mỗi lần đọc chuyển khỏi sổ, nguyên văn: "Chi phí mỗi lần đọc (bản Debug, trung vị `selectedRange` + `attributedSubstring`): Safari 0,6 + 3,7 ms, Chrome 0,3 + 0,8 ms, VS Code 0,3 + 0,7 ms." Số đo "Từ hệ thống vừa sửa", nguyên văn: "đo 11/11/2026 ở Notes và Mail, bản Release, phím cách 120 ms, tự sửa bật: trước khi sửa 'Tôi hoc␣⌫j bài mỗi tối.' ra 'Tôi hocj bài mỗi tối.' 4/4, vì hệ thống đã đổi 'hoc' thành 'học' trước phím j và gõ lại phím dấu là bỏ dấu (D26); cùng ca trên 'toi hoc␣⌫j bai', tắt tự sửa thì ra 'học'. Sau khi sửa: 'Tôi học bài mỗi tối.' 4/4. 'Hôm nay con hoc␣⌫j bài' đúng cả trước (6/6) và sau (4/4) khi sửa, vì hệ thống không sửa 'hoc' ở đó." "Giới hạn còn lại … chưa làm" ghi thành hệ quả đã chấp nhận.
- 11/11/2026 (D21, sổ viết lại): bỏ dẫn nhánh xử lý phím Space trong `Engine.cpp` của OpenKey (dẫn `docs/internal/research/OpenKeyNotes.md`); lý do không làm Quick Telex chuyển từ bảng "Đã biết nhưng không làm" vào D21.
- 12/11/2026 (theo D26): ngoại lệ của "Từ hệ thống vừa sửa". Cách nói cũ: "Không áp dụng khi từ Dấu đã trả là từ người gõ đã bỏ dấu bằng gõ đúp (D26) hoặc từ D4 đã khôi phục"; nay là từ kết thúc lúc còn hiện chữ của phím gõ đúp, vì ⌫ xoá chữ đó mở khoá D26.
- 17/11/2026: ý "Phạm vi" về lần đọc không nhận được gì. Cách nói cũ: "Ở mọi ô, app không trả chữ cho một lần đọc thì Dấu không đọc lại tới lần kích hoạt sau". Nay hai lần đọc liền nhau đều hỏng mới thôi đọc, vì một lần hỏng thoáng qua ở app Claude làm D20 tắt tới khi đổi app ("cao␣⌫s" ra "caos", ⌫⌫s ra "cas"). Ca này đã dựng lại trên đồ giả (`BackspaceThenMarkTests`).
- 17/11/2026: D20 đọc ở mọi nhịp gõ. Câu cũ ở "Phạm vi": "Chỉ đọc lại chữ khi phím trước đó trên cùng ô nhập cách ít nhất 50 ms (biên an toàn khi gõ dồn)." Câu cũ ở "Vì sao": "Ngưỡng 50 ms: app áp phím bất đồng bộ trả vị trí và chữ từ ảnh chụp cũ khi phím dồn, và chữ đọc từ ảnh chụp cũ có thể bị thay sai chỗ. Ở các app đã thử, không chờ cũng chưa hỏng chữ (…); vẫn giữ biên vì người quay lại sửa từ không gõ nhanh như vậy." Lý do đổi: "Hoc␣⌫j" gõ dồn ra "Hocj" ở Safari, Chrome, VS Code, Cursor, trong khi phép kiểm "App trả lời chậm" của D11 (M6) đã chặn rủi ro mà ngưỡng từng chặn. D11 "Dựng lại khi lệch" giữ ngưỡng 50 ms, bỏ chữ "(như D20 (Thêm dấu cho từ đã gõ))".

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Tính năng "Thêm dấu cho từ đã gõ" đọc chữ đang hiển thị như chữ cái, không như chuỗi phím đã gõ. Tính năng chỉ áp dụng khi kết quả là âm tiết tiếng Việt hợp lệ; nếu không, Dấu chèn nguyên phím đó như chữ cái.
>
> - Nhờ vậy tính năng không xung đột với D4 (Từ nước ngoài). Chữ "car" giữ được bằng "carr". Quay lại gõ thêm "s" sau đó vẫn ra "cars". Trường hợp gõ liền trong cùng từ thì do D26 (Gõ đúp phím dấu) quy định.
> - Áp dụng cho cả phím dấu thanh lẫn phím biến đổi (aa, ee, oo, w, dd…) theo luật bình thường trên chữ đang hiển thị.
> - Không tự thêm biến đổi khác để từ thành hợp lệ ("viet" + j → "vietj" vì "viẹt" không hợp lệ; "viet" + e + j → "việt").
> - "Hợp lệ" ở đây xét theo mức tiền tố của D30 (Kiểm tra chính tả), như lúc đang gõ ("viet" + e → "viêt"), với một khác biệt. Nguyên âm phải giữ đúng dấu phụ đang hiển thị, vì Dấu không tự thêm biến đổi khác. Vì vậy "viet" + j → "vietj", không chờ mũ như lúc gõ "viẹt". Hệ quả là "hoc" + f hiện "hòc". Khi kết thúc từ thì D31 (Âm tiết tiếng Việt hợp lệ) khôi phục thành "hocf".
>
> - Dấu không giữ "lịch sử từ" để Backspace quay lại sửa như OpenKey, vì trường hợp lùi về sau từ rồi gõ phím dấu đã được D20 phủ.
> - **Khi nào đọc:** Dấu đọc ở phím chữ cái, phím dấu thanh hoặc phím biến đổi đầu tiên khi bộ đệm trống mà chưa biết chữ trước con trỏ (sau reset, click, ⌫, Return hoặc Tab). Luật này áp dụng cả khi trước con trỏ không có chữ hoặc khi phím đó cuối cùng được chèn nguyên. Mỗi lần như vậy gồm một `selectedRange` và một lần đọc chữ trước con trỏ (N3 (Ít lời gọi vào ứng dụng đích)). Gõ liền qua dấu cách thì không đọc.
>
>   - Tính năng không áp dụng ở app đang bật gạch chân (D13 (Gạch chân là đường lui cuối cùng)), vì từ đã chốt nằm ngoài vùng gạch chân và chế độ đó không thay chữ đã chốt.
>   - Nếu app không trả vị trí hay chữ cho một lần đọc, phím đó đi như phím đầu của từ mới. Nếu hai lần đọc liền nhau đều không nhận được gì, Dấu không đọc lại tới lần kích hoạt sau (N3 (Ít lời gọi vào ứng dụng đích)). Một lần đọc được ở giữa thì bộ đếm bắt đầu lại.
>   - Dấu đọc ở mọi nhịp gõ, kể cả khi phím dồn ("Hoc␣⌫j" gõ nhanh vẫn ra "Học"). Chữ đọc được kiểm như ở D11 (Kiểm tra ngữ cảnh), ý "App trả lời chậm". Nếu không tin được chữ đó, phím đó không đặt dấu vào chữ đã có.
>
> - **Chữ cái gõ sát chữ có sẵn:** khi phím đầu tiên là chữ cái thường, Dấu cũng đọc từ ngay trước con trỏ. Chữ đó chỉ nối vào từ khi từ ghép vẫn là tiền tố hợp lệ theo D30; ngược lại, chữ đó bắt đầu từ mới ("q" có sẵn + "uer" → "quẻ", "g" + "ias" → "giá", "tiê" + "ngs" → "tiếng"; "tôi" + "laf" → "tôilà", "sắc" + "mauf" → "sắcmàu").
>   - Hệ quả là chữ cái gõ sau khi ⌫ qua dấu cách sẽ nối lại vào từ trước nếu kết quả hợp lệ ("ba␣⌫nj" → "bạn"). Ví dụ "duow␣⌫c" giữa từ hiện "dươc". Khi kết thúc từ thì D31 khôi phục "duơc", vì "ươc" cần sắc hoặc nặng.
>
>   - (a) Nếu chữ cuối của từ có sẵn là chữ thường mà phím là chữ hoa, phím đó bắt đầu từ mới, vì tiếng Việt không có chữ hoa giữa âm tiết ("#Hà" + "Nooij" → "#HàNội"; "VI" + "EEJT" → "VIỆT" và "V" + "ieejt" → "Việt" vẫn nối). Luật này không áp dụng khi phím đó đặt dấu thanh hoặc biến đổi lên từ có sẵn, vì khi đó phím không thêm chữ nào ("hoc" + "J" → "học").
>   - (b) Nếu từ có sẵn không phải tiếng Việt, chữ gõ tiếp, kể cả phím dấu, thuộc về từ đó và được chèn nguyên tới hết từ, như khi gõ liền ("foo" + "bar" → "foobar", "keyboard" + "bar" → "keyboardbar"). Từ có sẵn không phải tiếng Việt khi nó không là tiền tố hợp lệ theo D30, dài hơn 7 chữ cái như D33 (Độ dài từ) hoặc có chữ cái engine không biết.
>   - (b) thắng (a), vì chữ hoa giữa một từ nước ngoài là kiểu viết camelCase ("foo" + "Bar" → "fooBar", như gõ liền). Cái giá phải trả là từ tiếng Việt gõ dính sau từ nước ngoài cũng được chèn nguyên ("iPhone" + "mowis" → "iPhonemowis", như gõ liền).
>   - (c) Nếu phím đầu tiên là phím dấu thanh hoặc phím biến đổi mà không áp dụng được lên từ tiếng Việt có sẵn (từ ghép hết hợp lệ), phím đó bắt đầu từ mới như chữ cái ("anh" + "emx" → "anhẽm", "tôi" + "ddi" → "tôiđi"). Gõ đúp để xoá dấu theo D26 vẫn tính là áp dụng được ("cả" + "r" → "car").
> - **Từ hệ thống vừa sửa:** tự sửa chính tả của macOS (D4) có thể đổi từ Dấu vừa trả ngay sau dấu cách. Giả sử người gõ ⌫ qua dấu cách hoặc dấu câu vừa kết thúc từ (không tính Return, Tab) rồi gõ phím dấu và kết quả D20 trên từ Dấu đã trả trùng với chữ đang hiện (không phân biệt hoa thường). Khi đó Dấu giữ nguyên chữ, cho kết quả như khi hệ thống không sửa ("Tôi hoc␣⌫j bài" → "Tôi học bài", không thành "hocj"). Nếu hệ thống sửa thành chữ khác kết quả đó ("cat" → "cắt", ⌫ s), D20 tính trên chữ đang hiện như cũ.
>   - Luật này không áp dụng khi từ Dấu đã trả kết thúc lúc còn hiện chữ của phím gõ đúp (D26) hoặc khi đó là từ D4 đã khôi phục, vì người gõ đã chọn chữ không dấu ("carr" → "car", hệ thống sửa thành "cả", ⌫ r vẫn ra "car"). Từ mà Backspace đã xoá chữ của phím gõ đúp thì tính như mọi từ ("carr" ⌫ r → "cả").
>   - Dấu chỉ nhớ đúng từ vừa trả và quên nó khi có click, mũi tên, phím tắt, đổi nguồn hay ⌫ thứ hai. Đây không phải "lịch sử từ" nói ở trên.
> - **Sau sự kiện reset của D4:** sự kiện reset của D4 (mũi tên, click, đổi nguồn, ⌘, ⌃, ⌥) chỉ xoá bộ đệm, không chặn D20. Phím dấu kế tiếp có thể đặt dấu vào chữ ngay trước con trỏ. Ví dụ gõ "tooi" rồi ← thì con trỏ ở "tô|i"; gõ tiếp "s" thì phần trước con trỏ "tô" thành "tố", chữ "i" sau con trỏ giữ nguyên và cả từ là "tối". Gõ "to", đổi nguồn rồi đổi về, gõ "o" thì ra "tô". Muốn không có hành vi này thì tắt công tắc D20.
>
> - Từ mới viết thường hoặc viết hoa như từ có sẵn, gõ dính sau từ tiếng Việt mà vài chữ đầu ghép lại vẫn hợp lệ thì vẫn nối ("#hà" + "nooij" → "#hànooij", "ba" + "nawm" → "banawm"). Giữ song song hai cách hiểu thì sửa được, nhưng phải viết lại cả chữ có sẵn trong app.
> - Với từ hệ thống vừa sửa, nếu người gõ muốn xoá dấu hệ thống vừa thêm bằng cách gõ lại phím dấu, lần gõ đầu không đổi gì. Xoá bằng z hay ⌘Z vẫn chạy.
>
> **Vì sao:**
>
> - Ngưỡng là hai lần đọc hỏng liền nhau, không phải một. Ở app Claude, "cao␣⌫s" từng ra "caos". Gõ lại ⌫⌫s vẫn ra "cas". Trên đồ giả, chỉ việc thôi đọc sau một lần đọc hỏng trước đó mới tái hiện được đủ chuỗi đó. Lần đọc hỏng ấy chưa bắt được ngoài đời. Với ngưỡng hai lần, app không bao giờ cho đọc chỉ tốn thêm một lần đọc mỗi lần kích hoạt.
> - Dấu không chờ khi phím dồn. App áp phím bất đồng bộ có thể trả vị trí và chữ từ ảnh chụp cũ. Chữ đó có thể bị thay sai chỗ; phép kiểm "App trả lời chậm" của D11 chặn việc đó cho lần đọc này. Khi chờ 50 ms sau phím trước, "Hoc␣⌫j" gõ cách nhau 5 hay 30 ms ra "Hocj" ở Safari, Chrome, VS Code; khi không chờ thì ra "Học" (đo 17/11/2026, máy M1 Pro). Khi không chờ, mô phỏng Chrome, VS Code, Firefox ở 0–20 ms không hỏng chữ nào. App thật cũng chưa hỏng chữ (`docs/internal/history/LogM0ToM4.md`, bảng "Số đo (M1–M3)", dòng "D20 không chờ").
> - Cách xử lý chữ cái gõ sát chữ có sẵn chọn bằng mô phỏng engine trên 10.303 ca ngoài và các tình huống sửa chữ. Hai phương án đem so là chỉ đọc ở phím dấu và luôn nối; luôn nối làm hỏng 34 ca gõ từ mới sát từ cũ.
> - Với ba ngoại lệ, trên cùng 10.303 ca, (a) không đổi ca nào, (b) đổi 2 ca, (c) đổi 24 ca và không bất biến nào hỏng.
> - Luật "Từ hệ thống vừa sửa" có vì ở app bật tự sửa, hệ thống đổi "hoc" thành "học" trước phím j và gõ lại phím dấu là xoá dấu (D26), nên "Tôi hoc␣⌫j bài" từng ra "hocj".
>
> **Xem thêm:** mô phỏng ở [`docs/internal/research/external-test-inputs/README.md`](../research/external-test-inputs/README.md) mục 3.4; chi phí mỗi lần đọc và số đo "Từ hệ thống vừa sửa" ở [`docs/internal/history/DecisionsLog.md`](#nhật-ký-sổ-quyết-định) mục D20; cơ chế ở [`docs/internal/Architecture.md`](../Architecture.md) mục "Thêm dấu cho từ đã gõ".

- 17/12/2026 (người bảo trì chốt, cùng thay đổi ở D4 và D32): thêm ý "Từ D4 vừa khôi phục sau gõ đúp" và hệ quả "express␣⌫⌫s␣" → "ếp␣". Lý do: luật mới của D4 khôi phục về phím gốc làm hỏng cách sửa một lần lỡ gõ đúp sau dấu cách ("nhaamff␣⌫⌫f␣" ra "nhaamff" thay vì "nhầm"). Trong 15 luật đã đo, chỉ cách nhớ chữ đang ghép giữ đúng mọi ca sửa tiếng Việt (61.901 ca sinh từ hai danh sách âm tiết, ma trận `EditingTypedText.md`, TypistSim) mà không để lại từ tiếng Anh mang dấu. Hệ quả "express␣⌫⌫s␣" → "ếp␣" gặp ở 95 trên 97.592 từ tiếng Anh của lượt quét (chuỗi phím trùng hệt cách sửa B15). Cách nói cũ: "Dấu không giữ "lịch sử từ" để Backspace quay lại sửa như OpenKey."
- 18/12/2026 (sửa các nhóm lỗi mà lượt quét đường sửa `DictionarySweepTests.englishEditSweep` tìm ra): thêm ý "Gõ lại chữ vừa xoá" (ngoại lệ (a) thắng ý này, như trước đó) và điều kiện chữ đã nhớ không mất dấu của phím trước ở ý "Từ D4 vừa khôi phục sau gõ đúp". Lý do: từ tiếng Anh mà D4 để nguyên, ⌫ lùi vào rồi gõ lại đúng chữ vừa xoá, ra chữ lai hay mất chữ ở 5.163 trên 621.781 lượt ("their␣⌫⌫⌫ir␣" → "theỉ", "oroonoko␣⌫⌫⌫⌫⌫⌫onoko␣" → "onoko"); sau khi sửa còn 0. Cùng chuỗi phím nay ra cùng chữ như gõ mới, nên ca sửa chữ thừa sau dấu cách cũng đúng hơn ("ddungsg␣⌫⌫⌫s␣" → "đúng", TypistSim B31, X4). Phương án để "Gõ lại chữ vừa xoá" thắng cả chữ đã nhớ đưa 93 lượt "express␣⌫⌫s␣" → "ếp" về 0 nhưng làm hỏng cách sửa lỡ gõ đúp của người gõ tiếng Việt (TypistSim, sửa đúng ngay lần đầu theo phím: Telex 927 → 911, VNI 957 → 931 trên 1.086 và 1.130 lượt; "nhaamff␣⌫⌫f␣" ra "nhaamff"), nên hệ quả "express␣⌫⌫s␣" → "ếp␣" giữ nguyên.
- 18/12/2026 (16 lượt còn lại của lượt quét đường sửa, người bảo trì giao quyết định theo ý người gõ): ý "Gõ lại chữ vừa xoá" xét thêm phím thứ hai sau chữ đã nhớ, và phím gõ lại sau ⌫ xoá chữ mà chữ đã nhớ vừa hiện. Lý do: trong 93 lượt còn lại, 77 lượt là ⌫⌫ rồi gõ lại chữ cuối, thuộc hệ quả đã chấp nhận. 16 lượt kia xoá ba, bốn phím rồi gõ lại hai, ba chữ vừa xoá mà vẫn ra chữ Việt ("defender␣⌫⌫⌫er␣" → "đển", "beseech␣⌫⌫⌫⌫ech␣" → "bếch"), vì chữ đã nhớ lấy phím đầu rồi engine đi tiếp từ chữ đó. Sau khi sửa còn 77; phía tiếng Việt của lượt quét không đổi. TypistSim đổi đúng một ca, ở Telex: "ddeeer␣⌫⌫⌫er" ra "ddeeer" thay cho "để" (sửa đúng ngay lần đầu theo phím 927 → 926 trên 1.086); ca này ghi vào hệ quả đã chấp nhận, vì cùng chuỗi phím với gõ lại từ vừa xoá. Mọi đầu ra đổi so với trước, ngoài 16 lượt và ca TypistSim (probe của auditor, 71 chuỗi phím Telex và VNI): cùng lớp với "ddeeer", "ddaaay␣⌫⌫⌫ay␣" ("đây" → "ddaaay"), "ddeeef␣⌫⌫⌫ef␣" ("đề" → "ddeeef"), "ddeeen␣⌫⌫⌫en␣" và VNI "d9e66n␣⌫⌫⌫6n␣" ("đên" → chữ đã gõ); nhánh ⌫, "ddeeer␣⌫⌫⌫e⌫er␣" ("đẻ" → "ddeeer"), "nhaamff␣⌫⌫f⌫f␣" ("nhầf" → "nhaamff"), VNI "nha6m22␣⌫⌫2⌫2␣" ("nhầ2" → "nha6m22"), "express␣⌫⌫s⌫s␣" ("ếs" → "express"); chữ hoa, "DEFENDER␣⌫⌫⌫ER␣" và "Defender␣⌫⌫⌫er␣" ra đúng từ. Phương án giữ hành vi cũ và nới câu hệ quả đã chấp nhận bị loại. Bản cũ: ý "Gõ lại chữ vừa xoá" ghi "Dấu chỉ xét phím đầu tiên sau chuỗi ⌫ và không áp ý này khi chữ đọc được khác chữ đã nhớ", và hệ quả đã chấp nhận chỉ có câu "express␣⌫⌫s␣" → "ếp␣".
- 18/12/2026 (phím rút lại ngay bằng ⌫, theo ý người gõ): ý "Gõ lại chữ vừa xoá" coi một ⌫ ngay sau phím đầu là rút phím đó lại, ở cả nhánh chữ đã nhớ lẫn nhánh gõ lại chữ vừa xoá, kể cả khi ⌫ xoá cả từ một ký tự. Phím ký tự kế tiếp, bất kể phím nào, đi như phím đầu trên từ đã khôi phục; Return hay Tab kết thúc từ đã khôi phục như chuỗi ⌫ để lại, trừ ở ô chọn rồi gõ (D4 thắng); mũi tên, click và phím tắt giữ chữ ⌫ để lại. Ý "Từ D4 vừa khôi phục sau gõ đúp", D32 và D4 ý "Mốc khôi phục" thêm ngoại lệ tương ứng; câu hệ quả "nhaamff␣⌫⌫f⌫f␣" → "nhaamff␣" bỏ. Lý do: "nhaamff␣⌫⌫f⌫f␣" ra "nhaamff", "goossens␣⌫⌫⌫⌫⌫⌫s⌫ssens␣" ra "gssens", "ddungsg␣⌫⌫⌫s⌫s␣" ra "đúns", "are␣⌫⌫⌫r⌫re␣" ra "re", "defender␣⌫⌫⌫e⌫a␣" ra "đềa". Bất biến mới của `DictionarySweep`: đường có cặp phím đầu và ⌫ phải ra như đường không có cặp đó. Ở phía tiếng Anh, bất biến xét các từ mà kết thúc từ để nguyên như đã gõ, sau cặp đó gõ lại các chữ vừa xoá, "a", "s", "e" hay "A" thay chữ đầu của chúng, Return hoặc không gõ thêm. Ở phía tiếng Việt, mỗi chuỗi phím của 16.910 âm tiết được gõ thêm một lần phím cuối, ␣⌫⌫, rồi gõ lại phím cuối, "a", Return hoặc không gõ thêm. Kết quả trước khi sửa: 855.383 đường tiếng Anh, 63.557 (Telex) và 63.316 (VNI) chuỗi ra khác; sau: 0. Mọi đầu ra đổi là các đường đó, nay ra như đường không có cặp phím và ⌫, trong đó "express␣⌫⌫s⌫s␣" ra "ếp␣" như "express␣⌫⌫s␣" (trước đó "express"). Các phần khác của lượt quét và TypistSim không đổi. Bản cũ: ý này chỉ xét ⌫ sau phím áp lên chữ đã nhớ khi từ còn chữ, ý "Từ D4 vừa khôi phục sau gõ đúp" ghi "chỉ dùng chữ đã nhớ cho phím đầu tiên sau chuỗi ⌫", D32 chỉ nêu ngoại lệ chữ đã nhớ, và hệ quả đã chấp nhận có câu "nhaamff␣⌫⌫f⌫f␣" ra "nhaamff␣".

### D21. Gõ tắt phụ âm

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Gõ tắt chỉ áp dụng khi kết thúc từ (ranh giới theo D4 (Từ nước ngoài)) và chỉ khi kết quả là âm tiết tiếng Việt hợp lệ; nếu không thì D4 khôi phục. Cách này khác OpenKey, nơi gõ tắt chạy trước và chặn luôn bước khôi phục ("big" thành "bing" dù không hợp lệ).
> - Từ trùng như "bag" → "bang", "fix" → "phĩ" vẫn xảy ra vì người dùng đã chủ động bật tuỳ chọn. Test ghi rõ các ca này.
> - Trong lúc gõ, trước khi kết thúc từ, nếu tuỳ chọn bật thì f, j (VNI thêm w) ở đầu từ và g, h, k ở cuối từ được coi là phụ âm tạm hợp lệ, để phím dấu vẫn có tác dụng ("fanf" hiện "fàn", kết thúc từ ra "phàn").
>
> **Xem thêm:** cách OpenKey làm ở [`docs/internal/research/OpenKeyNotes.md`](../research/OpenKeyNotes.md) (B9).

### D22. Gõ tắt loại trừ z, f, w, j

- Tên cũ: "Gõ tắt phụ âm và 'Cho phép z, f, w, j' loại trừ nhau".

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Gõ tắt phụ âm và "Cho phép phụ âm z, f, w, j" loại trừ nhau.
>
> - Bật mục này thì mục kia tắt. Giao diện ghi rõ điều đó.
> - Với Telex, w đầu từ luôn thành ư (D23 (w → qu chỉ ở VNI)), nên "cho phép w" không có tác dụng. Giao diện ghi chú điều này khi người dùng đang dùng Telex.


### D23. w → qu chỉ ở VNI

- 29/10/2026: "sửa câu chữ 29/10/2026, bản trước ghi 'ư/ơ'".

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> **Vì sao:** trong OpenKey, quy tắc w → qu không bao giờ kích hoạt ở Telex, nên Dấu không đưa nó vào Telex.


### D24. Tên và định danh

- Tên cũ: "Tên".
- 29/10/2026: tên "Dấu" chốt 29/10/2026.
- 30/10/2026: tên miền `dau.codefastlabs.com` ("người dùng chốt 30/10/2026").
- 06/11/2026: "Dấu" là tên thương hiệu, không dịch, không bỏ dấu ở mọi ngôn ngữ ("người dùng nhấn mạnh 06/11/2026").

- 11/11/2026 (sổ viết lại): Team ID dẫn D7 thay cho "ký Developer ID ở M7"; tên cask "chọn sau khi tra" thành "chưa chọn"; thêm luật "mọi bản phải ký bằng một Team ID" từ câu hỏi đã trả lời "App Group với bản ký ad-hoc".
- 17/11/2026 (cùng D6): tên cask `dau`, trong tap `codefastlabs/homebrew-tap`. Bản trước: "Tên cask Homebrew: chưa chọn (câu hỏi mở "Tên Dấu")."

- 28/11/2026 (cùng D6): bản phát hành dùng Personal Team tới khi chuyển sang Developer ID; thêm ý App Group đổi theo Team ID. Bản trước, nguyên văn: "Bản phát triển dùng Personal Team `M58DANM3ZP`, còn bản phát hành ký Developer ID (D7 (Cập nhật và loại bản dựng))."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - "Dấu" là tên thương hiệu, như "Phở" hay "Mì Quảng". Ở mọi ngôn ngữ, tên vẫn viết là "Dấu", không dịch và không viết không dấu (`scripts/check-l10n/check.sh` chặn "Dau" trong chuỗi giao diện).
> - Tên luôn viết có dấu ở mọi chỗ người dùng nhìn thấy: tên app, tên nguồn đầu vào ("Dấu – Tiếng Việt"; trên macOS tiếng Anh là "Dấu – Vietnamese", D41 (Ngôn ngữ giao diện)), website và logo.
>
> - Tên miền là `dau.codefastlabs.com`.
> - Định danh kỹ thuật theo tên miền đảo. Bundle ID của app là `com.codefastlabs.dau`, của bộ gõ là `com.codefastlabs.dau.inputmethod.Dau`. ID của input mode là `com.codefastlabs.dau.inputmethod.Dau.vi`. App Group là `<Team ID>.com.codefastlabs.dau.shared`.
> - Mọi bản phải ký bằng một Team ID, vì App Group cần Team ID. Bản phát triển của người bảo trì dùng Personal Team `M58DANM3ZP`. Bản phát hành dùng cùng Personal Team tới khi chuyển sang Developer ID (D6 (Phát hành)).
> - Team ID của tài khoản Developer ID có thể khác `M58DANM3ZP`. Khi đó App Group đổi theo. App chủ mang cài đặt sang group mới một lần qua bản sao nó giữ trong cài đặt riêng của mình, không đọc group cũ, vì từ macOS 15 đọc group của team khác làm macOS hỏi quyền người dùng (D7 (Cập nhật và loại bản dựng), ý "Chuyển danh tính ký"; nguồn ở [`docs/internal/research/ReleaseSigning.md`](../research/ReleaseSigning.md)).
> - Tên cask Homebrew là `dau`, nằm trong tap `codefastlabs/homebrew-tap` (D6 (Phát hành)).
>
> **Vì sao:** "dau" đứng một mình dễ bị đọc thành "đau" hay "dầu". Bản ký ad-hoc (không Team ID) bị macOS 27 từ chối App Group mà không báo gì; bản có Team ID, kể cả Personal Team miễn phí, dùng được App Group không cần hồ sơ cấp phép và không có hộp thoại.

- 01/12/2026 (người bảo trì chốt theo đề xuất của agent điều phối): tên file người dùng tải về hay lưu là định danh kỹ thuật, chữ thường kebab-case, bắt đầu bằng `dau-`. Lý do: `Dau-` là tên thương hiệu bỏ dấu, điều D24 không cho, trong khi dạng không dấu D24 cho là `dau` chữ thường; file do script ghi ra theo luật đặt tên kebab-case của repo; đường dẫn tải trên GitHub phân biệt hoa thường; tên có dấu phải mã hoá trong đường dẫn tải. Bản trước: D24 không nói về tên file; DMG tên `Dau-<phiên bản>.dmg`, ảnh mã QR tên `Dau-VietQR.png`.
- 06/12/2026 (người bảo trì duyệt): ví dụ tên file đổi từ `dau-0.1.0-beta.2.dmg` sang `dau-0.1.0-beta.3.dmg`, vì `v0.1.0-beta.2` vẫn mang tên `Dau-…` cũ (hệ quả đã chấp nhận của mục này) và `v0.1.0-beta.3` là bản đầu tiên mang tên `dau-…`.
- 10/12/2026 (người bảo trì chốt): bản phát triển của người bảo trì luôn dùng cùng Team ID với bản phát hành, nên đổi sang Team ID của tài khoản Developer ID khi chuyển. Lý do: khác Team thì bản phát triển dùng App Group khác và hiện banner "Cài lại" khi bộ gõ đang cài là bản phát hành. Bản trước, nguyên văn: "Bản phát triển của người bảo trì và bản phát hành (tới khi chuyển sang Developer ID, D6) dùng Personal Team `M58DANM3ZP`."

- 10/12/2026 (người bảo trì chốt): tài khoản Apple Developer Program mang Team ID `M58DANM3ZP`, trùng Personal Team, nên Team ID của bản phát hành không đổi khi chuyển sang Developer ID và ý mang cài đặt sang App Group mới bị bỏ (mã `SettingsBackup` gỡ theo). Bản trước, nguyên văn: "Tới khi chuyển sang Developer ID (D6), Team ID đó là Personal Team `M58DANM3ZP`; từ khi chuyển, là Team ID của tài khoản Developer ID." và "Nếu Team ID của tài khoản Developer ID khác `M58DANM3ZP`, App Group đổi theo. App chủ mang cài đặt sang group mới một lần qua bản sao trong cài đặt riêng của nó, không đọc group cũ, vì từ macOS 15 đọc group của team khác làm macOS hỏi quyền."

### D25. Nhận diện

- 05/11/2026: "Biểu tượng theo loại bản (người dùng chốt 05/11/2026, các loại bản ở D7)".
- 05/11/2026: dải chéo Hổ phách ở góc dưới phải ("người dùng chọn 05/11/2026 giữa dải góc và nền sọc; nền sọc mất ở 16–32 pt và ở kiểu Trong suốt").
- 17/11/2026 (từ câu hỏi mở "Loại bản dựng"): bản phát triển giữ tên "Dấu".
- 18/11/2026 (theo D7 cùng ngày): bản Beta phân biệt bằng commit trong ngoặc thay vì số phiên bản. Bản trước, nguyên văn: "Kênh Beta dùng biểu tượng chuẩn, phân biệt bằng số phiên bản ("1.3.0 beta 2") ở trang Cập nhật & hỗ trợ và trong báo lỗi điền sẵn (D8 (Không telemetry))."

- 18/11/2026 (theo D7 cùng ngày, đổi từ ngữ): "bản chính thức" (bản CI ký) thành "bản phát hành"; luật không đổi.

- 18/11/2026 (người bảo trì chốt sau phản biện của agent điều phối): bản phát hành ghi số build trong ngoặc thay cho commit, khớp cửa sổ cập nhật của Sparkle; bản phát triển giữ commit; báo lỗi điền sẵn ghi cả số build và commit. Phương án đã loại: chỉ ghi số hiển thị (cửa sổ Sparkle vẫn hiện số build); ghi chữ "Beta" cạnh số phiên bản bằng cách đọc appcast (chữ phụ thuộc mạng). Bản trước, nguyên văn: "Kênh Beta dùng biểu tượng chuẩn. Số hiển thị không có chữ beta (D7); mỗi beta phân biệt bằng commit trong ngoặc ("Dấu 1.3.0 (a1b2c3d)") ở trang Cập nhật & hỗ trợ và trong báo lỗi điền sẵn (D8 (Không telemetry))."; D7: "Trong app, các beta phân biệt bằng commit trong ngoặc sau số hiển thị (D25 (Nhận diện))."

- 18/11/2026: bỏ dòng "Bản phát triển" ở trang Cập nhật & hỗ trợ của bản phát triển; biểu tượng và commit trong ngoặc đã phân biệt loại bản. Bản trước, nguyên văn: "…vì người đọc là người phát triển, và ghi "Bản phát triển" dưới tên và phiên bản ở trang Cập nhật & hỗ trợ; chỉ bản Debug…"; "biểu tượng và dòng "Bản phát triển" đã phân biệt"; ở "Vì sao": "Không ghi "Release": đặt cạnh "Bản phát triển" thì đọc thành hai từ đối nhau (phát triển / phát hành)."

- 28/11/2026 (cùng D6): bằng chứng bản phát hành. Bản trước, nguyên văn: "Bằng chứng là chữ ký Developer ID."

- 29/11/2026 (người bảo trì giao agent điều phối quyết định màu): Son dùng thêm cho phong bao lì xì trong hình trang trí theo mùa của website; màu Vàng mai mới chỉ cho hình trang trí theo mùa (`docs/internal/Brand.md`). Bản trước: "Màu Son chỉ dùng trong biểu tượng".

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Biểu tượng là chữ "ấ" màu Giấy trên nền Mực, riêng dấu sắc màu Son. Logo chữ "Dấu" dùng phông Be Vietnam Pro, một màu. Màu Son dùng trong biểu tượng và, ở hình trang trí theo mùa của website, cho phong bao lì xì (`docs/internal/Brand.md`, bảng màu); app vẫn dùng phông và màu hệ thống (D9 (Giao diện)).
> - **Biểu tượng theo loại bản** (các loại bản ở D7 (Cập nhật và loại bản dựng)):
>   - Biểu tượng chuẩn chỉ có ở bản phát hành, chọn bằng một cờ build mà chỉ quy trình phát hành trên CI đặt. Mặc định, tức mọi bản phát triển (Debug, Release tự dựng, bản người khác build), dùng biểu tượng **bản phát triển**.
>   - Biểu tượng bản phát triển giữ chữ "ấ", đổi nền và có thêm một dấu hiệu bằng hình, để vẫn nhận ra khi macOS bỏ màu (kiểu Trong suốt, Phủ màu của Icon Composer). Biểu tượng đó có **nền Chì, dải chéo màu Hổ phách ở góc dưới phải**. Biểu tượng không có chữ, không dùng Son cho dải và không đảo màu.
>   - Kênh Beta dùng biểu tượng chuẩn. Số hiển thị không có chữ beta (D7). Bản phát hành ghi số build (`CFBundleVersion`) trong ngoặc ("Dấu 1.3.0 (6520)") ở trang Cập nhật & hỗ trợ và thanh bên, như bảng About chuẩn của AppKit (`orderFrontStandardAboutPanel`) và khớp cách cửa sổ của Sparkle ghi khi hai bản cùng số hiển thị. Hàng "Kênh phát hành" cho biết bản là beta hay chính thức; điều đó không ghi cạnh số phiên bản.
>   - Báo lỗi điền sẵn (D8 (Không telemetry)) ghi cả số build và commit ("Dấu 1.3.0 (6520, a1b2c3d)"), vì từ số build không biết được bản dựng từ commit nào.
>   - Debug và Release không có hai biểu tượng riêng. Bản phát triển ghi commit thay cho số build ("Dấu 1.0.0 (a1b2c3d)"), vì người đọc là người phát triển. Trang Cập nhật & hỗ trợ không có dòng ghi loại bản. Chỉ bản Debug ghi thêm "Debug" trong ngoặc cùng commit ("Dấu 1.0.0 (a1b2c3d, Debug)"), cả cho bộ gõ đã cài; bản Release không ghi cấu hình. `scripts/dev/dau-version.sh` in commit và cấu hình (Debug hay Release) của từng bản đã cài.
>   - Bundle ID không đổi theo loại bản (D37 (Cài bộ gõ)).
>   - Tên cũng không đổi: bản phát triển vẫn là "Dấu" (tên app, tên nguồn "Dấu – Tiếng Việt"). Biểu tượng và commit trong ngoặc đã đủ phân biệt. Đổi tên nguồn giữa hai lần cài có thể vướng bộ đệm TIS (D37).
>
> **Vì sao:**
>
> - Biểu tượng chỉ trả lời câu "đây có phải bản phát hành không". Bằng chứng là DMG tải từ GitHub Releases có SHA-256 khớp trang tải về, và từ khi chuyển sang Developer ID (D6 (Phát hành)) là chữ ký Developer ID đã notarize. App chủ kiểm chữ ký của bộ gõ (D37).
> - Dấu hiệu là dải góc chứ không phải nền sọc, vì nền sọc mất ở 16–32 pt và ở kiểu Trong suốt. Biểu tượng không có chữ vì ở 16–32 pt chữ không đọc được. Biểu tượng không đảo màu vì dễ nhầm với kiểu Tối của biểu tượng chuẩn.
> - Kênh Beta dùng biểu tượng chuẩn vì người dùng Beta là người dùng thật. Đổi biểu tượng mỗi lần đổi kênh chỉ gây rối.
> - Bản phát hành ghi số build trong ngoặc vì người dùng không đọc được commit. Số build tăng dần nên so được bản nào mới hơn và trùng chữ với cửa sổ cập nhật: khi bản mới và bản đang chạy cùng số hiển thị, Sparkle tự ghi số build sau cả hai (`SPUStandardVersionDisplay`, Sparkle 2.10.1). Bản phát triển giữ commit vì người đọc cần biết bản dựng từ đâu.
> - Không có dòng "Bản phát triển", vì người thấy bản phát triển là người phát triển. Biểu tượng cùng commit trong ngoặc đã cho biết loại bản. Bản Release không ghi "Release" vì đó là trạng thái bình thường. Debug là ngoại lệ (log mỗi phím, `get-task-allow`, D8) nên mới cần ghi.
> - Hình trang trí theo mùa của website dùng Son cho phong bao lì xì và một màu mới, Vàng mai, cho hoa mai, vì chủ đề Tết cần hai màu quen thuộc đó để người đọc nhận ra ngay. Ngoại lệ chỉ nằm trong hình minh hoạ của dải trên thẻ ủng hộ, không bao giờ làm chữ, nút hay nền, và không dùng Hổ phách. Chủ dự án giao quyết định màu này cho phiên chính ngày 29/11/2026.
>
> **Xem thêm:** màu và artboard ở [`docs/internal/Brand.md`](../Brand.md).


### D26. Gõ đúp phím dấu

- Tên cũ: "Sau khi gõ đúp phím dấu".
- 29/10/2026: luật gốc, ngoại lệ "ooo" ("(29/10/2026)"); "Hệ quả đã chấp nhận (29/10/2026)": "password" → "pasword".
- 05/11/2026: "Giới hạn đã biết (người dùng chốt 05/11/2026, từ so sánh với ca thử của bộ gõ khác, `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9)".
- 05/11/2026: ngoại lệ chữ ư từ một phím w đứng riêng ("05/11/2026, người dùng giao phiên chính chọn sau khi phản biện").
- 12/11/2026: Backspace xoá chữ của phím gõ đúp thì mở khoá (agent điều phối chốt theo uỷ quyền của người bảo trì, sau một lần kiểm tra độc lập). Cách nói cũ: "Khoá này giữ nguyên tới hết từ, kể cả sau Backspace ("tesst" ⌫ s → "tess")."; mục lục: "Gõ đúp bỏ dấu và khoá phím dấu tới hết từ." Lý do: chữ của phím gõ đúp đã bị xoá thì không còn dấu hiệu người gõ chọn chữ gốc, nên "tiếng Việt thắng" của D4 áp dụng lại; người lỡ gõ đúp phím dấu rồi ⌫ gõ lại dấu không ra chữ muốn ("carr⌫r" ra "car"); OpenKey, XKey (`testTelex_UndoBackspaceRetype_ToneMark`, `_DD`), bamboo-core (`TestProcessRefresh2`) và gonhanh (`bug7_backspace_resets_stroke_reverted`) cũng mở khoá như vậy; uvie-rs (`backspace_after_tone_cancel`) cũng bỏ trạng thái gõ đúp khi ⌫ nhưng xoá theo phím ("ass⌫" → "á"), nên ca đó vẫn khác Dấu theo D32. Số đo từ mô phỏng người gõ (`docs/internal/research/EditingTypedText.md` mục 4, phương án d). Cùng thay đổi: D20 "Từ hệ thống vừa sửa" đổi "từ người gõ đã bỏ dấu bằng gõ đúp" thành "từ kết thúc lúc còn hiện chữ của phím gõ đúp"; D33 bỏ câu so sánh "như khoá gõ đúp của D26".

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Sau khi người gõ gõ đúp phím dấu để giữ chữ gốc (chuẩn Telex, D4 (Từ nước ngoài)), các phím dấu tiếp theo trong cùng từ được chèn nguyên như chữ cái. Khoá này kéo dài tới khi kết thúc từ (ranh giới theo D4) hoặc tới khi Backspace xoá chữ của phím gõ đúp ("carr" → "car", "carrs" → "cars"). Luật này khớp với ví dụ ở D20 (Thêm dấu cho từ đã gõ).
>
> - Gõ đúp phím biến đổi ("aaa" → "aa", "ddd" → "dd", "ww" → "w") và gõ đúp ở VNI ("a11" → "a1") theo cùng luật.
> - **Backspace:** khi chữ của phím gõ đúp còn trên màn hình, khoá giữ nguyên ("tesst" ⌫ s → "tess"). Khi Backspace xoá chữ đó, khoá mở và phím sau lại đặt dấu và biến đổi như thường ("carr" ⌫ r → "cả", "nhaamff" ⌫ f → "nhầm", "aaa" ⌫ a → "â", VNI "a11" ⌫ 1 → "á"). Chính lần Backspace đó cho kết quả như khi còn khoá.
> - Khoá không sang từ sau ("tesst" ⌫ s, dấu cách, "cas" → "tess cá").
> - "ooo" là ngoại lệ: "ooo" → "oo" nhưng **không** khoá phím dấu sau đó, để gõ được "xoong", "boong", "xoòng" ("xooongf" → "xoòng").
>
> - Chữ ư từ một phím w đứng riêng (D23 (w → qu chỉ ở VNI)) là một ngoại lệ khác. Khi sau chữ ư đó đã có nguyên âm khác, phím w sau không bỏ móc của nó ("ww" → "w" vẫn theo D26). Phím w đó là chữ cái. Khi kết thúc từ thì D4 khôi phục ("Warwick", "waxwing" giữ nguyên).
>
> - Từ tiếng Anh có chữ cái lặp trùng phím dấu thanh mất một chữ nếu gõ bình thường ("password" → "pasword", "coffee" → "cofee"). Muốn giữ thì gõ chữ đó 3 lần ("passsword", "cofffee").
> - Từ tiếng Anh có chữ cái lặp trùng phím dấu thanh hoặc phím biến đổi mất cả dấu lẫn một chữ ("worry" → "ưory", "express" → "êps", "versus" → "veus"). Dấu giữ nguyên hành vi này; người dùng gõ tiếng Anh bằng U.S. (D2 (Chuyển Việt/Anh)).
> - Khi Backspace lùi qua chữ của phím gõ đúp rồi gõ lại, từ thành chữ Việt ("tesst" ⌫⌫ "st" → "tét", "passs" ⌫⌫ "ssword" → "pasword"). Muốn giữ chữ gốc thì gõ đúp lại ("tesst" ⌫⌫ "sst" → "test").
> - "carr" ⌫ r ⌫ r ra "cr", vì Backspace trên "cả" bỏ cả chữ "ả" (D32 (Backspace)).
>
> **Vì sao:**
>
> - Phương án khôi phục theo phím gốc thay vì chữ hiển thị đã được cân nhắc. Với phương án đó, gõ "password" tự nhiên được, nhưng các từ vừa là tiếng Anh vừa là âm tiết hợp lệ có phím dấu thanh giữa từ (test, best, list, most, post) không còn cách nào gõ ở chế độ Tiếng Việt. Phương án bị loại vì mọi từ phải gõ được.
> - Với chữ ư, cách áp D26 đã bị loại, vì "Warwick" → "Waick", "waxwing" → "waing" và chữ mất không khôi phục được.
> - Backspace mở khoá vì khoá là dấu hiệu người gõ chọn chữ gốc. Dấu hiệu đó là chữ của phím gõ đúp trên màn hình. Xoá chữ đó thì không còn dấu hiệu, nên "tiếng Việt thắng" của D4 áp dụng lại. Người lỡ gõ đúp phím dấu thường xoá đúng chữ thừa rồi gõ lại dấu; khi khoá còn giữ qua Backspace, cách sửa đó không ra chữ muốn. OpenKey, XKey, bamboo-core và gonhanh cũng mở khoá như vậy.
>
> **Xem thêm:** ca thử của bộ gõ khác ở [`docs/internal/research/external-test-inputs/README.md`](../research/external-test-inputs/README.md) mục 1; mô phỏng người gõ sửa chữ ở [`docs/internal/research/EditingTypedText.md`](../research/EditingTypedText.md) mục 4.

- 17/12/2026 (người bảo trì chốt, cùng thay đổi ở D4): bỏ "worry" → "ưory" và "express" → "êps" khỏi hệ quả đã chấp nhận. Cách nói cũ: "Từ tiếng Anh có chữ cái lặp trùng phím dấu thanh hoặc phím biến đổi mất cả dấu lẫn một chữ ("worry" → "ưory", "express" → "êps", "versus" → "veus"). Dấu giữ nguyên hành vi này; người dùng gõ tiếng Anh bằng U.S. (D2)."

### D27. Không có phím gõ nhanh ơ, ư

- 29/10/2026: quyết định ghi ngày 29/10/2026.

### D28. Đặt dấu tự do

- 29/10/2026: luật khi bật và khi tắt ("(29/10/2026)").
- 05/11/2026: "Phím biến đổi khác loại (người dùng chốt 05/11/2026, từ so sánh với ca thử của bộ gõ khác, `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9)".
- 16/11/2026: tên cũ "Bỏ dấu tự do".

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - **Khi bật:** phím dấu thanh gõ ở bất kỳ đâu sau nguyên âm đầu cũng được, kể cả sau phụ âm cuối. Dấu thanh tự vào đúng nguyên âm và tự dời khi gõ thêm nguyên âm ("hof" + a → "hoà" kiểu mới).
>   - Phím d sau nguyên âm vẫn biến d đầu từ thành đ ("did" → "đi"); với từ trùng thì tiếng Việt thắng theo D4 (Từ nước ngoài).
>   - Phím biến đổi (aa, ee, oo, w, dd; VNI 6, 7, 8, 9) và phím dấu thanh tác dụng lên nguyên âm hay phụ âm phù hợp trong từ, không cần đứng sát ("tuongw" → "tương"; VNI "duo7c59" → "được").
> - **Khi tắt:** phím dấu thanh chỉ có tác dụng khi gõ ngay sau nguyên âm. Dấu đã đặt vẫn tự dời khi gõ thêm nguyên âm ("hof" + a → "hoà"). Phím biến đổi nguyên âm (w, aa, ee, oo; VNI 6, 7, 8) vẫn tác dụng từ xa ("tuongw" → "tương"). d chỉ thành đ khi hai d liền nhau ("did" giữ "did").
> - **Phím biến đổi khác loại:** gõ phím biến đổi lên nguyên âm đã có dấu phụ khác thì đổi sang dấu mới, kể cả trên cụm hai nguyên âm ("aaw" → "ă", "owo" → "ô", "ươ" + o → "uô", "cuoiwo" → "cuôi").


### D29. Telex đơn giản

- 29/10/2026: "(29/10/2026, theo Simple Telex 1 của OpenKey — xem `docs/internal/research/OpenKeyNotes.md` 3.5)".

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - w chỉ biến đổi khi trong từ có a, o, u để nhận dấu trăng hoặc móc. Theo D28 (Đặt dấu tự do), w không cần đứng sát ("tuongw" → "tương"). Nếu trong từ không có các nguyên âm đó thì w là chữ w và không thành ư, nên "web", "www" gõ thoải mái.
> - Telex đơn giản không có `[ ]` (như D27 (Không có phím gõ nhanh ơ, ư)).
> - Telex đơn giản không có gõ tắt w → qu (D23 (w → qu chỉ ở VNI)).
>
> **Xem thêm:** Simple Telex 1 của OpenKey ở [`docs/internal/research/OpenKeyNotes.md`](../research/OpenKeyNotes.md) mục 2.5.


### D30. Kiểm tra chính tả

- 29/10/2026: luật gốc ("(29/10/2026)").
- 05/11/2026: "Dấu thanh trên vần tắc (05/11/2026, người dùng giao phiên chính chọn sau khi phản biện; `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9)".

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Trong lúc gõ, engine chỉ xét từ có còn là **tiền tố** của một âm tiết hợp lệ hay không. Vì vậy "viêt", "hoc", "tră" vẫn biến đổi tiếp ("vieetj" → "việt", "hocj" → "học", "trawngf" → "trằng"). Quy tắc đầy đủ của D31 (Âm tiết tiếng Việt hợp lệ) chỉ áp khi kết thúc từ.
> - Sau Backspace (D32 (Backspace)), trạng thái sai chính tả tính lại từ chữ còn hiển thị.
>
> - **Dấu thanh trên vần tắc:** "tiền tố hợp lệ" chỉ xét chữ cái của âm tiết, còn dấu thanh chỉ được kiểm theo D31 khi kết thúc từ. Vì vậy huyền, hỏi, ngã trên vần có âm cuối p, t, c, ch vẫn được nhận giữa từ ("hoc" + f hiện "hòc"). Khi kết thúc từ, D4 (Từ nước ngoài) khôi phục từ đó ("metric", "catr" giữ nguyên).
>
> **Vì sao:** engine nhận dấu thanh trên vần tắc giữa từ để người gõ vẫn sửa được dấu bằng phím dấu thanh khác ("hocfj" → "học", "matfs" → "mát") và vẫn đặt dấu tự do được (D28 (Đặt dấu tự do), "cafts" → "cát"). Phương án chèn nguyên phím đó như chữ cái đã bị loại, vì nó làm hỏng cả ba cách gõ trên.


### D31. Âm tiết tiếng Việt hợp lệ

- 29/10/2026: định nghĩa gốc ("(29/10/2026)").
- 29/10/2026: "Nới cho địa danh (29/10/2026, phương án d)"; đo trên 428 từ tiếng Anh; vần "ăk" chỉ nhận khi ă đã có trước k ("(29/10/2026)").
- 05/11/2026: "Bổ sung (người dùng chốt 05/11/2026, từ so sánh với ca thử của bộ gõ khác, `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9)": phím dấu sau "qu", "qui" không hợp lệ, b, m, p, v với âm đệm o, u, vần "oao" và "uêu".
- 10/11/2026: chữ ă, â (có hoặc không có dấu thanh) và đ đứng một mình giữ nguyên khi kết thúc từ, hoa hay thường như nhau; tham chiếu Telex của Apple. Bản trước: "ă, â không đứng cuối âm tiết (\"aw\" khôi phục thành \"aw\")"; chữ đ đứng một mình cũng bị trả về "dd".

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Định nghĩa này dùng cho D4 (Từ nước ngoài), D20 (Thêm dấu cho từ đã gõ), D21 (Gõ tắt phụ âm) và D30 (Kiểm tra chính tả), theo chính tả chuẩn.
>
> - Các chữ c, k, q, g, gh, ng, ngh phân bố theo các quy tắc sau.
>   - gh và ngh chỉ đứng trước i, e, ê.
>   - c, g, ng không đứng trước i, e, ê, y.
>   - k đứng trước i, e, ê, y. Theo luật nới cho địa danh bên dưới thì k đứng trước mọi nguyên âm.
>   - c không đứng trước oa, oă, oe, uy, uê, uâ, vì chính tả viết qu.
>   - q luôn đi với u.
> - iê không đứng đầu âm tiết, mà viết là yê (yên, yêu). yê sau phụ âm chỉ có trong uyê (khuyên, tuyết).
> - Vần phải thuộc bảng vần hợp lệ do Dấu tự lập theo chính tả, không chép bảng của OpenKey. Bảng vần có "oao" (ngoao, ngoáo) và "uêu" (nguều).
> - Vần kết thúc bằng p, t, c, ch chỉ mang sắc hoặc nặng. Vần đó không có dấu thanh là không hợp lệ. Vì vậy "bak" với gõ tắt phụ âm vẫn giữ nguyên "bak".
>
> - **Chữ cái đứng một mình:** một từ chỉ gồm đúng một chữ ă hoặc â (có hoặc không có dấu thanh) hoặc một chữ đ, được giữ khi kết thúc từ, hoa hay thường như nhau (`aw` → "ă", `aa` → "â", `dd` → "đ", `aas` → "ấ", `AA` → "Â", `DD/c` → "Đ/c"). Muốn giữ chữ gốc thì gõ đúp phím (D26 (Gõ đúp phím dấu): `aaa` → "aa", `ddd` → "dd"). Từ dài hơn một chữ không đổi. Với D20, chữ "a" hoặc "d" có sẵn sát con trỏ rồi gõ `a`, `w` hoặc `d` cũng là từ một chữ, nên ra "â", "ă", "đ".
> - Phím dấu gõ ngay sau "qu" được nhận như sau "gi" ("qusa" → "quá"). "qui" vẫn không hợp lệ; theo chính tả chuẩn chỉ có "quy".
> - b, m, p, v đi với âm đệm o, u là hợp lệ (buýt, boa, voan). Vì vậy "more" → "moẻ" theo D4. Người gõ gõ đúp để giữ chữ gốc.
> - **Nới cho địa danh:** k được đứng trước mọi nguyên âm (Kon Tum, Bắc Kạn, Kơ Tu), "kr" được làm phụ âm đầu (Krông Pắc) và k được làm âm cuối **chỉ sau ă**, với cùng ràng buộc dấu như c (Đắk Lắk). Dấu không dùng danh sách ngoại lệ, cùng tinh thần với D4.
>
> - Với chữ cái đứng một mình, "AA", "DD", "aw", "dd" gõ hai phím ra "Â", "Đ", "ă", "đ". Muốn chữ gốc thì gõ đúp.
> - Với luật nới cho địa danh, trên 428 từ tiếng Anh có 6 từ đổi (karma → kẩm, Kansas → Kâns, Kris → Krí, hawks → hắk, gawks → gắk, awkward → akward).
>
> **Vì sao:**
>
> - Chữ cái đứng một mình được giữ vì người viết bảng chữ cái hay người dạy tiếng Việt gõ từng mặt chữ ("a, ă, â… d, đ") và chữ viết tắt "Đ/c", "Đ." bắt đầu bằng một chữ đ đứng riêng. Trước đó ba chữ này bị D4 trả về phím gốc. Không có cách gõ nào ngoài việc tắt tự khôi phục. Telex của Apple giữ các chữ này, kể cả chữ hoa.
> - Với địa danh, phương án cho k làm âm cuối ở mọi vần đã bị loại, vì nó làm hỏng 19 từ (ask → ák, task, desk, mask…).
> - "ăk" chỉ được nhận khi ă có trước k, vì cho "ak" là tiền tố hợp lệ sẽ làm "asks", "tasks", "masks" mất một chữ s (D26).
> - Phương án cho "qui" là hợp lệ đã bị loại, vì khi đó "quits" → "quít", "quips" → "quíp".
>
> **Xem thêm:** ba điểm "qu", âm đệm sau b, m, p, v và hai vần "oao", "uêu" lấy từ ca thử của bộ gõ khác ([`docs/internal/research/external-test-inputs/README.md`](../research/external-test-inputs/README.md) mục 2.2).

- 17/12/2026 (theo thay đổi D4 cùng ngày): "6 trên 428" thành "5 trên 428", vì "Kansas" nay khôi phục nguyên chữ thay vì ra "Kâns".

### D32. Backspace

- 29/10/2026: luật gốc ("(29/10/2026)").
- 05/11/2026: "quá" ⌫ → "qu" ("(05/11/2026)").
- 30/11/2026 (người bảo trì chốt): ⌫ bỏ chữ cuối cùng mọi dấu trên chữ đó, dấu thanh ở chữ khác giữ nguyên chỗ, và ở chế độ thay tại chỗ ⌫ luôn đi thẳng tới app. Cách nói cũ: "Backspace bỏ chữ cuối đang hiển thị khỏi bộ đệm và đặt lại dấu theo vần còn lại ("hoà" ⌫ → "hò")."; ý "Khi chỉ còn lại "qu" thì không còn vần để đặt dấu ("quá" ⌫ → "qu")."; mục lục: "Backspace bỏ chữ cuối đang hiện và đặt lại dấu."; Vì sao: "để tránh hai bộ đệm lệch nhau như ở OpenKey." Lý do: phép so bốn cách xử lý ⌫ trên mọi âm tiết ([`BackspacePolicy.md`](../research/BackspacePolicy.md)). Với luật cũ, ⌫ trong từ đang gõ khác ⌫ của app trên cùng chữ ở 675 âm tiết, thói quen xoá tới chữ sai rồi gõ lại hỏng ở thêm 5.200 trên 12.975 ca lỡ phím dấu, và xoá hết 12.975 từ có dấu cần 5.635 lần thay chữ. Luật cũ chỉ hơn ở lỗi nhầm nguyên âm cuối (trung bình 2,39 so với 2,52 phím). Ở kiểu đặt dấu cũ, phần còn lại không được đặt lại dấu, để ⌫ luôn đi thẳng.

- 17/12/2026 (người bảo trì chốt, cùng thay đổi ở D20): thêm ngoại lệ chữ đã nhớ của từ D4 vừa khôi phục sau gõ đúp.

### D33. Độ dài từ

- 29/10/2026: luật gốc ("(29/10/2026)").
- 05/11/2026: xoá hết từ bằng Backspace thì hết trạng thái đi thẳng ("người dùng chốt 05/11/2026, E9 của `docs/research/EXTERNAL-TEST-INPUTS.md`").
- 12/11/2026 (theo D26): bỏ "như khoá gõ đúp của D26 (Gõ đúp phím dấu)" sau câu trên, vì khoá D26 nay mở khi ⌫ xoá chữ của phím gõ đúp, không phải khi xoá hết từ.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Khi công tắc "Tự khôi phục từ không phải tiếng Việt" tắt, engine chỉ ngừng biến đổi mà không khôi phục, đúng với ý nghĩa của công tắc ở D30 (Kiểm tra chính tả).
> - Xoá hết từ bằng Backspace thì trạng thái chèn nguyên chấm dứt ("permission" + 10 ⌫ + "vieetj" → "việt").


### D34. Chữ hoa với phím biến đổi

- 29/10/2026: quyết định ghi ngày 29/10/2026.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Phím biến đổi và phím dấu thanh không đổi kiểu hoa của chữ. Chữ viết hoa hay thường theo chữ cái gõ đầu tiên ("dD" → "đ", "Dd" → "Đ", "aA" → "â").


### D35. "uơ" và "ươ"

- 29/10/2026: luật gốc ("(29/10/2026)").
- 05/11/2026: "Thứ tự u + móc + o (05/11/2026, người dùng giao phiên chính chọn sau khi phản biện) … trước đây VNI 'thu7o3' bị khôi phục thành phím gốc."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Móc trên cặp u-o (Telex "uow"/"uwo", VNI "uo7") cho "uơ" khi cặp đứng cuối từ ("huơ", "thuở") và tự thành "ươ" khi gõ thêm chữ sau ("uown" → "ươn", "nguwowif" → "người").
>
> - **Thứ tự u + móc + o:** Telex "uwo" và VNI "u7o" theo cùng luật ("uwo␣" → "uơ␣", "thuwor" → "thuở", VNI "thu7o3" → "thuở"; "nguwoif" → "người").
> - Phím móc gõ thêm trên cặp đó thêm móc cho u ("nguwowif", VNI "ngu7o72i" → "người"), chứ không bỏ móc theo D26 (Gõ đúp phím dấu).
>
> **Hệ quả đã chấp nhận:** "thu7o73␣" và "thuwowr␣" giữa từ thành "thưở", không phải vần hợp lệ, nên khi kết thúc từ D4 (Từ nước ngoài) khôi phục phím đã gõ.


### D36. VNI: chữ số thành dấu

- 29/10/2026: quyết định ghi ngày 29/10/2026.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Với VNI, chữ số sau âm tiết hợp lệ thành dấu ("U23" → "Ủ", "A4" → "Ã", "lan2" → "làn"), cùng luật tiếng Việt thắng (D4 (Từ nước ngoài)).
>
> - Muốn giữ chữ số thì gõ đúp ("U223" → "U23", D26 (Gõ đúp phím dấu)).


### D37. Cài bộ gõ

- Tên cũ: "Cài đặt bộ gõ (M5, 30/10/2026)".
- 30/10/2026: app chủ không chạy sandbox; định danh không đổi giữa các bản; bản trước về đăng xuất: "Lần cài đầu có thể phải đăng xuất một lần để nguồn nhập liệu xuất hiện: onboarding phát hiện và hướng dẫn."
- 02/11/2026: kiểm chữ ký và Team ID của bộ gõ, banner "Cài lại" ("người dùng duyệt 02/11/2026").
- 04/11/2026: "Bật lần đầu không cần đăng xuất (người dùng chốt 04/11/2026)". "Lý do (đo bằng bản thử rồi bằng Dấu thật 04/11/2026, macOS 27.2, tài khoản đã từng cài Dấu; `docs/research/M5-INSTALL.md` mục 0 (b)9, (b)10 và 8.1b vòng E): danh sách '+' và việc dựng hộp thoại đọc bộ đệm của System Settings, bộ đệm không làm mới khi có nguồn mới đăng ký (trước đây chỉ đăng xuất mới làm mới) …"
- 05/11/2026: một app vẫn không chọn được Dấu thì hướng dẫn đăng xuất rồi đăng nhập lại ("người dùng chốt 05/11/2026"). "Lý do (đo bằng Dấu thật 05/11/2026, `docs/research/M5-INSTALL.md` (b)12)".
- 05/11/2026: "Nâng cấp lúc mở app × kiểm chữ ký (người dùng chốt 05/11/2026, từ kiểm toán M5)".
- 09/11/2026: câu "Chưa làm cho gỡ cài đặt: bộ đệm còn nhớ bộ gõ đã gỡ" viết rõ là gỡ cài đặt chỉ xoá bộ đệm của System Settings (D16), bộ đệm của từng app thì chưa; luật không đổi.
- 10/11/2026: thêm "bản chủ" (bản trong Applications, nhận ra bằng mã băm chữ ký), chỉ bản chủ cài và thay bộ gõ, bộ gõ đã cài là bản nhúng của bản chủ. Bản trước: bản Dấu.app nào cũng cài được, và lúc mở app chỉ thay khi `CFBundleVersion` của bản nhúng lớn hơn. Cùng ngày, ý 05/11 đổi thành "Chữ ký sai thì không tự thay"; bản trước, nguyên văn: "Nâng cấp trước, kiểm chữ ký sau: khi bộ gõ đã cài vừa cũ hơn vừa có chữ ký sai, app nâng cấp trước; kiểm chữ ký và Team ID chạy sau khi nâng cấp xong, nên banner 'Cài lại' chỉ hiện khi bản đã cài sau đó vẫn sai." D19 thêm câu bộ gõ lùi theo bản chủ.
- 10/11/2026 (sau kiểm toán): trong onboarding, bộ gõ đã cài có chữ ký sai thì bước 2 yêu cầu "Cài lại" trước khi bật (trước đó "Bật Dấu" bật luôn bộ gõ đã cài, không kiểm chữ ký); hơn một bản Dấu.app trong cùng thư mục Applications thì trùng bản nào cũng là bản chủ (trước đó sổ không quy định).

- 11/11/2026: "Kiểm chữ ký" đổi từ so Team ID của bộ gõ với app chủ sang yêu cầu mã (chứng chỉ Apple, Team ID, định danh); thêm việc kiểm app chủ ở mục "Cài đặt Dấu…" và ý "Giới hạn" (chỉ phát hiện, không chặn). Bản trước: "app kiểm chữ ký và Team ID của bộ gõ đã cài; không khớp thì hiện banner 'Cài lại'." (rà soát bảo mật).

- 11/11/2026: thêm ý "Thay bộ gõ đã cài" (chép tạm rồi đổi chỗ cả khối, dừng bằng thông báo Darwin, không đụng tiến trình hệ thống, không đổi trạng thái bật) và hệ quả biểu tượng cũ tới khi đăng xuất: ghi điều mã đã làm mà sổ chưa nói (`docs/internal/research/InputMethodInstall.md` mục 3 và 6.2; agent điều phối chốt).
- 11/11/2026 (sổ viết lại): "Bật lần đầu không cần đăng xuất" đổi từ nhãn thành câu có điều kiện (macOS 27.2, tài khoản đã từng cài Dấu); các bước xoá bộ đệm (`com.apple.IntlDataCache.le*` trong mọi thư mục con của `DARWIN_USER_CACHE_DIR`) chỉ còn ở `docs/internal/Architecture.md`. Bỏ ngày khỏi "Vì sao" ("rà soát 11/11/2026", "`codesign -R`, 11/11/2026", "Apple DTS 6/2026"). Chuyển khỏi sổ, nguyên văn: "Đo 10/11/2026 (bản Debug, một máy, một lượt): bản do bộ cài chép trùng mã băm chữ ký với bản nhúng ở cả arm64 và x86_64, cả lần cài đầu lẫn lần thay. Chưa đo: bản ký Developer ID mang quarantine (M7 (Phát hành))."
- 16/11/2026: tên cũ "Cài đặt bộ gõ".

- 17/11/2026 (sau kiểm toán số đo; luật không đổi): ca Telegram ghi hai quan sát hợp lệ (menu, ⌃⌥Space). Bản trước, nguyên văn: "Telegram dựng bộ đệm lúc chưa có Dấu thì không chọn được Dấu, gõ vẫn ra bộ gõ khác."

- 28/11/2026 (cùng D6): thêm ý "Danh tính phát hành trước" để bản cập nhật đầu tiên ký Developer ID không hiện banner "Cài lại"; câu về banner nói rõ chỉ khi khác Team ID. Bản trước, nguyên văn: "Người chuyển từ bản phát triển sang bản phát hành (khác Team ID) thấy banner một lần."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - **Không đổi giữa các bản:** bundle ID, ID mode `….Dau.vi`, tên kết nối, tên file, tên tiến trình bộ gõ và ngôn ngữ của nguồn không đổi giữa các bản. Tên hiển thị và biểu tượng nguồn cũng nên giữ nguyên.
> - **Bật lần đầu:** khi người dùng bấm "Bật Dấu", app chép bộ gõ. Ngay trước khi đăng ký, app xoá bộ đệm danh sách nguồn đầu vào của System Settings và của từng app; thư mục nào không có quyền thì app bỏ qua và ghi nhật ký. App thoát System Settings nếu đang chạy, rồi xin macOS bật mục cha. Khi đó macOS mở System Settings và hỏi "Allow “Dấu” to enable “…”?". Trên macOS 27.2, ở tài khoản đã từng cài Dấu, các bước này cho bật mà không cần đăng xuất.
> - App chỉ tính là đã bật khi `com.apple.inputsources` › `AppleEnabledThirdPartyInputSources` có mục của Dấu, chứ không tin cờ enabled của TIS.
> - Sau khi đã bật, app quét lại một lượt. Bộ đệm nào vẫn không có bộ gõ của Dấu, vì dựng lại trong khoảng giữa lúc xoá và lúc đăng ký, thì app xoá rồi đăng ký lại một lần.
> - Gỡ cài đặt chỉ xoá bộ đệm của System Settings (D16 (Bảo trì và gỡ cài đặt)). Bộ đệm riêng của từng app vẫn nhớ bộ gõ đã gỡ. Hậu quả của việc đó chưa đo.
> - **Đường lui:** hành vi bộ đệm của System Settings và của từng app không có tài liệu Apple. Bản macOS sau có thể khác. Nếu đọc lại không thấy mục của Dấu, app hướng dẫn người dùng tự thêm bằng "+". Nếu "+" không có Dấu thì người dùng đăng xuất một lần (Apple DTS).
> - **Một app vẫn không chọn được Dấu** khi bộ đệm riêng của nó không xoá được, như ở các thư mục hệ thống bảo vệ. Khi đó Dấu hướng dẫn đăng xuất rồi đăng nhập lại một lần, ở màn "Đã bật" của onboarding, ở sheet Báo lỗi và ở phần Hỏi đáp của trang tải về.
>
> - **Bản chủ:** Dấu.app nằm trực tiếp trong `/Applications` là bản chủ của bộ gõ đã cài. Dấu.app ở đây là bản app mang bundle ID của Dấu, tìm theo bundle ID chứ không theo tên file. Liên kết tượng trưng không tính. Nếu `/Applications` không có Dấu.app thì bản nằm trực tiếp trong `~/Applications` là bản chủ. Một bản Dấu đang chạy là bản chủ khi mã băm chữ ký (cdhash) của nó trùng với bản đó, bất kể nó đang chạy từ đường dẫn nào. Nếu thư mục đó có hơn một bản Dấu.app thì trùng với bản nào trong số đó cũng là bản chủ.
> - **Chỉ bản chủ cài và thay bộ gõ:** bản không phải bản chủ (chạy từ ảnh đĩa, Downloads, thư mục build) không chép, không thay, không cài lại và không kiểm chữ ký bộ gõ đã cài. Khi bộ gõ chưa cài, bản đó hướng dẫn chuyển Dấu vào thư mục Applications rồi mở lại. Cài đặt, bật lại và gỡ cài đặt vẫn dùng được.
> - **Bộ gõ đã cài là bản nhúng của bản chủ:** mỗi lần mở, bản chủ so mã băm chữ ký của bộ gõ đã cài với bản nhúng, ở mọi kiến trúc. Nếu khác nhau, bản chủ thay bộ gõ bằng bản nhúng mà không đổi trạng thái bật hay chọn. Bản chủ không so số phiên bản. Nếu bộ gõ chưa cài thì bản chủ không làm gì, vì lần cài đầu do người dùng bấm.
>
>   - App chép bản nhúng vào một thư mục tạm ẩn ngay trong thư mục đích, gỡ cờ quarantine, kiểm chữ ký bản tạm, rồi đổi chỗ cả khối trong một bước. App không ghi đè từng file lên bundle đang chạy.
>   - App dừng bộ gõ cũ bằng một thông báo Darwin. Bộ gõ chốt từ đang gõ rồi tự thoát và chỉ thoát khi bundle trên đĩa không còn là bản nó đã chạy. Nếu quá hạn mà bộ gõ còn chạy, app chủ dừng đúng tiến trình bộ gõ của Dấu. macOS chạy bản mới ở phím kế tiếp.
>   - App không dừng tiến trình hệ thống nào (`imklaunchagent`, `TextInputMenuAgent`…). App đăng ký lại bộ gõ và không đổi trạng thái bật hay chọn.
>   - Lần thay diễn ra khi bản chủ vừa mở, nên lúc đó người dùng không gõ ở app khác (D7 (Cập nhật và loại bản dựng)).
> - **Kiểm chữ ký:** mỗi lần mở app và mỗi lần app lên trước, app kiểm chữ ký của bộ gõ đã cài theo một yêu cầu mã (code requirement). Yêu cầu đó gồm chữ ký hợp lệ ở mọi kiến trúc, chứng chỉ do Apple cấp, chứng chỉ lá thuộc Team ID của app chủ và định danh là bundle ID của bộ gõ. App chủ không có Team ID thì không bản nào đạt. Không đạt thì app hiện banner "Cài lại". Bản tạm lúc cài và thay cũng được kiểm theo yêu cầu đó.
>   - Mục "Cài đặt Dấu…" của bộ gõ cũng kiểm app chủ trước khi mở, theo bundle ID app chủ và cùng Team ID với bộ gõ. Bản nào đọc được mà không đạt thì không được mở.
>   - **Giới hạn:** kiểm chữ ký chỉ phát hiện, không chặn. Mọi tiến trình của người dùng ghi được `~/Library/Input Methods`. Bản thay thế giữ trạng thái đã bật của Dấu nên macOS không hỏi lại. Bản thay thế nhận phím tới lúc người dùng mở app chủ. Cách chặn là cài bộ gõ vào thư mục chỉ quản trị viên ghi được. Dấu chỉ cài cho từng tài khoản (`~/Library/Input Methods`) nên chấp nhận giới hạn này; việc cài cho cả máy để sau, khi có người dùng cần.
> - **Danh tính phát hành trước:** khi app chủ mang Team ID khác `M58DANM3ZP` (sau khi chuyển sang Developer ID, D6 (Phát hành)), bản chủ coi bộ gõ có chữ ký hợp lệ của Personal Team `M58DANM3ZP` là bản cũ của chính nó. Bản chủ thay bộ gõ đó bằng bản nhúng mà không hiện banner, như khi cùng Team ID. Ngoài ngoại lệ này, mọi Team ID khác vẫn theo ý dưới.
> - **Chữ ký sai thì không tự thay:** khi bộ gõ đã cài có chữ ký sai hoặc khác Team ID, app không tự thay, kể cả khi nó khác bản nhúng. Banner "Cài lại" hiện ra và người dùng bấm. Trong onboarding (D14 (Onboarding)), bước 2 hiện màn lỗi cài với nút "Cài lại" thay cho "Bật Dấu". Cài lại xong mới bật. Bản chủ không bật một bộ gõ có chữ ký sai (bản không phải bản chủ không kiểm chữ ký).
>
> **Hệ quả đã chấp nhận:** nếu một bản đổi biểu tượng, macOS còn hiện biểu tượng cũ tới khi đăng xuất, vì Dấu không dừng tiến trình hệ thống giữ ảnh đó (đã đo, `docs/internal/research/InputMethodInstall.md` mục 6). Tên nguồn chưa đo, nên mọi bản giữ cùng tên (D25). Nên giữ cả biểu tượng lẫn tên không đổi.
>
> **Vì sao:**
>
> - App chủ không chạy sandbox vì app phải chép bộ gõ vào `~/Library/Input Methods`, nâng cấp tại chỗ và dừng tiến trình bộ gõ cũ. App có sandbox thì file chép ra luôn bị gắn cờ quarantine mà app không gỡ được. App không dừng được app khác (Apple DTS; không bộ gõ tham khảo nào làm vậy).
> - Các định danh không đổi giữa các bản vì đổi thì bộ đệm TIS lệch và người dùng phải đăng xuất.
> - Bật không cần đăng xuất nhờ xoá bộ đệm (đo bằng bản thử rồi bằng Dấu thật). Danh sách "+" và việc dựng hộp thoại đều đọc bộ đệm của System Settings. Bộ đệm không làm mới khi có nguồn mới đăng ký; nếu không xoá thì chỉ đăng xuất mới làm mới nó. Yêu cầu bật gửi lúc trang Keyboard đang mở sẵn bị bỏ qua mà không báo gì.
> - Mỗi app có sandbox cũng giữ bộ đệm riêng và dùng nguyên bộ đệm có sẵn kể cả khi mở lại app. Telegram dựng bộ đệm lúc chưa có Dấu thì không chọn được Dấu từ menu nhập liệu. Vòng ⌃⌥Space bỏ qua Dấu. Khi xoá bộ đệm trước khi đăng ký, app đang chạy dựng lại bộ đệm ở lần đăng ký và dùng được nguồn mới mà không cần mở lại (bản thử).
> - Đăng xuất là đường lui cho các app còn lại (đo bằng Dấu thật). Sau một lần đăng nhập mới, mỗi app có sandbox dựng lại bộ đệm của nó ở lần đầu đọc nguồn đầu vào; thoát rồi mở lại app thì không.
> - App thay cả khối chứ không ghi đè từng file, vì tiến trình cũ còn đang ánh xạ mã của nó. App không dừng `imklaunchagent`, vì dừng nó làm app đang gõ mất kết nối với mọi bộ gõ cho tới khi mở lại app đó. Bộ gõ chỉ thoát khi bundle đã đổi, vì ai cũng phát được thông báo Darwin và một yêu cầu không kèm thay đổi không được làm đứt từ đang gõ (D18 (Phòng thủ với IMK)).
> - App kiểm chữ ký vì tài khoản người dùng ghi được thư mục `~/Library/Input Methods`, nên bundle có thể bị thay. macOS có chặn bundle bị thay hay vẫn đưa phím cho nó thì chưa đo.
> - Yêu cầu mã thay cho việc so hai Team ID, vì hai bản ký ad-hoc đều không có Team ID nên từng "khớp" nhau. Mã khác của cùng team cũng từng đạt. Bộ gõ đã cài bằng bản phát triển (Personal Team) đạt yêu cầu mới (`codesign -R`). Chứng chỉ Developer ID của cùng team cũng thoả `anchor apple generic` và Team ID.
> - Chữ ký sai thì không tự thay, vì bộ gõ nhận mọi phím gõ và tự thay sẽ che dấu hiệu bundle bị can thiệp. Người chuyển từ bản phát triển sang bản phát hành khác Team ID thấy banner một lần. Ngoại lệ "Danh tính phát hành trước" có vì nếu không, mọi người dùng beta thấy banner "Cài lại" ngay sau bản cập nhật Sparkle đầu tiên ký Developer ID, dù bộ gõ đúng là của Dấu. Chỉ người giữ chứng chỉ của Personal Team `M58DANM3ZP` ký được bộ gõ đạt ngoại lệ này, nên nó không mở đường cho bundle của người khác. Onboarding theo cùng luật, vì nếu "Bật Dấu" bật luôn bộ gõ đã cài thì Dấu tự tay bật một bundle mà nó biết không phải của mình.
> - Khi có hơn một bản trong cùng thư mục, mỗi bản đều do người dùng đặt vào Applications, nên mở bản nào thì bộ gõ theo bản đó. App không thêm màn yêu cầu xoá bớt.
> - Cần có bản chủ vì nếu bản Dấu.app nào cũng cài và thay được bộ gõ và chỉ thay khi số build của bản nhúng lớn hơn, thì ba điều xảy ra. Mở một bản mới hơn từ ảnh đĩa sẽ làm bộ gõ khác bản app đã cài. Quay về bản trước (D19 (Quay về bản trước)) không lùi được bộ gõ. Bản phát triển cùng số build không bao giờ được thay.
> - Bản chủ so mã băm với bản trong Applications, không xét đường dẫn đang chạy, vì macOS có thể chạy app từ một đường dẫn ngẫu nhiên (App Translocation). Điều kiện của việc đó không được Apple công bố. Không có cách được hỗ trợ để nhận biết hay lấy đường dẫn gốc (Apple DTS, Developer Forums 724969).
>
> **Xem thêm:** [`docs/internal/research/InputMethodInstall.md`](../research/InputMethodInstall.md) (mục 6 nâng cấp; mục 1 và 3 số đo khi bật); cách mã làm ở [`docs/internal/Architecture.md`](../Architecture.md) mục "Cài, bật, thay, gỡ bộ gõ".

- 01/12/2026 (người bảo trì chốt): ý "Thay bộ gõ đã cài" nay quy định app chủ chạy bản mới ngay sau khi bản cũ thoát, khi bộ gõ cũ đang chạy lúc thay. Bản trước, nguyên văn: "macOS chạy bản mới ở phím kế tiếp." Lý do: tiến trình mới chỉ chạy khi có phím tới và cần khoảng một giây để sẵn sàng, nên các phím gõ trong khoảng đó đi thẳng vào app ở dạng thô mà Dấu không thấy. Khi chữ đứng trước là tiếng Việt, tính năng tự sửa chính tả của macOS còn đổi chữ thô thành từ khác ("vieetj" thành "viết"). Số đo (Safari 27.2) ở [`docs/internal/research/IMKCapabilities.md`](../research/IMKCapabilities.md) mục 4.5. App chủ gửi Apple event đầu tiên của riêng Dấu thay cho `aevt/oapp`, vì bộ gõ coi một `aevt/oapp` từ tiến trình khác là người dùng mở nó và sẽ mở app chủ rồi thoát.

- 10/12/2026 (người bảo trì chốt): tài khoản Apple Developer Program mang Team ID `M58DANM3ZP`, trùng Personal Team, nên bỏ ý "Danh tính phát hành trước" (mã `InputMethodSigningTeams` gỡ theo). Bản trước, nguyên văn: "khi app chủ mang Team ID khác `M58DANM3ZP` (sau khi chuyển sang Developer ID, D6), bản chủ coi bộ gõ có chữ ký hợp lệ của Personal Team `M58DANM3ZP` là bản cũ của chính nó và thay bằng bản nhúng mà không hiện banner. Ngoài ngoại lệ này, mọi Team ID khác theo ý dưới."

- 16/12/2026 (người bảo trì chốt): giữ cài cho từng tài khoản; thêm hệ quả đã chấp nhận về Secure Input. Lý do: đo trên Dấu thật 16/12/2026 (macOS 27.2), bản ở `/Library/Input Methods` do root sở hữu chọn lại được khi Secure Input bật, bản ở `~/Library` thì không (`docs/internal/research/InputMethodInstall.md` mục 10.9); cài cho cả máy cần quyền quản trị mỗi lần cài, cập nhật và gỡ, mà tài khoản thường (máy công ty) không có.

### D38. Chữ trên giao diện

- 04/11/2026: quyết định "người dùng chốt 04/11/2026"; bản đầu: chữ của Dấu chỉ tiếng Việt.
- 05/11/2026: tên "Thùng rác" đọc từ chuỗi của macOS ("người dùng chốt 05/11/2026, từ kiểm toán M5").
- 06/11/2026: chữ của Dấu theo ngôn ngữ giao diện của Dấu ("D41; sửa 06/11/2026, bản trước: chỉ tiếng Việt").

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Chữ của Dấu theo ngôn ngữ giao diện của Dấu (D41 (Ngôn ngữ giao diện)).
> - Mọi tên giao diện của macOS (System Settings, Keyboard, Input Sources, Allow, tên bàn phím…) hiện **đúng như macOS của người dùng đang hiện**, theo ngôn ngữ của macOS chứ không theo ngôn ngữ của app. Dấu lấy chữ từ chính chuỗi của hệ thống và không tự dịch. Trên máy tiếng Anh, đường dẫn hiện là "System Settings › Keyboard › Input Sources"; trên máy tiếng Việt là "Cài đặt hệ thống › Bàn phím › Nguồn đầu vào". Tên bàn phím theo cùng tinh thần đó.
> - Tên "Thùng rác" (Trash) trong các thông báo gỡ cài đặt cũng đọc từ chuỗi của macOS, không viết cứng. Nếu không đọc được thì Dấu dùng tên tiếng Anh.
> - Khi nói về khái niệm chung, câu tiếng Việt dùng thuật ngữ Apple tiếng Việt ("nguồn đầu vào", không phải "nguồn nhập liệu"), còn câu tiếng Anh dùng thuật ngữ Apple tiếng Anh ("input source").
>
> **Vì sao:** hướng dẫn chỉ đúng khi tên khớp với thứ người dùng thấy. macOS tiếng Việt gọi Input Sources là "Nguồn đầu vào" (đọc từ chuỗi của System Settings 27.2).


### D39. Ủng hộ dự án

- 04/11/2026: GitHub Sponsors ("người dùng chốt 04/11/2026"); chuyển khoản VietQR "thêm cùng ngày".

- 11/11/2026 (sổ viết lại): "Còn mở: có đặt liên kết trong app hay không" chuyển thành câu hỏi mở.

- 22/11/2026: thêm phần ghi nhận người ủng hộ ở bốn chỗ (mục "Người ủng hộ" trong app, phần Cảm ơn trên trang web, ghi chú phát hành, khoản chi công khai), cùng luật đồng ý nêu tên. Cùng ngày: nút "Ủng hộ…" ở trang Cập nhật & hỗ trợ, nên câu hỏi mở "Liên kết ủng hộ trong app" đã trả lời và bỏ khỏi sổ.

- 28/11/2026: tiền ủng hộ đến người làm Dấu theo tư cách cá nhân, một phần cho chi phí của Dấu; mục tiêu tài khoản Apple Developer ghi trạng thái, không ghi số tiền; VietQR mang sẵn số tiền và nội dung người ủng hộ chọn, sinh trên trình duyệt. Bản trước không nói tiền đến ai; mục lục ghi "Dấu nhận ủng hộ tự nguyện, vẫn miễn phí trọn vẹn và ghi công người ủng hộ khi họ đồng ý."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Dấu nhận ủng hộ tự nguyện qua GitHub Sponsors và qua chuyển khoản trong nước bằng mã VietQR cho người không có thẻ thanh toán quốc tế.
> - Ủng hộ không làm đổi chuyện Dấu miễn phí trọn vẹn (D6 (Phát hành)). Dấu không có bản trả phí, không khoá tính năng và không có quảng cáo.
> - **Tiền ủng hộ đến tay người làm Dấu,** với tư cách cá nhân, như lời cảm ơn cho công sức. Một phần dùng cho chi phí của Dấu, trước hết là tài khoản Apple Developer Program (99 USD/năm) để bản phát hành được ký Developer ID và notarize (D6). Trang web và app nói đúng điều này, không nói như thể tiền đến một nhóm hay một tổ chức.
>
> - **Người ủng hộ tự chọn số tiền.** Mã VietQR trên trang mang sẵn số tiền và nội dung người ủng hộ chọn, sinh ngay trên trình duyệt, không gọi dịch vụ ngoài (D45 (Trang web)). Không có số tiền gợi ý mặc định nào được chọn sẵn.
> - Trang tải về có liên kết "Ủng hộ dự án" ở chân trang.
> - Trang Cập nhật & hỗ trợ của app có hàng "Ủng hộ dự án" với nút "Ủng hộ…" mở mục Góp sức của trang web trong trình duyệt.
> - Người dùng mở tài khoản Sponsors của tổ chức `codefastlabs` và tài khoản ngân hàng nhận chuyển khoản. `codefastlabs` là tài khoản của chính người làm Dấu, nên tiền qua Sponsors cũng đến người làm Dấu. Người dùng lo phần thuế, pháp lý, vì đây là việc cần tài khoản.
>
>   - Trang Cập nhật & hỗ trợ của app có mục "Người ủng hộ" liệt kê tên. Danh sách đi kèm bản phát hành, như danh sách tương thích (D7 (Cập nhật và loại bản dựng)); app không tải danh sách qua mạng.
>
>   - Mục Góp sức của trang web ghi tiền ủng hộ đã dùng vào việc gì. Mục này chỉ ghi khoản đã chi thật (N5 (Chỉ hứa điều đã kiểm chứng)).
>
> - Dấu chỉ nêu tên khi người ủng hộ đồng ý. Người ủng hộ qua GitHub Sponsors để chế độ công khai thì được tính là đồng ý. Người chuyển khoản VietQR muốn được nêu tên thì ghi tên muốn hiện vào nội dung chuyển khoản; Dấu không bao giờ nêu tên chủ tài khoản ngân hàng.
>
> **Vì sao ghi công như vậy:** người ủng hộ cần thấy tên mình ở chỗ họ dùng hằng ngày và thấy tiền của họ đã làm ra việc gì. Dấu không biết ai đã ủng hộ, vì Dấu không có tài khoản người dùng và không gửi dữ liệu đi (D8 (Không telemetry), N2 (Bộ gõ không có quyền mạng)), nên cách ghi nhận là ghi công công khai có sự đồng ý, không phải đặc quyền cần xác minh qua mạng. Số tiền và bảng xếp hạng bị loại vì chúng lộ thông tin riêng và tạo áp lực. Tiền đến người làm Dấu theo tư cách cá nhân, nên trang phải nói thẳng như vậy để người ủng hộ biết tiền của mình đi đâu. Mục tiêu tài khoản Apple cho người ủng hộ thấy một việc cụ thể tiền của họ làm được. QR mang sẵn số tiền để người ủng hộ không phải gõ lại, còn việc không chọn sẵn số nào giữ cho ủng hộ là tự nguyện. Người dùng chốt ngày 22/11/2026; chủ dự án chốt phần tiền đến cá nhân, mục tiêu tài khoản Apple và QR tự chọn số tiền ngày 28/11/2026.


- 11/12/2026 (người bảo trì chốt): tài khoản Apple Developer Program đăng ký ngày 10/12/2026 bằng tiền riêng, không bằng tiền ủng hộ, nên trạng thái "đã đủ" đổi thành "đã đăng ký" và phần "đã chi" không ghi khoản này. Bản trước, nguyên văn: "**Mục tiêu tài khoản Apple:** mục Góp sức ghi mục tiêu này cùng trạng thái "đang gây quỹ" hay "đã đủ, đăng ký ngày …", không ghi số tiền. Khoản đã chi ghi ở phần "đã chi" như mọi khoản khác."

### D40. Chữ dựng sẵn và phím z

- Tên cũ: "Phím ra chữ có dấu dựng sẵn và phím z".
- 05/11/2026: "người dùng chốt 05/11/2026, từ so sánh với ca thử của bộ gõ khác, `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9".

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> **Xem thêm:** ca thử của bộ gõ khác ở [`docs/internal/research/external-test-inputs/README.md`](../research/external-test-inputs/README.md) mục 1.


### D41. Ngôn ngữ giao diện

- 04/11/2026: nhu cầu nêu ra: người Việt dùng rộng rãi và người nước ngoài học tiếng Việt ("nêu 04/11/2026").
- 06/11/2026: hai ngôn ngữ, String Catalog gốc tiếng Anh ("người dùng chốt 06/11/2026"); tên nguồn trong câu chữ theo ngôn ngữ hệ thống ("người dùng chốt 06/11/2026").
- 06/11/2026: ô chọn ngôn ngữ trong Cài đặt ghi khoá `AppleLanguages` ("Theo hệ thống", Tiếng Việt, English; 06/11/2026), sau bị loại.
- 08/11/2026: "sửa 08/11/2026": dùng mục ngôn ngữ riêng từng ứng dụng của macOS ("N1; người dùng chốt 08/11/2026"). "Đo 08/11/2026 trên Dấu thật (macOS 27.2)": danh sách "+" có Dấu.app; macOS hỏi mở lại app và không tự mở lại ("đo 08/11/2026"). Nút "Mở lại Dấu" ("người dùng chốt 08/11/2026, canvas phiên bản 137").
- 06/12/2026 (người bảo trì chốt): chỗ nào đặt hai thứ tiếng cạnh nhau thì tiếng Việt đứng trước, vì người dùng chính là người Việt. Bản trước: ghi chú phát hành trên GitHub đặt tiếng Anh trước; hộp thoại cập nhật và mẫu issue đã đặt tiếng Việt trước.

- 11/11/2026 (sổ viết lại): bỏ ý "Thứ tự" (phần nền đã làm; phần còn lại thuộc M9 trong `docs/internal/Roadmap.md`) và "canvas trước, mã sau" (luật chung ở D9); số đo của mục ngôn ngữ riêng từng ứng dụng gộp vào "Vì sao". Nguyên văn ý cũ: "Thứ tự: phần nền (đổi khoá sang tiếng Anh kèm đủ bản tiếng Anh, bỏ việc ghim `vi` khi app khởi động, kiểm bản dịch đủ cả hai chiều) làm trước M7; phần còn lại ở M9 (đa ngôn ngữ)."

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - **Chọn ngôn ngữ:** Dấu đi theo danh sách ngôn ngữ ưu tiên của macOS và lấy ngôn ngữ đầu tiên mà Dấu có bản dịch. Nếu không có ngôn ngữ nào như vậy thì Dấu dùng tiếng Anh. Ngôn ngữ khác chỉ được thêm khi có người nói thạo duyệt bản dịch (N5 (Chỉ hứa điều đã kiểm chứng)).
> - **String Catalog:** ngôn ngữ gốc là tiếng Anh (`developmentLanguage: en`). Khoá là câu tiếng Anh. Tiếng Việt là bản dịch và phải đủ mọi chuỗi; thiếu chuỗi nào thì người dùng Việt thấy tiếng Anh ở chuỗi đó.
> - **Tên nguồn đầu vào:** tên là "Dấu – Tiếng Việt" trên macOS tiếng Việt và "Dấu – Vietnamese" trên macOS tiếng Anh (như "Vietnamese Telex" của Apple). macOS chọn tên theo ngôn ngữ của hệ thống. Dấu không đổi được điều đó. ID input mode không đổi (D24 (Tên và định danh), D37 (Cài bộ gõ)).
>   - Khi câu chữ của Dấu nhắc tên nguồn, câu đó dùng đúng tên macOS đang hiện, theo ngôn ngữ của hệ thống chứ không theo ngôn ngữ của app, như tên giao diện ở D38 (Chữ trên giao diện).
>   - "Dấu" giữ nguyên ở mọi ngôn ngữ (D24).
> - **Đặt ngôn ngữ riêng cho Dấu:** người dùng dùng mục ngôn ngữ riêng từng ứng dụng của macOS (System Settings › General › Language & Region › Applications). Dấu không làm ô chọn riêng. Cài đặt không có hàng "Ngôn ngữ" (N1 (Không làm lại việc hệ thống đã có)).
>   - Menu bộ gõ theo ngôn ngữ hệ thống (câu hỏi mở "Bộ gõ trong mục ngôn ngữ riêng từng ứng dụng").
>
> **Vì sao:**
>
> - Dấu có hai ngôn ngữ vì có hai nhóm người dùng: người Việt (nhóm dùng rộng rãi) và người nước ngoài học tiếng Việt.
> - Khoá là câu tiếng Anh vì macOS tự lùi về ngôn ngữ gốc nên không cần cấu hình riêng, sửa câu tiếng Việt không đổi khoá. Người dịch ngôn ngữ khác dịch từ tiếng Anh. Hai phương án đã loại là khoá bằng câu tiếng Việt, vì phải đặt vùng phát triển khác ngôn ngữ gốc để lùi về tiếng Anh, và khoá theo ngữ nghĩa (`onboarding.title`), vì Xcode không tự lấy chuỗi từ `Text("…")` và đọc mã không thấy chữ hiện ra.
> - Mục ngôn ngữ của macOS thay cho ô chọn riêng. Ô chọn ngôn ngữ trong Cài đặt ghi khoá `AppleLanguages` ("Theo hệ thống", Tiếng Việt, English) đã bị loại vì làm lại việc macOS đã có; điều người dùng thiếu chỉ là biết chỗ đổi. Đo trên Dấu thật (macOS 27.2) cho thấy danh sách "+" của mục đó có Dấu.app. Chọn tiếng Việt thì Dấu hiện tiếng Việt trên máy tiếng Anh. Khi đó macOS ghi `AppleLanguages` vào miền cài đặt `com.codefastlabs.dau`. Đổi xong thì macOS hỏi có mở lại app ngay không. Hàng "Ngôn ngữ" chỉ đọc và nút "Mở lại Dấu" đã bỏ, vì chúng chỉ nhắc lại việc macOS đã làm.


### D42. Ngưỡng hiệu năng

- 10/11/2026: quyết định mới, từ số đo bài tải nặng của M6. Thay câu hỏi mở "Ngưỡng hiệu năng (độ trễ p99, bộ nhớ): chốt sau khi đo, so với gõ bằng U.S."; bàn phím U.S. không dùng làm mốc vì không có log từng phím, đối chứng là Telex của Apple.
- 10/11/2026 (rà soát tài liệu): thêm dòng `heavy.sh` chưa chạy trọn lượt nào. Ngưỡng không đổi.

- 11/11/2026 (sổ viết lại): bỏ "`heavy.sh` chưa chạy trọn lượt nào (10/11/2026): số ở 'Vì sao' lấy từ các nhóm đã chạy xong" (việc còn lại chuyển sang `docs/internal/Roadmap.md`); "Ngưỡng bộ nhớ chưa chốt: mới đo trong một lượt 4 phút" thành câu hỏi mở. "Vì sao" bỏ ngày; nguyên văn cũ: "số đo M6 ngày 10/11/2026 trên một máy (chip M1 Pro): p50 0,65–1,92 ms, p99 3,7–13,2 ms".

- 12/11/2026 (người bảo trì giao agent điều phối): thêm ngưỡng bộ nhớ, tiến trình bộ gõ không quá 96 MB, khoảng 1,5 lần mức cao nhất đã thấy (64 MB, bản Debug, lượt `heavy.sh` dừng giữa chừng 10/11/2026); câu hỏi mở "Ngưỡng bộ nhớ" bỏ, nguyên văn là "mới đo trong một lượt ngắn, chưa đủ để đặt ngưỡng". "Vì sao" thêm số của lượt chạy trọn 12/11/2026 (p99 tới 14,2 ms; bộ nhớ 44–46 MB); bản trước: "(p50 tới 1,92 ms, p99 tới 13,2 ms) khoảng 1,5 lần". Ngưỡng thời gian không đổi.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - Đối chứng là Telex của Apple: chữ nó gõ ra dưới tải phải giống chữ của chính nó lúc rảnh. Nếu khác thì lượt đo không hợp lệ.
>
> **Vì sao:** ngưỡng cao hơn mức cao nhất đã đo ở M6 khoảng 1,4–1,6 lần (p50 1,92 ms, p99 14,2 ms; bộ nhớ 44–64 MB ở bản Debug), để một lượt đo xấu không gây báo động giả. Đo trên bản Debug vì bản Release không ghi gì theo từng phím (D8 (Không telemetry)). Lời gọi chẩn đoán sau mỗi lần thay chữ của bản Debug nằm ngoài thời gian đo; chênh lệch giữa Debug và Release chưa đo.
>
> **Xem thêm:** số đo M6 ở [`docs/internal/history/DecisionsLog.md`](#nhật-ký-sổ-quyết-định) mục D42.

- 13/12/2026 (người bảo trì chốt): ý thời gian ghi rõ ngưỡng xét ở từng ô và p99 của một ô là phím chậm nhất của ô đó, vì mỗi ô chỉ có khoảng 40 phím thay chữ. Cổng không đổi. Số trang web công bố cho lúc máy bận đổi từ p99 cao nhất của mọi ô, kể cả ô lúc rảnh, sang p99 gộp mọi phím thay chữ của các ô dưới tải (`docs/internal/Website.md` mục 3). Bản trước: "Với phím có thay chữ, thời gian xử lý phía bộ gõ có p50 không quá 3 ms và p99 không quá 20 ms."


### D43. Ô bỏ qua vùng thay chữ

- 11/11/2026 (cùng ngày): bản đầu nhận ra ô chỉ theo vị trí, "đổi ô hoặc kích hoạt lại thì xét lại từ đầu" và gửi trong phím cho kiểu xterm.js. Sau rà soát bảo mật: thêm bằng chứng dương (một lần đọc chữ), kết quả chỉ xét lại khi kích hoạt lại hay đổi client (đúng với mã), kiểu xterm.js ghi là vẫn thay tại chỗ tới khi chẩn đoán xong.

- 11/11/2026 (sổ viết lại): hai mục "Vì sao" gộp làm một; bỏ ngày và số lượt. Chuyển khỏi sổ, nguyên văn: "Đã đo: Ghostty, và terminal dựng bằng xterm.js (trang thử trong Chrome, cùng cơ chế với terminal trong app Claude; chính app Claude chưa đo)." "Ô nhận ra theo kiểu xterm.js … tới khi chẩn đoán xong lỗi chữ dồn khi gửi trong phím (lượt gõ thử thứ tư, 11/11/2026, nhật ký `docs/internal/Progress.md`)." "số đo ngày 11/11/2026, một lượt mỗi ô, trên một máy … Bản thử ký tự xoá, bật theo ứng dụng: … phím cách nhau 120 và 30 ms … (p50 0,29–0,37 ms, p99 0,44–0,76 ms)." "rà soát ngày 11/11/2026: … trước D43 ô đó ra gần như chuỗi phím gốc ('vieetj nguwowif tieengs ' ra 'vieetj nguưoưif tieengs ', vì w đứng riêng vẫn thành ư)."
- 12/11/2026 (người bảo trì giao agent điều phối; chẩn đoán chữ dồn ở xterm.js): kiểu xterm.js gửi ký tự xoá trong phím, nhưng chỉ khi từ phím Return gần nhất (hay từ lúc kích hoạt) Dấu chưa gửi lần thay có vùng thay nào; Return hay Tab ở ô kiểu xterm.js giữ từ như đang hiện như ở Ghostty. Bản trước: "Ô nhận ra theo kiểu xterm.js (vị trí dao động 0–2) vẫn thay tại chỗ như ô thường, chỉ ghi log." và "Kiểu xterm.js chưa gửi ký tự xoá vì gửi trong phím từng làm chữ dồn khi gõ thử, chưa rõ nguyên nhân." Nguyên nhân (mã Chromium, xterm.js 5.5.0, mô hình `FakeXtermPage`): `docs/internal/research/TerminalAndUnderline.md` mục 2. Chưa đo trên trang thật.
- 12/11/2026: đo trên trang thử xterm.js (Chrome, bộ gõ Debug f226cc4, 120 ms, một lượt): dòng sau Return ra đúng. "Vì sao", bản trước: "Mới kiểm bằng mô hình dựng từ mã, chưa đo trên trang thật."
- 12/11/2026: ô kiểu xterm.js không nhận ký tự xoá nữa, thay tại chỗ như trước D43; Ghostty giữ nguyên. Lý do: trên mô hình (`SharedViewTests`), ở app có terminal và trình soạn thảo cùng một client IMK, ký tự xoá lọt vào trình soạn thảo. Bản trước: "Ô nhận ra theo kiểu xterm.js (vị trí dao động 0–2): gửi phần sửa trong lúc app xử lý phím, thay cho phím; chỉ bắt đầu khi từ phím Return gần nhất (hay từ lúc kích hoạt, nếu chưa có Return) Dấu chưa gửi lần thay có vùng thay nào."
- 12/11/2026: ô kiểu Ghostty chỉ nhận ký tự xoá ở app không chứa nhân web, đọc từ cấu trúc gói; không đọc được thì không gửi. Bản trước, ở "Hệ quả đã chấp nhận": "Trang xterm.js mà mọi câu trả lời vị trí đều 0 bị xếp vào kiểu Ghostty và nhận ký tự xoá. Ký tự xoá khi đó có thể lọt sang trình soạn thảo cùng view. Theo mô hình, việc này xảy ra khi view đó từng có chữ gạch chân (Telex của Apple, phím chết ⌥); chưa đo."
- 12/11/2026: bỏ cách gửi ký tự xoá và mọi xử lý riêng cho ô bỏ qua vùng thay; Ghostty mang nhãn "Đề xuất" (D13), app mà terminal chỉ là một ô (VS Code, Cursor, app Claude) không gắn nhãn vì terminal. Lý do: khoảng 2 600 dòng mã và test (`RangeIgnoreDetector`, `WebHost`, cách gửi trong phím và sau phím, mô hình xterm.js và view chung) mà Ghostty vẫn sai một, hai từ đầu sau mỗi lần chuyển vào app (đo trong shell thật dùng hằng ngày, lệnh ngắn gần như luôn sai), xterm.js không bật được; gạch chân đo ra đúng ở Ghostty và terminal của VS Code. Bản trước, nguyên văn:

  > Có những ô nhập nhận chữ của `insertText(_:replacementRange:)` nhưng bỏ qua vùng thay: chữ mới được thêm vào sau thay vì thay chữ cũ (đã đo: Ghostty và terminal dựng bằng xterm.js). Ở ô kiểu Ghostty, Dấu vẫn thay chữ tại chỗ bằng cách gửi ký tự xoá (DEL, U+007F) cho từng chữ cần xoá rồi tới chữ mới, trong một lần `insertText` tại con trỏ; chương trình trong terminal xoá rồi in lại.
  >
  > - **Nhận ra ô:** dựa vào vị trí con trỏ app báo ở các phím có thay chữ (Dấu vốn đã hỏi ở các phím này, N3 (Ít lời gọi vào ứng dụng đích)), cộng một bằng chứng dương. Kết quả giữ tới hết lần kích hoạt; chỉ xét lại khi IMK kích hoạt lại bộ gõ hoặc đổi client, còn click hay đổi ô trong cùng app mà IMK không báo thì giữ.
  > - **Bằng chứng dương:** ở phím mà vị trí vừa đủ để nhận ra ô, Dấu đọc chữ trước con trỏ một lần. Ô loại này không cho đọc chữ đã gõ: app không trả chữ hoặc trả chữ không chứa chữ Dấu vừa gõ ở đó. App trả về đúng chữ Dấu vừa gõ thì ô đó gõ được bình thường, chỉ báo vị trí sai: không nhận ra, thay tại chỗ như cũ trong lần kích hoạt đó. Vị trí nhỏ một mình không đủ, vì ô tự vẽ báo vị trí hằng số và app đứng hình ở đầu văn bản trống cũng trả vị trí 0.
  > - **Yêu cầu với ngưỡng nhận ra** (ngưỡng nằm ở mã và test): không nhận nhầm ô gõ thường nào trong các lượt đo đã có, kể cả Chrome khi trang bận và đầu văn bản (vị trí 0 là vị trí thật); nhận ra Ghostty càng sớm càng tốt trong từ đầu tiên.
  > - **Lúc gửi:** ô nhận ra theo kiểu Ghostty (vị trí luôn 0): để phím tới app như thường, rồi gửi phần sửa ngay sau khi app xử lý xong phím, xoá luôn cả việc phím vừa làm.
  > - **Chỉ app không chứa nhân web nhận ký tự xoá:** Dấu đọc gói của app đang gõ (ngoài đường phím, mỗi phiên bản app một lần trong mỗi tiến trình bộ gõ; chỉ đọc cấu trúc gói, không đọc chữ hay dữ liệu của người dùng). App có nhân web thì ô kiểu Ghostty cũng thay tại chỗ như ô thường. Nhân web là: Chromium hay Electron (helper "Renderer", framework Electron hay CEF), Gecko hoặc WebKit (file thực thi, hay framework và dylib ở tầng đầu của `Frameworks` và `SharedFrameworks` trong gói, liên kết WebKit hay Safari; Sparkle không tính vì nó hiện web trong cửa sổ riêng). Không đọc được gói hay chưa đọc xong, thì không gửi ký tự xoá; kết quả về sau khi ô đã được nhận ra thì cách gửi ký tự xoá bắt đầu từ từ kế tiếp.
  > - **Ô kiểu xterm.js (vị trí dao động 0–2) không nhận ký tự xoá:** Dấu nhận ra ô (ghi nhật ký) nhưng vẫn thay tại chỗ như ô thường, nên chữ trong ô này sai như trước D43. Chỉ bật lại khi có cách bảo đảm không ký tự xoá nào tới ô soạn thảo nằm cùng view với terminal, đã đo trên app thật.
  > - **Khi đã gửi ký tự xoá:** không hỏi vị trí con trỏ, không đọc chữ; mỗi phím vẫn tối đa một lần `insertText`.
  > - **Khác "event tap + Backspace giả" đã loại:** không event tap, không giả lập phím, không xin quyền Trợ năng (N4 (Không tự đổi cài đặt hệ thống)). Ký tự xoá là chữ gửi qua API của InputMethodKit, chỉ tới ô đã nhận ra là bỏ qua vùng thay.
  > - **Gạch chân không phải cách sửa** cho những ô này: D13 (Gạch chân là đường lui cuối cùng) giữ nguyên, gạch chân vẫn chỉ do người dùng tự bật.
  > - **App có quy tắc gạch chân (D13): gạch chân thắng.** Dấu không xét ô bỏ qua vùng thay ở app đó.
  >
  > **Hệ quả đã chấp nhận:**
  >
  > - Ở ô đang nhận ký tự xoá, D20 (Thêm dấu cho từ đã gõ) và lần dựng lại của D11 (Kiểm tra ngữ cảnh) không chạy, vì không đọc được chữ.
  > - Terminal dựng bằng xterm.js (terminal tích hợp của VS Code, Cursor, terminal trong app Claude) gõ sai như trước D43: trên trang thử, `toois vieetj dd ` ra "toôoiís vieêetj dđd "; trong terminal của VS Code cũng sai (đã đo); Cursor và app Claude chưa đo.
  > - Nhân web mà cách đọc gói không thấy (nạp lúc chạy, nằm trong XPC service, plug-in hay framework lồng sâu hơn tầng đầu của `Frameworks` và `SharedFrameworks`) thì app bị coi là không chứa nhân web; nếu app đó có ô kiểu Ghostty cùng view với ô soạn thảo, ký tự xoá vẫn có thể lọt. Chưa gặp app nào như vậy.
  > - Terminal không chứa nhân web nhưng đặt ngoài `/Applications` (ví dụ `~/Applications`, bộ gõ chạy sandbox không đọc được gói) gõ sai như trước D43.
  > - Return hay Tab kết thúc một từ cần khôi phục (D4 (Từ nước ngoài)) ở Ghostty: app chạy phím trước khi phần sửa tới, nên từ giữ như đang hiện.
  > - Chương trình không coi DEL là lệnh xoá (vim ở chế độ lệnh, less) nhận ký tự đó như phím thường.
  > - Trước khi nhận ra, các phím đầu ra như ô thường (ở Ghostty: từ đầu, có khi cả từ thứ hai, sai mỗi lần kích hoạt).
  > - Chữ có thể chớp một khung hình ở cách gửi sau phím: chưa đo.
  > - Ô vừa báo vị trí hằng số 0 vừa không cho đọc chữ mà không phải terminal (nếu có) vẫn bị nhận ra và nhận ký tự xoá như chữ thường; chưa gặp app nào như vậy.
  > - Lần đọc chỉ bác được khi app trả chữ Dấu vừa gõ ở chỗ Dấu tự theo dõi (tính từ lúc kích hoạt). Ô báo vị trí hằng số 0 mà lúc kích hoạt đã có chữ trước con trỏ hoặc đã click trong cùng lần kích hoạt, và app đứng hình tới mức chưa có chữ nào của Dấu trong vùng đọc, vẫn bị nhận ra như khi không có bằng chứng dương. Mới thấy trên client giả, chưa gặp trên app thật.
  >
  > **Vì sao:**
  >
  > - Thay tại chỗ thường hỏng ở các ô này: Ghostty `dd` ra "dđ", `vieetj` ra "vieetj"; xterm.js `toois vieetj dd ` ra "toôoiís vieêetj dđd ". Telex của Apple ra đúng ở cả hai.
  > - Bản thử ký tự xoá ra đúng ở xterm.js (gửi trong phím) và ở Ghostty (gửi sau phím; zsh, vim), thời gian xử lý mỗi phím ngang thay tại chỗ thường.
  > - Ghostty phải gửi sau phím: Ghostty bỏ chữ bộ gõ bắt đầu bằng ký tự điều khiển trong lúc xử lý phím. xterm.js phải gửi trong phím: theo mã, chữ tới sau phím (trước khi nhả phím) bị bỏ.
  > - Không gửi ký tự xoá ở kiểu xterm.js: chữ đúng trong terminal không đáng đổi lấy rủi ro làm hỏng chữ ở nơi người dùng soạn thảo. Ở app Electron, terminal xterm.js và trình soạn thảo là hai phần tử của cùng một trang, tức cùng một client IMK. Click giữa chúng không tới bộ gõ (mã Chromium; đo trên VS Code: click từ terminal sang trình soạn thảo không kích hoạt lại bộ gõ), nên kết luận "terminal" giữ khi người dùng chuyển sang trình soạn thảo. Trên mô hình, ký tự xoá khi đó lọt vào trình soạn thảo ở mọi phím thay chữ. Cách bỏ kết luận khi vị trí lại tăng vẫn để lọt ký tự xoá ở từ đầu của ô rỗng. Gửi trong phím chỉ đúng từ dòng sau Return (đo trên trang thử, một lượt), dòng đầu vẫn sai.
  > - Chỉ app không chứa nhân web: trang xterm.js mà mọi câu trả lời vị trí đều 0 bị xếp vào kiểu Ghostty (mô hình: khi view đó từng có chữ gạch chân). Nhận theo hành vi thì không phân biệt được với Ghostty. Nhận theo cấu trúc gói thì không gãy khi app cập nhật thêm loại ô mới, như danh sách bundle ID sẽ gãy. Đọc thử trên các app cài trên một máy: Ghostty, Terminal, Zed, Sublime Text không chứa nhân web; VS Code, Cursor, app Claude, Chrome, Edge, Firefox, Safari, Telegram, Pages, Xcode có. Trong bộ gõ chạy sandbox (một lượt): Terminal và Ghostty đọc ra không chứa nhân web, VS Code có.
  > - Độ dài văn bản app báo (`length()`) là 0 ở mọi app đã thử, nên không dùng để nhận ra ô.
  > - Bằng chứng dương: trên client giả luôn báo `{0,0}` (ô gõ thường), cách nhận ra chỉ theo vị trí đã gửi ký tự xoá từ từ thứ hai và để chúng lại trong chữ. Theo mã nguồn, Ghostty trả chữ đang bôi đen hoặc không trả gì khi được hỏi chữ, nên lần đọc thêm không làm mất việc nhận ra Ghostty.
  >
  > **Xem thêm:** cơ chế đọc từ mã ở [`docs/internal/research/TerminalAndUnderline.md`](../research/TerminalAndUnderline.md); [`docs/internal/Compatibility.md`](../Compatibility.md) mục 6.8; cách nhận ra ở [`docs/internal/Architecture.md`](../Architecture.md) mục "Ô bỏ qua vùng thay chữ"; số đo ở [`docs/internal/history/DecisionsLog.md`](DecisionsLog.md) mục D43.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Có những ô nhận chữ của `insertText(_:replacementRange:)` nhưng bỏ qua vùng thay, nên chữ mới thêm vào sau thay vì thay chữ cũ. Các ô đã đo gồm Ghostty, terminal dựng bằng xterm.js và terminal Reworked của WebStorm (đo 17/11/2026, [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.9). Terminal xterm.js đã đo là terminal tích hợp của VS Code. Cursor và terminal trong app Claude cùng cơ chế nhưng chưa đo. **Dấu không xử lý riêng các ô này.** Dấu thay tại chỗ như ở mọi ô, nên chữ ở đó ra sai. Cách gõ đúng là gạch chân, do người dùng tự bật theo app (D13 (Gạch chân là đường lui cuối cùng)).
>
> - **Ghostty mang nhãn "Đề xuất"** (D13), vì cả app là terminal, nên bật gạch chân không làm hại ô nào khác.
> - **App mà terminal chỉ là một ô** (VS Code, Cursor, app Claude, WebStorm) không được gắn nhãn vì terminal. Bật gạch chân cho cả app thì mọi ô của app đó mất D20 (Thêm dấu cho từ đã gõ), chỉ để chữa một ô.
>
> - Nếu không bật gạch chân, chữ trong các ô này sai từ đầu tới cuối. Ở Ghostty, `toois` ra "toôis"; ở xterm.js, `toois vieetj dd ` ra "toôoiís vieêetj dđd ".
> - Ở Ghostty có gạch chân, Return nhấn ngay sau từ đang gạch chân bị nuốt. Người dùng phải nhấn lại. Đây là lỗi của Ghostty. Telex của Apple cũng bị ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 6.8).
> - Gạch chân không có D20 (D13).
>
> **Vì sao:**
>
> - Gạch chân đo ra đúng ở cả hai loại ô: Ghostty (zsh, vim) và terminal tích hợp của VS Code, kể cả trình soạn thảo cùng cửa sổ khi chuyển ô. Telex của Apple (cũng là gạch chân) ra đúng ở cả hai.
> - Cách sửa tại chỗ đã thử (gửi ký tự xoá DEL qua InputMethodKit, nhận ra ô theo vị trí con trỏ, đọc gói app để tránh app có nhân web) tốn khoảng 2 600 dòng mã và test mà vẫn không đạt.
>   - Ở Ghostty, một hai từ đầu sai sau mỗi lần chuyển vào app. Lệnh thật thường ngắn và gõ ngay sau khi chuyển vào, nên trong shell dùng hằng ngày, chữ gần như luôn sai.
>   - Ở xterm.js, cách sửa không bật được, vì ký tự xoá lọt vào trình soạn thảo cùng view.
> - Mỗi nhánh riêng trong đường xử lý phím là thêm một chỗ có thể sinh lỗi. Mã đơn giản đáng giá hơn một cách sửa chỉ đúng một phần.
>
> **Xem thêm:** cơ chế và số đo ở [`docs/internal/research/TerminalAndUnderline.md`](../research/TerminalAndUnderline.md); [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.6, 6.8; cách làm cũ và lý do bỏ ở [`docs/internal/history/DecisionsLog.md`](#nhật-ký-sổ-quyết-định) mục D43.


### D44. Văn xuôi tiếng Việt

- 22/11/2026: thêm luật "Văn tiếng Việt, không văn dịch" (danh mục ở `docs/CLAUDE.md`, nguồn ở `docs/internal/research/VietnameseProse.md`) và nói rõ `docs/internal/history/` được viết lại câu chữ nhưng giữ nguyên sự kiện, số đo, ngày. Danh mục ra đời từ lỗi dấu phẩy trước "và" lặp lại ở nhiều bản viết lại.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Tài liệu tiếng Việt trong dự án viết thành câu đủ ý, tự nhiên, rõ ràng và chính xác, theo cách một người viết tiếng Việt viết cho người khác đọc. Câu nào rút gọn đến mức người đọc phải tự điền chủ ngữ và vị ngữ hoặc tự đoán mối liên hệ giữa các vế thì câu đó chưa viết xong.
>
> - Mỗi câu nói trọn một việc hoặc một ý, có đủ chủ ngữ và vị ngữ.
> - Khi có nhiều ý ngang hàng thì mỗi ý viết thành một câu riêng. Các ý đó xuống dòng hoặc đứng sau gạch đầu dòng. Mỗi gạch đầu dòng là một câu đủ ý, không phải một cụm danh từ cộc.
> - Các câu nối tiếp nhau viết thành đoạn văn. Không nhồi nhiều việc vào một câu bằng dấu hai chấm, dấu gạch chéo hay ngoặc đơn chỉ để lấy ngắn.
> - Khi viết lại hoặc viết mới, người viết giữ tối đa ý nghĩa gốc. Không thêm sự kiện, không bỏ số đo, không làm lệch dữ liệu kiểm chứng và không đổi các thuật ngữ đã chốt trong [`docs/internal/Glossary.md`](../Glossary.md). Số N/D, mã lệnh và đường dẫn giữ nguyên.
> - Luật này áp cho mọi tài liệu markdown, kể cả sổ quyết định và tài liệu trong [`docs/internal/history/`](./), để người đọc không bị vấp khi tra cứu. Tài liệu trong `docs/internal/history/` được viết lại câu chữ nhưng giữ nguyên sự kiện, số đo và ngày như lúc ghi. Tài liệu hiện có được viết lại từng bước, có đối chiếu với bản cũ.
> - **Văn tiếng Việt, không văn dịch.** Câu theo cú pháp tiếng Việt, không theo khuôn câu tiếng Anh. Luật này áp cho cả tài liệu lẫn chuỗi giao diện tiếng Việt. Danh mục các thói quen câu tiếng Anh phải tránh, kèm cách sửa, nằm ở [`docs/CLAUDE.md`](../../CLAUDE.md) mục "Văn tiếng Việt, không văn dịch". Nguồn và số đo nằm ở [`docs/internal/research/VietnameseProse.md`](../research/VietnameseProse.md).
> - Tiêu đề mục và cột nhãn (như cột "Tên" trong bảng mục lục) được dùng cụm danh từ rõ nghĩa, không viết tắt khó hiểu. Phần diễn giải, tóm tắt luật (như cột "Luật") và ghi chú phân tích là văn xuôi và phải viết thành câu đủ ý.
> - Chuỗi giao diện theo quy chuẩn thiết kế của macOS về độ dài và cách gọi tên, nhưng dấu câu và cú pháp theo luật "Văn tiếng Việt, không văn dịch". Phần mô tả và hướng dẫn đi kèm trong tài liệu phải là câu văn xuôi đủ ý.
>
> **Vì sao:** quy định cũ về viết câu ngắn ở [`docs/CLAUDE.md`](../../CLAUDE.md) từng bị hiểu máy móc thành bỏ động từ và nối các vế bằng dấu câu, làm câu cụt và buộc người đọc tự dịch lại trong đầu. Miễn trừ cho một số tài liệu (như giữ văn phong cũ trong tài liệu lịch sử hay sổ quyết định) không có lý do chính đáng, vì người đọc các tài liệu đó vẫn vấp như vậy. Tài liệu cần vừa giữ đúng chi tiết kỹ thuật, vừa đọc tự nhiên. Người dùng giao phiên chính chốt ngày 20/11/2026.
>
> **Vì sao có luật văn dịch:** các lượt viết lại đầu tiên theo D44 vẫn mang thói quen câu tiếng Anh, rõ nhất là dấu phẩy trước "và" (426 chỗ trong tài liệu chính, đếm ngày 22/11/2026). Người dùng chỉ ra lỗi này và duyệt danh mục luật cùng ngày.
>
> **Hệ quả đã chấp nhận:** phần diễn giải sẽ dài hơn. Tài liệu hiện có được rà và viết lại từng bước mà không đổi số đo hay dữ kiện thực nghiệm.
>
> **Xem thêm:** quy tắc viết tài liệu ở [`docs/CLAUDE.md`](../../CLAUDE.md), mục "Thứ tự theo người đọc" và "Câu đủ ý".


## Đã biết nhưng không làm

- 04/11/2026: "Tách thành mục riêng ngày 04/11/2026, người dùng chốt".
- 05/11/2026: dòng "Tự thêm mũ/móc còn thiếu … tự tách âm tiết giữa từ" (uvie-rs), lý do "D20 (không tự thêm biến đổi khác), D30 (người dùng chốt 05/11/2026)".

- 11/11/2026 (sổ viết lại): lời dẫn sửa, vì cột "Bộ gõ khác có" có cả uvie-rs (theo ca thử ngoài) chứ không chỉ theo `OpenKeyNotes.md`. Hàng Quick Telex: lý do chuyển vào D21, nguyên văn cũ: "Kích hoạt cả giữa từ nên phá từ tiếng Anh có phụ âm đôi ('connect' → 'congect'); trùng mục đích với gõ tắt phụ âm (D21)". Hàng "Thông báo nổi và âm thanh" dẫn D2 thay cho D17. Các hàng chỉ còn dẫn số D/N.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Mục này liệt kê các tính năng người dùng có thể đã quen ở bộ gõ khác. Dấu biết các tính năng này và cố ý không làm; lý do nằm ở quyết định được dẫn. Muốn làm một mục thì phải sửa quyết định đó trước. Cột "Bộ gõ khác có" ghi bộ gõ đã đối chiếu: OpenKey theo `docs/internal/research/OpenKeyNotes.md`, uvie-rs theo ca thử ở `docs/internal/research/external-test-inputs/README.md`. Ký hiệu "—" nghĩa là chưa đối chiếu.


## Đã cân nhắc và loại bỏ

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Mục này ghi các cách làm đã bị loại; các tính năng không làm nằm ở mục trên.
>
> - Gửi ký tự xoá DEL qua InputMethodKit cho terminal (D43). Cách này bị bỏ ngày 12/11/2026 vì không đạt và tốn mã.
>
> - Các cách cho Google Docs gõ được, bị loại ngày 26/11/2026. Google Docs vẫn sai khi thay tại chỗ và là giới hạn đã biết ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10). Nguyên nhân Google Docs sai chữ ở [`docs/internal/research/WebEditorInput.md`](../research/WebEditorInput.md).
>   - Danh sách trang theo URL: Dấu phải đọc URL qua Accessibility, nên cần quyền Trợ năng (N4).
>   - Input mode "Tiếng Việt (gạch chân)" thứ hai: người dùng phải tự bật mode và tự chọn mode ở từng tab mới, và D2 chỉ cho một input mode.
>   - Quy tắc theo app ba trạng thái (Tự động, Thay tại chỗ, Gạch chân): một quy tắc theo app không tách được Google Docs với các tab khác trong cùng trình duyệt, và người dùng phải hiểu thêm một lựa chọn.
>   - Sửa thay tại chỗ ngay trong Google Docs: mọi đường trong tầm bộ gõ đã thử và không được (mục 10.5 và 10.6 của file trên).
>   - Gạch chân cho mọi app như Telex của Apple: mọi app mất D20.
>   - Dấu tự nhận ra ô giấu chữ (app báo con trỏ nằm trong chính từ vừa gõ) và tự gạch chân riêng ô đó: Dấu đổi cách gõ mà người dùng không chọn, không thấy được vì sao, và không tắt được ở riêng ô đó, nên không minh bạch. Bản thật đo được Google Docs gõ đúng sau một hai từ đầu của mỗi tab và không nhận nhầm app nào (số đo ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.10); đã gỡ ngày 26/11/2026.
>   - Cài đặt trợ năng trong Google Docs (chữ nổi, hỗ trợ trình đọc màn hình) và dùng Telex của Apple cho tab Google Docs: đều là cách vòng người dùng phải tự làm ([`docs/internal/research/WebEditorInput.md`](../research/WebEditorInput.md) mục 10.6 B).
>   - Gạch chân vô hình (chữ đánh dấu kèm thuộc tính để trình duyệt không vẽ gạch chân): Google Docs tự vẽ gạch chân cho chữ đang soạn, với mọi bộ thuộc tính đã thử trên Chrome và Safari (mục 10.7 của file trên).

- 02/12/2026: hai cách sửa lỗi app tụt quá lịch sử thao tác của D11 trong loạt phím dồn bị loại. (1) Nâng `FollowedText.editLimit`: lỗi chỉ dời tới loạt phím dài hơn, và mỗi phím phát lại nhiều thao tác hơn. (2) Giữ vị trí tự theo dõi với mọi câu trả lời lùi mà không chứng minh được trong loạt phím dồn: ở Terminal, chuỗi `std` ở 2 ms ra nhiều từ sai hơn bản Release (đo ngày 02/12/2026, máy M1 Pro, `docs/internal/history/LogM11.md`), vì Terminal không áp mọi thao tác theo thứ tự nên chữ của nó trái với lịch sử còn đủ, và khi đó câu trả lời của app mới đúng.

- 03/12/2026: luật chỉ coi chữ dạng phần đầu là bằng chứng app chậm sau khi client đã đưa ⌫ hay phím di chuyển trong lần kích hoạt bị loại. Luật đo bằng một bản Debug tạm ngày 03/12/2026, máy M1 Pro. Terminal 2.15 đúng 12/12. Firefox 161 khi trang bận, nhịp người, trước ⌫ đầu tiên sai 5/5 lượt, trong khi D11 hiện tại đúng 6/6 ở cùng ô. Chrome, Edge và Safari không đổi. Lỗi luật này gây ở Firefox, một trình duyệt phổ biến, nặng hơn lỗi nó sửa ở Terminal, vốn đã có nhãn. Chưa có tín hiệu nào tách được hai trường hợp mà không gắn với tên app (D5) (`docs/internal/research/UnseenEdits.md` mục 2 và 3.3).

- 14/12/2026: ghi lý do loại Rust/WASM và đa nền tảng, mục này trước đó chưa có. Dấu chỉ làm cho macOS vì các nền tảng khác đã có bộ gõ tiếng Việt tốt (D1). Không cần chạy ở nền tảng khác thì Swift và InputMethodKit đủ cho engine và cách thay tại chỗ, nên không cần một engine Rust biên dịch ra nhiều đích.

## Câu hỏi mở

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> Mục này chỉ giữ câu chưa có trả lời. Khi một câu đã được trả lời, luật chuyển vào quyết định liên quan, còn diễn biến ghi vào [`docs/internal/history/DecisionsLog.md`](#nhật-ký-sổ-quyết-định).
>
> - **Hộp thoại và đăng xuất khi bật bộ gõ** (D37): trên macOS 27.2 và macOS 15.8.1, việc bật có hộp thoại xin phép và không cần đăng xuất. Chưa biết điều đó có đúng trên macOS 14 và macOS 26, với bản ký Developer ID (kể cả bản mang quarantine) và trên tài khoản macOS mới hay không. Các nguồn nói trái nhau: Apple DTS nói cần đăng xuất, còn một dự án khác nói không (`docs/internal/research/InputMethodInstall.md` mục Hiện trạng, 1, 2, 10.4).
> - **Bản chủ trong `~/Applications`** (D37): sandbox của bộ gõ không đọc được bản trong thư mục nhà, nên mục "Cài đặt Dấu…" không kiểm được chữ ký của bản đó và chỉ mở nó khi `/Applications` không có bản nào đạt. Việc mở nó từ sandbox có chạy thật không thì chưa đo. Với bản chủ trong `/Applications`, việc mở chạy được và kiểm chữ ký chạy trong sandbox.
> - **Hộp thoại App Group với bản ký Developer ID** (D24): bản có Team ID Personal Team không có hộp thoại, còn bản Developer ID chưa kiểm.
> - **Bộ gõ đã bật khi chữ ký đổi Team ID** (D6, D37): chưa biết macOS có giữ trạng thái bật và chọn của nguồn khi bộ gõ đã bật được thay bằng bản ký Team ID khác hay không. Cũng chưa biết macOS có chặn hay hỏi quyền khi app chủ của team mới thay bộ gõ ký bởi team cũ (bảo vệ App Management từ macOS 13; [`docs/internal/research/ReleaseSigning.md`](../research/ReleaseSigning.md)). Hai câu này chỉ đo được ở beta đầu tiên ký Developer ID.
> - **Bộ gõ trong mục ngôn ngữ riêng từng ứng dụng** (D41): chưa biết danh sách "+" của System Settings › General › Language & Region › Applications có chọn được bộ gõ Dấu (`~/Library/Input Methods`) không, và chọn rồi thì menu bộ gõ ("Cài đặt Dấu…", tên kiểu gõ) có đổi theo không.
> - **VoiceOver đọc tên nguồn tiếng Việt** (D17): trên macOS để tiếng Anh, VoiceOver đọc đúng "Dấu – Vietnamese". Chưa biết VoiceOver có đọc đúng "Dấu – Tiếng Việt" khi macOS để tiếng Việt không.
>
> - **Từ tiếng Anh gõ nhầm rồi ⌫ trong từ** (D32 (Backspace), D4): sau ⌫, mốc khôi phục là chữ đang hiện, mà chữ đang hiện của từ tiếng Anh là chữ Telex dở, nên từ đó có thể không được khôi phục ("with" gõ thừa một chữ rồi ⌫ ra "ưith"; 93/380 từ trong danh sách đo). Câu hỏi là giữ D32 như hiện nay hay đổi mốc khôi phục sau ⌫ cho phần chữ đã chèn nguyên (phương án c); xem [`docs/internal/research/EditingTypedText.md`](../research/EditingTypedText.md), K3 và mục 4.2.
> - **Tên "Dấu"** (D24): việc tra nhãn hiệu (Cục Sở hữu trí tuệ VN) chưa làm. Một bộ gõ macOS khác có tên gần giống là DauKey (`emizuki/daukey`, GPLv3, repo tạo 23/10/2026, chưa có cask). Định danh không trùng, chỉ tên đọc lên gần nhau.

- 10/12/2026 (người bảo trì chốt): tài khoản Apple Developer Program mang Team ID `M58DANM3ZP`, trùng Personal Team, nên câu hỏi "Bộ gõ đã bật khi chữ ký đổi Team ID" đổi thành "Bộ gõ đã bật khi chứng chỉ ký đổi", và vế về app chủ của team mới thay bộ gõ của team cũ không còn áp. Bản trước, nguyên văn: "chưa biết macOS có giữ trạng thái bật và chọn hay không. Cũng chưa biết macOS có chặn hay hỏi quyền khi app chủ của team mới thay bộ gõ của team cũ hay không. Hai câu này chỉ đo được ở beta đầu tiên ký Developer ID."

### Bộ gõ trong mục ngôn ngữ riêng từng ứng dụng

- 08/11/2026: câu hỏi nêu ("nêu 08/11/2026").

### Hộp thoại và đăng xuất khi bật bộ gõ

- 02/11/2026 (hiện trạng trước 04/11/2026, nguyên văn): "Đo bằng Dấu thật (macOS 27.2, 02/11/2026): 'Bật Dấu' trả 0 nhưng macOS không ghi danh sách nguồn đang bật; Cài đặt nhận yêu cầu bật rồi báo lỗi 'Invalid value on inputSourceToBeEnabled', theo mã thì khi đó không dựng hộp thoại 'Cho phép … bật …?' (chuỗi này có trong Cài đặt nhưng chưa ai thấy hiện). Vì vậy: sau 'Bật Dấu' đọc lại trạng thái từ `com.apple.inputsources`, không tin TIS của chính tiến trình; chưa bật thì mở Cài đặt › Bàn phím và hướng dẫn bấm '+' (N4, D37). Đăng xuất: Apple DTS nói cần, một dự án khác nói không; trả lời bằng Dấu thật ở M5 T4."
- 04/11/2026: "Trên macOS 27.2 (04/11/2026, bản thử rồi Dấu thật): có hộp thoại xin phép, và không cần đăng xuất nếu làm theo D37; còn phải đo trên macOS 14–26 và bản ký Developer ID; không đo trên tài khoản macOS mới (T4 bỏ, người dùng chốt 04/11/2026)."
- 23/11/2026: macOS 15.8.1 trên máy Intel cho cùng kết quả (có hộp thoại xin phép, không cần đăng xuất); câu hỏi thu lại còn macOS 14, macOS 26, bản ký Developer ID và tài khoản macOS mới.

### Cài cho riêng mình hay cho cả máy

- 11/11/2026: chuyển từ "làm sau M5" sang "làm trước M7", vì là cách duy nhất chặn việc thay bundle bộ gõ (D37 ý "Giới hạn"; rà soát bảo mật).
- 04/11/2026: câu hỏi nêu ("người dùng nêu 04/11/2026, làm sau M5"). Bước đo một phần trong `docs/research/M5-INSTALL.md` mục 8.2 là bước P6.

### Hộp thoại App Group

- 30/10/2026: "Bản có Team ID: không có hộp thoại (30/10/2026)".

### Loại bản dựng

- 05/11/2026: câu hỏi nêu ("nêu 05/11/2026, chốt ở M7").
- 17/11/2026: đã trả lời, bỏ khỏi sổ (luật vào D7, D25). Bản cuối, nguyên văn: "khi có kênh Beta, kênh đó có cần cask Homebrew riêng (`dau@beta`) không, hay chỉ bật trong app (đang nghiêng về chỉ bật trong app); tên app của bản phát triển có thêm chữ để phân biệt không; bản phát triển có kiểm tra và cài bản chính thức qua Sparkle không (cài thì bản đang thử bị thay bằng bản khác Team ID). Tên nguồn "Dấu – Tiếng Việt" giữ nguyên ở mọi bản cho tới khi đo được bộ đệm TIS có giữ tên cũ khi đổi tên giữa hai lần cài không (D37)."

### Tên "Dấu"

- 30/10/2026: bundle ID và tên miền chính chốt ở D24 ("đã chốt ở D24, 30/10/2026").
- 17/11/2026: tên cask và tên tổ chức GitHub đã trả lời (D6, D24; tổ chức `codefastlabs` có sẵn), bỏ khỏi câu hỏi; tên miền "dấu.vn" cũng bỏ (giữ `dau.codefastlabs.com` của D24; ngày 17/11/2026 `xn--du-r5s.vn` chưa có bản ghi DNS, `dau.vn` và `dau.com.vn` đã có người đăng ký); thêm bộ gõ DauKey có tên gần giống. Bản trước, nguyên văn: "tra nhãn hiệu (Cục Sở hữu trí tuệ VN), tên miền (cân nhắc tên miền tiếng Việt có dấu "dấu.vn" bên cạnh một bản không dấu), tên cask Homebrew và tên tổ chức GitHub."

- 11/11/2026 (sổ viết lại): chỉ giữ câu chưa có trả lời. Thêm từ thân các quyết định: VoiceOver đọc tên nguồn (D17), liên kết ủng hộ trong app (D39), ngưỡng bộ nhớ (D42). Câu "Hộp thoại và đăng xuất" bỏ phần đã trả lời và "cách làm hiện hành" (nay ở D37). Câu "Bản chủ trong `~/Applications`" bỏ ngày đo ("đo 02/11/2026 với bản trong thư mục build"; "11/11/2026").
- 12/11/2026 (người bảo trì giao agent điều phối): bỏ "Ngưỡng bộ nhớ" (nay là luật ở D42); thêm "Từ tiếng Anh gõ nhầm rồi ⌫ trong từ" (D32, D4), từ K3 của `docs/internal/research/EditingTypedText.md`.

## Câu hỏi đã trả lời

### Hộp thoại App Group với bản ký Developer ID

- 10/12/2026: bản ký Developer ID mở sau khi Sparkle cập nhật không hiện hộp thoại App Group, và cài đặt giữ nguyên; luật chuyển vào D7, ý "Chuyển danh tính ký". Câu hỏi mở cũ, nguyên văn: "**Hộp thoại App Group với bản ký Developer ID** (D24): bản Personal Team không có hộp thoại, còn bản Developer ID chưa kiểm."

### Bộ gõ đã bật khi chứng chỉ ký đổi

- 10/12/2026: macOS giữ bộ gõ trong danh sách đã bật và giữ nó là nguồn đang chọn qua lần đổi chứng chỉ; câu thử gõ đúng ở Safari ngay sau đó. Luật chuyển vào D7, ý "Chuyển danh tính ký". Câu hỏi mở cũ, nguyên văn: "**Bộ gõ đã bật khi chứng chỉ ký đổi** (D6, D37): bản ký Developer ID giữ Team ID nhưng đổi chứng chỉ từ Apple Development sang Developer ID. Chưa biết macOS có giữ trạng thái bật và chọn của bộ gõ qua lần đổi đó hay không. Câu này chỉ đo được ở beta đầu tiên ký Developer ID."

### Cài cho riêng mình hay cho cả máy

- 13/11/2026 (danh sách cắt giảm): chỉ cài cho từng tài khoản (`~/Library/Input Methods`); cài cho cả máy để sau khi có người dùng cần. Câu hỏi mở cũ, nguyên văn: "**Cài cho riêng mình hay cho cả máy** (D37, ý "Kiểm chữ ký"; cách duy nhất chặn việc thay bundle bộ gõ): cho người dùng chọn cài bộ gõ vào `~/Library/Input Methods` hoặc `/Library/Input Methods` để mọi tài khoản dùng được. Chưa thiết kế; khi làm phải sửa D16, D37, có thể cả D6 (`.pkg` hay app chủ xin quyền quản trị) và D7 (nâng cấp bản cả máy cần quyền quản trị). Cần trả lời: mỗi tài khoản vẫn phải tự bật bằng "+" không; bản ở hai thư mục cùng bundle ID thì macOS chạy bản nào; gỡ bản cả máy khi tài khoản khác còn bật; tài khoản đăng nhập sau khi cài có thấy nguồn ngay không (`docs/internal/history/ResearchLog.md` mục 1, kế hoạch vòng thử 8.2 cũ)."

### Vị trí thay chữ (câu hỏi A/B)

- 29/10/2026: "Đã chốt (29/10/2026): cách A." Số đo M2 lúc đó ghi pointer `docs/internal/Progress.md` (nay ở `docs/internal/history/LogM2.md`). "Slack không đo: người dùng chọn Telegram thay cho Slack (30/10/2026); số đo Telegram ghi trong `docs/internal/Progress.md`." Hướng lúc đó: "Hướng cho app bất đồng bộ: M3 thử gạch chân (D13) theo bundle ID, đo ở 0 ms rồi chốt. Máy tải nặng: đo ở M6."
- 10/11/2026 (rà soát tài liệu): số đo phím dồn sau khi sửa không chép ở đây nữa, dẫn sang D13.

### App Group với bản ký ad-hoc

- 29/10/2026: bản ký ad-hoc bị từ chối im lặng, cần Team ID ("29/10/2026, `scripts/selftest/app-group.sh`").
- 30/10/2026: bản có Team ID (Personal Team miễn phí, ký "Apple Development", 30/10/2026) chạy được.

### App chủ có sandbox được không

- 30/10/2026: "Đã chốt: không sandbox (D37)."

### Chrome/Terminal có cần quyền Accessibility không

- Trước M2 (nguyên văn): "Mốc M2 phải kiểm chứng `insertText(_:replacementRange:)` trên các app này. Mặc định nếu không được: dùng gạch chân cho các app đó (D13), không xin quyền Accessibility (N4, bảo mật). Mọi câu trên giao diện và website về gạch chân hay quyền truy cập để ô trống cho tới khi có kết quả (N5)."
- 30/10/2026: "Trả lời (30/10/2026): không cần. … Lỗi khi phím đến dồn là do các app này áp phím bất đồng bộ, không phải do thiếu quyền: M3 thử gạch chân (D13), xem câu hỏi A/B."

### Mục bỏ khỏi sổ ngày 11/11/2026

Khi sổ viết lại dạng tra cứu (11/11/2026), mục "Câu hỏi đã trả lời" bỏ khỏi sổ; luật vào N3 (hỏi ở mỗi phím có thay chữ), N4 (không xin quyền Trợ năng), D24 (mọi bản cần Team ID), D37 (không sandbox). Phần chuyển khỏi sổ, nguyên văn:

- Vị trí thay chữ: "Số đo M2 (bộ gõ tối thiểu; bản Debug, `scripts/selftest/typing`): `selectedRange` p50 ~0,17–0,62 ms. Tỉ lệ trong thời gian một phím có thay chữ (p50): gõ tay 6–8% ở Safari, Chrome và 17% ở Sublime Text; tự gõ 30 ms/phím 35–42% ở Safari, Chrome, VS Code, Terminal (ở các app này cả phím chỉ mất ~0,6–1,5 ms). Số đo trên bản Debug, có thêm một lần hỏi chẩn đoán sau mỗi lần thay (`ReplaceDiag.swift`, không có ở Release). Số đo Telegram (thay cho Slack) và các số khác: `docs/internal/history/LogM0ToM4.md`." "Safari đúng ở mọi tốc độ; Chrome, VS Code, Terminal đúng khi phím cách nhau ≥ 20 ms nhưng sai khi phím dồn (< 10–20 ms) vì các app này áp phím bất đồng bộ nên `selectedRange` là ảnh chụp cũ."
- App Group với bản ký ad-hoc: "bị từ chối im lặng (containermanagerd REJECTED, cfprefsd từ chối ghi), không có hộp thoại; cần Team ID (`scripts/selftest/app-group.sh`). Bản có Team ID (Personal Team miễn phí, ký 'Apple Development'): chạy được, containermanagerd APPROVED, không hộp thoại, không cần hồ sơ cấp phép vì nhóm có tiền tố Team ID; bộ gõ nhận cài đặt qua thông báo Darwin, tiến trình app mới đọc lại được giá trị. `synchronize()` của suite App Group vẫn trả về false dù ghi thành công, nên không dùng làm dấu hiệu lỗi." (Câu cuối nay ở `docs/internal/Architecture.md` mục DauShared.)
- Chrome/Terminal có cần quyền Accessibility không: "Ít nhất một bộ gõ IMK khác (VietTelex) ghi trong README rằng phải bật Accessibility mới gõ được trong Terminal, iTerm và các trình duyệt Chromium. Trả lời: không cần. Bộ gõ không có quyền Trợ năng mà vẫn thay chữ đúng trong Chrome, VS Code, Terminal khi phím cách nhau từ 20 ms (Chrome gõ tay cũng đúng)."

## D44. Văn xuôi tiếng Việt

- 20/11/2026 (người bảo trì giao agent điều phối chốt): ban hành D44. Quy định văn xuôi trong mọi tài liệu markdown phải viết thành câu tiếng Việt hoàn chỉnh, tự nhiên, rõ ràng và chuẩn xác cao nhất, bảo toàn tối đa ý nghĩa gốc và số liệu thực nghiệm. Bỏ các ngoại lệ miễn trừ làm ảnh hưởng đến trải nghiệm của người đọc. Thay thế quy tắc viết câu ngắn cũ ở `docs/CLAUDE.md`.
- 29/11/2026: thêm vế cho chữ trên trang web. Trang viết giọng trong sáng, trang nhã, dùng phép đối, từ láy và thành ngữ hợp nghĩa ở tiêu đề và câu dẫn; hướng dẫn, quyền riêng tư và hỏi đáp vẫn viết câu đủ ý. Lý do: chữ trên trang theo đúng luật viết tài liệu (câu nào cũng đủ chủ ngữ "Dấu" hay "Bản này") đọc khô cứng, như biên bản.
- 02/12/2026: thêm ngoại lệ cho `.claude/` (file agent, lệnh). Văn bản ở đó viết bằng tiếng Anh, còn chữ agent ghi vào tài liệu, chat và đầu ra của script vẫn theo D44. Trước đó `.claude/` theo D44 và được viết lại bằng tiếng Việt. Lý do: người đọc của các file này là agent, không phải người.

## D45. Trang web

- 24/11/2026: ban hành D45. Roadmap M8 trước đó ghi "Người dùng chốt công nghệ của trang web"; bản tiếng Anh của trang tải về trước đó thuộc M9.
- 24/11/2026: D45 đổi ý "Quyền riêng tư" từ "trang không đo người đọc (không analytics, không Speed Insights)" thành "Đo lượt xem" bằng Vercel Web Analytics và `@codefast/tracking` ở làn exempt.
- 29/11/2026: D45 thêm ý "Giao diện tối". Người bảo trì duyệt cùng chín đề xuất trực quan hoá trang web; artboard đề xuất liệt kê các cặp tương phản đã tính.
- 05/12/2026: D45 thay ý "Giao diện tối" bằng "Chỉ giao diện sáng". Người bảo trì chốt sau nghiên cứu trang Apple tiếng Việt (`color-scheme: only light`); bảng màu tối, ba artboard tối của trang web và lượt Lighthouse, ảnh chụp ở chế độ tối bỏ cùng lúc. Bản trước, nguyên văn:

> - **Giao diện tối:** trang theo chế độ sáng hay tối của hệ thống (`prefers-color-scheme`), không có nút chuyển riêng. Bảng màu tối dựng từ màu thương hiệu, mọi cặp chữ và nền đạt tương phản WCAG AA; Son vẫn chỉ nằm trong biểu tượng.

- 29/11/2026: sổ rút gọn, mỗi mục còn luật, hệ quả đã chấp nhận và một hai câu lý do; luật không đổi. Bản trước của các đoạn đã rút gọn hay chuyển khỏi sổ, nguyên văn:

> - **Công nghệ:** trang web dựng bằng TanStack Start bản React và Tailwind CSS. Mọi trang prerender thành HTML tĩnh lúc build. Trang không có server lúc chạy, không dùng Nitro và không dùng API mà TanStack ghi là thử nghiệm. Vercel phục vụ thư mục đầu ra như file tĩnh.
> - **Chỗ đặt:** mã trang nằm trong repo của Dấu, ở `site/`. `site/appcast.xml` giữ nguyên chỗ. Bản build chép nó nguyên byte vào đầu ra. Trang đọc lúc build đúng các file dữ liệu mà app dùng, như danh sách tương thích và danh sách người ủng hộ (D39 (Ủng hộ dự án)).
> - **Ngôn ngữ:** trang có tiếng Việt ở `/` và tiếng Anh ở `/en`, từ M8. `x-default` trỏ về `/en`, theo cách D41 (Ngôn ngữ giao diện) lùi về tiếng Anh. Trang không tự chuyển theo ngôn ngữ trình duyệt. Khi app mở trang web, app chọn bản theo ngôn ngữ app đang hiện (D41).
> - **Đo lượt xem:** trang đếm lượt xem bằng Vercel Web Analytics, không cookie và không định danh người đọc. Sự kiện trên trang (bấm tải về, sao chép lệnh Homebrew, đổi ngôn ngữ) đi qua `@codefast/tracking`, chỉ ở làn không cần đồng ý (`consentRequirement: "exempt"`): không định danh ẩn danh, không banner xin đồng ý, không Google Analytics hay mạng quảng cáo. Vercel chỉ nhận sự kiện tuỳ chỉnh ở gói Pro trở lên. Ở gói Hobby, trang vẫn gửi sự kiện qua `@codefast/tracking` nhưng Vercel chỉ ghi lượt xem; mã giữ sẵn để khi lên Pro thì có số sự kiện ngay, đổi lại 2,9 KB JS chưa có tác dụng. Trang không gọi bên thứ ba; script và điểm nhận số liệu của Vercel nằm trên cùng tên miền. Phông tự phục vụ trên cùng tên miền.
>
> **Vì sao:**
>
> - Người dùng chọn họ TanStack bản React, Tailwind CSS và hai ngôn ngữ ngay từ M8. Trang tĩnh đủ cho nội dung của `docs/internal/Website.md`. Đo trên trang thử đầy đủ, Lighthouse đạt 100 ở cả bốn hạng mục trên điện thoại và máy tính ([`docs/internal/research/WebsiteStack.md`](../research/WebsiteStack.md)).
> - Nitro chỉ cần khi trang render lúc chạy. Preset tĩnh của Nitro làm được cùng việc với `vercel.json` nhưng còn là bản RC và thay prerender của TanStack Start. API thử nghiệm (Deferred Hydration, Server Components) chỉ bớt vài KB JS khi hiệu năng đã là 100, đổi lại có lỗi mở làm mất HTML dựng sẵn.
> - Repo chung giữ appcast và dữ liệu dùng chung trên một đường: địa chỉ feed nằm trong mọi bản app đã phát hành nên không đổi được. Script phát hành đọc `site/appcast.xml` trên `main`. Repo riêng chỉ bớt CI và pull request lẫn lộn, đổi lại appcast và dữ liệu phải đi qua hai repo.
> - Người dùng chọn đo trang để cải thiện nó. Mức đo giới hạn ở đếm không cookie, không định danh để giữ tinh thần D8 (Không telemetry): đếm như vậy không cần banner xin đồng ý, không gửi gì tới Google hay mạng quảng cáo. Mục Quyền riêng tư của trang nói đúng điều trang làm. Dùng đủ `@codefast/tracking` (banner, định danh ẩn danh, phần server hỏi vùng) bị loại vì cần server lúc chạy, trái với trang tĩnh.
> - Người dùng chốt ngày 24/11/2026.
>
> **Xem thêm:** nội dung trang ở [`docs/internal/Website.md`](../Website.md), cấu hình và số đo ở [`docs/internal/research/WebsiteStack.md`](../research/WebsiteStack.md).

