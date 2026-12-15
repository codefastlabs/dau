# Tương thích ứng dụng

Tài liệu này ghi Dấu gõ đúng hay sai trong từng ứng dụng, ở nhịp nào và vì sao, cùng các giới hạn còn lại và cách thử. Người bảo trì đọc khi đổi nhãn "Đề xuất" hay đo lại một ứng dụng; agent đọc khi sửa lỗi gõ ở một app. Mỗi số đo ghi máy, ngày và phiên bản app ngay cạnh nó. Ô nào chưa thử thì để trống, không điền bằng phỏng đoán. Đây không phải lời hứa (N5 (Chỉ hứa điều đã kiểm chứng)); trang web chỉ dùng kết quả theo [`docs/internal/Website.md`](Website.md).

## Hiện trạng (15/12/2026)

Tiêu chí của nhãn "Đề xuất" nằm ở D13 (Gạch chân là đường lui cuối cùng). Nhịp là khoảng nghỉ giữa hai phím khi tự gõ (`--delay` của `scripts/selftest/typing/run.sh`), không phải khoảng cách thật giữa hai phím lúc tới bộ gõ (mục 4.2). Gửi cả chuỗi một lần (0 ms) không là tiêu chí (D13). Chi tiết và điều kiện đo nằm ở mục 5.

Khi cả máy chịu tải (`scripts/selftest/load/heavy.sh`, bài đo của D42 (Ngưỡng hiệu năng) trước mỗi bản phát hành), chữ đúng ở mọi ô của Dấu ở Safari, Chrome và VS Code trong mọi lượt chạy trọn. Ngoại lệ duy nhất là một ô Safari vừa mở ngày 06/12/2026, mà Telex của Apple cũng gặp (mục 5.1, ý "Safari vừa mở"). Bài này gõ ở 50 ms giữa hai phím. Ngày 13/12/2026 cùng bài chạy thêm ở 20, 10, 5, 2 và 1 ms với bản Debug của `9c3553a`, rồi chạy lại ở 30–1 ms với bản Debug bật log chẩn đoán. Lượt đầu đúng 14/14 ô của Dấu ở mỗi nhịp. Lượt sau đúng mọi ô, gồm 36 ô trong pha tải (nhật ký [`LogM11.md`](history/LogM11.md) ngày 13/12). Cả hai lượt đều đo bản Debug, vì `heavy.sh` cần số đo theo phím, nên chưa có số đo dưới tải của bản Release. Câu của bài không có ⌫ hay phím di chuyển, nên không phím nào phải chờ. Số của từng lượt nằm ở nhật ký D42 ([`LogM6.md`](history/LogM6.md), [`LogM7.md`](history/LogM7.md), [`LogOutsideMilestones.md`](history/LogOutsideMilestones.md)), còn các lượt trên máy M1 Pro ngày 01/12 và 02/12/2026 nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Tải nặng (đoạn cũ của mục Hiện trạng)"; số của bản đang cho tải nằm ở `site/src/data/measurements.json`.

Bộ hồi quy trên app thật (`scripts/selftest/typing/regression.sh`, mục 4.2) chạy ngày 13/12/2026 trên máy M3 Max, macOS 27.2.1, với bản Release của `5c52b8b`, chế độ Telex và nhịp 80 ± 30 ms, một lượt mỗi ô. Lượt chạy gồm 11 ca trên TextEdit, Safari, Chrome, trang thử TipTap trong Chrome, VS Code, WebStorm, Zed, Notes và Obsidian. Mọi ô đúng, trừ hai chỗ. Ở Notes, ⌘⇧Z không trả lại từ vừa hoàn tác, với cả Telex của Apple (mục 5.8). Ở TextEdit và Notes, có lượt ra "Coffee" khi chữ đó gõ bằng U.S. (3 trong 13 lượt của Dấu, 0 trong 8 lượt của Telex của Apple, nguyên nhân chưa rõ). Ca ⌘A rồi gõ đè đúng ở cả 9 app khi app rảnh. Dưới tải (`--busy 300:1000`), lượt một lượt mỗi ô cho Safari đúng mọi ca, nhưng ba lượt mỗi ô cùng ngày cho thấy ca mũi tên rồi thêm dấu sai ở phần lớn lượt (mục 5.1). Chrome có hai lỗi chập chờn. Ở ca ⌘A rồi gõ đè, chữ đầu có lượt bị mất. Log và chữ đọc lại cho thấy Chrome áp ⌘A sau vài chữ gõ sau nó, nhưng kết luận này là suy luận, chưa đối chiếu mã nguồn Chrome. Lỗi gõ sau ⌘Z, ⌘⇧Z có bản sửa theo D11 ý "Sau phím tắt" (mục 5.2). Thư mục bằng chứng của mỗi lượt có `environment.txt` ghi bản Dấu, cài đặt gõ và phiên bản từng app.

| Ứng dụng | Thay tại chỗ | Gạch chân | Nhãn "Đề xuất" |
|---|---|---|---|
| Safari | Thang nhịp ngày 13/12/2026 (máy M3 Max, cách gửi phím hiện nay): khi máy rảnh đúng 18/18 ở 30–1 ms, rồi đúng mọi lượt ở 30–1 ms qua bản Release, bản Debug tắt log và bản Debug bật log (ba lượt mỗi nhịp mỗi bản); khi cả máy chịu tải, `heavy.sh` đúng 14/14 ô của Dấu ở mỗi nhịp 20, 10, 5, 2 và 1 ms (gộp Safari, Chrome và VS Code), rồi đúng mọi ô ở 30–1 ms với bản Debug bật log. Còn một lỗi của Dấu chưa sửa: khi trang bận, ca mũi tên rồi thêm dấu (`arrow-edit`) sai 3/3 lượt ở bản Release `5c52b8b` (13/12/2026, 80 ± 30 ms). Các ô khác đúng: trang rảnh ở 30–100 ms; trang bận ở nhịp người gõ nhanh và ở 10 ms; ⌫ rồi phím dấu ngay sau khi trang bận, nhờ ngoại lệ chờ ⌫ chưa áp của N3. Mục 5.1. | Đúng, kể cả khi gửi cả chuỗi một lần (2/2, 22/11/2026). | không |
| Chrome | Thang nhịp ngày 13/12/2026 (máy M3 Max, cách gửi phím hiện nay): khi máy rảnh đúng mọi lượt ở 30–2 ms (15/15, rồi đúng mọi lượt qua bản Release, bản Debug tắt log và bản Debug bật log, ba lượt mỗi nhịp mỗi bản). Ở 1 ms Dấu chưa đúng ổn định. Lượt sáng đúng 2/3. Lượt chiều, đo 10 lượt mỗi bản, cho bản Release sai 2/10, Debug tắt log 0/10 và Debug bật log 0/10; số lượt này chưa đủ để nói các bản khác nhau. Lượt sai thay nhầm chữ ở đầu câu, cùng dạng với lượt sai đã chẩn đoán ở [`ChromeStaleAnswerPastEditLimit.md`](research/ChromeStaleAnswerPastEditLimit.md); cơ chế chưa kiểm trên các lượt sai này, vì không lượt nào có log. Khi cả máy chịu tải, `heavy.sh` đúng 14/14 ô của Dấu ở mỗi nhịp 20–1 ms (gộp ba app), rồi đúng mọi ô ở 30–1 ms với bản Debug bật log. Ngày 02/12/2026 (máy M1 Pro, cách gửi phím cũ), 5, 2 và 1 ms đúng 9/9 sau bản sửa của D11. Khi trang bận, ca ⌘A rồi gõ đè còn có lượt mất chữ đầu (13/12/2026, mục 5.2). Các ô khác đúng: trang bận ở nhịp người gõ nhanh và ở 10 ms; trình soạn thảo TipTap. Mục 5.2. | Đúng ở 0 ms. | không |
| Edge | Đúng ở 5–20 ms và khi trang bận. Đo lại sau khi Dấu tự chèn ký tự (N3), Edge đúng ở 5 ms, 20 ms và 20 ms khi trang bận (28/11/2026, máy M3 Max, Edge 158.0.4370.45, bản phát hành 0.0.1 (7510)). Lần đo gần nhất: ngày 12/12/2026 (máy M3 Max, Edge 158.0.4370.61, bản Debug), câu mẫu mặc định và câu Return sau từ khôi phục đúng 1/1 mỗi câu (mục 5.13). Mục 5.2. | Đúng ở 0 ms. | không |
| Firefox | Đúng ở 5–20 ms và khi trang bận. Sau khi Dấu tự chèn ký tự, Firefox đúng 2/2 khi trang bận, ở 10 ms và ở nhịp người gõ nhanh (22/11/2026, máy M3 Max, Firefox 160.0.1). Ngày 03/12/2026 (máy M1 Pro, Firefox 161.0, bản Debug của `b845cb8`), câu `std` khi trang bận ở 120 ms, cùng câu có ⌫ và câu `std` khi trang rảnh ở 80 ± 30 ms đều đúng 3/3. Lần đo gần nhất: ngày 12/12/2026 (máy M3 Max, Firefox 162.0, bản Debug), câu mẫu mặc định và câu Return sau từ khôi phục đúng 1/1 mỗi câu (mục 5.13). Mục 5.2. | Đúng ở 0 ms. | không |
| Brave | Đúng 11/11 ca của bộ hồi quy ở 80 ± 30 ms (15/12/2026, máy M3 Max, Brave 159.1.101.63). Mục 5.2. | chưa đo | không |
| Vivaldi | Đúng 11/11 ca của bộ hồi quy ở 80 ± 30 ms (15/12/2026, máy M3 Max, Vivaldi 8.3.4191.57). Mục 5.2. | chưa đo | không |
| Zen | Đúng 11/11 ca của bộ hồi quy ở 80 ± 30 ms trong cửa sổ chính (15/12/2026, máy M3 Max, Zen 1.26b). Mục 5.2. | chưa đo | không |
| VS Code | Thang nhịp ngày 13/12/2026 (máy M3 Max, cách gửi phím hiện nay): khi máy rảnh đúng 18/18 ở 30–1 ms, rồi đúng mọi lượt ở 30–1 ms qua bản Release, bản Debug tắt log và bản Debug bật log (ba lượt mỗi nhịp mỗi bản); khi cả máy chịu tải, `heavy.sh` đúng 14/14 ô của Dấu ở mỗi nhịp 20–1 ms (gộp ba app), rồi đúng mọi ô ở 30–1 ms với bản Debug bật log. Các lượt này chạy trên `5e4b222` và `9c3553a`, tức đã có bản sửa theo D11 ý "Sau phím tắt". Với cách gửi phím cũ: gửi đều bằng CGEvent ở 5 và 10 ms, Dấu đúng 6/6 (01/12/2026, máy M3 Max, VS Code 1.148.0); ở 5, 2 và 1 ms, sau bản sửa của D11, Dấu đúng 8/9, lượt sai do quãng nghỉ giả của phím thử, và khi phím thử mang mốc giờ lúc gửi thì 5 ms đúng 3/3 (02/12/2026, máy M1 Pro). Mục 5.3. | Đúng ở 0 ms. | không |
| Cursor | Khung agent (⌘L) và ô nhập Agents đúng ở mọi lượt đã đo. Trình soạn thảo đúng ở nhịp gõ thật với cả cài đặt `editor.accessibilitySupport` là `on` và mặc định `auto`: câu `edit` đúng 10/10 ở 30 và 20 ms (Grok Build 3.33.23, tên mới của Cursor, 05/12/2026, máy M3 Max). Các lượt trước: với `on`, hoặc `off` kèm EditContext, đúng 2/2 (3.31.15); với `off`, đúng 10/10 (3.32.10). Với `auto` gửi bằng CGEvent (3.32.24), câu `edit` đúng ở 20 ms, sai 1 từ ở 10 ms và sai nhiều từ ở 5 ms khi phím dồn từ đầu văn bản trống. Ca 5 ms chỉ tái hiện bằng phím thử tốc độ máy gõ, không có ở nhịp gõ thật, nên không ghi là giới hạn. Mục 5.4. | chưa đo | không |
| Terminal | Ngày 13/12/2026 (máy M3 Max, cách gửi phím hiện nay) đúng 3/3 ở 30 và 20 ms và đúng 0/3 ở 10 ms; Telex của Apple cũng sai ở 10 ms. Lượt sau cùng ngày, qua bản Release, bản Debug tắt log và bản Debug bật log (ba lượt mỗi nhịp mỗi bản): đúng 9/9 ở 30 ms, 8/9 ở 20 ms và 0/9 ở mỗi nhịp 10, 5, 2 và 1 ms. Telex của Apple (một lượt mỗi nhịp) cũng sai ở 10, 5, 2 và 1 ms, và sai nhiều từ hơn Dấu. Phép đo chưa tách được phần do Terminal và phần do macOS. Trước đó đúng ở 30 ms (2/2 ngày 02/12 và 2/2 ngày 03/12/2026). Với cách gửi phím cũ (trước 12/12/2026), Dấu sai ở 10 ms (0/3) và còn sai ở 20 ms (đúng 2/3), như nhau ở lượt ngày 01/12 và lượt đo lại ngày 03/12/2026, và sai 9/9 ở 5, 2 và 1 ms; Telex của Apple khi đó cũng sai ở 10 và 20 ms. Với cách gửi hiện nay (13/12/2026), Telex của Apple ở 20 ms chỉ khác đáp án ở "mêting", tức đúng chữ của nó. ⌫, ⌃W, ⌃U, các mũi tên và ⇥ không tới bộ gõ, nên ở nhịp người chữ đã xoá có thể hiện lại (D11 chứng minh nhầm là app chậm). Mục 5.5, 6.5. | Đúng ở 5–20 ms (17/11/2026), sai ở 0 ms. | **có** |
| Ghostty | Sai ở mọi nhịp đã đo, vì app bỏ qua vùng thay và Dấu không xử lý riêng (D43; mục 5.6). | Chữ đúng, nhưng Return ngay sau từ bị nuốt. | **có** |
| xterm.js (trang thử trong Chrome) | Sai (D43; mục 6.8), cả khi đo lại sau khi Dấu tự chèn ký tự (03/12/2026, máy M1 Pro, Chrome 158, xterm.js 5.5.0). | Đúng. | không |
| Terminal tích hợp của VS Code (xterm.js) | Sai (D43), cả khi đo lại sau khi Dấu tự chèn ký tự (03/12/2026, máy M1 Pro, VS Code 1.149.0, xterm.js 6.1 beta). Trình soạn thảo cùng cửa sổ vẫn đúng sau khi chuyển từ terminal sang (mục 6.8). | Đúng, cả khi chuyển sang trình soạn thảo. | không (D43) |
| Sublime Text | Đúng, kể cả thêm dấu cho từ đã gõ sau ⌫ và sau ←, ở 120 ms (11/11/2026) và ở 30 ms sau khi Dấu tự chèn ký tự (23/11/2026, máy M3 Max, Build 4215). Sai khi gõ Tab ngay sau một từ cần khôi phục: "Sunrise⇥" ra "Sủnise" (12/12/2026, máy M3 Max, Build 4215, mục 5.13). Mục 5.7. | Không thêm dấu được cho từ đã chốt. | không |
| Zed | Đúng ở 30 ms, kể cả ⌫ và thêm dấu cho từ đã gõ (23/11/2026, máy M3 Max, Zed 1.29.2, mục 5.11). Lần đo gần nhất: bộ hồi quy ngày 13/12/2026 (máy M3 Max, bản Release `5c52b8b`, 80 ± 30 ms, một lượt mỗi ca) đúng mọi ca. Sai khi gõ Return ngay sau một từ cần khôi phục, vì Return không tới bộ gõ (12/12/2026, Zed 1.32.0, mục 5.13). | chưa đo | không |
| Xcode | Đúng ở 30 ms trên tệp Swift, nơi Xcode gợi ý hoàn thành mã: dòng mã có chuỗi tiếng Việt 3/3, câu `edit` trong comment 3/3 (05/12/2026, máy M3 Max). Đúng ở 30 ms trên tệp văn bản, kể cả ⌫ và thêm dấu cho từ đã gõ (23/11/2026). Mục 5.11. | chưa đo | không |
| WebStorm, trình soạn thảo | Đúng ở 80 ms và 30 ms, kể cả khôi phục từ tiếng Anh (D4), đo lại sau khi Dấu tự chèn ký tự (01/12/2026, máy M1 Pro, WebStorm 2026.3, mục 5.9). Lần đo gần nhất: bộ hồi quy ngày 13/12/2026 (máy M3 Max, WebStorm 2026.3.1, bản Release `5c52b8b`, 80 ± 30 ms, một lượt mỗi ca) đúng mọi ca. Ở lượt hai lượt mỗi ca cùng ngày, ca ⌘Z rồi gõ tiếp sai 1/2, vì ⌘Z của WebStorm có lúc chỉ hoàn tác từ cuối; Dấu thay đúng chỗ theo chữ WebStorm giữ (mục 5.9). Return và Tab ngay sau một từ cần khôi phục để nguyên chữ đang hiện ("Sủnise") mà không mất từ (D4, ý "Ô chọn rồi gõ"). Từ vẫn mất khi lần khôi phục là lần thay đầu tiên từ lúc kích hoạt (12/12/2026, mục 5.9 và 5.13). | Đúng ở 80 ms. | không |
| WebStorm, terminal | Sai (D43; mục 6.8). | Đúng ở 80 ms. | không (D43) |
| Notes | Đúng ở 30 ms, đo lại sau khi Dấu tự chèn ký tự (28/11/2026, máy M3 Max, bản phát hành 0.0.1 (7510)). Lần đo gần nhất: bộ hồi quy ngày 13/12/2026 (máy M3 Max, Notes 4.13, bản Release `5c52b8b`, 80 ± 30 ms) đúng mọi ca, trừ hai chỗ ghi ở đoạn trên bảng: ⌘⇧Z không trả lại từ vừa hoàn tác, với cả Telex của Apple, và có lượt ra "Coffee". Mục 5.8. | chưa đo | không |
| TextEdit | Đúng ở mọi ca của bộ hồi quy (`scripts/selftest/typing/regression.sh`, 80 ± 30 ms, bản Release của `5c52b8b`, 13/12/2026, máy M3 Max), trừ hai ca. Ở ca thứ nhất, tự sửa chính tả của macOS đổi "đi" thành "dì" với cả Telex của Apple (mục 6.1). Ở ca thứ hai, có lượt ra "Coffee" khi chữ đó gõ bằng U.S.; nguyên nhân chưa rõ (đoạn trên bảng). Mục 4.2. | chưa đo | không |
| Mail | Đúng ở 30 ms, đo lại sau khi Dấu tự chèn ký tự (28/11/2026, máy M3 Max, bản phát hành 0.0.1 (7510)). Số đo ngày 11/11 (120 ms) và 12/11/2026 (30 ms) chỉ nói về tự sửa chính tả của macOS (mục 6.1). Mục 5.8. | chưa đo | không |
| Telegram | Đúng ở 5 và 30 ms với chuỗi chuẩn, đo lại sau khi Dấu tự chèn ký tự (28/11/2026, máy M3 Max, bản phát hành 0.0.1 (7510)), và ở 100 ± 30 ms với chuỗi `edit` (17/11/2026). Mục 5.8. | chưa đo | không |
| Zalo | Ô soạn tin của My Documents (tên cũ "Cloud của tôi") đúng ở 80 ± 30 ms, 30 ms và 10 ms với câu `edit`: 8/8 (06/12/2026, máy M3 Max, Zalo 26.11.20). Mục 5.12. | chưa đo | không |
| Facebook (Chrome, Safari) | Ô soạn bài viết đúng ở 80 ± 30 ms, 30 ms và 10 ms với câu `edit`: 8/8 ở mỗi trình duyệt (06/12/2026, máy M3 Max, Chrome 158, Safari 27.2). Mục 5.12. | chưa đo | không |
| Messenger (`messenger.com`, Chrome, Safari) | Ô soạn tin đúng ở 80 ± 30 ms, 30 ms và 10 ms với câu `edit`: 8/8 ở mỗi trình duyệt (06/12/2026, máy M3 Max, Chrome 158, Safari 27.2). Mục 5.12. | chưa đo | không |
| Discord | Ô soạn tin của một kênh đúng ở 80 ± 30 ms, 30 ms và 10 ms với câu `edit`: 8/8 (06/12/2026, máy M3 Max, Discord 0.0.425). Mục 5.12. | chưa đo | không |
| Antigravity | Ô nhắn tin đúng ở 30 ms, kể cả ⌫ và thêm dấu cho từ đã gõ (23/11/2026, máy M3 Max, Antigravity 2.33.0, mục 5.11). | chưa đo | không |
| Obsidian | Đúng ở 30 ms, kể cả ⌫ và thêm dấu cho từ đã gõ (23/11/2026, máy M3 Max, Obsidian 1.15.1, mục 5.11). Lần đo gần nhất: bộ hồi quy ngày 13/12/2026 (máy M3 Max, bản Release `5c52b8b`, 80 ± 30 ms, một lượt mỗi ca) đúng mọi ca. | chưa đo | không |
| Notion | Đúng ở 30 ms, kể cả ⌫ và thêm dấu cho từ đã gõ (23/11/2026, mục 5.11); câu thêm dấu cho từ đã gõ ở 80 ± 30 ms đúng 3/3 (26/11/2026, máy M1 Pro, Notion 7.43.2). | chưa đo | không |
| Word trên web (Chrome) | Đúng ở 80 ± 30 ms, kể cả thêm dấu cho từ đã gõ: 9/9 sau khi Dấu tự chèn ký tự (22/11/2026, Chrome 158). Mục 5.10. | Mất ký tự đầu khi tài liệu trống vừa bị chọn hết ngay trước khi gõ (6/6, 22/11/2026), như Telex của Apple. Mục 5.10. | không |
| Google Docs (Chrome, Safari) | Sai 3/3 lượt ở 80 ± 30 ms (17/11/2026, máy M3 Max). Dấu không thêm dấu được cho từ đã gõ và sai mọi lần thay quá một ký tự, nên sai cả chữ gõ liền mà Telex của Apple gõ đúng. Lý do là Google Docs luôn trả vị trí con trỏ là (1, 0), nên Dấu chỉ thay được một ký tự (mục 5.10). | Chữ gõ liền đúng 5/5 (23/11/2026, Chrome 158); không thêm dấu cho từ đã chốt (mục 6.8). Mục 5.10. | không |

