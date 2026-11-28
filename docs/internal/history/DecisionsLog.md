# Nhật ký sổ quyết định

Lưu trữ cách từng nguyên tắc và quyết định trong `docs/Decisions.md` đã thay đổi: ngày, ai chốt, bản trước, cách nói cũ và các lần đo dẫn tới thay đổi. Tài liệu này ghi lại quá khứ, không sửa cho khớp hiện trạng; luật hiện hành chỉ đọc ở `docs/Decisions.md`. Các mục chuyển nguyên văn từ sổ quyết định khi viết lại sổ theo dạng tên – luật – vì sao (09/11/2026), nên còn giữ mã nội bộ của thời đó (E1–E9 là câu hỏi trong `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9.8; câu hỏi A/B, cách A/B là hỏi vị trí con trỏ ở mỗi phím hay tự cộng dồn vị trí; K1, T4, vòng E, vòng U là bước đo trong `docs/research/M5-INSTALL.md`). Lần đổi sau: thêm một dòng có ngày dưới đúng mục.

## Đầu sổ

- Lời dẫn đầu sổ trước 09/11/2026: "Muốn đổi một quyết định: sửa ở đây, ghi lý do và ngày, trong cùng commit với thay đổi mã."
- 09/11/2026: viết lại sổ theo dạng tên – luật – vì sao, người dùng duyệt; ngày, người quyết và bản trước chuyển sang file này. Nghĩa của mọi nguyên tắc và quyết định giữ nguyên.

- 11/11/2026: sổ viết lại dạng tra cứu (phiên chính, theo rà soát tài liệu): mục lục có bảng số – tên – luật một dòng, mỗi N và D là một tiêu đề riêng (có liên kết trên GitHub), mỗi quyết định gồm luật, hệ quả đã chấp nhận, vì sao, xem thêm. Thuật toán, hằng số và cách mã làm chuyển sang `docs/internal/Architecture.md`; ngày, số lượt đo và bảng số đo chuyển vào file này (các mục ghi "chuyển khỏi sổ 11/11/2026" bên dưới). Mục "Câu hỏi đã trả lời" bỏ: luật vào N3, N4, D24; số đo vào mục cùng tên cuối file này. Số và tên mọi N, D giữ nguyên; luật không đổi, trừ D7, D13, D14 (ghi ở từng mục).

- 12/11/2026 (người dùng duyệt, sau ba lượt kiểm toán tài liệu so với mã): sửa câu cho khớp mã, không đổi hành vi, ở N3 (khi nào hỏi vị trí; "Vì sao" không còn đọc thành trái D11), D20 (chỉ ô đang nhận ký tự xoá; app không trả chữ thì không đọc lại tới lần kích hoạt sau), D21 (VNI thêm w), D30 (công tắc cũng điều khiển khôi phục giữa từ, D33), D37 (tìm bản chủ theo bundle ID), D42 (lời gọi chẩn đoán nằm ngoài thời gian đo), D43 (Ghostty sai một, hai từ đầu; D20 chỉ tắt ở ô đang nhận ký tự xoá; thêm cặp D13 × D43 với gạch chân thắng); thêm hàng `[ ]` thành ơ ư (D27) vào "Đã biết nhưng không làm". Bản trước của từng câu: lịch sử git của `docs/Decisions.md` (commit này). D8 giữ nguyên; mã đổi theo D8.

- 13/11/2026 (người dùng chọn năm việc của danh sách cắt giảm, nhánh `slim/cut-list`): thu phạm vi trước bản thử đầu. Bản trước, nguyên văn:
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

- 13/11/2026 (người dùng duyệt, nhánh `slim/cut-list`): D9 thêm ý thanh công cụ cao như nhau trên mọi trang và hệ quả đã chấp nhận trên macOS 14–25. Lý do: bỏ cụm Lùi/Tiến làm thanh co lại ở ba trang không có nút (đo trên macOS 27.2, nút đóng từ 18,18 xuống 8,8, tiêu đề nhỏ), cửa sổ đổi dáng khi chuyển trang. Bốn cách đã đo cùng một lượt, kèm một lần không cách nào để đối chứng: `toolbar(.visible, for: .windowToolbar)` và `.unified(showsTitle: true)` không có tác dụng; `ToolbarSpacer` (macOS 26+) và một mục trong suốt tự làm giữ được thanh; chọn `ToolbarSpacer` vì là mục của hệ thống, không phải view giả. Bản trước, nguyên văn: "**Vỏ cửa sổ Cài đặt:** không có cụm Lùi/Tiến (bốn trang, sidebar luôn hiện); tiêu đề trang là `navigationTitle` của hệ thống; không tự vẽ tiêu đề, không ẩn tiêu đề cửa sổ bằng cách với vào `NSWindow`."; "**Hệ quả đã chấp nhận:** ô tìm sidebar dùng lề chuẩn của sidebar nên ô tìm và hàng đầu lệch System Settings 1–2 pt; không chỉnh lề cho khớp pixel."

- 16/11/2026 (người dùng chốt, thống nhất thuật ngữ; luật ở `docs/internal/Glossary.md` mục "Từ dễ hiểu hai nghĩa"): đổi tên D28 và D37 (ghi dưới từng mục), "bỏ dấu" nghĩa xoá thành "xoá dấu", "cài đặt" làm động từ thành "cài", "phím dấu" nghĩa hẹp thành "phím dấu thanh", "nguồn nhập liệu" thành "nguồn đầu vào". Luật không đổi. Bản trước của từng câu: lịch sử git của `docs/Decisions.md` (0ea31f3).

- 22/11/2026 (người dùng duyệt, dọn dẹp sau khi N3 đổi sang Dấu tự chèn ký tự): sửa câu cho khớp mã, không đổi hành vi. N3 thêm ba loại phím đi thẳng mà mã đã để đi thẳng nhưng sổ chưa nêu: phím chết, sự kiện mang nhiều ký tự và phím đến trong lúc đang xử lý phím trước (D18). D20, D26, D30, D33, D36 và câu hỏi mở "Từ tiếng Anh gõ nhầm rồi ⌫ trong từ" đổi "đi thẳng" thành "chèn nguyên" ở các chỗ nói về ký tự engine để nguyên, vì từ 22/11 "đi thẳng" trong N3 chỉ còn nghĩa là phím để app tự xử lý. D22 trích đúng nhãn giao diện "Cho phép phụ âm z, f, w, j" thay cho "Cho phép z, f, w, j". Bản trước của từng câu: lịch sử git của `docs/Decisions.md` (commit này).

## Nguyên tắc

### N3. Ít lời gọi vào ứng dụng đích

- Tên cũ: "Tối thiểu lời gọi vào ứng dụng đích khi đang gõ."
- 29/10/2026: "Sửa 29/10/2026 theo số đo M2, xem câu hỏi A/B; bản trước: 'Không hỏi ngược ứng dụng đích khi đang gõ liên tục'."
- 30/10/2026: bổ sung ngoại lệ của "Thêm dấu cho từ đã gõ" (D20) ở phím dấu/biến đổi đầu tiên khi bộ đệm trống ("bổ sung 30/10/2026").
- 02/11/2026: bổ sung ngoại lệ đọc chữ trước con trỏ khi lệch vị trí ở phím có thay chữ và ở phím dấu/biến đổi đầu tiên trong một từ đã hết hợp lệ (D11) ("bổ sung 02/11/2026").
- 05/11/2026: bổ sung phím chữ cái vào ngoại lệ của D20 ("bổ sung 05/11/2026, E8").
- 10/11/2026: ngoại lệ đọc chữ khi lệch vị trí nay tính cả lần thay đầu của một từ, so với vị trí Dấu tự theo dõi (D11), người dùng duyệt; số lời gọi tối đa mỗi phím không đổi.

- 11/11/2026: thêm ngoại lệ của D43: một lần đọc chữ trước con trỏ khi sắp nhận ra ô, tối đa một lần mỗi lần kích hoạt (rà soát bảo mật, người dùng duyệt).

- 11/11/2026 (sổ viết lại): ba ngoại lệ đọc chữ (D11, D20, D43) gộp thành một ý dẫn số, chi tiết ở từng quyết định; thêm luật đã chốt trong "Câu hỏi đã trả lời" (vị trí thay chữ) là hỏi `selectedRange` ở mỗi phím có thay chữ, không tự cộng dồn vị trí. Lý do cũ dẫn tới mục "Câu hỏi đã trả lời" nay dẫn tới file này.

- 23/11/2026 (người dùng duyệt, cùng thay đổi của D11 "Ô chỉ giữ từ trước con trỏ"): ý hỏi vị trí thêm câu về ô chỉ giữ từ trước con trỏ; ý "Ngoại lệ sau ⌫ chưa áp" tính vị trí chờ theo hệ vị trí đang dùng; "Vì sao" nói vị trí trong chữ ô nhận đang giữ thay cho vị trí tuyệt đối. Bản trước, nguyên văn: "Nếu `selectedRange` đầu tiên trả đúng vị trí Dấu theo dõi cộng số đơn vị ⌫ xoá, nghĩa là app chưa áp ⌫,"; "**Vì sao:** `insertText(_:replacementRange:)` cần vị trí tuyệt đối của từ đang gõ. Chỉ cộng dồn từ một vị trí gốc thì không biết lúc app tự sửa chữ hay con trỏ đi chỗ khác. VS Code đổi gốc toạ độ. Vị trí Dấu tự theo dõi chỉ dùng khi chữ đọc được chứng minh app trả lời chậm (D11, ý "App trả lời chậm")." Bằng chứng: `docs/internal/research/MonacoInput.md` mục 5 và 6, `docs/internal/Compatibility.md` mục 5.4.

- 26/11/2026 (người dùng duyệt): thêm ý "Ngoại lệ gõ đè vùng chọn" và đoạn "Vì sao" của nó; danh sách phím đi thẳng nêu thêm phím gõ đè vùng chọn. Trước đó mọi ký tự engine để nguyên đều do Dấu chèn, kể cả khi ô có vùng chọn. Bằng chứng: `docs/internal/Compatibility.md` mục 5.10.

### N4. Không tự đổi cài đặt hệ thống

- Tên cũ: "Không tự ý đổi cài đặt hệ thống của người dùng."
- 30/10/2026: "Sửa 30/10/2026, M5; bản trước: 'Chỉ hướng dẫn hoặc mở đúng màn hình Cài đặt'."
- 04/11/2026: nút "Bật Dấu"/"Bật lại" xoá bộ đệm danh sách nguồn nhập liệu và thoát System Settings ("người dùng chốt 04/11/2026; thêm bộ đệm của từng app cùng ngày").

- 11/11/2026 (sổ viết lại): hai ý về "Bật Dấu" và "Gỡ cài đặt" gộp thành một ý dẫn D37, D16; thêm "Dấu không xin quyền Trợ năng", chuyển từ câu hỏi đã trả lời "Chrome/Terminal có cần quyền Accessibility không".
- 16/11/2026 (người dùng duyệt, sau kiểm toán M6): "đã bỏ Dấu bằng "–"" viết đủ "đã bỏ Dấu khỏi nguồn đầu vào bằng "–"" (`docs/internal/Glossary.md` mục "Từ dễ hiểu hai nghĩa"). Luật không đổi.

## Quyết định

### D1. Nền tảng

- 23/11/2026 (người dùng giao phiên chính ghi): Dấu chạy được trên máy Intel. Bản Release universal của commit `2ab6cd5`, ký Apple Development, cài từ DMG trên một máy Intel Core i5 chạy macOS 15.8.1 (24H32); onboarding, bật và gõ thử đều đạt, không cần đăng xuất. Bản trước, nguyên văn: "Dấu mới được kiểm trên macOS 27 và Apple silicon. Beta đầu tiên nói rõ điều đó và không hứa macOS 14–26 hay máy Intel tới khi kiểm (N5 (Chỉ hứa điều đã kiểm chứng))."

### D2. Chuyển Việt/Anh

- 30/10/2026: "Sửa 30/10/2026; bản trước: hai input mode 'Tiếng Việt'/'Tiếng Anh' trong Dấu. Lý do: chế độ Anh chỉ cho phím đi thẳng, trùng bàn phím tiếng Anh của macOS (N1); nằm ở nhóm 'Tiếng Anh' trong danh sách thêm nguồn nên người dùng không tìm thấy; làm mất các tiện ích chỉ nguồn của macOS có, như dùng Caps Lock để chuyển sang/về bàn phím tiếng Anh. Từ tiếng Anh lẫn trong câu Việt đã có D4 lo."

### D4. Từ nước ngoài

- 29/10/2026: "Sửa ngày 29/10/2026; bản trước dùng danh sách từ tiếng Anh nhúng sẵn."
- 29/10/2026: "Bổ sung 29/10/2026: Architecture.md ghi 'Space/dấu câu' trong khi D4 chỉ ghi Space; thống nhất theo cách này." (Ranh giới từ.)
- 29/10/2026: "Mốc khôi phục" thêm vào D4.
- 30/10/2026: "Cũng chỉ reset, không khôi phục (bổ sung 30/10/2026, khớp mã M2): đổi cài đặt, đổi nguồn nhập liệu, đổi ô nhập hoặc ứng dụng giữa chừng một từ."
- 30/10/2026: "Giới hạn đã biết — tự sửa chính tả của macOS" ghi ngày 30/10/2026, kèm việc cần làm: "Ghi vào ma trận tương thích ở M3."

- 11/11/2026: giới hạn "tự sửa chính tả của macOS" mở rộng sau lượt /dogfood và chẩn đoán (nhật ký Progress 11/11), người dùng duyệt: tự sửa chạy với mọi bộ gõ (Telex của Apple, bản thử chèn bằng `insertText`), đổi cả chữ cái đứng một mình ("d" → "Đ") và nối sang ý mới của D20. Bản trước bắt đầu: "từ macOS 27.2, ở app bật tự sửa chính tả, hệ thống có thể sửa chữ tiếng Anh vừa gõ thành chữ tiếng Việt khi phía trước là câu tiếng Việt".
- 11/11/2026: thêm ca từ quên dấu bị sửa thành từ khác ("cat" → "cắt") và bong bóng gợi ý, sau khi đo ở nhịp giống người (tự sửa ở dấu cách không phụ thuộc nhịp); người dùng chọn ghi giới hạn thay vì mở rộng ý D20 "Từ hệ thống vừa sửa" (áp phím lên từ Dấu đã trả).
- 11/11/2026: "Vì sao" của phần chỉ reset viết lại. Bản trước: "Mũi tên, Esc, click và tổ hợp phím chỉ reset vì lúc đó con trỏ có thể đã đi chỗ khác, ghi lại chữ dễ thay sai vùng." Câu đó trái với D20, nơi phím sau reset vẫn sửa chữ trước con trỏ; nay nói rõ lý do là không khôi phục theo chuỗi phím cũ và D20 chỉ sửa chữ đọc lại được (rà soát bảo mật, người dùng duyệt).

- 11/11/2026 (sổ viết lại): đoạn "Giới hạn đã biết — tự sửa chính tả của macOS" rút còn luật. Phần chuyển khỏi sổ, nguyên văn: "Nó có thể sửa chữ tiếng Anh thành chữ tiếng Việt khi phía trước là câu tiếng Việt ('…Sunrise car␣' → 'cả'), kể cả khi gõ bằng bàn phím U.S. Việc này xảy ra sau khi Dấu đã trả đúng 'car' nên đè lên kết quả gõ đúp ('carr' → 'car'). Chữ cái đứng một mình cũng bị đổi ('Mình chọn phương án d.' → 'Mình chọn phương án Đ.'). … Từ quên dấu có thể bị sửa thành từ khác ý người gõ ('Bé xây lâu đài cat␣' → 'cắt'); quay lại thêm dấu lúc đó tính trên chữ đang hiện ('cắt' + ⌫s → 'căts'), Dấu không đoán từ người gõ định viết. Các ca đã thấy đều là chữ còn thiếu dấu lúc bấm dấu cách; từ đã gõ dấu ngay trong từ không bị sửa ở lần đo nào ('Bé xây lâu đài cats␣' → 'cát', gõ tay). Hệ thống hiện chữ định sửa trong một bong bóng dưới từ khi người gõ dừng sau từ; dấu cách chấp nhận."

- 17/11/2026 (người dùng duyệt, sau kiểm toán số đo; luật không đổi): "từ macOS 27.2" thành "trên macOS 27.2 (bản đã đo)", vì chưa đo bản trước.

### D5. Quy tắc theo ứng dụng

- 30/10/2026: "Sửa 30/10/2026 cùng D2; bản trước: quy tắc có 'chế độ khi mở app' và tuỳ chọn nhớ chế độ theo app. Lý do: khi bỏ chế độ Anh, đổi sang U.S. phải gọi `TISSelectInputSource` từ bộ gõ; đo 30/10/2026: lệnh đổi được nguồn nhưng bước macOS báo cho app đang gõ bị sandbox chặn (`deny mach-lookup com.apple.tsm.portname`, per-pid), thêm temporary-exception không gỡ được; còn khi U.S. đang bật thì Dấu không nhận sự kiện nào để đổi lại. Thêm một tiến trình chạy nền chỉ để đổi nguồn là không đáng."

- 17/11/2026 (người dùng duyệt, sau kiểm toán các lượt đo trước `0bf8d3f`): câu "Đo được" trong "Vì sao" sửa cho đúng điều đã đo; luật không đổi. Bản trước, nguyên văn: "Đo được: lệnh đổi được nguồn nhưng bước macOS báo cho app đang gõ bị sandbox chặn (`deny mach-lookup com.apple.tsm.portname`, per-pid), thêm temporary-exception không gỡ được;"

### D6. Phát hành

- 17/11/2026 (người dùng chốt): cask Homebrew nằm trong tap riêng `codefastlabs/homebrew-tap`, chuyển vào `homebrew/cask` khi repo đạt ngưỡng nổi bật. Lý do: tra ngày 17/11/2026 thấy tên `dau` còn trống trong `homebrew/cask` (không cask, không formula nào trùng), nhưng repo 0 sao, dưới ngưỡng nhận gói. Bản trước, nguyên văn: "GPLv3. DMG ký Developer ID + notarize trên GitHub Releases. Homebrew cask (khai báo `auto_updates true`) sau bản thử đầu. Không có Mac App Store."
- 18/11/2026 (người dùng chốt, khi rà kịch bản phát hành): "sau bản thử đầu" đổi thành "từ bản thử đầu", ở thân và mục lục, cho khớp phần lý do và Roadmap M7 (bản thử đầu cài được bằng `brew`); luật không đổi. Thêm ý "Cask theo bản nào" (trước đó chỉ ghi trong `docs/internal/Releasing.md`).

- 18/11/2026 (người dùng chốt, theo D7 cùng ngày): cask và nút "Tải về" trên trang web theo giai đoạn như kênh mặc định. Bản trước, nguyên văn: "khi chỉ có một kênh (D7 (Cập nhật và loại bản dựng)), cask trỏ vào bản mới nhất đã công bố, kể cả beta; khi có kênh Beta, cask chỉ trỏ vào bản ổn định."

- 28/11/2026 (chủ dự án chốt trong chat): beta đầu tiên ra trước khi có Developer ID, ký Personal Team và không notarize; bản chính thức đầu tiên chờ một beta ký Developer ID. Bản trước, nguyên văn: "Bản phát hành là DMG ký Developer ID và notarize, đăng trên GitHub Releases."; mục lục: "Dấu phát hành theo GPLv3 dưới dạng DMG đã ký và notarize."

### D7. Cập nhật và loại bản dựng

- Tên cũ: "Cập nhật".
- 05/11/2026: "Loại bản dựng (người dùng chốt 05/11/2026)."
- 09/11/2026: câu "`dau-version.sh` cũng trả lời được" (cấu hình build và commit) sửa thành "cho biết commit của từng bản đã cài": script không in cấu hình build; luật không đổi.

- 11/11/2026: thêm ý "Thay bộ gõ đã cài" ở D37 và dẫn sang từ ý "Cài bản mới lúc người dùng không gõ"; ghi điều mã đã làm mà sổ chưa nói (`docs/internal/research/InputMethodInstall.md` mục 6.2), phiên chính chốt. Số hiển thị ví dụ đổi từ "1.3 beta 2" thành "1.3.0 beta 2" (tag `v1.3.0-beta.2`) cho khớp dạng ba số của D25 và mã; luật không đổi.

- 17/11/2026 (người dùng chốt khi lập kế hoạch M7): thêm URL appcast `https://dau.codefastlabs.com/appcast.xml` (chọn thay cho GitHub Pages, buộc URL vào GitHub và `releases/latest/download`, không tính bản prerelease); chỉ bản chính thức có URL appcast; kênh Beta bật trong app, không có cask riêng; bản thử đầu "0.1.0 beta 1". Ba ý về loại bản lấy từ câu hỏi mở "Loại bản dựng".
- 17/11/2026 (người dùng chọn khi duyệt artboard M7): cửa sổ chuẩn của Sparkle thay cho thẻ cập nhật sáu trạng thái và thông báo tự vẽ (artboard "Trạng thái thẻ cập nhật", "Thông báo cập nhật" bỏ khỏi canvas); chỉ kiểm tra lúc Dấu mở; không cài ngầm. Bản trước, nguyên văn: "Cài bản mới lúc người dùng không gõ, sau đó dừng tiến trình bộ gõ cũ để hệ thống nạp bản mới; cách thay bộ gõ đã cài ở D37, ý "Thay bộ gõ đã cài"." Phương án đã loại: giữ bản tự vẽ (cần user driver riêng); thêm kiểm tra khi Dấu không mở (tiến trình nền, để sau bản thử đầu).
- 18/11/2026 (người dùng chốt, từ so sánh với cách Apple đánh số phiên bản): số hiển thị luôn là ba số nguyên, chữ beta chỉ ở tag, GitHub và appcast; bản ổn định là tệp nhị phân của beta cuối, không dựng lại; bản thử đầu là tag `v0.1.0-beta.1`, số hiển thị "0.1.0". Bản trước, nguyên văn: "**Số phiên bản:** `CFBundleVersion` là số build tăng dần, Sparkle so sánh bằng số này; số hiển thị dạng "1.3.0 beta 2", tag git dạng `v1.3.0-beta.2`; bản ổn định dựng lại từ cùng commit với bản beta cuối, số hiển thị không có chữ beta. Bản thử đầu là "0.1.0 beta 1" (tag `v0.1.0-beta.1`)." Phương án đã loại: giữ chữ beta trong số hiển thị (bản ổn định phải dựng lại, thành tệp chưa ai chạy).
- 17/11/2026 (người dùng đồng ý đề xuất của phiên chính): thêm "Hệ quả đã chấp nhận" về ⌘Q giữa lúc cài (Sparkle cài lúc thoát mà không mở lại Dấu); app-ui-dev phát hiện khi đọc `SPUUserDriver.h` lúc nối Sparkle. Phương án đã loại: thêm mã ép mở lại Dấu sau khi cài.

- 18/11/2026 (người dùng chốt trong chat): hai kênh Beta và Chính thức từ beta đầu tiên, người dùng chọn trong app; kênh mặc định theo giai đoạn lúc cài, tức chưa có bản chính thức thì Beta, đã có thì Chính thức, sau đó chỉ người dùng đổi; lựa chọn Chính thức hiện nhưng tắt khi appcast chưa có bản chính thức. Đổi từ ngữ cho ba trục loại bản: "bản chính thức" (bản CI ký) thành "bản phát hành", "bản ổn định" thành "bản chính thức", "bản thử đầu" thành "beta đầu tiên". Phương án đã loại: giữ một kênh tới khi có tín hiệu cần kênh Beta; nhịp phát hành cố định. Bản trước, nguyên văn: "Sparkle 2 nằm trong app chủ, appcast ký EdDSA, một kênh. Kênh Beta và phát hành theo đợt để sau bản thử đầu."; "Khi có kênh Beta, người dùng bật kênh đó trong app; không có cask Homebrew riêng cho Beta (D6 (Phát hành))."; "Kênh: một kênh; Ổn định/Beta khi có kênh Beta, chỉ ở bản chính thức."; các câu khác: lịch sử git của `docs/Decisions.md` (commit này).

- 28/11/2026 (chủ dự án chốt, cùng D6): bản phát hành định nghĩa theo quy trình dựng và danh tính phát hành của D6; thêm ý "Chuyển danh tính ký". Bản trước, nguyên văn: "Theo người ký, **bản phát hành** là bản ký Developer ID của codefastlabs, đã notarize và chỉ dựng bằng quy trình phát hành trên CI. Mọi bản khác (ký Personal Team, bản người khác tự build hay bản fork) là **bản phát triển**."; "Bản phát triển không bao giờ bị Sparkle thay bằng một bản khác Team ID."

### D8. Không telemetry

- 02/11/2026: nhật ký từng phím chỉ ở bản Debug, bật bằng `DauPerfLog` ("người dùng chốt 02/11/2026").

- 11/11/2026: thêm ý log bộ gõ ở bản phát hành không ghi app đích hay thời điểm theo từng lần kích hoạt (hai dòng log Release từng ghi bundle ID ở mức công khai; rà soát bảo mật, người dùng duyệt).

- 17/11/2026 (người dùng chọn khi duyệt artboard M7): bỏ đường email, chỉ còn GitHub issue điền sẵn; nút "Sao chép nội dung" bỏ khỏi sheet báo lỗi. Bản trước, nguyên văn: "Không telemetry. Báo lỗi qua GitHub issue điền sẵn hoặc "Sao chép nội dung" để gửi email." Lý do: repo chưa có địa chỉ email nhận báo lỗi.

- 18/11/2026 (theo D7 cùng ngày, đổi từ ngữ): "bản phát hành" ở D8 nghĩa là cấu hình Release, viết lại thành "bản Release"; luật không đổi.

### D9. Giao diện

- 29/10/2026: bản trước của chuẩn đối chiếu: "Bố cục, chữ, khoảng cách theo mockup; riêng hình dáng control do macOS vẽ", chốt 29/10/2026.
- 29/10/2026: "Màu (chốt 29/10/2026)".
- 02/11/2026: "Chuẩn đối chiếu (sửa 02/11/2026)"; canvas trước, người dùng duyệt, rồi mới sửa mã ("người dùng chốt 02/11/2026"). "Lý do: app dựng bằng UI thuần nhưng lại chỉnh thông số cho khớp mockup (ví dụ lề hàng sidebar), vừa trái N1 vừa dễ vỡ khi macOS đổi; người dùng chốt 02/11/2026."
- 02/11/2026: nút mở/thu "Nâng cao": "đo macOS 27.2, 02/11/2026; lý do cũ 'thụt lề sai bố cục' không còn đúng".
- 05/11/2026: "Vỏ cửa sổ Cài đặt (người dùng chốt 05/11/2026; `docs/internal/research/SwiftUIWindowAPI.md`, đo bằng app thử)".
- 05/11/2026: ngoại lệ "theo HIG" cho sidebar (sidebar kéo thu được); cách đã loại cùng ngày: "duyệt cây view tìm `NSSplitView` mà `NavigationSplitView` dựng, phủ view lên đường chia".
- 06/11/2026: "Sidebar cố định như System Settings (người dùng chốt 06/11/2026, thay ngoại lệ 'theo HIG' ngày 05/11/2026: kéo thu sidebar bị giật và System Settings không cho thu)."

- 11/11/2026 (sổ viết lại): bỏ chi tiết dựng `NSSplitViewController` (`canCollapse = false`, `canCollapseFromWindowResize = false`, độ dày tối thiểu bằng tối đa, `NSHostingController`, `sceneBridgingOptions`, `NSSearchField` `controlSize = .large`) và số "sidebar rộng 232"; cách dựng ở `docs/internal/Architecture.md` mục "Cửa sổ Cài đặt", số đo ở `docs/internal/research/SystemSettingsReference.md`. Luật không đổi.
- 24/11/2026 (người dùng duyệt artboard): glyph của ô icon sidebar đổi từ nét sang trắng đặc, Dấu vẫn tự vẽ glyph thay vì dùng SF Symbols. Lý do: glyph nét 1 pt chiếm 10–11 pt của ô 20 trông nhỏ hơn icon System Settings (12–15 pt, đo trên macOS 27.2). Bản trước, nguyên văn: "Ô icon sidebar dùng `systemBlue/systemPurple/systemOrange/systemGreen` (glyph nét theo mockup)."

### D11. Kiểm tra ngữ cảnh

- 30/10/2026: "Sửa 30/10/2026 theo chốt A/B; bản trước: 'chỉ đọc lại khi có dấu hiệu lệch', vị trí tuyệt đối để ngỏ." Bản viết lúc đó: "hỏi `selectedRange` một lần để lấy vị trí tuyệt đối (cách A, N3)".
- 02/11/2026: gợi ý tự hoàn thành ("người dùng chốt 02/11/2026; trước đó mọi vùng bôi đen đều tính là lệch, 'gox' trong thanh địa chỉ Chrome").
- 02/11/2026: dựng lại khi lệch ("người dùng chốt 02/11/2026: bấm chuột vào thanh địa chỉ Chrome không được báo cho bộ gõ, 'tieemf' thành 'tieemf'").
- 02/11/2026: từ đã hết hợp lệ ("người dùng chốt 02/11/2026: ⌘A trong thanh địa chỉ Chrome là phím tắt menu, không tới bộ gõ, 'tốt', ⌘A, 'toots' ra 'toots' và hỏng tới dấu cách").
- 10/11/2026: thêm ý "App trả lời chậm" (thay ở vị trí Dấu tự theo dõi khi `selectedRange` lùi tối đa 2 chữ), người dùng duyệt. Bản trước: "Vị trí khác dự đoán (app tự sửa chữ, con trỏ đã đi chỗ khác) thì reset bộ đệm, không thay chữ." Câu trong "Câu hỏi đã trả lời" (vị trí thay chữ) trước đó: "Tự cộng dồn vị trí cũng không cứu được (vị trí gốc cũng là ảnh chụp cũ; VS Code đổi gốc toạ độ). Hướng cho app bất đồng bộ: gạch chân theo D13".
- 10/11/2026: ý "App trả lời chậm" viết lại theo mã (50b67ec và bản sửa ca đầu văn bản), người dùng duyệt: chạy ở mọi tốc độ gõ; giới hạn chậm là 2 thao tác cộng số thao tác của loạt phím dồn; vùng thay luôn kết thúc ở vị trí Dấu theo dõi; ở đầu văn bản, trong cùng loạt phím dồn, không cần chữ của app để so. Bản trước: "Khi kiểm: `selectedRange` lùi sau vị trí đó tối đa 2 chữ và phím trước cách ít nhất 50 ms"; "Phím dồn dưới 50 ms: chưa áp dụng (M6)". Câu trong "Câu hỏi đã trả lời" (vị trí thay chữ) trước đó: "App chậm mà phím cách từ 50 ms: Dấu dùng vị trí tự theo dõi, kiểm bằng chữ đọc được (D11, M6). Phím dồn dưới 50 ms: chưa có cách, đang làm ở M6".
- 10/11/2026 (rà soát tài liệu, người dùng duyệt): bỏ dòng "Chỉ đọc chữ từ ứng dụng (`attributedSubstring`) cho tính năng \"Thêm dấu cho từ đã gõ\" (D20)", trái với ba chỗ đọc chữ khác của chính D11. "Vì sao": "Telex của Apple cùng điều kiện ra chữ 2/3 lượt" thành 2 ô đo hợp lệ, ô thứ ba là đo hỏng do cách script chuyển nguồn; số đo phím dồn chỉ còn ghi ở D13.

- 11/11/2026 (sổ viết lại): ý "App trả lời chậm" rút còn luật và bất biến; giới hạn chậm (`lateLimit` 2 thao tác cộng loạt phím dồn dưới 50 ms) và điều kiện so chữ khi chậm quá giới hạn chỉ còn ở `docs/internal/Architecture.md` mục "App trả lời chậm". Số đo chuyển khỏi sổ, nguyên văn từ "Vì sao": "Thay theo vị trí đó sai 3/3 lượt, thay theo vị trí Dấu tự theo dõi đúng 3/3; Telex của Apple cùng điều kiện ra chữ ở cả 2 ô đo hợp lệ, ô thứ ba là đo hỏng do cách script chuyển nguồn (M6, 09–10/11/2026)"; "sau khi sửa, ca đó đúng mọi lần nó xảy ra (10/11/2026)" (ca đầu văn bản trong VS Code).
- 16/11/2026 (người dùng duyệt, sau kiểm toán M6): ý "App trả lời chậm" thêm câu nói rằng cùng phép chứng minh dùng cho lần đọc chữ của D20 và của ý "Từ đã hết hợp lệ" (mã đã làm vậy trong M6, trước chỉ ghi ở `docs/internal/Architecture.md`). "Vì sao": câu cũ "Telex của Apple cùng điều kiện ra đúng" nói mạnh hơn số đo (Apple ra chữ của chính nó, có "Hocj", "mêting"), nay là "ra cùng chữ như khi trang rảnh (2 ô đo hợp lệ)".

- 17/11/2026 (người dùng duyệt, sau kiểm toán các lượt đo trước `0bf8d3f`): số ô đối chứng Telex của Apple ghi đủ. Bản trước: "(2 ô đo hợp lệ)".

- 17/11/2026 (người dùng duyệt, sau kiểm toán số đo; luật không đổi): "Vì sao" thêm câu log VS Code 10/11 khớp mô hình giữ con trỏ sau chữ hơn, luật đúng với cả hai mô hình.

- 23/11/2026 (người dùng duyệt, chọn sửa từ gốc cho trình soạn thảo Cursor): thêm ý "Ô chỉ giữ từ trước con trỏ" và dòng "Vì sao" của nó; ý đầu nói vị trí con trỏ trong chữ ô nhận đang giữ; bất biến vùng thay tính theo hệ vị trí đang dùng; mục lục thêm câu về ô chỉ giữ từ trước con trỏ. Bản trước, nguyên văn: "Ở mỗi phím có thay chữ, Dấu hỏi `selectedRange` một lần để lấy vị trí tuyệt đối (N3 (Ít lời gọi vào ứng dụng đích))."; "Vùng thay luôn kết thúc ở vị trí Dấu theo dõi." Lý do: trình soạn thảo Cursor 3.31.15 nhận chữ qua ô textarea ẩn của Monaco, ô chỉ giữ từ trước con trỏ khi chế độ hỗ trợ trình đọc màn hình tắt (mặc định), và câu trả lời cũ của Chromium tính trong một từ đã không còn ("Hocj", "dđược", "meting"). Bản vá trước đó cho riêng lần đọc của D20 (`CursorTracker.wordFromWordStart`, commit `0208bdd`) bị bỏ. Bằng chứng: `docs/internal/research/MonacoInput.md` mục 5 và 6, `docs/internal/Compatibility.md` mục 5.4.

- 23/11/2026 (người dùng duyệt, sau khi đo hai phương án trên trình soạn thảo Cursor): ý "Ô chỉ giữ từ trước con trỏ" nhận cả câu trả lời là chữ ô giữ một đơn vị ở dạng bộ đệm, và câu trả lời một chữ cái của một trạng thái đã chậm trong từ đang gõ. Bản trước, nguyên văn: "Câu trả lời phải cho thấy toàn bộ chữ app giữ. Chữ đó phải là chữ ô giữ ở một trạng thái gần đây, tính từ chữ Dấu đã gửi, dài ít nhất hai đơn vị, và không trùng trạng thái nào của văn bản Dấu theo dõi tính từ đầu văn bản." "Vì sao", nguyên văn: "Điều kiện "ít nhất hai đơn vị" loại Google Docs, nơi app luôn trả một ký tự." Phương án chỉ đòi câu trả lời dài ít nhất hai đơn vị (Cursor câu `edit` 5 ms đúng 5/7) không chọn, vì nó còn sai khi câu trả lời là chữ cái đầu của từ. Google Docs chưa đo với luật mới.

### D12. Ưu tiên tiến trình

- 10/11/2026: thêm ý "Số đo" từ bài tải nặng của M6, người dùng duyệt. Lời quyết định không đổi.
- 10/11/2026 (rà soát tài liệu, người dùng duyệt): ý "Số đo" ghi ô cao hơn lúc rảnh (p99 của Chrome) và cách đo; câu "Chưa có dấu hiệu App Nap hay bị xếp vào nhân tiết kiệm điện" thành "chưa đo trực tiếp". Lời quyết định không đổi.

- 11/11/2026 (sổ viết lại): ý "Số đo" chuyển khỏi sổ. Nguyên văn: "Số đo (M6, 10/11/2026): dưới tải nặng (mọi nhân bận, bộ nhớ trống còn khoảng 40%), Dấu đúng chữ ở Safari, Chrome, VS Code và thời gian mỗi phím không cao hơn lúc rảnh, trừ p99 của phím có thay chữ ở Chrome (6,0 lên 6,7 ms). Mới đo một nhóm cho mỗi điều kiện, nhóm rảnh chạy trước nhóm tải. App Nap và việc bị xếp vào nhân tiết kiệm điện chưa đo trực tiếp; số đo trên không cho thấy cần bật gì thêm." Luật không đổi.

### D13. Gạch chân là đường lui cuối cùng

- Tên cũ: "Ứng dụng không hỗ trợ thay chữ tại chỗ".
- 30/10/2026: mặc định mọi app không gạch chân, danh sách chỉ gắn nhãn "Đề xuất" ("chốt 30/10/2026").
- 30/10/2026: Firefox vào danh sách đề xuất ban đầu ("thêm theo số đo: thay tại chỗ sai ở 0 và 5 ms, gạch chân đúng ở 0 ms; người dùng duyệt 30/10/2026").
- 09/11/2026: câu "từ 10 ms đều đúng" trong lý do viết lại cho khớp số đo: VS Code ở 10 ms sai một lần ở lượt M2 với câu mẫu cũ; luật không đổi.
- 10/11/2026: đổi tên thành "Gạch chân là đường lui cuối cùng", người dùng duyệt. Thay tại chỗ là cách gõ của Dấu, gõ sai ở một app là lỗi phải sửa; nhãn "Đề xuất" chỉ giữ cho app mà thay tại chỗ còn sai ở tốc độ gõ thật. Bản trước: "Gạch chân (marked text) là đường lui, bật theo quy tắc riêng của từng app"; "Danh sách đề xuất ban đầu: VS Code, các app Electron/Chromium và Firefox". Do M6 bước 1: Chrome trang bận sai 3/3 khi thay theo vị trí của app, đúng 3/3 khi thay theo vị trí Dấu tự theo dõi.
- 10/11/2026: Chrome, Firefox và VS Code bỏ nhãn "Đề xuất", người dùng duyệt: đo ở nhịp 5, 10, 20 ms sau các lần sửa ở M6 (`docs/internal/history/LogM6.md`, nhật ký 10/11). Bản trước: "Hiện còn nhãn: VS Code, các app Electron/Chromium và Firefox (sai khi phím dồn, M3)".
- 10/11/2026 (rà soát tài liệu, người dùng duyệt): danh sách còn nhãn ghi số đo lại của Edge và thêm Cursor. Bản trước: "Edge, Brave, Arc và các app Electron khác (sai khi phím dồn ở M3 hoặc xếp theo công nghệ giao diện; chưa đo lại sau lần sửa ở M6)". "Vì sao (nhãn đã bỏ)" ghi nhịp 5, 10, 20 ms là nhịp danh nghĩa và số lượt mỗi app.
- 10/11/2026: Edge bỏ nhãn "Đề xuất" (người dùng duyệt), theo số đo lại cùng ngày; hàng mẫu Edge trên các artboard SettingsApps* đổi thành Cursor (canvas phiên bản 148). Bản trước: "Hiện còn nhãn: Edge (đo lại 10/11/2026 …; bỏ nhãn sau khi đổi hàng mẫu trên artboard), Cursor…".

- 11/11/2026: Brave, Arc và các app Electron khác bỏ nhãn "Đề xuất"; chỉ Cursor còn nhãn. Phiên chính chốt theo luật của chính D13, là nhãn chỉ gắn theo số đo. Các app này mang nhãn theo công nghệ giao diện, chưa đo; nhãn chỉ gắn khi số đo cho thấy sai. Kết quả đo ở app này không suy ra cho app kia (Cursor cũng là Electron mà còn sai), nên chưa nhãn cho tới khi đo. Thêm câu "Không gắn nhãn theo công nghệ giao diện khi chưa đo". Bản trước: "Hiện còn nhãn: Cursor (…), Brave, Arc và các app Electron khác (xếp theo công nghệ giao diện, chưa đo sau lần sửa ở M6)". `Apps/Dau/Resources/CompatibilityList.json` sửa theo trong cùng lượt.
- 11/11/2026: "Vì sao (nhãn hiện có)" bỏ (số đo M3 của các app nay không còn nhãn). Nguyên văn: "đo ở M3 (độ tin cậy) bằng câu mẫu `scripts/selftest/typing/run.sh`: thay tại chỗ chỉ sai khi phím cách nhau dưới 10 ms (Chrome, Terminal sai ở 0 ms; VS Code ở 0 và 5 ms), từ 10 ms đúng ở lượt đo M3; riêng VS Code ở 10 ms đã sai một lần ở lượt đo M2 với câu mẫu cũ, từ 20 ms đúng ở mọi lượt (`docs/internal/Compatibility.md` mục 6.2); gạch chân sửa được Chrome và VS Code ở 0 ms, Terminal ở 0 ms vẫn lỗi (còn vẽ marked text cũ). Firefox vào danh sách theo số đo: thay tại chỗ sai ở 0 và 5 ms, gạch chân đúng ở 0 ms."
- 11/11/2026: số lượt của "Vì sao (nhãn đã bỏ)" chuyển khỏi sổ, nguyên văn: "đo 10/11/2026, app rảnh, ở nhịp danh nghĩa 5, 10, 20 ms (khoảng cách phím thật phần lớn 10–20 ms; dưới 10 ms chưa đo được bằng script này): Chrome và Firefox đúng 7/7 lượt mỗi app, Edge 9/9 lượt và 3/3 lượt khi trang bận; VS Code đúng 14/15 lượt, lượt sai không phải lỗi vị trí thay chữ (vài phím đầu không tới bộ gõ, nguyên nhân chưa rõ)."
- 12/11/2026 (người dùng chọn, cùng thay đổi của D43): thêm ngoại lệ ô bỏ qua vùng thay chữ (gạch chân là cách gõ đúng ở đó) và nhãn Ghostty. Bản trước: "Hiện chỉ Cursor có nhãn. Terminal không đề xuất."

- 17/11/2026 (đo lại Cursor 3.30.14; luật không đổi): Cursor bỏ nhãn theo luật sẵn có của D13, là nhãn chỉ cho app đo thấy sai. Bản trước, nguyên văn: "Hiện Cursor và Ghostty có nhãn."; "Cursor: trình soạn thảo còn sai ở nhịp danh nghĩa 5 ms và ở một ca gõ dồn 20 ms; gạch chân đúng."; "(Cursor cũng là Electron mà còn sai)".

- 17/11/2026 (người dùng duyệt, sau kiểm toán số đo; luật không đổi): lý do không đề xuất Terminal viết theo số đo ở nhịp người. Bản trước, nguyên văn: "Terminal của macOS: gạch chân cũng không sửa được lỗi khi phím dồn ở đó (còn vẽ marked text cũ)."

- 17/11/2026 (người dùng chốt, theo luật sẵn có của D13 sau khi đo Terminal 2.15): Terminal có nhãn. Bản trước, nguyên văn: "Ghostty là app có nhãn. Terminal của macOS không đề xuất."; "Terminal của macOS: thay tại chỗ đúng ở 30 và 120 ms; gạch chân không làm tốt hơn (cả hai chỉ sai khi phím gửi một lượt, 0 ms, không phải tiêu chí), nên không đề xuất."

### D14. Onboarding

- 11/11/2026: ghi điều mã đã làm mà sổ chưa nói (`docs/internal/research/InputMethodInstall.md` mục 5 và 6.2), phiên chính chốt: bước 1 chỉ hiện khi một bộ gõ chặn phím trong `KnownInputMethods` đang chạy (đã cài mà không chạy thì không chặn); nguồn tiếng Việt kiểu IMK khác đang bật chỉ nhắc nhẹ ở bước 2. Thêm hai dòng dẫn D37 (bước 2 "Cài lại" khi chữ ký sai; màn chuyển vào Applications). Bản trước của bước 1: "Bước 1 phát hiện bộ gõ cũ đang chạy (OpenKey, EVKey, GoTiengViet…) qua `NSWorkspace` và hướng dẫn tắt (N4)."

### D16. Bảo trì và gỡ cài đặt

- Tên cũ: "Bảo trì".
- 04/11/2026: "Gỡ cài đặt cần người dùng bấm '–' (người dùng chốt 04/11/2026)".
- 04/11/2026: app không tự chuyển bàn phím ("người dùng chốt 04/11/2026: trên macOS 27.2 nút '–' bấm được cả khi Dấu đang được chọn và macOS tự chuyển sang nguồn khác, đo bằng Dấu thật").
- 04/11/2026: gỡ tự động không cần "–" bị loại: "đo bằng bản thử ở mục 8.1b vòng U … cài lại thì macOS bật Dấu ngay không hỏi (K1); người dùng chọn máy sạch và việc gỡ do chính họ xác nhận bằng '–'."
- 05/11/2026: "Dấu đã cài nhưng không có trong nguồn đầu vào (người dùng chốt 05/11/2026, từ kiểm toán M5) … (trước đây sheet nháy lên rồi gỡ ngay)."

- 11/11/2026 (sổ viết lại): ba ý "Quy tắc kèm theo khi gỡ" (huỷ hay lỗi không xoá gì; không đụng container riêng của bộ gõ; app không tự xoá chính nó) chuyển từ `docs/internal/Architecture.md` vào sổ; luật không đổi.
- 16/11/2026 (người dùng duyệt, sau kiểm toán M6): dòng mục lục "Gỡ chỉ chạy sau khi người dùng bỏ Dấu bằng "–"." viết đủ "bỏ Dấu khỏi nguồn đầu vào". Luật không đổi.
- 23/11/2026 (người dùng chọn, sau một lượt phản biện): gỡ trọn cả app. Người dùng gỡ Dấu trên một máy Intel rồi thấy Dấu.app vẫn còn trong Applications, dù alert xác nhận hỏi "Gỡ Dấu khỏi máy?". Bản trước, nguyên văn: "App không tự xoá chính nó, chỉ hướng dẫn rồi thoát." Dòng mục lục trước: "App chỉ gỡ bộ gõ sau khi người dùng bỏ Dấu khỏi nguồn đầu vào bằng nút "–"." Artboard mới: UninstallDone.

### D17. Trợ năng

- 30/10/2026: "Sửa 30/10/2026 cùng D2; bản trước: Dấu thông báo khi đổi chế độ Việt/Anh của mình."
- 30/10/2026: hệ thống có đọc khi chuyển nguồn, đo ở M3 (`docs/internal/history/LogM0ToM4.md` ngày 30/10/2026).

- 11/11/2026 (sổ viết lại): "đọc đúng tên 'Dấu – Tiếng Việt' chưa xác nhận, kiểm ở M7 (phát hành)" chuyển thành câu hỏi mở.

- 28/11/2026 (đo ở bước 4 kế hoạch M7, chủ dự án nghe cùng): VoiceOver đọc đúng "Dấu – Vietnamese" trên macOS để tiếng Anh; câu hỏi mở thu lại về macOS để tiếng Việt; thêm ý ⌃⌥Space trùng phím bổ trợ của VoiceOver. Bản trước, nguyên văn: "Lượt kiểm bằng VoiceOver cho thấy hệ thống có đọc khi chuyển nguồn (`docs/internal/history/LogM0ToM4.md`). VoiceOver có đọc đúng tên "Dấu – Tiếng Việt" hay không vẫn là câu hỏi mở."

### D18. Phòng thủ với IMK

- 11/11/2026: thêm kiểm biên số do app trả, hoãn lời gọi lồng, thông báo từ tiến trình khác chỉ là gợi ý và test fuzz bắt buộc (người dùng duyệt), vì rà soát bảo mật tìm ra hai đường crash do tràn số.

- 11/11/2026 (sổ viết lại): "rà soát ngày 11/11/2026" trong "Vì sao" bỏ ngày; thêm "yêu cầu thoát" vào danh sách thông báo từ tiến trình khác. Bộ gõ chỉ thoát khi bundle trên đĩa đã đổi (`InputMethodLifecycle.shouldQuit`).

### D20. Thêm dấu cho từ đã gõ

- 29/10/2026: phần "Chi tiết (29/10/2026)": áp dụng cho cả phím dấu thanh lẫn phím biến đổi; không tự thêm biến đổi khác; "hợp lệ" theo mức tiền tố của D30; gõ đúp trên từ đọc lại; không giữ "lịch sử từ".
- 30/10/2026: "Phạm vi (chốt 30/10/2026, M3)".
- 30/10/2026: "D4 × D20 (chốt 30/10/2026)": sự kiện reset của D4 chỉ xoá bộ đệm, không chặn D20.
- Trước 05/11/2026, D20 chỉ đọc chữ trước con trỏ ở phím dấu/biến đổi; chữ cái thường gõ sau reset hay sau Backspace bắt đầu từ mới ("q" có sẵn + "uer" → "qủe").
- 05/11/2026: "Chữ cái gõ sát chữ có sẵn (chốt 05/11/2026, câu hỏi E8)", "ngược lại chữ đó bắt đầu từ mới như trước". Chọn giữa ba phương án bằng mô phỏng: chỉ đọc ở phím dấu ("cách cũ"), luôn nối và chỉ nối khi từ ghép còn là tiền tố hợp lệ (`docs/research/EXTERNAL-TEST-INPUTS.md` mục 9.8).
- 05/11/2026: "Ba ngoại lệ (chốt 05/11/2026, sau mô phỏng)". Ở ngoại lệ (a), "hoc" + "J" → "học" ghi "như trước".

- 11/11/2026: thêm ý "Từ hệ thống vừa sửa" (người dùng duyệt) sau khi đo "Tôi hoc␣⌫j bài" ra "hocj" khi tự sửa của macOS bật. Đề xuất đầu bị gác vì phản ví dụ "cat" → "cát" rồi ⌫ s; phản ví dụ sai vì D20 không có tự sửa cũng cho "cát", nên đưa lại đề xuất, thêm ngoại lệ cho từ đã bỏ dấu bằng gõ đúp (D26) hoặc D4 đã khôi phục.

- 11/11/2026 (sổ viết lại): "đo ở 0–30 ms chưa thấy hỏng" thay bằng dẫn tới dòng "D20 không chờ" của `docs/internal/history/LogM0ToM4.md`. Chi phí mỗi lần đọc chuyển khỏi sổ, nguyên văn: "Chi phí mỗi lần đọc (bản Debug, trung vị `selectedRange` + `attributedSubstring`): TextEdit 0,4 + 1,0 ms, Safari 0,6 + 3,7 ms, Chrome 0,3 + 0,8 ms, VS Code 0,3 + 0,7 ms." Số đo "Từ hệ thống vừa sửa", nguyên văn: "đo 11/11/2026 ở Notes và Mail, bản Release, phím cách 120 ms, tự sửa bật: trước khi sửa 'Tôi hoc␣⌫j bài mỗi tối.' ra 'Tôi hocj bài mỗi tối.' 4/4, vì hệ thống đã đổi 'hoc' thành 'học' trước phím j và gõ lại phím dấu là bỏ dấu (D26); cùng ca trên 'toi hoc␣⌫j bai', tắt tự sửa thì ra 'học'. Sau khi sửa: 'Tôi học bài mỗi tối.' 4/4. 'Hôm nay con hoc␣⌫j bài' đúng cả trước (6/6) và sau (4/4) khi sửa, vì hệ thống không sửa 'hoc' ở đó." "Giới hạn còn lại … chưa làm" ghi thành hệ quả đã chấp nhận.
- 11/11/2026 (D21, sổ viết lại): bỏ dẫn nhánh xử lý phím Space trong `Engine.cpp` của OpenKey (dẫn `docs/internal/research/OpenKeyNotes.md`); lý do không làm Quick Telex chuyển từ bảng "Đã biết nhưng không làm" vào D21.
- 12/11/2026 (theo D26): ngoại lệ của "Từ hệ thống vừa sửa". Cách nói cũ: "Không áp dụng khi từ Dấu đã trả là từ người gõ đã bỏ dấu bằng gõ đúp (D26) hoặc từ D4 đã khôi phục"; nay là từ kết thúc lúc còn hiện chữ của phím gõ đúp, vì ⌫ xoá chữ đó mở khoá D26.
- 17/11/2026 (người dùng duyệt): ý "Phạm vi" về lần đọc không nhận được gì. Cách nói cũ: "Ở mọi ô, app không trả chữ cho một lần đọc thì Dấu không đọc lại tới lần kích hoạt sau". Nay hai lần đọc liền nhau đều hỏng mới thôi đọc, vì một lần hỏng thoáng qua ở app Claude làm D20 tắt tới khi đổi app ("cao␣⌫s" ra "caos", ⌫⌫s ra "cas"). Ca này đã dựng lại trên đồ giả (`BackspaceThenMarkTests`).
- 17/11/2026 (người dùng duyệt): D20 đọc ở mọi nhịp gõ. Câu cũ ở "Phạm vi": "Chỉ đọc lại chữ khi phím trước đó trên cùng ô nhập cách ít nhất 50 ms (biên an toàn khi gõ dồn)." Câu cũ ở "Vì sao": "Ngưỡng 50 ms: app áp phím bất đồng bộ trả vị trí và chữ từ ảnh chụp cũ khi phím dồn, và chữ đọc từ ảnh chụp cũ có thể bị thay sai chỗ. Ở các app đã thử, không chờ cũng chưa hỏng chữ (…); vẫn giữ biên vì người quay lại sửa từ không gõ nhanh như vậy." Lý do đổi: "Hoc␣⌫j" gõ dồn ra "Hocj" ở Safari, Chrome, VS Code, Cursor, trong khi phép kiểm "App trả lời chậm" của D11 (M6) đã chặn rủi ro mà ngưỡng từng chặn. D11 "Dựng lại khi lệch" giữ ngưỡng 50 ms, bỏ chữ "(như D20 (Thêm dấu cho từ đã gõ))".

### D22. Gõ tắt loại trừ z, f, w, j

- Tên cũ: "Gõ tắt phụ âm và 'Cho phép z, f, w, j' loại trừ nhau".

### D23. w → qu chỉ ở VNI

- 29/10/2026: "sửa câu chữ 29/10/2026, bản trước ghi 'ư/ơ'".

### D24. Tên và định danh

- Tên cũ: "Tên".
- 29/10/2026: tên "Dấu" chốt 29/10/2026.
- 30/10/2026: tên miền `dau.codefastlabs.com` ("người dùng chốt 30/10/2026").
- 06/11/2026: "Dấu" là tên thương hiệu, không dịch, không bỏ dấu ở mọi ngôn ngữ ("người dùng nhấn mạnh 06/11/2026").

- 11/11/2026 (sổ viết lại): Team ID dẫn D7 thay cho "ký Developer ID ở M7"; tên cask "chọn sau khi tra" thành "chưa chọn"; thêm luật "mọi bản phải ký bằng một Team ID" từ câu hỏi đã trả lời "App Group với bản ký ad-hoc".
- 17/11/2026 (người dùng chốt, cùng D6): tên cask `dau`, trong tap `codefastlabs/homebrew-tap`. Bản trước: "Tên cask Homebrew: chưa chọn (câu hỏi mở "Tên Dấu")."

- 28/11/2026 (cùng D6): bản phát hành dùng Personal Team tới khi chuyển sang Developer ID; thêm ý App Group đổi theo Team ID. Bản trước, nguyên văn: "Bản phát triển dùng Personal Team `M58DANM3ZP`, còn bản phát hành ký Developer ID (D7 (Cập nhật và loại bản dựng))."

### D25. Nhận diện

- 05/11/2026: "Biểu tượng theo loại bản (người dùng chốt 05/11/2026, các loại bản ở D7)".
- 05/11/2026: dải chéo Hổ phách ở góc dưới phải ("người dùng chọn 05/11/2026 giữa dải góc và nền sọc; nền sọc mất ở 16–32 pt và ở kiểu Trong suốt").
- 17/11/2026 (người dùng chốt, từ câu hỏi mở "Loại bản dựng"): bản phát triển giữ tên "Dấu".
- 18/11/2026 (theo D7 cùng ngày): bản Beta phân biệt bằng commit trong ngoặc thay vì số phiên bản. Bản trước, nguyên văn: "Kênh Beta dùng biểu tượng chuẩn, phân biệt bằng số phiên bản ("1.3.0 beta 2") ở trang Cập nhật & hỗ trợ và trong báo lỗi điền sẵn (D8 (Không telemetry))."

- 18/11/2026 (theo D7 cùng ngày, đổi từ ngữ): "bản chính thức" (bản CI ký) thành "bản phát hành"; luật không đổi.

- 18/11/2026 (người dùng chốt, sau phản biện của phiên chính): bản phát hành ghi số build trong ngoặc thay cho commit, khớp cửa sổ cập nhật của Sparkle; bản phát triển giữ commit; báo lỗi điền sẵn ghi cả số build và commit. Phương án đã loại: chỉ ghi số hiển thị (cửa sổ Sparkle vẫn hiện số build); ghi chữ "Beta" cạnh số phiên bản bằng cách đọc appcast (chữ phụ thuộc mạng). Bản trước, nguyên văn: "Kênh Beta dùng biểu tượng chuẩn. Số hiển thị không có chữ beta (D7); mỗi beta phân biệt bằng commit trong ngoặc ("Dấu 1.3.0 (a1b2c3d)") ở trang Cập nhật & hỗ trợ và trong báo lỗi điền sẵn (D8 (Không telemetry))."; D7: "Trong app, các beta phân biệt bằng commit trong ngoặc sau số hiển thị (D25 (Nhận diện))."

- 18/11/2026 (người dùng chốt): bỏ dòng "Bản phát triển" ở trang Cập nhật & hỗ trợ của bản phát triển; biểu tượng và commit trong ngoặc đã phân biệt loại bản. Bản trước, nguyên văn: "…vì người đọc là người phát triển, và ghi "Bản phát triển" dưới tên và phiên bản ở trang Cập nhật & hỗ trợ; chỉ bản Debug…"; "biểu tượng và dòng "Bản phát triển" đã phân biệt"; ở "Vì sao": "Không ghi "Release": đặt cạnh "Bản phát triển" thì đọc thành hai từ đối nhau (phát triển / phát hành)."

- 28/11/2026 (cùng D6): bằng chứng bản phát hành. Bản trước, nguyên văn: "Bằng chứng là chữ ký Developer ID."

- 29/11/2026 (chủ dự án giao quyết định màu cho phiên chính): Son dùng thêm cho phong bao lì xì trong hình trang trí theo mùa của website; màu Vàng mai mới chỉ cho hình trang trí theo mùa (`docs/internal/Brand.md`). Bản trước: "Màu Son chỉ dùng trong biểu tượng".

### D26. Gõ đúp phím dấu

- Tên cũ: "Sau khi gõ đúp phím dấu".
- 29/10/2026: luật gốc, ngoại lệ "ooo" ("(29/10/2026)"); "Hệ quả đã chấp nhận (29/10/2026)": "password" → "pasword".
- 05/11/2026: "Giới hạn đã biết (người dùng chốt 05/11/2026, từ so sánh với ca thử của bộ gõ khác, `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9)".
- 05/11/2026: ngoại lệ chữ ư từ một phím w đứng riêng ("05/11/2026, người dùng giao phiên chính chọn sau khi phản biện").
- 12/11/2026: Backspace xoá chữ của phím gõ đúp thì mở khoá (người dùng giao phiên chính chốt, sau một lượt kiểm tra độc lập). Cách nói cũ: "Khoá này giữ nguyên tới hết từ, kể cả sau Backspace ("tesst" ⌫ s → "tess")."; mục lục: "Gõ đúp bỏ dấu và khoá phím dấu tới hết từ." Lý do: chữ của phím gõ đúp đã bị xoá thì không còn dấu hiệu người gõ chọn chữ gốc, nên "tiếng Việt thắng" của D4 áp dụng lại; người lỡ gõ đúp phím dấu rồi ⌫ gõ lại dấu không ra chữ muốn ("carr⌫r" ra "car"); OpenKey, XKey (`testTelex_UndoBackspaceRetype_ToneMark`, `_DD`), bamboo-core (`TestProcessRefresh2`) và gonhanh (`bug7_backspace_resets_stroke_reverted`) cũng mở khoá như vậy; uvie-rs (`backspace_after_tone_cancel`) cũng bỏ trạng thái gõ đúp khi ⌫ nhưng xoá theo phím ("ass⌫" → "á"), nên ca đó vẫn khác Dấu theo D32. Số đo từ mô phỏng người gõ (`docs/internal/research/EditingTypedText.md` mục 4, phương án d). Cùng lượt: D20 "Từ hệ thống vừa sửa" đổi "từ người gõ đã bỏ dấu bằng gõ đúp" thành "từ kết thúc lúc còn hiện chữ của phím gõ đúp"; D33 bỏ câu so sánh "như khoá gõ đúp của D26".

### D27. Không có phím gõ nhanh ơ, ư

- 29/10/2026: quyết định ghi ngày 29/10/2026.

### D28. Đặt dấu tự do

- 29/10/2026: luật khi bật và khi tắt ("(29/10/2026)").
- 05/11/2026: "Phím biến đổi khác loại (người dùng chốt 05/11/2026, từ so sánh với ca thử của bộ gõ khác, `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9)".
- 16/11/2026: tên cũ "Bỏ dấu tự do".

### D29. Telex đơn giản

- 29/10/2026: "(29/10/2026, theo Simple Telex 1 của OpenKey — xem `docs/internal/research/OpenKeyNotes.md` 3.5)".

### D30. Kiểm tra chính tả

- 29/10/2026: luật gốc ("(29/10/2026)").
- 05/11/2026: "Dấu thanh trên vần tắc (05/11/2026, người dùng giao phiên chính chọn sau khi phản biện; `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9)".

### D31. Âm tiết tiếng Việt hợp lệ

- 29/10/2026: định nghĩa gốc ("(29/10/2026)").
- 29/10/2026: "Nới cho địa danh (29/10/2026, phương án d)"; đo trên 428 từ tiếng Anh; vần "ăk" chỉ nhận khi ă đã có trước k ("(29/10/2026)").
- 05/11/2026: "Bổ sung (người dùng chốt 05/11/2026, từ so sánh với ca thử của bộ gõ khác, `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9)": phím dấu sau "qu", "qui" không hợp lệ, b, m, p, v với âm đệm o, u, vần "oao" và "uêu".
- 10/11/2026: chữ ă, â (có hoặc không có dấu thanh) và đ đứng một mình giữ nguyên khi kết thúc từ, hoa hay thường như nhau, người dùng duyệt; tham chiếu Telex của Apple. Bản trước: "ă, â không đứng cuối âm tiết (\"aw\" khôi phục thành \"aw\")"; chữ đ đứng một mình cũng bị trả về "dd".

### D32. Backspace

- 29/10/2026: luật gốc ("(29/10/2026)").
- 05/11/2026: "quá" ⌫ → "qu" ("(05/11/2026)").

### D33. Độ dài từ

- 29/10/2026: luật gốc ("(29/10/2026)").
- 05/11/2026: xoá hết từ bằng Backspace thì hết trạng thái đi thẳng ("người dùng chốt 05/11/2026, E9 của `docs/research/EXTERNAL-TEST-INPUTS.md`").
- 12/11/2026 (theo D26): bỏ "như khoá gõ đúp của D26 (Gõ đúp phím dấu)" sau câu trên, vì khoá D26 nay mở khi ⌫ xoá chữ của phím gõ đúp, không phải khi xoá hết từ.

### D34. Chữ hoa với phím biến đổi

- 29/10/2026: quyết định ghi ngày 29/10/2026.

### D35. "uơ" và "ươ"

- 29/10/2026: luật gốc ("(29/10/2026)").
- 05/11/2026: "Thứ tự u + móc + o (05/11/2026, người dùng giao phiên chính chọn sau khi phản biện) … trước đây VNI 'thu7o3' bị khôi phục thành phím gốc."

### D36. VNI: chữ số thành dấu

- 29/10/2026: quyết định ghi ngày 29/10/2026.

### D37. Cài bộ gõ

- Tên cũ: "Cài đặt bộ gõ (M5, 30/10/2026)".
- 30/10/2026: app chủ không chạy sandbox; định danh không đổi giữa các bản; bản trước về đăng xuất: "Lần cài đầu có thể phải đăng xuất một lần để nguồn nhập liệu xuất hiện: onboarding phát hiện và hướng dẫn."
- 02/11/2026: kiểm chữ ký và Team ID của bộ gõ, banner "Cài lại" ("người dùng duyệt 02/11/2026").
- 04/11/2026: "Bật lần đầu không cần đăng xuất (người dùng chốt 04/11/2026)". "Lý do (đo bằng bản thử rồi bằng Dấu thật 04/11/2026, macOS 27.2, tài khoản đã từng cài Dấu; `docs/research/M5-INSTALL.md` mục 0 (b)9, (b)10 và 8.1b vòng E): danh sách '+' và việc dựng hộp thoại đọc bộ đệm của System Settings, bộ đệm không làm mới khi có nguồn mới đăng ký (trước đây chỉ đăng xuất mới làm mới) …"
- 05/11/2026: một app vẫn không chọn được Dấu thì hướng dẫn đăng xuất rồi đăng nhập lại ("người dùng chốt 05/11/2026"). "Lý do (đo bằng Dấu thật 05/11/2026, `docs/research/M5-INSTALL.md` (b)12)".
- 05/11/2026: "Nâng cấp lúc mở app × kiểm chữ ký (người dùng chốt 05/11/2026, từ kiểm toán M5)".
- 09/11/2026: câu "Chưa làm cho gỡ cài đặt: bộ đệm còn nhớ bộ gõ đã gỡ" viết rõ là gỡ cài đặt chỉ xoá bộ đệm của System Settings (D16), bộ đệm của từng app thì chưa; luật không đổi.
- 10/11/2026: thêm "bản chủ" (bản trong Applications, nhận ra bằng mã băm chữ ký), chỉ bản chủ cài và thay bộ gõ, bộ gõ đã cài là bản nhúng của bản chủ; người dùng duyệt 10/11/2026. Bản trước: bản Dấu.app nào cũng cài được, và lúc mở app chỉ thay khi `CFBundleVersion` của bản nhúng lớn hơn. Cùng ngày, ý 05/11 đổi thành "Chữ ký sai thì không tự thay"; bản trước, nguyên văn: "Nâng cấp trước, kiểm chữ ký sau: khi bộ gõ đã cài vừa cũ hơn vừa có chữ ký sai, app nâng cấp trước; kiểm chữ ký và Team ID chạy sau khi nâng cấp xong, nên banner 'Cài lại' chỉ hiện khi bản đã cài sau đó vẫn sai." D19 thêm câu bộ gõ lùi theo bản chủ.
- 10/11/2026 (sau kiểm toán, người dùng chọn): trong onboarding, bộ gõ đã cài có chữ ký sai thì bước 2 yêu cầu "Cài lại" trước khi bật (trước đó "Bật Dấu" bật luôn bộ gõ đã cài, không kiểm chữ ký); hơn một bản Dấu.app trong cùng thư mục Applications thì trùng bản nào cũng là bản chủ (trước đó sổ không quy định).

- 11/11/2026: "Kiểm chữ ký" đổi từ so Team ID của bộ gõ với app chủ sang yêu cầu mã (chứng chỉ Apple, Team ID, định danh); thêm việc kiểm app chủ ở mục "Cài đặt Dấu…" và ý "Giới hạn" (chỉ phát hiện, không chặn). Bản trước: "app kiểm chữ ký và Team ID của bộ gõ đã cài; không khớp thì hiện banner 'Cài lại'." (rà soát bảo mật, người dùng duyệt).

- 11/11/2026: thêm ý "Thay bộ gõ đã cài" (chép tạm rồi đổi chỗ cả khối, dừng bằng thông báo Darwin, không đụng tiến trình hệ thống, không đổi trạng thái bật) và hệ quả biểu tượng cũ tới khi đăng xuất: ghi điều mã đã làm mà sổ chưa nói (`docs/internal/research/InputMethodInstall.md` mục 3 và 6.2), phiên chính chốt.
- 11/11/2026 (sổ viết lại): "Bật lần đầu không cần đăng xuất" đổi từ nhãn thành câu có điều kiện (macOS 27.2, tài khoản đã từng cài Dấu); các bước xoá bộ đệm (`com.apple.IntlDataCache.le*` trong mọi thư mục con của `DARWIN_USER_CACHE_DIR`) chỉ còn ở `docs/internal/Architecture.md`. Bỏ ngày khỏi "Vì sao" ("rà soát 11/11/2026", "`codesign -R`, 11/11/2026", "Apple DTS 6/2026"). Chuyển khỏi sổ, nguyên văn: "Đo 10/11/2026 (bản Debug, một máy, một lượt): bản do bộ cài chép trùng mã băm chữ ký với bản nhúng ở cả arm64 và x86_64, cả lần cài đầu lẫn lần thay. Chưa đo: bản ký Developer ID mang quarantine (M7 (Phát hành))."
- 16/11/2026: tên cũ "Cài đặt bộ gõ".

- 17/11/2026 (người dùng duyệt, sau kiểm toán số đo; luật không đổi): ca Telegram ghi hai quan sát hợp lệ (menu, ⌃⌥Space). Bản trước, nguyên văn: "Telegram dựng bộ đệm lúc chưa có Dấu thì không chọn được Dấu, gõ vẫn ra bộ gõ khác."

- 28/11/2026 (cùng D6): thêm ý "Danh tính phát hành trước" để bản cập nhật đầu tiên ký Developer ID không hiện banner "Cài lại"; câu về banner nói rõ chỉ khi khác Team ID. Bản trước, nguyên văn: "Người chuyển từ bản phát triển sang bản phát hành (khác Team ID) thấy banner một lần."

### D38. Chữ trên giao diện

- 04/11/2026: quyết định "người dùng chốt 04/11/2026"; bản đầu: chữ của Dấu chỉ tiếng Việt.
- 05/11/2026: tên "Thùng rác" đọc từ chuỗi của macOS ("người dùng chốt 05/11/2026, từ kiểm toán M5").
- 06/11/2026: chữ của Dấu theo ngôn ngữ giao diện của Dấu ("D41; sửa 06/11/2026, bản trước: chỉ tiếng Việt").

### D39. Ủng hộ dự án

- 04/11/2026: GitHub Sponsors ("người dùng chốt 04/11/2026"); chuyển khoản VietQR "thêm cùng ngày".

- 11/11/2026 (sổ viết lại): "Còn mở: có đặt liên kết trong app hay không" chuyển thành câu hỏi mở.

- 22/11/2026: thêm phần ghi nhận người ủng hộ ở bốn chỗ (mục "Người ủng hộ" trong app, phần Cảm ơn trên trang web, ghi chú phát hành, khoản chi công khai), cùng luật đồng ý nêu tên; người dùng chốt. Cùng ngày, người dùng duyệt nút "Ủng hộ…" ở trang Cập nhật & hỗ trợ, nên câu hỏi mở "Liên kết ủng hộ trong app" đã trả lời và bỏ khỏi sổ.

- 28/11/2026 (chủ dự án chốt trong chat): tiền ủng hộ đến người làm Dấu theo tư cách cá nhân, một phần cho chi phí của Dấu; mục tiêu tài khoản Apple Developer ghi trạng thái, không ghi số tiền; VietQR mang sẵn số tiền và nội dung người ủng hộ chọn, sinh trên trình duyệt. Bản trước không nói tiền đến ai; mục lục ghi "Dấu nhận ủng hộ tự nguyện, vẫn miễn phí trọn vẹn và ghi công người ủng hộ khi họ đồng ý."

### D40. Chữ dựng sẵn và phím z

- Tên cũ: "Phím ra chữ có dấu dựng sẵn và phím z".
- 05/11/2026: "người dùng chốt 05/11/2026, từ so sánh với ca thử của bộ gõ khác, `docs/research/EXTERNAL-TEST-INPUTS.md` mục 9".

### D41. Ngôn ngữ giao diện

- 04/11/2026: nhu cầu nêu ra: người Việt dùng rộng rãi và người nước ngoài học tiếng Việt ("nêu 04/11/2026").
- 06/11/2026: hai ngôn ngữ, String Catalog gốc tiếng Anh ("người dùng chốt 06/11/2026"); tên nguồn trong câu chữ theo ngôn ngữ hệ thống ("người dùng chốt 06/11/2026").
- 06/11/2026: ô chọn ngôn ngữ trong Cài đặt ghi khoá `AppleLanguages` ("Theo hệ thống", Tiếng Việt, English; 06/11/2026), sau bị loại.
- 08/11/2026: "sửa 08/11/2026": dùng mục ngôn ngữ riêng từng ứng dụng của macOS ("N1; người dùng chốt 08/11/2026"). "Đo 08/11/2026 trên Dấu thật (macOS 27.2)": danh sách "+" có Dấu.app; macOS hỏi mở lại app và không tự mở lại ("đo 08/11/2026"). Nút "Mở lại Dấu" ("người dùng chốt 08/11/2026, canvas phiên bản 137").

- 11/11/2026 (sổ viết lại): bỏ ý "Thứ tự" (phần nền đã làm; phần còn lại thuộc M9 trong `docs/internal/Roadmap.md`) và "canvas trước, mã sau" (luật chung ở D9); số đo của mục ngôn ngữ riêng từng ứng dụng gộp vào "Vì sao". Nguyên văn ý cũ: "Thứ tự: phần nền (đổi khoá sang tiếng Anh kèm đủ bản tiếng Anh, bỏ việc ghim `vi` khi app khởi động, kiểm bản dịch đủ cả hai chiều) làm trước M7; phần còn lại ở M9 (đa ngôn ngữ)."

### D42. Ngưỡng hiệu năng

- 10/11/2026: quyết định mới, người dùng duyệt, từ số đo bài tải nặng của M6. Thay câu hỏi mở "Ngưỡng hiệu năng (độ trễ p99, bộ nhớ): chốt sau khi đo, so với gõ bằng U.S."; bàn phím U.S. không dùng làm mốc vì không có log từng phím, đối chứng là Telex của Apple.
- 10/11/2026 (rà soát tài liệu, người dùng duyệt): thêm dòng `heavy.sh` chưa chạy trọn lượt nào. Ngưỡng không đổi.

- 11/11/2026 (sổ viết lại): bỏ "`heavy.sh` chưa chạy trọn lượt nào (10/11/2026): số ở 'Vì sao' lấy từ các nhóm đã chạy xong" (việc còn lại chuyển sang `docs/internal/Roadmap.md`); "Ngưỡng bộ nhớ chưa chốt: mới đo trong một lượt 4 phút" thành câu hỏi mở. "Vì sao" bỏ ngày; nguyên văn cũ: "số đo M6 ngày 10/11/2026 trên một máy (chip M1 Pro): p50 0,65–1,92 ms, p99 3,7–13,2 ms".

- 12/11/2026 (người dùng giao phiên chính): thêm ngưỡng bộ nhớ, tiến trình bộ gõ không quá 96 MB, khoảng 1,5 lần mức cao nhất đã thấy (64 MB, bản Debug, lượt `heavy.sh` dừng giữa chừng 10/11/2026); câu hỏi mở "Ngưỡng bộ nhớ" bỏ, nguyên văn là "mới đo trong một lượt ngắn, chưa đủ để đặt ngưỡng". "Vì sao" thêm số của lượt chạy trọn 12/11/2026 (p99 tới 14,2 ms; bộ nhớ 44–46 MB); bản trước: "(p50 tới 1,92 ms, p99 tới 13,2 ms) khoảng 1,5 lần". Ngưỡng thời gian không đổi.

### D43. Ô bỏ qua vùng thay chữ

- 11/11/2026 (chốt cùng ngày): bản đầu nhận ra ô chỉ theo vị trí, "đổi ô hoặc kích hoạt lại thì xét lại từ đầu" và gửi trong phím cho kiểu xterm.js. Sau rà soát bảo mật (người dùng duyệt): thêm bằng chứng dương (một lần đọc chữ), kết quả chỉ xét lại khi kích hoạt lại hay đổi client (đúng với mã), kiểu xterm.js ghi là vẫn thay tại chỗ tới khi chẩn đoán xong.

- 11/11/2026 (sổ viết lại): hai mục "Vì sao" gộp làm một; bỏ ngày và số lượt. Chuyển khỏi sổ, nguyên văn: "Đã đo: Ghostty, và terminal dựng bằng xterm.js (trang thử trong Chrome, cùng cơ chế với terminal trong app Claude; chính app Claude chưa đo)." "Ô nhận ra theo kiểu xterm.js … tới khi chẩn đoán xong lỗi chữ dồn khi gửi trong phím (lượt gõ thử thứ tư, 11/11/2026, nhật ký `docs/internal/Progress.md`)." "số đo ngày 11/11/2026, một lượt mỗi ô, trên một máy … Bản thử ký tự xoá, bật theo ứng dụng: … phím cách nhau 120 và 30 ms … (p50 0,29–0,37 ms, p99 0,44–0,76 ms)." "rà soát ngày 11/11/2026: … trước D43 ô đó ra gần như chuỗi phím gốc ('vieetj nguwowif tieengs ' ra 'vieetj nguưoưif tieengs ', vì w đứng riêng vẫn thành ư)."
- 12/11/2026 (người dùng giao phiên chính; chẩn đoán chữ dồn ở xterm.js, imk-dev): kiểu xterm.js gửi ký tự xoá trong phím, nhưng chỉ khi từ phím Return gần nhất (hay từ lúc kích hoạt) Dấu chưa gửi lần thay có vùng thay nào; Return hay Tab ở ô kiểu xterm.js giữ từ như đang hiện như ở Ghostty. Bản trước: "Ô nhận ra theo kiểu xterm.js (vị trí dao động 0–2) vẫn thay tại chỗ như ô thường, chỉ ghi log." và "Kiểu xterm.js chưa gửi ký tự xoá vì gửi trong phím từng làm chữ dồn khi gõ thử, chưa rõ nguyên nhân." Nguyên nhân (mã Chromium, xterm.js 5.5.0, mô hình `FakeXtermPage`): `docs/internal/research/TerminalAndUnderline.md` mục 2. Chưa đo trên trang thật.
- 12/11/2026: đo trên trang thử xterm.js (Chrome, bộ gõ Debug f226cc4, 120 ms, một lượt): dòng sau Return ra đúng. "Vì sao", bản trước: "Mới kiểm bằng mô hình dựng từ mã, chưa đo trên trang thật."
- 12/11/2026 (người dùng chọn): ô kiểu xterm.js không nhận ký tự xoá nữa, thay tại chỗ như trước D43; Ghostty giữ nguyên. Lý do: trên mô hình (`SharedViewTests`), ở app có terminal và trình soạn thảo cùng một client IMK, ký tự xoá lọt vào trình soạn thảo. Bản trước: "Ô nhận ra theo kiểu xterm.js (vị trí dao động 0–2): gửi phần sửa trong lúc app xử lý phím, thay cho phím; chỉ bắt đầu khi từ phím Return gần nhất (hay từ lúc kích hoạt, nếu chưa có Return) Dấu chưa gửi lần thay có vùng thay nào."
- 12/11/2026 (người dùng duyệt): ô kiểu Ghostty chỉ nhận ký tự xoá ở app không chứa nhân web, đọc từ cấu trúc gói; không đọc được thì không gửi. Bản trước, ở "Hệ quả đã chấp nhận": "Trang xterm.js mà mọi câu trả lời vị trí đều 0 bị xếp vào kiểu Ghostty và nhận ký tự xoá. Ký tự xoá khi đó có thể lọt sang trình soạn thảo cùng view. Theo mô hình, việc này xảy ra khi view đó từng có chữ gạch chân (Telex của Apple, phím chết ⌥); chưa đo."
- 12/11/2026 (người dùng chọn): bỏ cách gửi ký tự xoá và mọi xử lý riêng cho ô bỏ qua vùng thay; Ghostty mang nhãn "Đề xuất" (D13), app mà terminal chỉ là một ô (VS Code, Cursor, app Claude) không gắn nhãn vì terminal. Lý do: khoảng 2 600 dòng mã và test (`RangeIgnoreDetector`, `WebHost`, cách gửi trong phím và sau phím, mô hình xterm.js và view chung) mà Ghostty vẫn sai một, hai từ đầu sau mỗi lần chuyển vào app (đo trong shell thật dùng hằng ngày, lệnh ngắn gần như luôn sai), xterm.js không bật được; gạch chân đo ra đúng ở Ghostty và terminal của VS Code. Bản trước, nguyên văn:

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

### D44. Văn xuôi tiếng Việt

- 22/11/2026: thêm luật "Văn tiếng Việt, không văn dịch" (danh mục ở `docs/CLAUDE.md`, nguồn ở `docs/internal/research/VietnameseProse.md`) và nói rõ `docs/internal/history/` được viết lại câu chữ nhưng giữ nguyên sự kiện, số đo, ngày. Người dùng chỉ ra lỗi dấu phẩy trước "và" và duyệt danh mục.

## Đã biết nhưng không làm

- 04/11/2026: "Tách thành mục riêng ngày 04/11/2026, người dùng chốt".
- 05/11/2026: dòng "Tự thêm mũ/móc còn thiếu … tự tách âm tiết giữa từ" (uvie-rs), lý do "D20 (không tự thêm biến đổi khác), D30 (người dùng chốt 05/11/2026)".

- 11/11/2026 (sổ viết lại): lời dẫn sửa, vì cột "Bộ gõ khác có" có cả uvie-rs (theo ca thử ngoài) chứ không chỉ theo `OpenKeyNotes.md`. Hàng Quick Telex: lý do chuyển vào D21, nguyên văn cũ: "Kích hoạt cả giữa từ nên phá từ tiếng Anh có phụ âm đôi ('connect' → 'congect'); trùng mục đích với gõ tắt phụ âm (D21)". Hàng "Thông báo nổi và âm thanh" dẫn D2 thay cho D17. Các hàng chỉ còn dẫn số D/N.

## Câu hỏi mở

### Bộ gõ trong mục ngôn ngữ riêng từng ứng dụng

- 08/11/2026: câu hỏi nêu ("nêu 08/11/2026").

### Hộp thoại và đăng xuất khi bật bộ gõ

- 02/11/2026 (hiện trạng trước 04/11/2026, nguyên văn): "Đo bằng Dấu thật (macOS 27.2, 02/11/2026): 'Bật Dấu' trả 0 nhưng macOS không ghi danh sách nguồn đang bật; Cài đặt nhận yêu cầu bật rồi báo lỗi 'Invalid value on inputSourceToBeEnabled', theo mã thì khi đó không dựng hộp thoại 'Cho phép … bật …?' (chuỗi này có trong Cài đặt nhưng chưa ai thấy hiện). Vì vậy: sau 'Bật Dấu' đọc lại trạng thái từ `com.apple.inputsources`, không tin TIS của chính tiến trình; chưa bật thì mở Cài đặt › Bàn phím và hướng dẫn bấm '+' (N4, D37). Đăng xuất: Apple DTS nói cần, một dự án khác nói không; trả lời bằng Dấu thật ở M5 T4."
- 04/11/2026: "Trên macOS 27.2 (04/11/2026, bản thử rồi Dấu thật): có hộp thoại xin phép, và không cần đăng xuất nếu làm theo D37; còn phải đo trên macOS 14–26 và bản ký Developer ID; không đo trên tài khoản macOS mới (T4 bỏ, người dùng chốt 04/11/2026)."
- 23/11/2026: macOS 15.8.1 trên máy Intel cho cùng kết quả (có hộp thoại xin phép, không cần đăng xuất); câu hỏi thu lại còn macOS 14, macOS 26, bản ký Developer ID và tài khoản macOS mới.

### Cài cho riêng mình hay cho cả máy

- 11/11/2026: chuyển từ "làm sau M5" sang "làm trước M7", vì là cách duy nhất chặn việc thay bundle bộ gõ (D37 ý "Giới hạn"; rà soát bảo mật, người dùng duyệt).
- 04/11/2026: câu hỏi nêu ("người dùng nêu 04/11/2026, làm sau M5"). Bước đo một phần trong `docs/research/M5-INSTALL.md` mục 8.2 là bước P6.

### Hộp thoại App Group

- 30/10/2026: "Bản có Team ID: không có hộp thoại (30/10/2026)".

### Loại bản dựng

- 05/11/2026: câu hỏi nêu ("nêu 05/11/2026, chốt ở M7").
- 17/11/2026: đã trả lời, bỏ khỏi sổ (luật vào D7, D25). Bản cuối, nguyên văn: "khi có kênh Beta, kênh đó có cần cask Homebrew riêng (`dau@beta`) không, hay chỉ bật trong app (đang nghiêng về chỉ bật trong app); tên app của bản phát triển có thêm chữ để phân biệt không; bản phát triển có kiểm tra và cài bản chính thức qua Sparkle không (cài thì bản đang thử bị thay bằng bản khác Team ID). Tên nguồn "Dấu – Tiếng Việt" giữ nguyên ở mọi bản cho tới khi đo được bộ đệm TIS có giữ tên cũ khi đổi tên giữa hai lần cài không (D37)."

### Tên "Dấu"

- 30/10/2026: bundle ID và tên miền chính chốt ở D24 ("đã chốt ở D24, 30/10/2026").
- 17/11/2026: tên cask và tên tổ chức GitHub đã trả lời (D6, D24; tổ chức `codefastlabs` có sẵn), bỏ khỏi câu hỏi; tên miền "dấu.vn" cũng bỏ (người dùng chốt giữ `dau.codefastlabs.com` của D24; ngày 17/11/2026 `xn--du-r5s.vn` chưa có bản ghi DNS, `dau.vn` và `dau.com.vn` đã có người đăng ký); thêm bộ gõ DauKey có tên gần giống. Bản trước, nguyên văn: "tra nhãn hiệu (Cục Sở hữu trí tuệ VN), tên miền (cân nhắc tên miền tiếng Việt có dấu "dấu.vn" bên cạnh một bản không dấu), tên cask Homebrew và tên tổ chức GitHub."

- 11/11/2026 (sổ viết lại): chỉ giữ câu chưa có trả lời. Thêm từ thân các quyết định: VoiceOver đọc tên nguồn (D17), liên kết ủng hộ trong app (D39), ngưỡng bộ nhớ (D42). Câu "Hộp thoại và đăng xuất" bỏ phần đã trả lời và "cách làm hiện hành" (nay ở D37). Câu "Bản chủ trong `~/Applications`" bỏ ngày đo ("đo 02/11/2026 với bản trong thư mục build"; "11/11/2026").
- 12/11/2026 (người dùng giao phiên chính): bỏ "Ngưỡng bộ nhớ" (nay là luật ở D42); thêm "Từ tiếng Anh gõ nhầm rồi ⌫ trong từ" (D32, D4), từ K3 của `docs/internal/research/EditingTypedText.md`.

## Câu hỏi đã trả lời

### Cài cho riêng mình hay cho cả máy

- 13/11/2026 (người dùng chọn, danh sách cắt giảm): chỉ cài cho từng tài khoản (`~/Library/Input Methods`); cài cho cả máy để sau khi có người dùng cần. Câu hỏi mở cũ, nguyên văn: "**Cài cho riêng mình hay cho cả máy** (D37, ý "Kiểm chữ ký"; cách duy nhất chặn việc thay bundle bộ gõ): cho người dùng chọn cài bộ gõ vào `~/Library/Input Methods` hoặc `/Library/Input Methods` để mọi tài khoản dùng được. Chưa thiết kế; khi làm phải sửa D16, D37, có thể cả D6 (`.pkg` hay app chủ xin quyền quản trị) và D7 (nâng cấp bản cả máy cần quyền quản trị). Cần trả lời: mỗi tài khoản vẫn phải tự bật bằng "+" không; bản ở hai thư mục cùng bundle ID thì macOS chạy bản nào; gỡ bản cả máy khi tài khoản khác còn bật; tài khoản đăng nhập sau khi cài có thấy nguồn ngay không (`docs/internal/history/ResearchLog.md` mục 1, kế hoạch vòng thử 8.2 cũ)."

### Vị trí thay chữ (câu hỏi A/B)

- 29/10/2026: "Đã chốt (29/10/2026): cách A." Số đo M2 lúc đó ghi pointer `docs/internal/Progress.md` (nay ở `docs/internal/history/LogM0ToM4.md`). "Slack không đo: người dùng chọn Telegram thay cho Slack (30/10/2026); số đo Telegram ghi trong `docs/internal/Progress.md`." Hướng lúc đó: "Hướng cho app bất đồng bộ: M3 thử gạch chân (D13) theo bundle ID, đo ở 0 ms rồi chốt. Máy tải nặng: đo ở M6."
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

- Vị trí thay chữ: "Số đo M2 (bộ gõ tối thiểu; bản Debug, `scripts/selftest/typing`): `selectedRange` p50 ~0,17–0,62 ms. Tỉ lệ trong thời gian một phím có thay chữ (p50): gõ tay 6–8% ở TextEdit, Safari, Chrome và 17% ở Sublime Text; tự gõ 30 ms/phím 10% ở TextEdit, 35–42% ở Safari, Chrome, VS Code, Terminal (ở các app này cả phím chỉ mất ~0,6–1,5 ms). Số đo trên bản Debug, có thêm một lần hỏi chẩn đoán sau mỗi lần thay (`ReplaceDiag.swift`, không có ở Release). Số đo Telegram (thay cho Slack) và các số khác: `docs/internal/history/LogM0ToM4.md`." "TextEdit, Safari đúng ở mọi tốc độ; Chrome, VS Code, Terminal đúng khi phím cách nhau ≥ 20 ms nhưng sai khi phím dồn (< 10–20 ms) vì các app này áp phím bất đồng bộ nên `selectedRange` là ảnh chụp cũ."
- App Group với bản ký ad-hoc: "bị từ chối im lặng (containermanagerd REJECTED, cfprefsd từ chối ghi), không có hộp thoại; cần Team ID (`scripts/selftest/app-group.sh`). Bản có Team ID (Personal Team miễn phí, ký 'Apple Development'): chạy được, containermanagerd APPROVED, không hộp thoại, không cần hồ sơ cấp phép vì nhóm có tiền tố Team ID; bộ gõ nhận cài đặt qua thông báo Darwin, tiến trình app mới đọc lại được giá trị. `synchronize()` của suite App Group vẫn trả về false dù ghi thành công, nên không dùng làm dấu hiệu lỗi." (Câu cuối nay ở `docs/internal/Architecture.md` mục DauShared.)
- Chrome/Terminal có cần quyền Accessibility không: "Ít nhất một bộ gõ IMK khác (VietTelex) ghi trong README rằng phải bật Accessibility mới gõ được trong Terminal, iTerm và các trình duyệt Chromium. Trả lời: không cần. Bộ gõ không có quyền Trợ năng mà vẫn thay chữ đúng trong Chrome, VS Code, Terminal khi phím cách nhau từ 20 ms (Chrome gõ tay cũng đúng)."

## D44. Văn xuôi tiếng Việt

- 20/11/2026 (người dùng giao phiên chính chốt): ban hành D44. Quy định văn xuôi trong mọi tài liệu markdown phải viết thành câu tiếng Việt hoàn chỉnh, tự nhiên, rõ ràng và chuẩn xác cao nhất, bảo toàn tối đa ý nghĩa gốc và số liệu thực nghiệm. Bỏ các ngoại lệ miễn trừ làm ảnh hưởng đến trải nghiệm của người đọc. Thay thế quy tắc viết câu ngắn cũ ở `docs/CLAUDE.md`.

## D45. Trang web

- 24/11/2026 (người dùng chốt): ban hành D45. Roadmap M8 trước đó ghi "Người dùng chốt công nghệ của trang web"; bản tiếng Anh của trang tải về trước đó thuộc M9.
- 24/11/2026 (người dùng chọn): D45 đổi ý "Quyền riêng tư" từ "trang không đo người đọc (không analytics, không Speed Insights)" thành "Đo lượt xem" bằng Vercel Web Analytics và `@codefast/tracking` ở làn exempt.