- Arc và các app Electron khác không có nhãn. Chúng chưa được đo, nên chưa có số đo nào cho thấy sai (D13). Kết quả của Chrome, Edge, VS Code hay Cursor không được suy ra cho các app này, vì kết quả đo ở app này không suy ra cho app kia. Nếu đo mà thấy sai thì gắn lại nhãn theo D13.
- Với trình duyệt, script chỉ gõ khi ô của trang có focus, nên mọi số đo trình duyệt là gõ vào ô của trang.
- 27 trong 46 ứng dụng ở mục 3 có số đo (với JetBrains IDE thì chỉ có WebStorm). Danh sách chưa đo nằm ở mục 7.

## 1. Danh sách tương thích

- Danh sách có sẵn trong bản build, ở `Apps/Dau/Resources/CompatibilityList.json`, với model `CompatibilityList` trong DauShared. Mỗi mục gồm bundle ID, cờ `suggestUnderline` và ghi chú cho người bảo trì. Các trường chỉ trang web đọc ghi ở comment của `CompatibilityList`. Phiên đo tương thích sửa các trường đó cùng lúc với bảng ở mục "Hiện trạng".
- Danh sách đi kèm app và đổi theo bản cập nhật app (D7 (Cập nhật và loại bản dựng), N2 (Bộ gõ không có quyền mạng)).
- Ứng dụng có `suggestUnderline` hiện ở mục "Đề xuất" của trang Ứng dụng (D5 (Quy tắc theo ứng dụng), D13; hành vi nằm ở [`docs/internal/UI.md`](UI.md), mục "Ứng dụng").
- Ứng dụng nào được gắn nhãn thì theo D13. Bundle ID lấy từ mục 3.

## 2. Vì sao ghi công nghệ giao diện

Dấu thay chữ tại chỗ: ở phím có thay chữ, Dấu hỏi `selectedRange` một lần rồi gọi `insertText(_:replacementRange:)` (D11 (Kiểm tra ngữ cảnh), N3 (Ít lời gọi vào ứng dụng đích)). Cách này cần ứng dụng trả vị trí con trỏ đúng vào lúc hỏi và thay theo vùng thay. Công nghệ giao diện giúp tìm chỗ cần đo và giải thích kết quả đã đo, nhưng không thay cho phép đo: kết quả của app này không suy ra cho app khác (D13). Các nhóm đã đo cho thấy:

- AppKit (Notes) áp phím ngay và chưa thấy lỗi.
- WebKit (Safari) giữ phím đi thẳng trong một hàng riêng khi trang bận hay khi phím dồn, nên Dấu tự chèn ký tự (N3; mục 5.1, 5.10).
- Chromium và Electron áp phím bất đồng bộ và trả vị trí cũ khi phím dồn hay khi app bận (mục 6.2). Terminal dựng bằng AppKit nhưng cũng làm vậy, nên cùng một công nghệ không cho cùng kết quả.
- Terminal tự vẽ (Ghostty) và xterm.js bỏ qua vùng thay (mục 6.8).
- Client không hỗ trợ TSMDocumentAccess thì trả `NSNotFound` cho `selectedRange` và bỏ qua vùng thay ([`docs/internal/research/IMKAPINotes.md`](research/IMKAPINotes.md)). Bộ gõ đếm trường hợp này là `unsupported`, và chưa gặp ở ứng dụng nào. Tài liệu phía ứng dụng nằm ở https://developer.apple.com/documentation/appkit/nstextinputclient/selectedrange() và https://developer.apple.com/documentation/appkit/nstextinputclient/inserttext(_:replacementrange:)
- Gạch chân dùng `setMarkedText(_:selectionRange:replacementRange:)` và không hỏi vị trí, nên không bị lỗi bất đồng bộ; đổi lại, chế độ này không có D20 (Thêm dấu cho từ đã gõ).

## 3. Ứng dụng và công nghệ giao diện

Công nghệ đọc từ bundle (`Contents/Frameworks`, `otool -L`, không mở app) trên máy M3 Max ngày 15/12/2026; với app không có trên máy đó, cột này ghi "suy luận". "web" nghĩa là thử trong trình duyệt. Cột cuối là kết quả đo (mục 5) kèm phiên bản app lúc đo nếu nhật ký có, hoặc "chưa đo".

| Nhóm | Ứng dụng | Bundle ID | Công nghệ giao diện | Kết quả |
|---|---|---|---|---|
| Trình duyệt | Safari | `com.apple.Safari` | WebKit | đã đo, mục 5.1 (lúc đo gần nhất: 27.2 ngày 13/12/2026) |
| Trình duyệt | Chrome | `com.google.Chrome` | Chromium | đã đo, mục 5.2 (lúc đo gần nhất: 158.0.8127.109 ngày 13/12/2026) |
| Trình duyệt | Firefox | `org.mozilla.firefox` (Nightly: `org.mozilla.nightly`) | Gecko | đã đo, mục 5.2 (lúc đo gần nhất: 162.0 ngày 12/12/2026) |
| Trình duyệt | Edge | `com.microsoft.edgemac` | Chromium (`Microsoft Edge Framework`) | đã đo, mục 5.2 (lúc đo gần nhất: 158.0.4370.61 ngày 12/12/2026) |
| Trình duyệt | Arc | `company.thebrowser.Browser` | Chromium (suy luận) | chưa đo |
| Trình duyệt | Brave | `com.brave.Browser` | Chromium (`Brave Browser Framework`) | đã đo, mục 5.2 (lúc đo: 159.1.101.63 ngày 15/12/2026) |
| Trình duyệt | Vivaldi | `com.vivaldi.Vivaldi` | Chromium (`Vivaldi Framework`) | đã đo, mục 5.2 (lúc đo: 8.3.4191.57 ngày 15/12/2026) |
| Trình duyệt | Zen | `app.zen-browser.zen` | Gecko (`XUL`, dựng từ Firefox) | đã đo, mục 5.2 (lúc đo: 1.26b ngày 15/12/2026) |
| Soạn mã | VS Code | `com.microsoft.VSCode` | Electron | đã đo, mục 5.3 (lúc đo gần nhất: 1.150.0 ngày 13/12/2026) |
| Soạn mã | Cursor (từ 3.33 tên app là Grok Build) | `com.todesktop.230313mzl4w4u92` | Electron (dựng từ VS Code) | đã đo, mục 5.4 (lúc đo gần nhất: 3.33.23) |
| Soạn mã | Zed | `dev.zed.Zed` | tự vẽ bằng Metal (GPUI, Rust), vỏ AppKit | đã đo, mục 5.11 và 5.13 (lúc đo gần nhất: 1.32.0 ngày 12/12/2026) |
| Soạn mã | Sublime Text | `com.sublimetext.4` | tự vẽ, vỏ AppKit | đã đo, mục 5.7 (lúc đo: Build 4215) |
| Soạn mã | JetBrains IDE | `com.jetbrains.WebStorm`; khác: `com.jetbrains.intellij`, `com.jetbrains.intellij.ce`, `com.jetbrains.pycharm`, `com.jetbrains.goland`, `com.google.android.studio` | Java (JetBrains Runtime); terminal Reworked dựng trên trình giả lập Ghostty VT | WebStorm đã đo, mục 5.9 (lúc đo: 2026.3) |
| Soạn mã | Xcode | `com.apple.dt.Xcode` | AppKit, trình soạn mã riêng | đã đo trên tệp văn bản và tệp Swift có gợi ý hoàn thành mã, mục 5.11 (lúc đo: 27.2) |
| Soạn mã | Antigravity | `com.google.antigravity` | Electron; bản 2.x là app agent, chỉ có ô nhắn tin | đã đo, mục 5.11 (lúc đo: 2.33.0) |
| Terminal | Terminal | `com.apple.Terminal` | AppKit, chờ shell in lại chữ | đã đo, mục 5.5 (lúc đo gần nhất: 2.15 ngày 13/12/2026) |
| Terminal | iTerm2 | `com.googlecode.iterm2` | AppKit (suy luận) | chưa đo |
| Terminal | Warp | `dev.warp.Warp-Stable` | tự vẽ bằng Metal, Rust (suy luận) | chưa đo |
| Terminal | Ghostty | `com.mitchellh.ghostty` | AppKit + SwiftUI, vẽ bằng Metal | đã đo, mục 5.6 (lúc đo: 1.4.0) |
| Chat | Zalo | `com.vng.zalo` | Electron | đã đo, mục 5.12 |
| Chat | Messenger | web (`messenger.com`, `facebook.com`) | trình duyệt | đã đo ô soạn tin của `messenger.com` và ô soạn bài viết của `facebook.com` trong Chrome và Safari, mục 5.12. Meta ngừng app Messenger cho Mac từ 15/12/2025 ([TechCrunch](https://techcrunch.com/2025/10/16/meta-to-shut-down-messenger-desktop-apps-for-mac-and-windows/), [AppleInsider](https://appleinsider.com/articles/25/12/15/facebook-messenger-for-macos-departs-the-desktop)) |
| Chat | Telegram | `ru.keepcoder.Telegram` | AppKit, Swift ("Telegram for macOS") | đã đo, mục 5.8 (lúc đo: 13.1.0) |
| Chat | Telegram Desktop | `org.telegram.desktop` | Qt (suy luận) | chưa đo; đại diện nhóm Qt |
| Chat | Discord | `com.hnc.Discord` | Electron | đã đo, mục 5.12 (lúc đo: 0.0.425) |
| Chat | Slack | `com.tinyspeck.slackmacgap` | Electron (suy luận) | chưa đo |
| Chat | Microsoft Teams | `com.microsoft.teams2` (bản cũ `com.microsoft.teams`) | web view (suy luận) | chưa đo |
| Văn phòng | Word | `com.microsoft.Word` | vỏ AppKit, bộ soạn chữ riêng (suy luận) | chưa đo |
| Văn phòng | Excel | `com.microsoft.Excel` | như Word (suy luận) | chưa đo; ô bảng tính có chế độ sửa riêng |
| Văn phòng | PowerPoint | `com.microsoft.Powerpoint` | như Word (suy luận) | chưa đo |
| Văn phòng | Pages | `com.apple.Pages` (bản Creator Studio); bản iWork cũ: `com.apple.iWork.Pages` | AppKit, bộ soạn chữ riêng của iWork | chưa đo; quy tắc phải ghi cả hai ID |
| Văn phòng | Numbers | `com.apple.Numbers` (bản Creator Studio); bản iWork cũ: `com.apple.iWork.Numbers` | như Pages | chưa đo; ô bảng tính |
| Văn phòng | Keynote | `com.apple.Keynote` (bản Creator Studio); bản iWork cũ: `com.apple.iWork.Keynote` | như Pages | chưa đo |
| Văn phòng | Google Docs | web | trình duyệt; vẽ bằng canvas từ 2021 ([Google Workspace Updates](https://workspaceupdates.googleblog.com/2021/05/Google-Docs-Canvas-Based-Rendering-Update.html)), chữ nhập qua một ô ẩn (suy luận) | đã đo, mục 5.10: sai (lúc đo: Chrome 157.0.8103.79) |
| Văn phòng | Word trên web | web | trình duyệt | đã đo, mục 5.10: đúng (lúc đo: Chrome 158.0.8127.37) |
| Văn phòng | Google Sheets | web | trình duyệt | chưa đo |
| Văn phòng | Notion | `notion.id` | Electron, trình soạn khối riêng | đã đo, mục 5.11 (lúc đo: 7.44.1) |
| Văn phòng | Obsidian | `md.obsidian` | Electron, trình soạn thảo CodeMirror | đã đo, mục 5.11 (lúc đo: 1.15.1) |
| Apple | Ghi chú (Notes) | `com.apple.Notes` | AppKit | đã đo, mục 5.8 (lúc đo: 4.13) |
| Apple | TextEdit | `com.apple.TextEdit` | AppKit (`NSTextView`) | đã đo, mục 4.2 (bộ hồi quy; lúc đo: 1.21 ngày 13/12/2026) |
| Apple | Mail | `com.apple.mail` | AppKit; khung soạn thư dùng WebKit (suy luận) | đã đo, mục 5.8 (lúc đo: 16.0) |
| Apple | Tin nhắn (Messages) | `com.apple.MobileSMS` | Mac Catalyst | chưa đo |
| Apple | Spotlight | `com.apple.Spotlight` | giao diện hệ thống | chưa đo; ô tìm có gợi ý tự hoàn thành |
| Apple | Finder (đổi tên tệp) | `com.apple.finder` | AppKit | chưa đo |
| Khác | Figma | `com.figma.Desktop` | Electron, nội dung vẽ bằng canvas | chưa đo |
| Khác | Raycast | `com.raycast.macos` | AppKit (suy luận) | chưa đo; ô tìm có gợi ý |
| Khác | Alfred | `com.runningwithcrayons.Alfred` | AppKit (suy luận) | chưa đo; ô tìm có gợi ý |

Bundle ID mà bộ gõ thật sự nhận có thể khác cột trên, ví dụ khi đó là tiến trình con của trình duyệt. Khi thử, hãy đọc ID từ `scripts/perf/perf-report.sh` (mục 4.4) và sửa cột nếu khác.

## 4. Cách thử

### 4.1 Chuẩn bị

1. Thoát các bộ gõ tiếng Việt khác đang chạy (OpenKey, EVKey, GoTiengViet…), kể cả các bộ gõ trong Mục đăng nhập.
2. Đo độ đúng bằng bản Release (`scripts/dev/install-app.sh`), vì đó là bản người dùng gõ (mục 4.2). Khi cần nhật ký từng phím để chẩn đoán hay đo thời gian (mục 4.4), cài bản Debug bằng `scripts/dev/install-app.sh --debug`, vì chỉ bản Debug có nhật ký đó (D8 (Không telemetry)). Thử xong thì trả bộ gõ về bản đã cài trước lần thử (nếu là bản Release thì dùng `scripts/dev/install-app.sh --no-build`).
3. Lần đầu trên một máy, mở Dấu trong `/Applications`, bấm "Bật Dấu" rồi bấm Allow (D37 (Cài bộ gõ)). Nếu không bật được thì theo đường lui của D37: tự thêm Dấu bằng "+" trong danh sách nguồn đầu vào của System Settings. Nếu "+" không có Dấu thì đăng xuất một lần ([`docs/internal/research/InputMethodInstall.md`](research/InputMethodInstall.md) mục 1.3, 3.2).
4. Giữ U.S. (hoặc một nguồn tiếng Anh khác) trong danh sách nguồn, vì Dấu chỉ có nguồn tiếng Việt (D2 (Chuyển Việt/Anh)).
5. Nếu máy bật "Automatically switch to a document’s input source", mỗi ứng dụng nhớ nguồn riêng, nên phải chọn lại Dấu sau khi chuyển sang ứng dụng cần thử.
6. Nếu bộ gõ không chạy, xem log bằng `/usr/bin/log stream --predicate 'process == "DauInputMethod"'` (trong zsh, `log` là một lệnh có sẵn khác).
7. Chỉ gõ vào ô nháp: tài liệu mới không lưu, Saved Messages của Telegram hay ô soạn tin không gửi. Không gửi tin và không lưu tệp khi chưa được phép.
8. Ghi lại ngày, commit của Dấu, phiên bản ứng dụng, phiên bản macOS và chế độ gạch chân của ứng dụng đó.

### 4.2 Gõ

- Phép thử của Dấu là chữ cuối cùng mà app thật giữ sau khi Dấu bản Release gõ, không phải việc gửi phím thành công hay việc phím tổng hợp giống phím của bàn phím. `scripts/selftest/typing/regression.sh` chạy lại bộ ca hồi quy `scripts/selftest/typing/regression-cases.tsv` trên nhiều app, mỗi ô một lần gọi `run.sh`. Bộ ca gồm gõ liền, đổi dấu, ⌫ và ⌥⌫, Return, hoàn tác rồi làm lại, hoàn tác rồi gõ tiếp, thêm dấu cho từ đã gõ sau ⌫ và sau mũi tên, chọn một từ hay chọn hết rồi gõ đè, chuyển app và chuyển nguồn bằng phím tắt của macOS. Script ghi môi trường (bản Dấu đã cài, cài đặt gõ, phiên bản macOS và từng app) vào thư mục bằng chứng và in ma trận app × ca. Kết quả ghi theo mức bằng chứng: test đơn vị đạt, phím tổng hợp đạt (`check-key-sender.sh`), tích hợp trên app thật đạt (`regression.sh`, `run.sh`), dưới tải đạt (`--busy`, `load/heavy.sh`), hoặc chưa kiểm. Kết quả của một mức không dùng để kết luận cho mức khác.
- Với ứng dụng có trong `scripts/selftest/typing/run.sh`, script tự gõ. Đầu script ghi ứng dụng nào được hỗ trợ, câu mẫu và đáp án, các tuỳ chọn (`--delay`, `--keys`, `--underline`, `--source`, `--busy`…), cách mở và đọc chữ và các quyền cần cấp. Script chiếm màn hình; chạy nó theo chế độ quyền của Claude Code (CLAUDE.md, mục "Điều phối").
- Về nhịp, bộ hồi quy gõ ở 80 ± 30 ms, gần nhịp người gõ; 120 ms là nhịp chậm của các lượt đo cũ; 30 tới 1 ms dùng để tìm ngưỡng phím dồn; `--busy` dùng cho trang bận.
- Từ ngày 12/12/2026, mọi phím và phím tắt trong lượt gõ thử, kể cả ⌘A, ⌘Z, ⌥⌫, Esc, ⌘⇥ chuyển app và phím tắt chuyển nguồn, đi qua `KeySender.swift` bằng CGEvent. Mỗi phím bổ trợ là một lần nhấn riêng: phím bổ trợ xuống, phím xuống, phím lên, phím bổ trợ lên theo thứ tự ngược lại, theo cách tài liệu của Apple cho `CGEventCreateKeyboardEvent` mô tả một lần gõ có phím bổ trợ. Cú bấm chuột trong lượt gõ đi qua `Pointer.swift`. AppleScript và Accessibility chỉ còn dùng để dựng cảnh (mở app, mở cửa sổ, đặt focus) và đọc trạng thái. Script ghi khoảng cách lúc gửi vào `<app>.sent` khi có `--out`. `scripts/selftest/typing/check-key-sender.sh` ghi lại các sự kiện mà `KeySender` gửi, giữ chúng không tới app nào, rồi kiểm thứ tự, cờ phím bổ trợ, mốc giờ và nhịp.
- Phím gửi bằng CGEvent khác phím của bàn phím ở vài chỗ đã biết (đầu `KeySender.swift`). So hai loại không phải điều kiện của phép thử nào; `scripts/selftest/typing/record-keyboard.sh` là công cụ nghiên cứu tuỳ chọn để so khi một lỗi chỉ gặp lúc gõ tay. CGEvent gửi được nhịp nhanh nhất là 1 ms. Gửi không nghỉ (`--delay 0`) thì chỉ hai phím đầu tới bộ gõ, ở Safari, Chrome, VS Code và Terminal, với cả Dấu lẫn Telex của Apple (02/12/2026, máy M1 Pro), nên script báo lỗi khi gặp `--delay 0`.
- Số đo trước ngày 12/12/2026 dùng cách gửi khác (System Events, rồi phím chữ bằng CGEvent chưa mang cờ phím bổ trợ) và không so thẳng với số đo từ ngày 12/12/2026; cách gửi cũ và nhịp thật của nó ghi ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn".
- Đối chứng là Telex của Apple trong cùng điều kiện (`--source`), theo [`scripts/CLAUDE.md`](../../scripts/CLAUDE.md) mục "Đo độ đúng khi gõ".
- Với ứng dụng khác, gõ tay (tốc độ bình thường, rồi gõ nhanh hết sức) và ghi rõ cách thử ở mục 5.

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

- Chạy `scripts/perf/perf-report.sh --last 5m --app <tên app hoặc một phần bundle ID>` ngay sau khi gõ; `typing/run.sh` tự in báo cáo này. Các cột, cách bật nhật ký từng phím (`DauPerfLog`) và cách tắt sau khi đo được ghi ở đầu script.
- Ghi lại `selectedRange` p50 / p99 µs, `count_mismatch` (vị trí khác dự đoán) và `count_unsupported` (ứng dụng trả `NSNotFound`).
- Nếu `event_client-changed` tăng theo từng phím hay `event_client-not-text-input` khác 0, hãy báo lại ngay.
- Nhật ký của bản Debug không gọi thêm vào app, nên số đo chỉ gồm các lời gọi phím vốn có. Bản Release không ghi gì theo từng phím (D8), nên số đo lấy từ bản Debug. Nếu cần p99 đáng tin thì gõ thêm vài trăm phím có dấu.

## 5. Số đo theo ứng dụng

Số M1–M3 (29–30/10/2026) nằm ở bảng "Số đo (M1–M3)" của [`docs/internal/history/LogM0ToM4.md`](history/LogM0ToM4.md) và ở nhật ký 30/10 trong cùng file. Ma trận chạy ngày 30/10/2026 nằm ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md). Số M6 nằm ở [`docs/internal/history/LogM6.md`](history/LogM6.md). Số sau M6 nằm ở các nhật ký [`docs/internal/history/LogM7.md`](history/LogM7.md), [`docs/internal/history/LogM11.md`](history/LogM11.md) và [`docs/internal/history/LogOutsideMilestones.md`](history/LogOutsideMilestones.md), theo ngày. Số µs là `selectedRange` p50 / p99 ở 30 ms, với phím có thay chữ, trên bản Debug. Phím dồn ở M6 có nhịp danh nghĩa 5, 10, 20 ms, nhưng khoảng cách phím thật phần lớn là 10–20 ms. Trang bận ở M6 là trang thử chặn luồng chính 300 ms mỗi giây, với phím cách nhau 100 ± 30 ms.

### 5.1 Safari

Ở lượt đo mới nhất của mỗi ô, Safari 27.2 thay tại chỗ đúng, trừ một lỗi của Dấu chưa sửa: khi trang bận, ca mũi tên rồi thêm dấu (`arrow-edit`) sai 3/3 lượt ở bản Release `5c52b8b` (13/12/2026, ý cuối của "Trang bận và ⌫"). Khi trang rảnh, Dấu đúng ở nhịp 30, 50 và 100 ms và khi gửi đều bằng CGEvent ở 10, 5 và 2 ms, dù phím vẫn tới bộ gõ thành cụm cách nhau dưới 2 ms. Ngày 13/12/2026, với cách gửi phím hiện nay, Dấu đúng 18/18 ở 30–1 ms. Ngày 02/12/2026, với cách gửi phím cũ, ở 1 ms có lượt chữ đọc lại thiếu phím ở cuối câu, nhưng chữ không sai dấu hay sai chỗ; ca này chưa tái hiện sau 8 lượt và nguyên nhân chưa rõ. Khi trang bận, Dấu đúng ở nhịp người gõ nhanh và ở 10 ms. Ca ⌫ rồi phím dấu ngay sau khi trang bận cũng đúng, nhờ ngoại lệ chờ ⌫ chưa áp của N3 (Ít lời gọi vào ứng dụng đích); ở Safari ⌫ áp trong khoảng 3 ms. Luật ⌫ hiện hành của D32 (Backspace) ra đúng chữ (`hoaf⌫ ` ra "ho"). Gửi cả chuỗi một lần cũng đúng, nhưng đó không là tiêu chí (D13 (Gạch chân là đường lui cuối cùng)). Gạch chân đúng, kể cả khi gửi cả chuỗi một lần. Ngay khi Safari vừa mở, hai phím đầu có thể tới trang ngược thứ tự ("Chiều" ra "hCieeuf"). Telex của Apple cũng gặp ca này, nên đây không là lỗi của Dấu (ý "Safari vừa mở" dưới đây). Safari không mang nhãn "Đề xuất".

Trước khi Dấu tự chèn ký tự (N3, 22/11/2026), Safari sai khi phím dồn hay trang bận, vì WebKit để phím đi thẳng chờ trong hàng, còn lần thay của bộ gõ tới trang trước các phím đó. Cơ chế và các hướng đã xét nằm ở [`docs/internal/research/LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 5. Lý do chọn tự chèn cho mọi app, giữ ⌫ đi thẳng và chờ ⌫ chưa áp nằm ở [`docs/Decisions.md`](../Decisions.md) N3 (ý 2 và đoạn "Vì sao Dấu tự chèn ký tự"). Số đo trước khi tự chèn và các lượt đã có lượt mới hơn thay nằm ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md), mục "Safari và Chrome khi phím dồn hay trang bận, trước khi Dấu tự chèn ký tự" và mục "Safari (mục cũ 5.1, chuyển 02/12/2026)".

- Lệnh đo là `scripts/selftest/typing/run.sh` với chuỗi `edit` hoặc `std` lấy từ `scripts/selftest/load/run.sh --text edit|std --print keys|expect`; "trang bận, nhịp người gõ nhanh" là `--busy 300:1000 --delay 40 --jitter 20 --word-pause 150`, còn "trang bận 10 ms" là `--busy 300:1000 --delay 10`.
- Câu mẫu đúng ở 30 ms, gõ tay đúng và gạch chân đúng ở 30 ms (29–30/10/2026).
- `selectedRange` của Safari là 622 / 1.057 µs; mismatch là 0.
- Gạch chân khi gửi cả chuỗi `std` một lần (`--underline`), sau khi Dấu tự chèn ký tự (đo 22/11/2026, 10:23–10:36, máy M3 Max, macOS 27.2.x, Safari 27.2, bản Debug của cây làm việc trên `1bfbcd3` kèm thay đổi tự chèn, cài bằng `scripts/dev/install-app.sh --debug`): Safari đúng 2/2, không còn dấu cách dời chỗ (trước: dời 2/3). Ngày 23/11/2026, gạch chân ở Chrome và Safari đúng 2/2 (mục 5.2, ý đầu của "Trang bận, sau các bản sửa phép chứng minh app chậm"); nhật ký không ghi lượt đó gửi cả chuỗi một lần hay gõ theo nhịp.

#### Trang rảnh, phím dồn và nhịp thật

- Các lượt ngày 01/12 và 02/12/2026, với cách gửi phím cũ, nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn". Lượt ngày 13/12/2026 với cách gửi hiện nay thay chúng (đoạn đầu mục này).

#### Safari vừa mở

- Đo ngày 06/12/2026, 11:29–11:40, máy M3 Max, macOS 27.2.1, Safari 27.2, bản Debug của `0c44efd`. Mỗi lượt thoát Safari rồi mở lại, gõ "Chieeuf nay anh " bằng `--cgevent` ở 50 ms. Kết quả:
  - Dấu qua `scripts/selftest/typing/run.sh`: hỏng 1/4 lượt có kết quả, ra "hCieeuf".
  - Dấu trên trang ghi sự kiện của ô (`scripts/research/safari-first-keys/run.sh`): hỏng 3/12. Ở cả ba lượt, trang nhận chữ "h" trước chữ "C", và con trỏ không lùi. Bản Release `b712a57` qua cùng script hỏng 1/3.
  - Telex của Apple qua `typing/run.sh --source com.apple.inputmethod.VietnameseIM.VietnameseTelex`: hỏng 2/12, cũng ra "hCieeuf".
- Ở mọi lượt hỏng của Dấu, hai phím đầu tới bộ gõ cách nhau dưới 1 ms (0,12–0,95 ms), vì phím đầu bị giữ lại. Ở mọi lượt đạt, khoảng cách đó từ 5 ms trở lên. Bài tải nặng của D42 ngày 06/12/2026 cũng gặp ca này một lần, ở ô Safari đầu tiên. Lượt chạy lại khi Safari đã mở sẵn đúng ở mọi ô.
- Khi Safari đã chạy sẵn, phím dồn dưới 1 ms không đảo thứ tự (từ đầu đúng 6/6 lượt ở 1 ms cùng ngày). Cơ chế và lần đọc mã WebKit ở [`docs/internal/research/LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 5.5.

#### Trang bận và ⌫

- Chờ ⌫ chưa áp (ngoại lệ của N3) đo ngày 22/11/2026, 11:14–11:45, trên máy M3 Max, với bản Debug của cây làm việc trên `28901f8`, cài bằng `scripts/dev/install-app.sh --debug`. Đối chứng là bản Release của `28901f8`, không có phần chờ, cùng máy, cùng ô. Lệnh như trên, thêm `--out <dir>`. Thời gian chờ đọc từ các trường `bksp`, `bksp_asks`, `bksp_wait_ns` trong log perf của bản Debug.
  - Ở Safari, lần hỏi `selectedRange` đầu tiên bị chặn tới khi trang rảnh (`sel_ns` khoảng 195 ms ở phím đầu khi trang bận); sau đó ⌫ áp trong khoảng 3 ms. Cả 5 lần chờ ở Safari đều thấy ⌫ áp, mỗi lần 3 ms.

  | Ô (Safari) | Bản có chờ | Đối chứng (không chờ) |
  |---|---|---|
  | trang bận 10 ms, "khoong⌫g" | đúng 3/3 (hai bản trước của phần chờ cũng 3/3); 3 lần chờ, mỗi lần 3 ms, đều áp | sáng cùng ngày: "khôngg kó"/"khôngg khó" 2/3 |
  | trang bận, nhịp người gõ nhanh | đúng 3/3 (cộng 3/3 với bản chờ trước đó); không lần chờ nào bật ở ô này | sáng cùng ngày: 2/3 ("Hocj") |
  | VS Code 5 ms, Firefox 5 ms | đúng 2/2 và 1/1, không chờ | — |

  - Ở lượt trước với bản chờ (11:24–11:30), Safari đúng 9/9 ô (5 ms, `std` 0 ms, `hoaf⌫`). Chrome 5 ms, VS Code, Firefox, `cursoragents`, Notes và Terminal đều đúng, `hoaf⌫` ở Chrome, VS Code và Firefox cũng đúng. Không ô nào phải chờ.
  - Ở Chrome, trong lúc bộ gõ chờ, câu trả lời không đổi, vì bộ đệm của Chrome không cập nhật khi bộ gõ đang chặn. Với hạn 0,3 s, mọi lần chờ đều hết hạn sau 402–414 ms. Chữ sai ở từ khác do các phím dồn lại sau lúc đứng. Hạn chờ nay là 20 ms (N3, đoạn "Vì sao ngoại lệ sau ⌫ chưa áp"; hằng số trong `InPlaceComposer`). Với hạn 20 ms, mỗi lần chờ ở Chrome hết hạn sau 21–22 ms và chữ không đổi. Số đo Chrome của lượt này nằm ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Chrome, Edge, Firefox (mục cũ 5.2, chuyển 02/12/2026)".
- Kiểm lại "Hoc ⌫j" (23/11/2026, 12:58–13:10, máy M1 Pro, macOS 27.2.1, bản Release của bản sửa "Hocj"; câu `edit` có "Hoc ⌫j"; Safari 27.2): trang bận 10 ms đúng 2/2, trang bận nhịp người gõ nhanh 1/1, trang rảnh 10 ms 1/1.
- Sau khi D32 đổi sang xoá chữ cùng mọi dấu trên chữ đó và ⌫ luôn đi thẳng tới app (đo 30/11/2026, 19:34–19:38, máy M3 Max, macOS 27.2.1, bản Debug của cây làm việc trên `e6518d8`): ô `hoaf⌫ ` (`--keys "hoaf⌫ " --expect "ho "`, 30 ms) ra "ho" ở cả Safari và Chrome. Chuỗi `edit` khi trang bận, nhịp người gõ nhanh, đúng 3/3 ở Safari và 3/3 ở Chrome. Đoạn sáu lần sửa bằng ⌫ ([`CompetitorComparison.md`](research/CompetitorComparison.md) mục 4.2) ra đúng chữ của luật mới ở cả hai app, 1/1 mỗi app.
- Lượt kiểm hồi quy ngày 23/11/2026 ở mục 5.2 có thêm các ô Safari: gửi một lần, trang rảnh 5 ms, mũi tên khi trang bận, gạch chân và trang bận.
- Bộ hồi quy dưới tải (13/12/2026, máy M3 Max, macOS 27.2.1, Safari 27.2, `regression.sh --all --busy 300:1000`, 80 ± 30 ms, 3 lượt mỗi ô). Ca `arrow-edit` (`Tooi yeeu Ha Nooij←←←←f`) sai 3/3 lượt ở bản Release `5c52b8b` và 2/3 lượt ở bản Debug có neo sau phím tắt, ra "Tôi yêu Haf Nội" hay "Tôi yêu Ha Nồi". Khi trang rảnh, ca này đúng. Log của bản Debug cho thấy sau bốn phím ← liền nhau Dấu không còn vị trí để chờ (N3, ý "Ngoại lệ sau phím di chuyển chưa áp"). Câu trả lời ở `f` khi đó có lúc là vị trí trước các phím ←, nên dấu vào "Nội", có lúc lần đọc của D20 không cho từ để thêm dấu. Lỗi này là của Dấu và chưa sửa.
- Cùng lượt đo, ca `undo-type` (`Hoom nay ddepj{cmd+z} quas `) có lượt ra "Hôm nay  quá ", vì ⌘Z của Safari khi trang bận xoá cả "đẹp" thay vì phần vừa thay. Dấu thay ở đúng vị trí Safari trả ở mọi lượt. Tần suất như nhau ở hai bản: trong 15 cặp lượt xen kẽ, bản Debug `cb9ad63` ra như vậy 3 lần, bản Debug có neo 4 lần.

### 5.2 Chrome, Edge, Firefox, Brave, Vivaldi, Zen

Chrome thay tại chỗ đúng ở phần lớn ô đã đo, trừ hai lỗi còn mở. Ở 1 ms khi trang rảnh, bản Release `5e4b222` sai 2/10 lượt (13/12/2026, việc mở ở [`Progress.md`](Progress.md)). Khi trang bận, ca ⌘A rồi gõ đè có lượt mất chữ đầu (ý "⌘A rồi gõ đè khi trang bận" dưới đây). Khi trang rảnh, gửi đều bằng CGEvent, Dấu đúng ở 10 ms và, sau bản sửa của D11 (Kiểm tra ngữ cảnh) ở ý "App trả lời chậm" (02/12/2026, cách gửi phím cũ), ở 5, 2 và 1 ms. Khi trang bận, Dấu đúng ở nhịp người gõ nhanh và ở 10 ms, kể cả lần đọc của D20 (Thêm dấu cho từ đã gõ) sau ⌫ khi Chrome trả lời chậm. Trong trình soạn thảo TipTap, Dấu cũng đúng. Luật ⌫ hiện hành của D32 ra đúng chữ ở Chrome (mục 5.1). Chờ ⌫ chưa áp của N3 hết hạn sau 21–22 ms ở Chrome và không đổi chữ (mục 5.1). Edge đúng khi phím dồn, khi trang bận và khi đo lại sau khi Dấu tự chèn ký tự. Firefox đúng khi phím dồn và khi trang bận, ở 10 ms lẫn nhịp người gõ nhanh. Gạch chân đúng ở 0 ms ở cả ba trình duyệt. Không trình duyệt nào mang nhãn "Đề xuất". Ca mũi tên rồi thêm dấu (`arrow-edit` của bộ hồi quy) đúng ở Chrome khi trang rảnh (13/12/2026) và ở Brave, Vivaldi, Zen (15/12/2026). Click reset chưa được đo.

Cơ chế Chrome trả lời chậm, phép chứng minh app chậm và các bản sửa nằm ở [`docs/internal/research/LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 1 và 3 và ở [`docs/internal/Architecture.md`](Architecture.md) mục "App trả lời chậm". Các lượt đo trước các bản sửa đó và các lượt đã có lượt mới hơn thay nằm ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md), mục "Safari và Chrome khi phím dồn hay trang bận, trước khi Dấu tự chèn ký tự" và mục "Chrome, Edge, Firefox (mục cũ 5.2, chuyển 02/12/2026)".

- Gạch chân ở 0 ms đúng ở cả ba trình duyệt.
- `selectedRange` của Chrome là 415 / 694, của Edge là 369 / 6.828 và của Firefox là 265 / 1.174 µs.
- Các lượt ngày 10/11, 12/11 và 17/11/2026, trước khi Dấu tự chèn ký tự, nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn".
- Edge đo lại sau khi Dấu tự chèn ký tự (N3): đúng ở 5 ms, 20 ms và 20 ms khi trang bận (28/11/2026, máy M3 Max, Edge 158.0.4370.45, bản phát hành 0.0.1 (7510)).
- TipTap, chữ ngay sau Return. Các lượt đo có ↩ ở ô `tiptap` trước ngày 13/12/2026 không dùng được, vì trang thử khi đó hỏng ở Return, kể cả khi gõ bằng U.S.; kết quả "Chuc mừng úc" ghi ngày 12/12/2026 là của trang hỏng đó (nhật ký [`LogM11.md`](history/LogM11.md) ngày 13/12). Đo lại ngày 13/12/2026 (máy M3 Max, macOS 27.2.1, Chrome 158.0.8127.109, bản Debug của `682313d`, 80 ± 30 ms), chuỗi `Hoom nay vui lawms↩Chucs muwngf ` ra "Hôm nay vui lắm", xuống dòng, "Chúc mừng " ở 3/3 lượt.
- ⌘A rồi gõ đè khi trang bận (cùng ngày, máy, Chrome và bản; `--busy 300:1000`, 80 ± 30 ms, `Hoom nay trowif ddepj{cmd+a}Chucs muwngf `). Dấu đúng 1/4 lượt; ở các lượt sai, mất chữ đầu ("húc mừng", "cs mừng"). Telex của Apple sai 3/3: chữ cũ còn nguyên và "Chúc mừng" nối vào sau, tức ⌘A không chọn được chữ. Khi trang rảnh, Dấu đúng 4/4. Safari bận đúng 1/1. Cùng chuỗi phím ra đúng ở 10 ô soạn thảo khi app rảnh. Đo lại ngày 13/12/2026 (máy M3 Max, bản Debug của `682313d`, cùng lệnh): Dấu sai 3/4 lượt khi trang bận ("cs mừng", "úc mừng", "cs mừng") và đúng 1/1 khi trang rảnh, xen giữa các lượt bận. Cơ chế đọc từ log từng phím và chữ đọc lại: ở mọi lượt sai, từ `C` tới `s` Dấu chỉ chèn chữ tại con trỏ, không thay chữ nào, vậy mà tới `s` Chrome chỉ còn giữ 1 hoặc 2 ký tự, và chữ cuối thiếu "C", "Ch" hay "Chu". Chrome áp ⌘A sau khi đã chèn vài chữ gõ sau nó, nên chính lần chọn hết đó làm các chữ ấy bị gõ đè. Kết luận này suy từ chữ đọc lại và log, chưa đối chiếu mã nguồn Chrome. Telex của Apple cho cùng loại lệch thứ tự ở dạng khác: ⌘A áp sau mọi chữ, nên không còn chữ nào bị gõ đè. Nếu cơ chế đó đúng thì bộ gõ không dựng lại được chữ app đã tự gõ đè, nên lỗi này nằm ngoài D11. Đo thêm ngày 13/12/2026 (cùng máy, bản Release của `5c52b8b`, cùng chuỗi): `--busy 600:1000` đúng 5/6 lượt, `--busy 900:1000` đúng 1/5 lượt, và mọi lượt sai đều thiếu chữ đầu theo cùng cách.
- Bộ hồi quy dưới tải (13/12/2026, máy M3 Max, macOS 27.2.1, Chrome 158.0.8127.109 và Safari 27.2, bản Release của `5c52b8b`, `regression.sh --all --busy 300:1000`): Safari đúng 11/11 ca. Ở Chrome, ca ⌘A rồi gõ đè đúng 4/4 lượt, tức lỗi ở ý trên chập chờn. Ca `undo-redo` (⌘Z, ⌘⇧Z, rồi gõ " quas") sai 1 trong 4 lượt trên bản Release, ra "Hôm nay trời đẹp qáa ". Cơ chế đọc từ log từng phím của bản Debug `dc24b0e` (cùng mã ứng dụng): sau ⌘Z ⌘⇧Z Dấu không theo dõi vị trí con trỏ, và phím đầu tiên là dấu cách nên không có lần đọc của D20. Ở phím `s`, Chrome trả vị trí 18 trong khi chữ thật dài 20, nên Dấu thay "q" thành "á" ("áua"). Bản sửa theo D11 ý "Sau phím tắt" neo vị trí theo dõi tại câu trả lời ở dấu cách. Đo ngày 13/12/2026 (cùng máy và điều kiện), bản Debug của bản sửa đúng 11/11 lượt `undo-redo`. Ở một lượt, Chrome trả 18 so với 20 và phép chứng minh app chậm thay đúng chỗ. Cùng ngày, bản Release `5c52b8b` sai 1 trong 7 lượt và bản Debug `dc24b0e` sai 2 trong 5 lượt, trong đó một lượt ra "Hôm nay trời đ quá " vì lần ⌘⇧Z không có tác dụng, cơ chế chưa rõ. Ca `undo-type` (⌘Z rồi gõ tiếp) có lượt ra "Hôm nay đẹpquá ", mất dấu cách: 3 trong 12 lượt ở bản Release `5c52b8b` và bản Debug `dc24b0e`, 0 trong 11 lượt ở bản sửa. Log không đủ để biết bản sửa có liên quan tới chỗ khác nhau này hay không.

#### Trang bận, sau các bản sửa phép chứng minh app chậm

- Lượt kiểm hồi quy ngày 23/11/2026 (00:30–00:54), lượt tìm ra lỗi "mọot", nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn".
- Bản sửa lỗi "mọot" (vị trí neo đầu tiên là một mốc như câu trả lời đúng lúc; [`docs/internal/research/LateAnswerFixes.md`](research/LateAnswerFixes.md) mục 3.3) đo ngày 23/11/2026, 06:14–06:20, cùng máy và các app như lượt kiểm hồi quy, bản Debug của cây làm việc trên `86f7876`. Khi trang bận, Chrome đúng 6/6 ở nhịp người gõ nhanh và 3/3 ở 10 ms. Telex của Apple trong cùng điều kiện ra đúng chữ của nó ("mêting", "Hocj"). Khi trang rảnh, ở 5 ms, Chrome, Safari và VS Code đúng 1/1. Khi trang bận, ở nhịp người gõ nhanh, Safari và Firefox đúng 1/1. Thời gian phím có thay chữ ở Chrome: p50 0,77 ms, p99 1,8 ms.
- Lần đọc của D20 sau ⌫ khi Chrome trả lời chậm (23/11/2026, 12:13–12:22, máy M1 Pro, macOS 27.2.1, Chrome 157.0.8103.79, Safari 27.2, Firefox 160.0.1, VS Code 1.147.0; tải trung bình 1 phút 10–35). Câu `edit`, trang bận `--busy 300:1000`, 10 ms. Bản Debug của bản sửa đúng 10/10. Đối chứng xen kẽ là bản Release của `main` trước bản sửa, đúng 1/4; ba lượt sai đều ra "Hocj tiếng" (trước đó cùng ngày, cùng máy: đúng 6/16). Ở 2 trong 10 lượt của bản sửa, lần đọc của D20 trả vị trí chậm 6 và 7 thao tác, được chứng minh ở dạng bộ đệm Chromium và từ được gieo; ở 8 lượt còn lại vị trí trả trùng vị trí Dấu theo dõi. Cũng với bản sửa: Chrome trang bận ở nhịp người gõ nhanh, Chrome trang rảnh 5 ms, Safari và Firefox trang bận 10 ms, VS Code (ô `vscodefile`) 5 ms đều đúng 1/1.
- Kiểm lại "Hoc ⌫j" sau bản sửa (23/11/2026, 12:58–13:10, máy M1 Pro, macOS 27.2.1, bản Release của bản sửa "Hocj"; câu `edit` có "Hoc ⌫j"; Chrome 157.0.8103.79, Edge 157.0.4341.60, Firefox 160.0.1). Trang bận `--busy 300:1000`: Chrome đúng 3/3 ở 10 ms, 2/2 ở 5 ms, 2/2 ở nhịp người gõ nhanh, 2/2 ở 10 ms khi máy thêm 8 tiến trình chiếm CPU; Edge 2/2 ở 10 ms; Firefox 3/3 ở 10 ms, 1/1 ở nhịp người gõ nhanh. Trang rảnh 10 ms: Chrome, Firefox đúng 1/1. Ô `tiptap` 10 ms đúng 1/1.
- Luật ⌫ mới của D32 và chuỗi `edit` khi trang bận, nhịp người gõ nhanh, ở Chrome (30/11/2026): mục 5.1.
- Firefox 161.0 (03/12/2026, 14:48–14:58, máy M1 Pro, macOS 27.2.1, bản Debug của `b845cb8` với luật thử của [`docs/internal/research/UnseenEdits.md`](research/UnseenEdits.md) mục 3 tắt, ba lượt mỗi ô): câu `std` ở 120 ms khi trang bận `--busy 300:1000` đúng 3/3, cùng câu có ⌫ ở từ thứ hai đúng 3/3, câu `std` khi trang rảnh ở 80 ± 30 ms, nghỉ 250 ms sau dấu cách, đúng 3/3. Khi trang rảnh, một lượt có 3 phím mà Firefox trả lời chậm (kind `late`), nên Firefox có lúc chậm cả ở nhịp người trên trang rảnh. Phép chứng minh app chậm xử lý đúng các phím đó.

#### Phím dồn khi trang rảnh

- Các lượt ngày 01/12 và 02/12/2026, với cách gửi phím cũ, nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn".
- Brave, Vivaldi và Zen lần đầu (15/12/2026, 06:54–07:16, máy M3 Max, macOS 27.2.1, bản Release của `3e12d4f`, Telex, 80 ± 30 ms, một lượt mỗi ô; `regression.sh --apps brave,vivaldi,zen`): mỗi trình duyệt đúng 11/11 ca áp dụng (ca hoàn tác rồi gõ tiếp chỉ chạy ở app đã biết chữ hoàn tác để lại). Ô `zen` nạp trang thử trong cửa sổ chính của Zen; lý do ghi ở `open_zen_tab` trong `scripts/selftest/typing/run.sh`.
- Click reset chưa được đo. Mũi tên rồi thêm dấu là ca `arrow-edit` của bộ hồi quy, đúng ở các lượt trên.

### 5.3 VS Code

VS Code thay tại chỗ đúng ở mọi nhịp 30–1 ms ngày 13/12/2026 (máy M3 Max, VS Code 1.150.0, cách gửi phím hiện nay), qua bản Release `5e4b222`, bản Debug tắt log và bản Debug bật log, ba lượt mỗi nhịp mỗi bản. Với cách gửi phím cũ, gửi đều bằng CGEvent ở 5 và 10 ms, Dấu đúng 6/6 (01/12/2026, máy M3 Max, VS Code 1.148.0). Ở 5, 2 và 1 ms, sau bản sửa của D11 (Kiểm tra ngữ cảnh) ở ý "App trả lời chậm", Dấu đúng 8/9. Lượt sai do quãng nghỉ giả của phím thử, và khi phím thử mang mốc giờ lúc gửi thì 5 ms đúng 3/3 (02/12/2026, máy M1 Pro). Câu `edit` có "Hoc ⌫j", nên các lượt này kiểm cả ⌫ (D32 (Backspace)) lẫn thêm dấu cho từ đã gõ (D20 (Thêm dấu cho từ đã gõ)). Dưới tải, chữ cũng đúng ở mọi ô (mục "Hiện trạng"). Gạch chân đúng ở 0 ms. VS Code không có nhãn "Đề xuất". Trình soạn thảo của VS Code nhận chữ qua EditContext, nên kiểu vị trí không đi theo chế độ hỗ trợ trình đọc màn hình như ở Cursor ([`docs/internal/research/MonacoInput.md`](research/MonacoInput.md) mục 1). Terminal tích hợp (xterm.js) thay tại chỗ sai (D43 (Ô bỏ qua vùng thay chữ); mục 6.8). VS Code khi app bận chưa được đo. Các lượt đo trước khi Dấu tự chèn ký tự (N3) và trước bản sửa của D11 nằm ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "VS Code (mục cũ 5.3)".

- Các lượt ngày 01/12 và 02/12/2026, với cách gửi phím cũ, nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn".
- Ô `vscodefile`, câu `edit` 10 ms (23/11/2026, 12:58–13:10, máy M1 Pro, macOS 27.2.1, bản Release của bản sửa "Hocj"; câu `edit` có "Hoc ⌫j"): đúng 1/1.
- Backspace và thêm dấu cho từ đã gõ (120 ms) đều đúng. `selectedRange` là 230 / 885 µs.
- Gạch chân đúng ở 0 ms.
- Trường hợp app bận chưa được đo.

### 5.4 Cursor

Cursor là một app với một bundle ID, nhưng có hai kiểu cửa sổ. Từ bản 3.33, gói app mang tên Grok Build (`Grok Build.app`, cask Homebrew `grok-build-app`), còn bundle ID và tên tiến trình vẫn như cũ, nên `typing/run.sh` tìm app theo bundle ID. Cửa sổ Agents mở khi chạy app và có ô nhập ở giữa. Cửa sổ IDE có giao diện kiểu VS Code, gồm trình soạn thảo và khung agent (mở bằng ⌘L).

Khung agent (`cursorchat`) và ô nhập Agents (`cursoragents`) thay tại chỗ đúng ở mọi lượt đã đo, kể cả câu `edit` ở 10 ms sau khi Dấu tự chèn ký tự (2/2 mỗi ô, 23/11/2026, Cursor 3.31.15). Trình soạn thảo (`cursor`) đúng hay sai tuỳ kiểu vị trí mà Cursor trả, và kiểu vị trí đi theo cài đặt `editor.accessibilitySupport` của Cursor (cơ chế ở [`docs/internal/research/MonacoInput.md`](research/MonacoInput.md) mục 2 và 5):

- Với `on`, hoặc với `off` kèm `editor.experimentalEditContextEnabled`, vị trí tính từ đầu văn bản và câu `edit` đúng 2/2 mỗi cài đặt (23/11/2026, Cursor 3.31.15).
- Với `off`, ô chỉ giữ từ trước con trỏ và Dấu tính vị trí theo ý "Ô chỉ giữ từ trước con trỏ" của D11. Câu `edit` đúng 10/10 ở 5 ms (01/12/2026, Cursor 3.32.10). Các lượt "5 ms" của Cursor trước ngày 02/12/2026 gửi qua System Events, nên nhịp thật khoảng 23 ms ([`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn").
- Với `auto` (mặc định), ngày 02/12/2026 trên máy M1 Pro, trình soạn thảo Cursor 3.32.24 là ô chỉ giữ từ trước con trỏ. Gửi bằng CGEvent, câu `edit` đúng ở 30 và 20 ms (1 lượt mỗi nhịp), sai 1 từ ở 10 ms và sai hầu hết các từ ở 5 ms. Ở 5 ms, các phím dồn ngay từ đầu văn bản trống, nên Dấu không nhận ra loại ô. Ca 5 ms này chỉ có với phím thử tốc độ máy gõ, không có ở nhịp gõ thật, nên không ghi là giới hạn của Dấu. Điều gì bật chế độ hỗ trợ trình đọc màn hình khi cài đặt là `auto` thì chưa rõ.

Ở chế độ `off`, còn hai ca chưa sửa ([`docs/internal/research/MonacoInput.md`](research/MonacoInput.md) mục 6.7). Thế hoà ở đầu văn bản làm một từ thiếu dấu ("mot"), gặp 2 lần trong 49 lượt `edit` 5 ms trên Cursor 3.31.15. Ca "đeeuf" gặp 1 lần trong 10 lượt trên Cursor 3.31.15, không gặp lại trong 10 lượt trên Cursor 3.32.10, và cơ chế chưa rõ. Ca câu trả lời là vùng thay còn chọn ("trươcs") đã sửa và chưa tái hiện sau 10 lượt trên Cursor 3.32.10. Khi đổi chế độ giữa câu ở 100 ms, `on` sang `off` có 1/2 lượt thiếu dấu một từ ở lúc đổi. Ở lượt đo 15:35–15:55 ngày 23/11/2026, "Hoc ⌫j" ra "Học" ở mọi lượt. Gạch chân chưa được đo. Terminal tích hợp của Cursor dùng xterm.js như VS Code nhưng chưa được đo (D43, mục 6.8). Cursor không có nhãn "Đề xuất". Các lượt đo trước các bản sửa hiện nay nằm ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cursor (mục cũ 5.4)".

**Trình soạn thảo, cài đặt `off` (ô chỉ giữ từ trước con trỏ)**

- Hai lượt ngày 23/11/2026 trước bản sửa cho câu trả lời là vùng thay còn chọn (Cursor 3.31.15, bản Debug) nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn". Lượt thứ hai đếm thế hoà ở đầu văn bản 2 lần trong 49 lượt 5 ms và gặp "đeeuf" một lần.
- Sau bản sửa cho câu trả lời là vùng thay còn chọn ([`docs/internal/research/MonacoInput.md`](research/MonacoInput.md) mục 6.7; 01/12/2026, 12:50–12:54, máy M1 Pro, macOS 27.2.1, Cursor 3.32.10, cài đặt `off`, bản Debug của cây làm việc trên `99a52a3` kèm bản sửa). Câu `edit` 5 ms đúng 10/10. Dấu ở hệ ô giữ trong cả 10 lượt (nhận ra ở từ đầu tiên có câu trả lời khác vị trí theo dõi), không có phím nào lệch và không lượt nào gặp câu trả lời là vùng thay còn chọn (`mid_replace=1`: 0) hay ca "đeeuf". Đối chứng Telex của Apple ở 10 ms (1 lượt) chỉ khác đáp án ở "mêting" và "Hocj", tức D4 và D20 mà nó không có, nên ô đo hợp lệ. Cùng bản sửa, Chrome 158.0.8127.88 trang bận 10 ms với câu `edit` đúng 2/2 và không gặp câu trả lời là vùng thay còn chọn.

**Kiểu vị trí theo cài đặt**

- Bảng kiểu vị trí theo từng cài đặt (23/11/2026, Cursor 3.31.15, bản Debug `a8015af`, trước bản sửa cho ô chỉ giữ từ trước con trỏ) nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn".
- Điều gì bật chế độ trình đọc màn hình ở các lượt buổi sáng 17/11/2026 (Cursor 3.30.14, cài đặt `auto`, vị trí tính từ đầu văn bản) chưa rõ.

**Trình soạn thảo, cài đặt `auto` và nhịp thật (Cursor 3.32.24)**

- Số đo ngày 02/12/2026 (bản Release `9aa2bff`, cách gửi phím cũ) nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn".

**Trình soạn thảo, nhịp thật trên Grok Build 3.33.23**

- Đo ngày 05/12/2026, 21:07–21:10, máy M3 Max, macOS 27.2.1, Grok Build 3.33.23, bộ gõ bản Release `b712a57`, câu `edit` gửi bằng CGEvent. Với cài đặt `"editor.accessibilitySupport": "on"`, câu đúng 3/3 ở 30 ms và 2/2 ở 20 ms. Với mặc định `auto`, câu cũng đúng 3/3 ở 30 ms và 2/2 ở 20 ms. Bản Release không ghi log theo phím (D8), nên lượt này không cho biết Cursor trả vị trí theo kiểu nào. Lệnh: `scripts/selftest/typing/run.sh --delay 30 --keys "$(scripts/selftest/load/run.sh --text edit --print keys)" --expect "$(scripts/selftest/load/run.sh --text edit --print expect)" --apps cursor`, với `--delay 20` cho nhịp 20 ms.

**Khung agent và ô nhập Agents**

| Ngày, bản Cursor, điều kiện | Chuỗi, nhịp | `cursorchat` | `cursoragents` |
|---|---|---|---|
| 17/11/2026, 3.30.14, máy M1 Pro, macOS 27.2, bản Debug fa5ce8f+; nguồn chuyển bằng phím tắt hệ thống, có xác nhận bộ gõ trong ô | câu mẫu mặc định, 5 ms | đúng | đúng |
| như trên | `std`, 5 ms | đúng 1/1 | đúng 1/1 |
| như trên | `edit`, 100 ± 30 ms | đúng 1/1 | đúng 1/1 |
| 17/11/2026, 3.30.14, bản Debug của mã lúc đo | `edit`, 5 ms | đúng 1/1 | đúng 1/1 |
| 22/11/2026, máy M3 Max, bản Debug của cây làm việc trên `1bfbcd3` kèm thay đổi tự chèn, trang rảnh | `edit`, 5 ms | — | đúng 1/1 |
| 23/11/2026, 13:50–13:52, máy M1 Pro, 3.31.15, bản Release `179b3b6` | `edit`, 10 ms | đúng cả câu 2/2 | đúng cả câu 2/2 |
| 23/11/2026, 15:35–15:55, máy M1 Pro, 3.31.15, bản Debug của bản sửa cho ô chỉ giữ từ trước con trỏ | — | đúng 1/1 | đúng 1/1 |

- Ngày 17/11/2026 (Cursor 3.30.14), khung agent và ô nhập Agents luôn trả vị trí tính từ đầu văn bản, bằng vị trí Dấu theo dõi hoặc chậm 1–4 thao tác kiểu bộ đệm Chromium (`kind=late`, chữ vẫn đúng).

**Gạch chân và nhãn**

- Gạch chân chưa được đo trên Cursor 3.30.14 và các bản sau.
- Cursor không có nhãn "Đề xuất".

### 5.5 Terminal

Terminal mang nhãn "Đề xuất" (D13), vì thay tại chỗ còn sai khi phím dồn mà gạch chân thì đúng ở 5, 10 và 20 ms. Ngày 13/12/2026, với cách gửi phím hiện nay, Dấu đúng 9/9 ở 30 ms, 8/9 ở 20 ms và 0/9 ở mỗi nhịp 10, 5, 2 và 1 ms; Telex của Apple cũng sai từ 10 ms trở xuống, còn ở 20 ms nó đúng chữ của nó. Với cách gửi phím cũ, ở 30 ms Dấu thay tại chỗ đúng (2/2, 02/12/2026); gửi đều bằng CGEvent, Dấu sai ở 10 ms (0/3) và còn sai ở 20 ms (đúng 2/3), và Telex của Apple khi đó cũng sai ở cả hai nhịp. Ở 5, 2 và 1 ms, Dấu sai cả 9/9 lượt, và bản sửa của D11 vẫn sai ở 2 ms. Qua System Events, phím tới bộ gõ không gần nhau hơn khoảng 10 ms, và Dấu đúng ở các nhịp ghi 1, 5 và 20 ms, sai một lượt ở 10 ms (4/5). Terminal áp phím bất đồng bộ (mục 6.2). Gạch chân ở 0 ms sai, vì Terminal còn vẽ marked text cũ tới phím sau, nhưng 0 ms không phải tiêu chí. Terminal không đưa ⌫ cho bộ gõ, nên thêm dấu cho từ đã gõ sau ⌫ (D20) ra "hocj". Terminal cũng không đưa ⌃W, ⌃U, ←, →, ↑ và ⇥ cho bộ gõ; cơ chế và số đo của các phím này nằm ở mục 6.5. Số đo trước khi Dấu tự chèn ký tự (17/11/2026) nằm ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Terminal (mục cũ 5.5)".

- Các lượt đo ngày 22/11, 01/12 và 02/12/2026, trước cách gửi phím hiện nay, nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn".
- Gạch chân ở 0 ms vẫn sai: chữ chốt đúng, nhưng Terminal còn vẽ marked text cũ tới phím sau. Ở 5, 10 và 20 ms thì gạch chân đúng (3/3 ngày 17/11/2026). Thay tại chỗ sai khi phím dồn dưới 30 ms còn gạch chân thì đúng, nên Terminal có nhãn "Đề xuất" (D13).
- Thêm dấu cho từ đã gõ ra "hocj", vì ⌫ không tới bộ gõ (mục 6.5). `selectedRange` là 408 / 637 µs.
- Ngày 12/11/2026 (120 và 30 ms, một lượt mỗi mức), Dấu đúng, trừ ⌫ (mục 6.5).
- Đo lại ngày 03/12/2026, máy M1 Pro, macOS 27.2.1, Terminal 2.15, Dấu bản Release `495145b` (phần bộ gõ khớp `main`), một lượt mỗi câu. Ở 120 ms, ⌫ vẫn không tới bộ gõ: `tooi dungf windows ddeer hoaf⌫f hats vowis banj ` ra "hoaf" thay cho "hò", và `hoom nay tooi ddi hoc ⌫j vui ver ` ra "hocj" thay cho "học" (mục 6.5). Telex của Apple ở hai câu này ra "hof" và "hocj"; nó không có D20, nên "hocj" là chữ của chính nó. Kết quả khớp các lượt trước, nên nhãn giữ nguyên. Cùng lượt, các ô gửi đều bằng cách gửi phím cũ nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn".

### 5.6 Ghostty

Ghostty bỏ qua vùng thay và luôn báo `selectedRange` là `{0,0}`, nên thay tại chỗ sai ở mọi nhịp đã đo (30, 50 và 120 ms), còn gạch chân đúng ngay từ từ đầu, kể cả trong shell thật của người dùng. Dấu không xử lý riêng Ghostty (D43), và Ghostty mang nhãn "Đề xuất" (D13). Khi thay tại chỗ, kiểu chữ sai đi theo nhịp thật: ở nhịp nhanh, phần thay bị nối thêm ("toôi yeêu"); ở nhịp chậm hơn, chữ ra nguyên phím ("carr tooi yeeu"). Return nhấn ngay sau từ đang gạch chân bị nuốt, với cả Dấu và Telex của Apple; đây là lỗi của Ghostty (mục 6.8). Cơ chế, các bộ gõ khác trong Ghostty, bản sửa phía Ghostty và các hướng để Ghostty gõ đúng nằm ở [`docs/internal/research/GhosttyInput.md`](research/GhosttyInput.md); mục này chỉ giữ số đo. Số đo của cách gửi ký tự xoá (D43 cũ, đã bỏ) nằm ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Ghostty (mục cũ 5.6)".

- Phiên bản 1.4.0 đo ngày 11/11/2026 bằng `scripts/research/terminal-underline/run.sh` và `typing/run.sh` (`ghostty`, `ghosttyvim`), ở dấu nhắc của trình sửa dòng zsh và trong vim, có đối chứng Telex của Apple. Thay tại chỗ sai ở 120 ms (`dd` → "dđ", `toois` → "toôis", `vieetj` → "vieetj"). `selectedRange` luôn là `{0,0}`. Telex của Apple thì đúng.
- Với gạch chân, chữ đúng, kể cả trong shell thật của người dùng ngay từ từ đầu (12/11/2026, bản sau khi bỏ D43 cũ). Return ngay sau từ đang gạch chân bị nuốt, kể cả với Telex của Apple (mục 6.8).
- Số đo ngày 02/12/2026 so hai cách gửi phím cũ (CGEvent và System Events) ở 30 và 50 ms nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn".

### 5.7 Sublime Text

Sublime Text thay tại chỗ đúng, kể cả thêm dấu cho từ đã gõ sau ⌫ và sau ←, ở 120 ms (11/11/2026) và ở 30 ms sau khi Dấu tự chèn ký tự (23/11/2026). ⌫ tới bộ gõ (mục 5.11). Còn một lỗi chưa sửa: Tab gõ ngay sau một từ cần khôi phục để nguyên chữ đang hiện ("Sủnise") thay vì khôi phục "Sunrise" (12/12/2026, mục 5.13). Gạch chân không thêm dấu được cho từ đã chốt, giống Telex của Apple (mục 6.8), nên ở Sublime Text không nên bật gạch chân. Sublime Text không có nhãn "Đề xuất".

- Build 4215 đo ngày 11/11/2026 ở 120 ms (`scripts/research/terminal-underline/run.sh`). Thay tại chỗ đúng, kể cả thêm dấu cho từ đã gõ sau ⌫ và sau ←.
- Sau khi Dấu tự chèn ký tự, Build 4215 đo lại ngày 23/11/2026 trên máy M3 Max ở 30 ms (cách đo ở mục 5.11): câu `edit` và `hoaf⌫` đều đúng 1/1.
- Gạch chân không thêm dấu được cho từ đã chốt, giống Telex của Apple (mục 6.8), nên ở Sublime Text không nên bật gạch chân.
- Khi gõ tay ngày 29/10/2026, `selectedRange` là 334 / 3.718 µs (n=35, sơ bộ).

### 5.8 Notes, Mail, Telegram

Ở Notes, Mail và Telegram, Dấu thay tại chỗ đúng ở mọi ô đã đo, kể cả khi đo lại sau khi Dấu tự chèn ký tự (N3) ngày 28/11/2026. Ở Notes, ⌫ và thêm dấu cho từ đã gõ (D20) đúng, cả ở câu `edit` 10 ms (23/11/2026). Ở Telegram, chuỗi `std` đúng ở 5 và 30 ms và câu `edit` đúng ở 100 ± 30 ms. Ở Mail, chỉ câu mẫu đã đo. Các ca sai ở Notes và Mail khi gõ hằng ngày là do tự sửa chính tả của macOS, xảy ra với mọi bộ gõ (mục 6.1). Gạch chân chưa đo ở ba app này, và cả ba không có nhãn "Đề xuất". Bộ hồi quy ngày 13/12/2026 đúng ở Notes, trừ ca ⌘⇧Z mà Telex của Apple cũng sai (ý cuối mục này) và một lượt ra "Coffee" chưa rõ nguyên nhân (mục "Hiện trạng").

- Notes 4.13 (30/10/2026): câu mẫu đúng ở 30 ms (mismatch 0). Backspace và thêm dấu cho từ đã gõ đúng ("Học", vì Notes tự viết hoa chữ đầu). Notes không tự sửa "car". `selectedRange` là 330 / 1.135 µs; `insertText` cao nhất trong các app đã đo (3.799 / 10.207 µs).
- Notes, câu `edit` 10 ms (23/11/2026, 12:58–13:10, máy M1 Pro, macOS 27.2.1, bản Release của bản sửa "Hocj"; câu `edit` có "Hoc ⌫j"): đúng 1/1.
- Mail 16.0 (30/10/2026): câu mẫu đúng ở 30 ms (Mail tự viết hoa chữ đầu), còn phần còn lại chưa thử. `selectedRange` là 375 / 1.245 µs. Số đo tự sửa chính tả của macOS ở Mail là ngày 11/11/2026 (120 ms) và 12/11/2026 (30 ms), ở mục 6.1.
- Telegram 13.1.0 (30/10/2026, tự gõ 30 ms mỗi phím qua System Events, trong Saved Messages, không gửi): câu mẫu cũ đúng, không có gạch chân, không nhảy chữ. `selectedRange` là 240 / 1.670 µs.
- Telegram 13.1.0 (17/11/2026, ô `telegram` của `typing/run.sh`, tức ô soạn tin của Saved Messages, không gửi; bản Debug của `8d3e93a`, máy M1 Pro, chuyển nguồn bằng phím tắt hệ thống, có xác nhận trong ô): `std` ở 5 ms đúng 1/1 và ở 30 ms đúng 1/1, `edit` ở 100 ± 30 ms đúng 1/1. Telex của Apple ở 5 ms hợp lệ.
- Đo lại sau N3 ngày 28/11/2026 (máy M3 Max, bản phát hành 0.0.1 (7510)): Notes đúng, Mail đúng, Telegram đúng ở 5 và 30 ms với chuỗi chuẩn (bảng ở mục "Hiện trạng"; nhật ký [`docs/internal/history/LogM7.md`](history/LogM7.md) ngày 28/11).
- Hai ca sai ở Notes và Mail khi gõ hằng ngày (11/11/2026) là do tự sửa của macOS, xảy ra với mọi bộ gõ (mục 6.1).
- Notes 4.13, ⌘Z rồi ⌘⇧Z ngay sau một từ có dấu (13/12/2026, máy M3 Max, macOS 27.2.1, bản Release của `5c52b8b`, ca `undo-redo` của `scripts/selftest/typing/regression.sh`, 80 ± 30 ms): ⌘⇧Z không trả lại từ vừa hoàn tác. Dấu ra "Hôm nay trời đ quá " ở 4/4 lượt, Telex của Apple ra "Hôm nay trời  quá " ở 3/3 lượt. Cùng ca đúng ở TextEdit (Dấu 4/4, Telex của Apple 3/3) và ở 7 app khác của bộ hồi quy, nên đây là cách Notes làm lại chữ do bộ gõ đưa vào, không riêng Dấu. Cơ chế trong Notes chưa đọc.

### 5.9 WebStorm

Trong trình soạn thảo của WebStorm 2026.3, Dấu thay tại chỗ đúng ở 80 ± 30 ms và ở 30 ms, kể cả khôi phục từ tiếng Anh (D4), từ khi Dấu tự chèn ký tự (N3; đo lại 01/12/2026). Terminal Reworked của WebStorm bỏ qua vùng thay (mục 6.8), nên thay tại chỗ ở đó sai. Gạch chân đúng ở cả hai ô (17/11/2026). WebStorm không có nhãn "Đề xuất" (D43). Trình soạn thảo của WebStorm là ô chọn rồi gõ (D4, ý "Ô chọn rồi gõ"), nên Return và Tab gõ ngay sau một từ cần khôi phục để nguyên chữ đang hiện mà không mất từ: "Sunrise↩carr " ra "Sủnise↩car " (12/12/2026, 3/3). Trước bản sửa đó, Return làm mất gần hết từ ("S↩car "). Từ vẫn mất khi lần khôi phục là lần thay đầu tiên từ lúc kích hoạt, vì khi đó Dấu chưa nhận ra loại ô ("windows↩carr " ra "↩car " ở Telex, 3/3; hệ quả đã chấp nhận của D4). Khi gõ nhanh, vùng sắp thay đôi khi hiện như vùng chọn trong một khung hình, còn chữ vẫn đúng (mục 6.10). Cơ chế và chẩn đoán nằm ở [`docs/internal/research/JetBrainsInput.md`](research/JetBrainsInput.md). Kết quả trình soạn thảo ngày 17/11/2026, trước N3, nằm ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "WebStorm (mục cũ 5.9)".

- Phiên bản 2026.3 (WS-263.7307.202, JetBrains Runtime 25.0.4.1 b635.79) đo ngày 17/11/2026 bằng `typing/run.sh`, ở hai ô: `webstorm` (trình soạn thảo, tệp `.txt` trong dự án tạm) và `webstormterm` (terminal Reworked, mặc định của bản này). Lượt đo dùng câu mẫu mặc định, 80 ± 30 ms một phím, nghỉ 250 ms sau mỗi từ, một lượt mỗi ô, có đối chứng Telex của Apple. Cơ chế và chẩn đoán nằm ở [`docs/internal/research/JetBrainsInput.md`](research/JetBrainsInput.md).
- Đo lại ngày 01/12/2026 (13:06–13:08, máy M1 Pro, macOS 27.2.1, WebStorm 2026.3 bản WS-263.7307.348 đang mở một dự án khác, bản Debug có ghi `commitComposition` và `deactivateServer`), cùng câu mẫu mặc định: Dấu thay tại chỗ đúng 2/2 ở 80 ± 30 ms (nghỉ 250 ms sau mỗi từ) và 1/1 ở 30 ms, ra "windows car tôi yêu tiếng Việt, Sunrise". Trong lúc gõ không có reset nào. Chỉ phím đầu có lần đọc của D20, và log không có dòng `name=commit-composition` nào. Telex của Apple ra "ưindows car tôi yêu tiếng Việt, Sủnise" (1/1), như lần đo trước. Vì vậy lỗi khôi phục D4 đã hết từ khi Dấu tự chèn ký tự (N3). Cơ chế của reset cũ nằm ở [`docs/internal/research/JetBrainsInput.md`](research/JetBrainsInput.md) mục 4.2 và 4.4.
- Kết quả Return và Tab trước khi Dấu nhận ra ô chọn rồi gõ (12/12/2026, "S↩car " 3/3) nằm ở [`CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Cách gửi phím cũ và các lượt đã có lượt mới hơn".
- Ô chọn rồi gõ (D4, ý "Ô chọn rồi gõ"), đo ngày 12/12/2026 (cùng máy và WebStorm, 80 ± 30 ms, ba lượt mỗi câu, bản Debug có mã của bản sửa). Chế độ gõ đọc từ cài đặt trong App Group, trước và sau mỗi nhóm. Ở mọi lượt, lần hỏi `selectedRange` ngay sau lần thay đầu tiên trả đúng vùng vừa thay, nên ô được nhận là ô chọn rồi gõ.
  - Telex đơn giản (14:45–14:47): "Sunrise↩carr " ra "Sủnise↩car ", "Sunrise⇥carr " ra "Sủnise", Tab, "car ", và "windows↩carr " ra "windows↩car " (3/3 mỗi câu). Ô được nhận ra ở phím "r" của "Sunrise", trước Return và Tab. "windows" không đổi khi gõ nên Return đi thẳng (`pass`).
  - Telex (14:18–14:25 và 14:43): "Sunrise↩carr " ra "Sủnise↩car ", "Chaof Sunrise↩carr " ra "Chào Sủnise↩car ", "Sunrise⇥carr " ra "Sủnise", Tab, "car " và "Chaof windows↩carr " ra "Chào ưindows↩car " (3/3 mỗi câu). Từ không mất, Return và Tab vẫn tới WebStorm, và từ đứng trước chúng giữ chữ đang hiện. "Sunrise carr " ra "Sunrise car " (3/3), vì dấu cách vẫn khôi phục. Câu `edit` của `scripts/selftest/load/run.sh` ra đúng (1/1).
  - Còn sai ở Telex: "windows↩carr " gõ ngay sau lúc kích hoạt ra "↩car " ở cả bản Release `66a34e2` và bản sửa (3/3 mỗi bản). Telex đổi "w" đầu từ thành "ư", nên Return phải khôi phục "windows". Lần khôi phục đó là lần thay đầu tiên từ lúc kích hoạt, nên ô chưa được nhận (hệ quả đã chấp nhận của D4). Ở Telex đơn giản, ca này không xảy ra.
  - Lệnh: `scripts/selftest/typing/run.sh --delay 80 --jitter 30 --keys 'Sunrise⇥carr ' --apps webstorm` (đọc lại, không có đáp án).
- Ở terminal, thay tại chỗ ra "ưindows caảr toôi yeêu tieêngs Vieêtj, Sunủnise", byte gửi xuống shell giống hệt và không có ký tự xoá: đây là ô bỏ qua vùng thay (mục 6.8).
- Gạch chân đúng ở cả hai ô. Telex của Apple ra "ưindows car tôi yêu tiếng Việt, Sủnise" ở cả hai ô (nó không có khôi phục từ tiếng Anh).
- ⌘Z ngay sau một từ có dấu, rồi gõ tiếp (13/12/2026, máy M3 Max, macOS 27.2.1, WebStorm 2026.3.1, 80 ± 30 ms, `Hoom nay ddepj{cmd+z} quas `). ⌘Z có lúc hoàn tác cả lượt gõ, ra " quá ", có lúc chỉ hoàn tác "đẹp", ra "Hôm nay  quá ". Bản Release `5c52b8b` và bản Debug có neo sau phím tắt đều ra mỗi kiểu 1 trong 2 lượt. Dấu thay đúng chỗ theo chữ WebStorm giữ ở mọi lượt, nên ca `undo-type-run` của bộ hồi quy không chạy ở WebStorm.

### 5.10 Google Docs, Word trên web

Word trên web (Chrome) thay tại chỗ đúng ở 80 ± 30 ms một phím, kể cả thêm dấu cho từ đã gõ ở cả bốn chỗ D20 (Thêm dấu cho từ đã gõ) của câu thử. Sau khi Dấu tự chèn ký tự, Word trên web đúng 9/9 lượt (22/11/2026, Chrome 158) và 3/3 lượt khi bấm vào tài liệu rồi gõ ngay (26/11/2026). Gõ đè lên chữ đã chọn cũng đúng 3/3. Khi tài liệu trống vừa bị chọn hết ngay trước khi gõ, Word bỏ lần soạn chữ đánh dấu đầu tiên, nên Telex của Apple và gạch chân của Dấu đều mất chữ đầu. Người dùng bấm vào tài liệu rồi gõ không gặp điều kiện này. Word trên web không mang nhãn "Đề xuất".

Google Docs thay tại chỗ sai ở cả Chrome và Safari, ở mọi lượt đã đo. Google Docs luôn báo vị trí con trỏ là `(1, 0)` và trước con trỏ chỉ đưa bộ gõ đúng một ký tự. Vì vậy Dấu chỉ thay được một ký tự: lần thay một ký tự áp đúng chỗ, còn mọi lần thay hai, ba ký tự (dấu thanh trên vần "inh", "ơi"…) không gửi đi được. Chữ gõ liền vì thế sai ("minhf", "buôỉ"). D20 cũng không thêm dấu được cho từ đã gõ. Telex của Apple gõ đúng chữ gõ liền ở cùng ô. Ở Chrome, từ ngày 26/11/2026 có lượt ra một kiểu chữ sai khác (mất dấu từ từ thứ hai) và có lượt vẫn ra kiểu cũ; nguyên nhân chưa rõ. Gạch chân ở Google Docs trên Chrome cho chữ gõ liền đúng 5/5, nhưng không thêm dấu cho từ đã chốt (mục 6.8). Google Docs không mang nhãn "Đề xuất". Gạch chân áp theo app (D5 (Quy tắc theo ứng dụng)), nên bật cho Chrome thì áp cho mọi trang trong Chrome. Google Docs là giới hạn đã biết. Các cách sửa đã loại nằm ở [`docs/Decisions.md`](../Decisions.md) mục "Đã cân nhắc và loại bỏ"; cơ chế và các đường đã xét nằm ở [`docs/internal/research/WebEditorInput.md`](research/WebEditorInput.md) mục 8 và 10.

Google Docs trên Safari áp sai ký tự mà bộ gõ chèn khi ô có vùng chọn, nên phím gõ đè lên vùng chọn đi thẳng để app tự thay (N3, ý "Ngoại lệ gõ đè vùng chọn"). Với bản sửa đó, chữ đầu gõ đè giữ được 3/3 lượt (26/11/2026). Ở Safari khi trang bận, phím gõ ngay sau ⇧⌥← chờ trang áp phím di chuyển (N3, ý "Ngoại lệ sau phím di chuyển chưa áp"). Với bản sửa đó, Safari trang bận đúng 6/6, rồi 3/3 khi có thêm luật "Chỉ chờ khi có ích" (01/12/2026). Lượt đo trước hai bản sửa, cùng số đo của bản tự gạch chân ở ô giấu chữ đã gỡ, nằm ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Google Docs, Word trên web (mục cũ 5.10)".

**Google Docs, thay tại chỗ**

- Đo ngày 17/11/2026, máy M3 Max, macOS 27.2.1, Chrome 157.0.8103.79, bộ gõ Release `0b1a42d`, bằng `scripts/selftest/typing/typed-word-docs.sh` (ô `gdocs`, `wordweb` của `typing/run.sh`, trong một tài liệu trống, tài khoản đã đăng nhập sẵn), 80 ± 30 ms một phím, nghỉ 250 ms sau mỗi từ, có đối chứng Telex của Apple. Câu thử có bốn lần ⌫ qua dấu cách rồi thêm dấu cho từ vừa gõ (D20) và một ⌫ trong từ tiếng Anh; chuỗi phím và đáp án nằm ở đầu script.
- Ở Google Docs (giao diện tiếng Việt), Dấu sai 3/3 lượt. Cả ba lượt ra cùng một chữ: "Homo nay minhf hocj tiengé Vietẹ voiws banj, buôỉ học online râts vui." D20 không đặt dấu ở cả bốn chỗ. Chữ gõ liền cũng sai ("minhf", "voiws banj", "buôỉ", "râts"), trong khi Telex của Apple gõ đúng các từ đó ("mình", "với bạn", "buổi", "rất").
- Số đo của lượt chẩn đoán cùng ngày (bản Debug `34644a3`, cả Chrome và Safari) và của lượt dò ngày 22/11/2026 nằm ở [`WebEditorInput.md`](research/WebEditorInput.md) mục 10.8.
- Đo Google Docs trên Chrome ngày 23/11/2026 (00:02–00:04, Chrome 158.0.8127.37, bộ gõ Release `eae4d28`, `typed-word-docs.sh --apps gdocs`): gõ một chuỗi đánh dấu mở đầu bằng chữ số ("1qkpb ") trước câu thử. Chữ ra giống ngày 17/11: Dấu ra "Homo nay minhf hocj tiengé Vietẹ voiws banj, buôỉ học online râts vui." 3/3, còn Telex của Apple ra "Homo nay mình hocj tiengé Vietẹ với bạn, buổi học online rất vui." 1/1.
- Gõ thẳng vào tài liệu Google Docs trống trên Chrome (26/11/2026, máy M1 Pro, Chrome 157.0.8103.79), từ 11:07 Dấu thay tại chỗ ra chữ mất dấu từ từ thứ hai, ví dụ "Hôm nay minhf hoc tiengs Viet voi ban, buoi hoc online rat vui." (9/9 lượt, có hay không bấm chuột, có hay không ⌘A trước khi gõ). Telex của Apple ra đúng cả câu (2/2) trong cùng điều kiện. Cùng ngày, lúc 10:26, cũng tài liệu trống, không chuỗi đánh dấu, có ⌘A ⌘C rồi → trước khi gõ, Dấu ra kiểu sai cũ ("Hôm nay minhf học tiêngs Viêtj…"); Google Docs trên Safari lúc 11:06 cũng ra kiểu sai cũ. Vậy có điều gì đó đổi trên Chrome giữa 10:26 và 11:07, không phải chuỗi đánh dấu hay cách đặt focus. Các giả thuyết còn mở: trạng thái của tài liệu sau nhiều lần xoá, một thay đổi của Google phía máy chủ, trạng thái của Chrome hay của tiến trình bộ gõ. Chưa có lượt nào phân định chúng, nên nguyên nhân chưa rõ. Trên một tài liệu mới do script tạo, lần gõ đầu lúc 12:52 ra đúng chữ sai của ngày 17/11, còn hai lần gõ sau vào chính tài liệu đó (13:00, 13:04) lại ra kiểu mất dấu này.

**Google Docs, gạch chân**

- Gạch chân ở Google Docs trên Chrome (23/11/2026, 00:08–00:11, máy M3 Max, Chrome 158.0.8127.37). Bộ gõ là bản Debug của `064249e`, ép gạch chân bằng `typing/run.sh --underline`, có `underline-on` trong nhật ký ở từng lượt. Câu không có ⌫ và nhịp như lượt chẩn đoán ngày 17/11, gõ sau chuỗi đánh dấu. Dấu đúng 5/5 ("Hôm nay mình học tiếng Việt với bạn, buổi học online rất vui."), trong khi thay tại chỗ sai ở cùng ô và cùng giờ, 1/1 ("minhf", "tiêngs", "buôỉ"). Gạch chân không hỏi vị trí nên không vướng vị trí `(1, 0)` của Google Docs. Câu của `typed-word-docs.sh` ra "Homo nay mình hocj tiengé Vietẹ với bạn, buổi học online rất vui." 1/1: gạch chân không thêm dấu cho từ đã chốt (mục 6.8), như Telex của Apple.

**Word trên web**

- Sau khi Dấu tự chèn ký tự (N3), Word trên web đo lại ngày 22/11/2026, 23:36–23:59, trên máy M3 Max, Chrome 158.0.8127.37, cùng câu và nhịp của `typed-word-docs.sh`. Dấu đúng 9/9, ở cả bốn chỗ D20: 3 lượt với bộ gõ Release `fde2fe5`, 6 lượt với bản Debug của cùng mã. Telex của Apple ra "Homo nay mình hocj tiengé Vietẹ với bạn, buổi học online rất vui.", giống ngày 17/11, nên ô hợp lệ.
- Ô tài liệu web của `typing/run.sh` bấm vào tài liệu rồi gõ câu thử ngay, không chọn hay gõ gì trước nó, như người dùng làm. Điều kiện đo này quan trọng: khi tài liệu Word trên web còn trống và vừa bị chọn hết (⌘A) ngay trước khi gõ, Word bỏ lần soạn chữ đánh dấu (marked text) đầu tiên. Telex của Apple khi đó ra "kpb" cho "qkpb" và "om nay" cho "Hom nay", Dấu ở chế độ gạch chân cũng mất chữ như vậy (22/11/2026, máy M3 Max, Chrome 158.0.8127.37). Ngày 26/11/2026 (máy M1 Pro, Chrome 157.0.8103.79, Telex của Apple, 3 lượt mỗi cách, xen kẽ), bấm vào tài liệu rồi gõ ngay thì đúng 3/3; có ⌘A ⌘C trước khi gõ thì mất chữ đầu 3/3, kể cả khi bấm chuột lại sau đó. Người dùng bấm vào tài liệu rồi gõ không gặp điều kiện này. Với cách đo mới, cùng ngày, Dấu và Telex của Apple đều đúng 3/3 (xen kẽ).
- Word trên web tự viết hoa chữ đầu câu và chữ sau dấu chấm cùng một dấu cách khi Dấu gõ (3/3, câu bắt đầu bằng chữ thường). Telex của Apple gõ bằng chữ đánh dấu thì Word không tự viết hoa (3/3, ra "hôm nay").

**Gõ đè vùng chọn và phím ngay sau ⇧⌥←**

- Gõ đè vùng chọn sau bản sửa theo N3, ý "Ngoại lệ gõ đè vùng chọn" (26/11/2026, 16:21–16:31, máy M1 Pro, macOS 27.2.1, Safari 27.2, Chrome 157.0.8103.79; bản Debug của cây làm việc trên `ba24643`, cài bằng `scripts/dev/install-app.sh --debug`). Lệnh: `scripts/selftest/typing/run.sh --delay 80 --jitter 30 --word-pause 250 --keys "Xem⇱Xin chaof banj " --expect "Xin chào bạn "`, mỗi lượt một tài liệu mới; ⇱ là ⇧⌥←, chọn từ "Xem" vừa gõ. Kết quả:
  - `gdocssafari`: "Xin" giữ được ký tự đầu 3/3 lượt (kind `overtype` trong log). Cả ba lượt ra "Xin chaof bạn": từ đầu có dấu của một tab mới sai như đã biết (số đo của bản tự gạch chân ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Google Docs, Word trên web (mục cũ 5.10)"), rồi Dấu tự gạch chân (bản lúc đo còn tự gạch chân). Đối chứng cùng phím không có ⇱ cũng ra "Xin chaof bạn" (1/1).
  - `gdocs`: 3/3 lượt ra "Xin chaò bạn", giống đối chứng không có ⇱ (3/3).
  - `wordweb`: đúng 3/3.
- Phím gõ ngay sau ⇧⌥← ở Safari khi trang bận, sau bản sửa theo N3, ý "Ngoại lệ sau phím di chuyển chưa áp" (01/12/2026, 12:47–12:54, máy M1 Pro, macOS 27.2.1, Safari 27.2, Chrome 158.0.8127.88). Hai bản Debug cài xen kẽ qua từng lượt bằng `scripts/dev/install-app.sh --debug --no-build`: bản của `99a52a3` (đối chứng) và bản của cây làm việc trên đó kèm bản sửa. Lệnh: `scripts/selftest/typing/run.sh --busy 300:1000 --delay 10 --keys "Xem⇱Xin chaof banj, hoom nay raats vui " --expect "Xin chào bạn, hôm nay rất vui " --apps safari`. Kết quả:
  - Bản `99a52a3`: sai 2/3, ra "XemXin chào bạn, hôm nay rất vui", như lỗi trước bản sửa ghi ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md) mục "Google Docs, Word trên web (mục cũ 5.10)".
  - Bản sửa: đúng 6/6, phím "X" sau ⇧⌥← luôn thấy vùng chọn `(0, 3)` và đi thẳng để Safari gõ đè (kind `overtype`). Ở 3/6 lượt, câu trả lời đầu của "X" còn là vị trí trước ⇧⌥← và "X" chờ một lần hỏi, 3,1–6,0 ms. Ở 3/6 lượt còn lại, câu trả lời đầu đã có vùng chọn. Khi đó phím "i" sau đó chờ phím gõ đè 2,9–5,6 ms như trước. Ở nhịp người gõ (`--delay 80 --jitter 30 --word-pause 250`, trang bận) đúng 2/2 và không phím nào phải chờ.
  - Đối chứng Telex của Apple, trang bận, nhịp 10 ms: đúng 1/1, nên ô đo hợp lệ.
  - Chrome trang bận, nhịp 10 ms, cùng bản sửa: đúng 2/2, không phím nào phải chờ (Chrome đã báo vùng chọn ở câu trả lời đầu).
  - Với luật "Chỉ chờ khi có ích" thêm vào sau đó (13:07–13:09, bản Debug có luật đó, trừ bước cuối nêu ở cuối ý này): Safari trang bận đúng 3/3 với câu trên và 2/2 với câu `edit` (có ⌫); mỗi lần chờ một lần hỏi, 2,7–4,8 ms, không lần nào hết hạn. Chrome trang bận đúng 2/2 với câu trên và 2/2 với câu `edit`, không phím nào phải chờ, nên lượt này chưa lần nào kích hoạt luật đó trên Chrome thật. Test đơn vị `MoveKeyTests` kiểm luật đó. Bản đo chưa có bước cuối của luật, tức lần chờ sau phím di chuyển hết hạn thì không tính. Bước đó chỉ đổi kết quả khi một lần chờ hết hạn, mà lượt này không có lần nào.

### 5.11 Zed, Xcode, Antigravity, Obsidian, Notion

Các app này được đo để biết ngoài Terminal (mục 6.5) còn app nào giữ ⌫ lại, không đưa cho bộ gõ. Ở cả năm app, ⌫ tới bộ gõ và chữ đúng. Dấu thay tại chỗ đúng ở 30 ms, kể cả ⌫ giữa từ và thêm dấu cho từ đã gõ (D20), sau khi Dấu tự chèn ký tự (23/11/2026). Ở Notion, thêm dấu cho từ đã gõ cũng đúng ở 80 ± 30 ms (3/3, 26/11/2026). Xcode được đo thêm trên tệp Swift, nơi có gợi ý hoàn thành mã (ý cuối của mục này). Gạch chân chưa đo ở năm app này, và không app nào có nhãn "Đề xuất".

Đo ngày 23/11/2026, 06:34–06:44 và 07:03–07:04 (Notion), máy M3 Max, bộ gõ Release của `db57e09`. Nhịp là 30 ms một phím. Có hai chuỗi phím. Chuỗi thứ nhất là câu `edit` (`scripts/selftest/load/run.sh --text edit --print keys|expect`), có ⌫ giữa từ ("khoong⌫g") và ⌫ qua dấu cách rồi thêm dấu (D20, "Hoc ⌫j"). Chuỗi thứ hai là `--keys "hoaf⌫ " --expect "hò "`, theo luật D32 trước ngày 30/11/2026. Luật hiện nay ra "ho ". Chuỗi này chưa đo lại theo luật mới, nhưng kết luận ⌫ tới bộ gõ không phụ thuộc chữ gõ ra. Lệnh là `scripts/selftest/typing/run.sh` với ô `zed`, `xcode`, `antigravity`, `obsidian`, `notion`; ô nào gõ vào đâu ghi ở đầu script.

| Ứng dụng | Ô gõ | Câu `edit` | `hoaf⌫` |
|---|---|---|---|
| Zed 1.29.2 | trình soạn thảo, tệp văn bản trống | đúng 1/1 | đúng 2/2 |
| Xcode 27.2 | trình soạn mã, tệp văn bản trống mở bằng `xed` | đúng 1/1 | đúng 1/1 |
| Antigravity 2.33.0 | ô nhắn tin của app agent, không gửi | đúng 1/1 | đúng 1/1 |
| Obsidian 1.15.1 | ghi chú trong một kho tạm | đúng 1/1 | đúng 1/1 |
| Notion 7.44.1 | thân một trang riêng tư mới, đưa vào Trash sau khi đo | đúng 1/1 | đúng 1/1 |

- Xcode 27.2 trên tệp Swift (05/12/2026, 21:02–21:07, máy M3 Max, macOS 27.2.1, bộ gõ bản Release `b712a57`, 30 ms, CGEvent; ô `xcodeswift` mở tệp `.swift` trống bằng `xed`). Câu `edit` sau `// ` (trong comment) đúng 3/3. Dòng mã `--keys 'let greeting = "Chucs banj mootj ngayf vui ver"' --expect 'let greeting = "Chúc bạn một ngày vui vẻ"'` đúng 3/3, và cùng dòng trong tệp văn bản (ô `xcode`) đúng 1/1. Lượt này không có ô đối chứng Telex của Apple dùng được.
- Notion 7.43.2, giao diện tiếng Việt (26/11/2026, 15:30–15:32, máy M1 Pro, bản Debug của `cf1a29a`): câu thêm dấu cho từ đã gõ của `scripts/selftest/typing/typed-word-docs.sh` ("Hom ⌫o nay minhf hoc ⌫j tieng ⌫es Viet ⌫ej voiws banj, buooir hojc onlinr⌫e raats vui. ") với `typing/run.sh --delay 80 --jitter 30 --word-pause 250 --apps notion`. Dấu đúng 3/3, cả bốn chỗ D20 và ⌫ giữa từ. Telex của Apple ra "Hm Ho nay mình hoc hoj tieng tiené Viet Vieẹ với bạn, buổi học online rất vui.": ô hợp lệ, và Telex của Apple không có D20.
- Sublime Text cũng đo lại trong phép đo này (mục 5.7).
- Bộ gõ bản Release không ghi nhật ký từng phím (D8), nên phép đo này không có số đo thời gian.

### 5.12 Zalo, Discord, Facebook, Messenger

Ở ô soạn tin của Zalo và Discord, ô soạn bài viết của Facebook và ô soạn tin của Messenger trong Chrome và Safari, Dấu thay tại chỗ đúng ở mọi ô đã đo, kể cả ⌫ giữa từ, thêm dấu cho từ đã gõ và từ tiếng Anh xen giữa câu. Các ô này cần đăng nhập, nên script gõ bằng ô `focused` của `scripts/selftest/typing/run.sh`: ô gõ đã mở và có focus từ trước, script không mở, không gửi và không đóng gì, rồi xoá trống ô sau khi đọc chữ.

Đo ngày 06/12/2026, 15:47–16:00, máy M3 Max, macOS 27.2.1, bộ gõ bản Release `6e7d616`, gửi phím bằng CGEvent. Zalo 26.11.20 gõ vào ô soạn tin của My Documents (tên cũ "Cloud của tôi"), không gửi. Chrome 158.0.8127.108 gõ vào ô soạn bài viết của `facebook.com/post/create`, không đăng. Messenger đo cùng ngày, 16:11–16:17, cùng máy và cùng bản bộ gõ: Chrome gõ vào ô soạn tin của cuộc chat với chính tài khoản đang đăng nhập trên `messenger.com`, không gửi. Discord 0.0.425 đo cùng ngày, 16:22–16:28, cùng máy và cùng bản bộ gõ: script gõ vào ô soạn tin của một kênh thuộc chính tài khoản đang đăng nhập, không gửi. Messenger trong Safari 27.2 đo cùng ngày, 16:38–16:43, cùng máy, cùng bản bộ gõ và cùng cuộc chat như trên Chrome, không gửi. Facebook trong Safari đo sau đó, 16:45–16:50, cùng máy, cùng bản bộ gõ và cùng ô soạn bài viết như trên Chrome, không đăng.

| Ô | Facebook (Chrome) | Facebook (Safari) | Messenger (Chrome) | Messenger (Safari) | Zalo | Discord |
|---|---|---|---|---|---|---|
| Câu `edit`, 80 ± 30 ms, nghỉ thêm 250 ms sau dấu cách | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 |
| Câu `edit`, 30 ms | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 | đúng 3/3 |
| Câu `edit`, 10 ms | đúng 2/2 | đúng 2/2 | đúng 2/2 | đúng 2/2 | đúng 2/2 | đúng 2/2 |
| Chuỗi chuẩn "Hoom nay tooi vieets baif…", 80 ± 30 ms | đúng 1/1 | đúng 1/1 | đúng 1/1 | đúng 1/1 | đúng 1/1 | đúng 1/1 |
| Chuỗi chuẩn, Telex của Apple | đúng 1/1 | đúng 1/1 | đúng 1/1 | đúng 1/1 | sai 1/1: từ đầu ra "Hom" thay cho "Hôm" | đúng 1/1 |

- Câu `edit` là `EDIT_KEYS` của `scripts/selftest/load/run.sh`.
- Ở ô Telex của Apple trong Zalo, các từ sau từ đầu đều đúng, nên Telex có tác dụng và ô đo hợp lệ. Lỗi ở từ đầu của ô trống chỉ có 1 lượt, chưa đo thêm.
- Bộ gõ bản Release không ghi nhật ký từng phím (D8), nên phép đo này không có số đo thời gian.

### 5.13 Return ngay sau một từ khôi phục

Khi gõ Return ngay sau một từ cần khôi phục (D4), Dấu thay từ đó rồi để Return đi tiếp tới app (`InPlaceComposer`, nhánh `endWord`). Đo ngày 12/12/2026 trên máy M3 Max, macOS 27.2.1, bản Debug của cây làm việc trên `feedaf5`, Telex đơn giản, 80 ± 30 ms. Câu thử là "Sunrise↩carr ", đáp án là "Sunrise", xuống dòng, rồi "car ". Lệnh: `scripts/selftest/typing/run.sh --delay 80 --jitter 30 --keys 'Sunrise↩carr ' --expect $'Sunrise\ncar ' --apps <app>`.

| Ứng dụng | Kết quả | Ghi chú |
|---|---|---|
| Safari 27.2, Chrome 158.0.8127.109, Edge 158.0.4370.61, Firefox 162.0 (trang thử) | đúng 1/1 mỗi app | |
| VS Code 1.149.0 (`vscode`, `vscodefile`), Cursor, Sublime Text 4215, Xcode 27.2, Obsidian 1.15.1 | đúng 1/1 mỗi ô | |
| Notes 4.13, Mail 16.0 | đúng 1/1 mỗi app | macOS tự viết hoa chữ đầu dòng mới ("Car"); Dấu không viết chữ đó. |
| TipTap (trang thử trong Chrome) | không dùng được | Trang thử ngày đó hỏng ở Return: Return không tạo đoạn mới (mục 5.2, ý "TipTap, chữ ngay sau Return"). Chữ đọc lại vì thế nối hai đoạn ("Sunrisecar"). |
| WebStorm 2026.3.1 | trước bản sửa: sai 3/3, "S↩car "; sau bản sửa: "Sủnise↩car " 3/3 | Trước bản sửa, Dấu ghi Return là `replace`: JBR chọn vùng thay, rồi action Enter chạy trên vùng đó và bỏ chữ thay. Sau bản sửa, Return không khôi phục ở ô này (D4, ý "Ô chọn rồi gõ"; mục 5.9). |
| Zed 1.32.0 | sai 3/3: "Sủnise↩car " | Return không tới bộ gõ: log có đủ mọi phím trừ Return, nên Dấu không biết từ đã hết. Với "windows↩carr ", Dấu gõ tiếp "carr" như phần sau của "windows" và ra "carr" (3/3). |

Ở mọi app đúng, chữ thay của Dấu áp trước khi app xử lý Return. Hai app sai có hai cơ chế riêng, không phải lỗi chung của đường thay rồi để phím đi.

Cách nhận ra ô chọn rồi gõ (D4, ý "Ô chọn rồi gõ") đo ngày 12/12/2026, 14:08–14:25, cùng máy, bản Debug của cây làm việc trên `96fa48d`, ở Telex. Bảng trên đo ở Telex đơn giản; các câu thử không có "w" nên ra cùng chữ ở hai chế độ.

- Ở mọi ô trong bảng trừ WebStorm, lần hỏi `selectedRange` ngay sau lần thay đầu tiên trả vị trí con trỏ ngay sau chữ mới. Ô được nhận là ô áp chữ ngay, nên Return vẫn khôi phục như trên. "Chaof Sunrise↩carr " cho kết quả như bảng ở 3/3 lượt mỗi ô, và "Sunrise↩carr " như bảng ở 1/1 lượt mỗi ô (không chạy lại TipTap và Zed). Hai câu chạy trên hai bản build của bản sửa, một bản cần hai lần hỏi trả vùng thay mới nhận ô và một bản cần một lần; ở các ô này cả hai bản đều nhận ô áp chữ ngay từ lần hỏi đầu.
- Câu `edit` của `scripts/selftest/load/run.sh` gõ 5 ms một phím ra đúng ở Cursor, VS Code, Chrome và Safari (6/6 lượt mỗi app ở Cursor và VS Code qua hai bản build, 3/3 ở Chrome và Safari). Ở Cursor và VS Code, các lần hỏi phần lớn không trả câu nào rõ loại; không lần nào trả vùng vừa thay.
- Không ô nào ngoài WebStorm được nhận là ô chọn rồi gõ.

Tab ngay sau "Sunrise" (`'Sunrise⇥carr '`, đọc lại không có đáp án, Telex, bản sửa, 1/1 mỗi ô): VS Code, Cursor và Xcode ra "Sunrise", Tab, "car ". Sublime Text 4215 ra "Sủnise", Tab, "car " ở cả bản sửa (1/1) lẫn bản Release `66a34e2` (3/3), dù log của bản sửa ghi ô áp chữ ngay và Dấu vẫn khôi phục. Cơ chế ở Sublime chưa đọc.

## 6. Giới hạn đã biết

Các lỗi đã sửa (mục cũ 6.4 Backspace trong Chromium, 6.6 và 6.7 biểu tượng nguồn, 6.9 ⌫ rồi phím dấu ở Safari khi trang bận) nằm ở [`docs/internal/history/CompatibilityFixed.md`](history/CompatibilityFixed.md).

### 6.1 Tự sửa chính tả của macOS đè lên chữ đã giữ

- Ở ứng dụng bật tự sửa chính tả, khi phía trước là một câu tiếng Việt, macOS 27.2 có thể sửa chữ tiếng Anh vừa gõ thành chữ tiếng Việt ("…Sunrise car␣" → "cả"). Hiện tượng này xảy ra với Dấu và với Telex của Apple (log của Dấu chỉ có `pass`) và hết khi tắt "Correct Spelling Automatically". Với bàn phím U.S. thì chưa kiểm. macOS sửa chữ sau khi Dấu đã trả đúng chữ, nên bản sửa đè lên kết quả gõ đúp ("carr" → "car").
- Chữ cái đứng một mình cũng bị đổi ("Mình chọn phương án d." → "Mình chọn phương án Đ.").
- Từ quên dấu có thể bị sửa thành một từ khác ý người gõ ("Bé xây lâu đài cat␣" → "cắt"). Nếu quay lại thêm dấu lúc đó, Dấu tính trên chữ đang hiện ("cắt" + ⌫s → "căts"); Dấu không đoán từ người gõ định viết.
- Tự sửa cũng sửa các từ mà D4 trả về chuỗi phím (12/11/2026, `typing/run.sh --keys`, 30 ms, một lượt mỗi câu). Mail sửa "ddep" → "đẹp", "vieet" → "việt", "ddungsg" → "đúng". Notes sửa "vieet" → "việt", "ddungsg" → "đúng", nhưng "ddep" → "đé". Ở hai app này, với ba từ thử và một lượt mỗi câu, tự sửa che phần lớn nhóm lỗi K1 ([`docs/internal/research/EditingTypedText.md`](research/EditingTypedText.md) mục 3). Số đo này chưa đủ để nói cho các app khác có tự sửa. Ở ứng dụng không có tự sửa (Chrome, trình soạn thảo mã), nhóm lỗi này vẫn còn.
- Các ca đã thấy đều là chữ còn thiếu dấu lúc bấm dấu cách. Từ đã gõ dấu ngay trong từ không bị sửa ở lần đo nào ("Bé xây lâu đài cats␣" → "cát", gõ tay).
- Có một ngoại lệ: ngày 23/11/2026 (máy M3 Max, macOS 27.2.1), Notes sửa "mình đi" thành "mình dì" trong chuỗi `std`, 30 ms, ở cả Dấu (3/3) lẫn Telex của Apple (1/1). Log của Dấu cho thấy "đ" được thay đúng chỗ và không còn phép thay nào ở từ đó. Ngày 22/11 cùng ô vẫn ra "đi". Vì sao hệ thống bắt đầu sửa từ này thì chưa rõ.
- Hệ thống hiện chữ định sửa trong một bong bóng dưới từ khi người gõ dừng sau từ đó. Dấu cách chấp nhận chữ trong bong bóng.
- Giới hạn và cách Dấu xử lý nằm ở D4 (đoạn "Giới hạn đã biết") và D20 (ý "Từ hệ thống vừa sửa"). Người dùng hoàn tác bằng ⌘Z hoặc bấm vào chữ bị sửa.
- Tự sửa là thuộc tính của từng ô do ứng dụng quyết định (ví dụ `NSTextView.isAutomaticSpellingCorrectionEnabled`, https://developer.apple.com/documentation/appkit/nstextview/isautomaticspellingcorrectionenabled), nên ứng dụng không dùng hệ thống văn bản của Apple có thể không bị (suy luận).
- Câu mẫu của `typing/run.sh` đặt "carr" trước câu tiếng Việt để né việc này (chú thích đầu script).

### 6.2 Ứng dụng áp phím bất đồng bộ

- Chromium, Electron và Terminal áp phím bất đồng bộ, nên khi phím đến dồn hay app bận, `selectedRange` trả vị trí cũ. Ảnh chụp cũ này không cập nhật trong lúc `handle` đang chạy (hỏi lại 10 lần, cách nhau 2 ms, vẫn y nguyên). Đo lại ngày 03/12/2026 trên máy M1 Pro, hỏi lại mỗi 2 ms trong 20 ms ngay sau lần đọc của phép chứng minh app chậm: câu trả lời không đổi lần nào ở Terminal 2.15 khi phím dồn 10 ms (0/53, trong đó 33 lần app chậm thật), ở Chrome 158 (0/3) và ở Firefox 161 (0/19) khi trang bận ([`docs/internal/research/UnseenEdits.md`](research/UnseenEdits.md) mục 2).
- Nguyên nhân không phải do thiếu quyền Trợ năng, vì bộ gõ không có quyền đó mà vẫn đúng khi phím không dồn, như Terminal đúng 9/9 ở 30 ms (13/12/2026, mục 5.5).
- Cách xử lý theo D11 ý "App trả lời chậm" (cơ chế nằm ở [`docs/internal/Architecture.md`](Architecture.md) mục "App trả lời chậm"). Dấu vẫn hỏi `selectedRange` ở phím có thay chữ và tự theo dõi vị trí con trỏ. Khi vị trí app trả khác, Dấu đọc chữ trước con trỏ một lần để chứng minh app chỉ chưa áp các thao tác vừa gõ, rồi thay ở vị trí tự theo dõi. Nếu không chứng minh được thì Dấu dựng lại hoặc reset.
- Ở các app đã đo, chữ tiếng Việt đúng, trừ app bỏ qua vùng thay (mục 6.8). Ngoại lệ là Terminal. Ở 30 ms, Terminal đúng trừ các phím nó không đưa cho bộ gõ: ở 120 ms, ⌫, ⌃W và ⌃U đều làm Dấu ra sai chữ (mục 6.5). Khi phím dồn dưới 30 ms, Terminal còn có lượt sai (mục 5.5).
- Các hướng không dùng gồm: tự cộng dồn vị trí từ một vị trí gốc thay vì hỏi, vì vị trí gốc cũng là ảnh chụp cũ và VS Code đổi gốc toạ độ; chờ ứng dụng rồi hỏi lại; và so chữ trước con trỏ bằng `attributedSubstring` làm phép thay (Safari trả chữ cũ, nên cách này hỏng cả Safari).
- Dữ liệu công khai không cho biết người gõ tay có hay có hai phím cách nhau dưới 10 ms ([`CompetitorComparison.md`](research/CompetitorComparison.md) mục 3). Một người gõ tiếng Việt trong một phiên (02/12/2026, máy M1 Pro) có 4 trong 601 khoảng cách dưới 10 ms, và lúc tới bộ gõ không khoảng nào dưới 2 ms (nhật ký [`LogM11.md`](history/LogM11.md) ngày 02/12). Phím lặp khi giữ phím, máy dưới tải hay ứng dụng tạm đứng có thể làm phím đến dồn (suy luận).

### 6.3 Ô mật khẩu

Ở ô nhập bảo mật (ví dụ ô mật khẩu trong Safari), macOS giữ bàn phím `com.apple.keylayout.US` (nguồn mà TIS báo). Dấu không nhận phím nào. Đây là hành vi của hệ thống, không phải lỗi ([`docs/internal/history/M2Testing.md`](history/M2Testing.md) mục 4 dòng 17).

### 6.5 Terminal không gửi ⌫ và các phím không phải ký tự cho bộ gõ

Terminal xử lý ⌫ mà không đưa phím cho bộ gõ, nên Dấu không biết chữ đã bị xoá. Chữ sau ⌫ vẫn như D32, vì Terminal cũng xoá chữ cuối cùng dấu trên chữ đó, nhưng phím gõ tiếp tính trên từ cũ ("tooi⌫s" ra "tôs"). D20 sau ⌫ không chạy ("hocj"). Lượt đo D20 ngày 30/10/2026 phát hiện lỗi này (nhật ký 30/10 trong [`docs/internal/history/LogM0ToM4.md`](history/LogM0ToM4.md)). Lượt đo ngày 12/11/2026 (`hoaf⌫` trong câu, 120 và 30 ms) xác nhận rằng Terminal ra "ho". Lượt đo lại ngày 03/12/2026 (Terminal 2.15, 120 ms, mục 5.5) cho thấy lỗi còn nguyên: "hoaf⌫f" ra "hoaf", "hoc ⌫j" ra "hocj". Ở các app khác đã đo `hoaf⌫` (mục 5), ⌫ đều tới bộ gõ, kể cả các app có trình soạn thảo riêng như Zed, Xcode, Obsidian và Notion (mục 5.11).

Lỗi này còn làm chữ đã xoá hiện lại. Sau một ⌫ mà Dấu không thấy, chữ còn lại trong Terminal trùng một trạng thái cũ trong lịch sử thao tác của Dấu. Phép chứng minh app trả lời chậm (D11, ý "App trả lời chậm") coi đó là Terminal chưa áp các thao tác vừa gõ. Dấu vì thế thay ở vị trí nó theo dõi và đưa lại chữ đã bị xoá. Phép chứng minh đó coi app áp đúng các thao tác Dấu gửi, theo đúng thứ tự, và không tính tới thao tác Dấu không thấy.

- Gõ `ha⌫as⌫as⌫as⌫` ở 120 ms (03/12/2026, máy M1 Pro, Terminal 2.15, Dấu bản Release `495145b`, mỗi đoạn đầu một lượt): sau `ha⌫a` ra "hâ" thay cho "ha", sau `ha⌫as` ra "hấ" thay cho "há", sau `ha⌫as⌫as` ra đúng "há", sau `ha⌫as⌫as⌫as` ra "hâs" thay cho "há", và cuối chuỗi ra "hâ" thay cho "h". Telex của Apple ra đúng "há" và "h" ở hai đoạn cuối.
- Bản Debug của `e19c903` ra "hâ" ở cả ba lượt của chuỗi đầy đủ. Log của ba lượt giống nhau: ở phím a sau ⌫ thứ nhất và thứ ba, Dấu chứng minh được app chậm (kind `late`) và thay ở vị trí nó theo dõi; ở phím a sau ⌫ thứ hai, phép chứng minh không qua, Dấu dựng lại từ chữ của Terminal (kind `resync_pass`) nên ra đúng. Lệnh: `scripts/selftest/typing/run.sh --delay 120 --keys "ha⌫as⌫as⌫as⌫" --out DIR --apps terminal`.
- Các phím khác (03/12/2026, 14:03–14:21, máy M1 Pro, Terminal 2.15, 120 ms, zsh không plugin, bản Debug của cây làm việc trên `099439a` có đầu dò tạm, một lượt mỗi ô, riêng ô ⌫ ba lượt): Terminal không đưa ⌫, ⌃W, ⌃U, ←, →, ↑ và ⇥ cho bộ gõ, vì log perf không có dòng nào cho các phím đó. Dấu sai ở ⌫ ("hâ" thay cho "h", 3/3), ⌃W ("chào ânh" thay cho "chào anh") và ⌃U ("nh" thay cho "anh"), còn Telex của Apple đúng cả ba. Ở ←, Dấu ra đúng "chào" dù phép chứng minh app chậm cũng qua sai, vì Terminal áp vùng thay theo chữ nó giữ. Ở →, ↑ và ⇥, cả hai bộ gõ đúng, vì chữ các phím này để lại không trùng trạng thái cũ nào. Ở mọi lần phép chứng minh qua sai, chữ trước câu trả lời là phần đầu của chữ Dấu đã gõ (5/5), y như chữ Firefox trả khi trang bận. Cơ chế, các tín hiệu đã thử và đề xuất sửa D11 nằm ở [`docs/internal/research/UnseenEdits.md`](research/UnseenEdits.md). Lệnh: `scripts/research/terminal-unseen-keys/run.sh --all`.

### 6.8 Terminal bỏ qua vùng thay; gạch chân không sửa được từ đã chốt

- Cơ chế (đọc từ mã) và các hướng đã xét nằm ở [`docs/internal/research/GhosttyInput.md`](research/GhosttyInput.md) cho Ghostty và [`docs/internal/research/TerminalAndUnderline.md`](research/TerminalAndUnderline.md) cho xterm.js. Chuỗi phím và đáp án nằm ở `scripts/research/terminal-underline/run.sh`. Quyết định là D43.
- Ghostty 1.4.0 không thay theo `replacementRange` và báo `selectedRange` là `{0,0}`. Đây không phải trường hợp app trả lời chậm (mục 6.2), nên hỏi lại bao lâu cũng không đúng. Dấu không xử lý riêng (D43): thay tại chỗ sai, gạch chân đúng và Ghostty mang nhãn "Đề xuất". Số đo nằm ở mục 5.6.
- Terminal Reworked của WebStorm 2026.3 cùng loại: thay tại chỗ sai, gạch chân đúng (mục 5.9). Terminal này không gắn nhãn (D43).
- Terminal dựng bằng xterm.js cho thay tại chỗ sai và gạch chân đúng, kể cả ở trình soạn thảo cùng cửa sổ khi chuyển ô (số đo nằm ở mục 2 của tài liệu research nói trên). Đó là terminal tích hợp của VS Code. Cursor và app Claude dùng cùng cơ chế nhưng chưa đo. Các app này không gắn nhãn (D43).
- Ghostty nuốt Return ngay sau khi chốt chữ gạch chân, với Dấu và với Telex của Apple. Đây là lỗi của Ghostty; tình trạng bản sửa của Ghostty nằm ở [`docs/internal/research/GhosttyInput.md`](research/GhosttyInput.md) mục 4.
- Gạch chân (D13) không có D20: ⌫ về từ đã chốt hay ← vào giữa từ rồi gõ dấu, thì ra chữ gốc ("baj", "tôsi"); Telex của Apple cũng vậy. Ứng dụng thay tại chỗ đúng (như Sublime Text) không nên bật gạch chân.

### 6.10 WebStorm vẽ vùng thay như vùng chọn trong một khung hình

- Trong trình soạn thảo của WebStorm, vùng chữ Dấu sắp thay đôi khi hiện nền xanh của vùng chọn trong một khung hình hiển thị (khoảng 16 ms), rồi khung kế tiếp đã có chữ mới. Chữ cuối cùng luôn đúng. Vùng xanh trùng đúng vùng thay, như "ơi" trước khi thành "ời" ở phím `f` của "trowif" và "ep" trước khi thành "ẹp" ở phím `j` của "ddepj". Nền editor, các ký tự khác và con trỏ không đổi, và không có gạch chân của chữ đang soạn.
- Đo ngày 12/12/2026 trên máy M3 Max, macOS 27.2.1, WebStorm 2026.3.1 (WS-263.8311.213, JetBrains Runtime 25.0.5.1 b635.102), bản Release `5c52b8b` ở chế độ Telex. Phép đo quay màn hình ở 60 hay 120 khung một giây, rồi dò từng khung của dòng chữ tìm màu vùng chọn. Bộ dò bắt được vùng chọn ⌘A lúc script đọc lại chữ ở mọi khung.
  - Gõ nhanh, 50 ± 20 ms một phím, câu "Hoom nay trowif ddepj, chungs tooi cungf nhau hocj tieengs Vieejt vaf vieets max nguoonf mowr. " gõ hai lần vào tệp `.txt` trống của một dự án đã tin cậy: 2 trong khoảng 38 lần thay hiện vùng chọn. Cả hai rơi vào phím dấu giữa từ, ở lần thay thứ ba và thứ tư của lượt.
  - Gõ chậm, 400 ms một phím, câu "Tooi yeeu tieengs Vieejt " trong tệp `.txt` của dự án tạm và "Tooi yeeu tieengs Vieejt nhaats " trong tệp `.ts` của dự án đã tin cậy: 0 trong 14 lần thay. Số lần còn ít nên chưa nói được gõ chậm thì không bao giờ hiện.
  - Chưa đo ở Telex đơn giản. Cả hai chế độ thay chữ qua cùng một đường, nên dự đoán kết quả giống nhau.
- Cơ chế nằm ở [`docs/internal/research/JetBrainsInput.md`](research/JetBrainsInput.md) mục 1.2. JetBrains Runtime làm vùng thay bằng hai bước, chọn vùng rồi gõ chữ mới, nên giữa hai bước có một lúc vùng thay đang được chọn; WebStorm đôi khi vẽ đúng lúc đó lên màn hình. Mọi bộ gõ gửi vùng thay vào WebStorm đều qua hai bước này. Ứng dụng áp vùng thay ngay (như VS Code) không có bước chọn.
- Dấu không xử lý riêng. Chữ luôn đúng và vệt chỉ dài một khung hình. Mọi cách đổi ở phía Dấu đều đổi cơ chế đã chốt: gạch chân (D13) hiện suốt lúc gõ, vùng thay ngắn hơn vẫn phải chọn ít nhất một ký tự, còn giả lập ⌫ thì trái với thay tại chỗ. Muốn hết vệt thì JetBrains Runtime phải chọn và gõ chữ trong cùng một việc trên luồng giao diện.
- Lệnh dựng lại: mở một tệp `.txt` trống trong WebStorm, quay màn hình chứa cửa sổ đó (ví dụ `ffmpeg -f avfoundation -framerate 120 -pixel_format nv12 -i "<số màn hình>:none" -c:v h264_videotoolbox -b:v 60M build/flash.mp4`), rồi chạy `scripts/selftest/typing/run.sh --delay 50 --jitter 20 --keys '<câu trên, hai lần>' --apps focused`.

## 7. Còn mở

Các mục dưới đây chưa gắn mốc: người thử báo lỗi thay vì đo trước (`docs/internal/Roadmap.md` mục "Tồn đọng chưa gắn mốc").

- Các ứng dụng chưa đo (mục 3) là Arc, JetBrains IDE trừ WebStorm, iTerm2, Warp, Telegram Desktop, Slack, Microsoft Teams, Word, Excel, PowerPoint, Pages, Numbers, Keynote, Google Sheets, Messages, Spotlight, Finder, Figma, Raycast, Alfred và phần còn lại của Mail. Các ứng dụng Electron đáng thử thêm là Claude (`com.anthropic.claudefordesktop`), GitHub Desktop (`com.github.GitHubClient`) và Postman (`com.postmanlabs.mac`); ngoài ra còn Zoom (`us.zoom.xos`).
- VS Code khi app bận chưa được đo.
- Với Google Docs (Chrome và Safari), cần tìm cách sửa khi trước con trỏ bộ gõ chỉ thấy một ký tự (mục 5.10; các đường đã xét nằm ở [`docs/internal/research/WebEditorInput.md`](research/WebEditorInput.md) mục 10). Sửa nhiều bước và gửi thẳng vùng thay rộng hơn đều đã đo và không được (mục 10.6 của file đó).
- Click reset chưa được đo. Mũi tên rồi thêm dấu (D4 × D20) là ca `arrow-edit` của bộ hồi quy, đã đo ở 9 ô ngày 13/12/2026 và ở Brave, Vivaldi, Zen ngày 15/12/2026 (mục "Hiện trạng", mục 5.1, 5.2).
- Ở Chrome, "vieetj" từng giữ nguyên trong thanh địa chỉ tab mới khi gõ tay (ghi ngày 02/11/2026, phiên bản Chrome không ghi). Lỗi này chưa tái hiện được ở nhịp 150 tới 15 ms, có hay không ⌘L (nhật ký [`LogM5.md`](history/LogM5.md) ngày 02/11).
- Với tự sửa chính tả của macOS (mục 6.1), còn phải biết những ứng dụng nào bật nó và từ nào bị sửa.
- Terminal trong app Claude (xterm.js trong Electron) chưa được đo; VS Code dùng cùng cơ chế và đã được đo (mục 6.8).
- Pages, Numbers và Keynote bản Creator Studio mang bundle ID khác bản iWork cũ (mục 3). Nếu các ứng dụng này cần quy tắc, danh sách tương thích phải ghi đủ cả hai ID.
