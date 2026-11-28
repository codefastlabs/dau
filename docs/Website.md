# Trang web

Tài liệu này ghi nội dung và quy tắc của trang web Dấu. Trang web gồm trang tải về (M8 (Website)) và trang so sánh cách gõ (M10 (Học cách gõ)). Mốc và tiêu chí xong nằm ở [`docs/Roadmap.md`](Roadmap.md), nhận diện ở [`docs/Brand.md`](Brand.md), giao diện app ở [`docs/UI.md`](UI.md).

Công nghệ, chỗ đặt mã và ngôn ngữ của trang theo D45 (Trang web). Cấu hình và nguồn dữ liệu nằm ở [`docs/research/WebsiteStack.md`](research/WebsiteStack.md).

Mọi trang theo các quy tắc chung sau:

- Trang chỉ hứa điều đã kiểm chứng (N5 (Chỉ hứa điều đã kiểm chứng)). Ô số liệu để trống dạng `[Kết quả bài test tải nặng]` cho tới khi có kết quả test thật. Trang không ghi "chạy tốt trong mọi app" và không đặt danh sách logo ứng dụng khi chưa có số đo ([`docs/Compatibility.md`](Compatibility.md)).
- Trang không gọi tên sản phẩm khác.
- Nút tải không dùng logo Apple, vì đó là nhãn hiệu của Apple; nút dùng biểu tượng mũi tên tải xuống.
- Mỗi trang có bản tiếng Việt và bản tiếng Anh với cùng nội dung và cùng mã mục. Tên giao diện macOS trong bản tiếng Việt ghi bằng tiếng Việt của Apple, kèm tiếng Anh trong ngoặc, vì trang không biết macOS của người đọc dùng ngôn ngữ nào. Bản tiếng Anh chỉ ghi tên tiếng Anh của Apple (D38 (Chữ trên giao diện)).
- Trang không có ảnh chụp app. Các mô hình minh hoạ thay cho ảnh chụp, vì ảnh chụp phải chụp lại mỗi khi giao diện đổi và phải có bản cho từng ngôn ngữ.
- Hướng dẫn cài và bật Dấu nằm trong mục Hỏi đáp và trong onboarding của app, không có trang riêng. Bước mở Dấu lần đầu qua Gatekeeper nằm ở mục Tải về, vì bản beta chưa được Apple notarize (D6 (Phát hành)).
- Trang lỗi 404 hiện cùng lúc tiếng Việt và tiếng Anh, vì một đường dẫn lạ không cho biết người đọc muốn bản nào ([artboard](canvas/NotFound.png)).

## Trang tải về (M8)

Artboard của trang có bản máy tính và bản điện thoại, mỗi bản bằng tiếng Việt và tiếng Anh. Canvas giới hạn mỗi artboard cao 8.000 px, nên mỗi bản tách thành phần trên (đầu trang tới Bảng gõ) và phần dưới (Quyền riêng tư tới chân trang):

- Máy tính, tiếng Việt: [phần trên](canvas/Landing.png), [phần dưới](canvas/LandingLower.png).
- Máy tính, tiếng Anh: [phần trên](canvas/LandingEn.png), [phần dưới](canvas/LandingEnLower.png).
- Điện thoại, tiếng Việt: [phần trên](canvas/LandingMobile.png), [phần dưới](canvas/LandingMobileLower.png), [phần cuối](canvas/LandingMobileDownload.png).
- Điện thoại, tiếng Anh: [phần trên](canvas/LandingMobileEn.png), [phần dưới](canvas/LandingMobileEnLower.png), [phần cuối](canvas/LandingMobileEnDownload.png).

- Trang dùng phông Be Vietnam Pro, nền Giấy và màu nhấn Mực (D25 (Nhận diện)).
- Một mã nguồn responsive phục vụ cả máy tính lẫn điện thoại.
- Các mô hình minh hoạ cách Dấu làm việc nằm ở trang "Trang web" của canvas, cạnh artboard trang tải về. Mỗi mục dưới đây dẫn tới mô hình của nó. Mọi ví dụ chữ trong mô hình lấy từ một test của engine. Hoạt ảnh trong mô hình là CSS dựng sẵn và chỉ hiện khung cuối khi người dùng bật giảm chuyển động (`prefers-reduced-motion`). Mỗi hoạt ảnh gõ phím mở bằng trạng thái trước phím đầu (ô trống hoặc từ đã gõ sẵn) rồi đi từng phím. Phím đang gõ sáng lên cùng lúc với chữ nó tạo ra. Ô chữ hiện đủ mọi bước mà test engine kiểm.

Các mục xếp theo thứ tự sau. Trang mở bằng một ý: Dấu thay chữ ngay tại chỗ bạn gõ, không gạch chân và không phím giả. Các mục giữa là bằng chứng cho ý đó. Trang khép bằng nút tải trước phần góp sức. Mã mục ghi trong ngoặc sau tên mục, giống nhau ở hai bản; app và tài liệu dẫn tới mục bằng mã này.

1. **Thanh điều hướng** có logo, các liên kết Tính năng, Bảng gõ, Hỏi đáp, GitHub (ẩn trên điện thoại) và nút chính.
2. **Hero:**
   - Một dòng chữ nhỏ chứa cụm "Bộ gõ tiếng Việt cho macOS" để máy tìm kiếm nhận ra trang. Trên điện thoại, dòng này chỉ có đúng cụm đó.
   - Tiêu đề là câu "Gõ tiếng Việt trên Mac, tự nhiên như vốn có." Trên máy tính, tiêu đề nằm trong hai đến ba dòng.
   - Phụ đề là câu "Dấu thay chữ ngay tại chỗ bạn gõ: không gạch chân, không phím xoá giả. Gõ Telex hay VNI như bạn vẫn quen." Câu này đúng với mặc định của D13 (Gạch chân là đường lui cuối cùng) và cách làm của N3 (Ít lời gọi vào ứng dụng đích).
   - Bên dưới phụ đề có nút chính, nút "Xem mã nguồn" và một dòng yêu cầu hệ thống. Dòng này ghi bản macOS tối thiểu cùng các bản đã kiểm theo D1 (Nền tảng), không hứa bản chưa kiểm.
   - Bên phải là hoạt ảnh phát lại chuỗi phím thành chữ có dấu. Hoạt ảnh gõ câu "tôi yêu tiếng Việt", xuống dòng rồi gõ "hoà bình". Cỡ chữ co theo bề rộng khung, nên mỗi dòng gõ ra không bị ngắt giữa chừng. Hoạt ảnh chỉ hiện phím vừa gõ, không hiện sẵn cả chuỗi. Từ "hoà" gõ dấu giữa chừng (`hofa`) theo mô hình [Gõ phím dấu ở đâu cũng được](canvas/ModelTonePlacement.png) (D28 (Đặt dấu tự do), D15 (Cài đặt mặc định)). Hoạt ảnh dựng sẵn bằng CSS, không phải engine chạy trên web. Khi người dùng bật giảm chuyển động (`prefers-reduced-motion`), hoạt ảnh đứng ở câu đã gõ xong.
3. **Vì sao có Dấu** (`#why`) so ba loại bộ gõ trên cùng bốn phím h, o, a, f, theo mô hình [Ba cách gõ “hoà”](canvas/ModelThreeWays.png) (N3, D13). Mục chỉ tả cách mỗi loại làm việc.
   - Bộ gõ có sẵn của macOS dùng gạch chân.
   - Bộ gõ giả lập phím xoá chữ cũ rồi gõ lại bằng phím giả. Dấu không đo các bộ gõ này, nên mục không đặt số đo nào cho chúng (N5).
   - Dấu thay đúng phần chữ cần đổi trong một lần. Chỉ Dấu có số đo khi máy bận, lấy từ lượt bài tải nặng mới nhất của D42 (Ngưỡng hiệu năng). Số này viết bằng lời người dùng hiểu: thời gian Dấu xử lý 99% số phím có đổi chữ, so với một lần màn hình vẽ lại, kèm chữ gõ ra có đúng không. Ngày, máy, bản dùng để đo và ngưỡng phát hành nằm ở một dòng chữ nhỏ. Bên cạnh là danh sách ứng dụng đã kiểm chứng gõ đúng; danh sách chỉ gồm ứng dụng không mang nhãn "Đề xuất" trong `docs/Compatibility.md`.
   - Mục không có tên API. Mô hình [Đường đi của một phím](canvas/ModelKeyFlow.png) thuộc trang M10, không thuộc trang này.
4. **Tính năng** (`#features`) gồm bốn thẻ. Mỗi thẻ đặt phần hoạt ảnh (ô gõ và phím) của mô hình tương ứng, không đặt tiêu đề hay đoạn dẫn của mô hình:
   - [Giữ nguyên từ nước ngoài](canvas/ModelForeignWords.png) (D4, D26).
   - [Thêm dấu cho từ đã gõ](canvas/ModelAddMarks.png) (D20, D32, D13). Thẻ nói rõ tính năng không áp ở ứng dụng đang bật gạch chân.
   - [Theo từng ứng dụng](canvas/ModelPerApp.png) (D5, D13, D43). Ứng dụng mang nhãn "Đề xuất" chỉ lấy từ `docs/Compatibility.md`.
   - [Như một phần của macOS](canvas/ModelPartOfMacOS.png) (D2, N1, N4).
5. **Bảng gõ Telex và VNI** (`#typing-table`) là một bảng thật (`<table>`). Cột "Tên" ẩn trên điện thoại. Cạnh bảng là ba ô gõ của mô hình [VNI: chữ số sau âm tiết thành dấu](canvas/ModelVNI.png) (D36, D26); mô hình này cũng dùng cho câu hỏi đáp về VNI.
6. **Quyền riêng tư** (`#privacy`) nằm trên nền Mực, theo mô hình [Những gì bạn gõ ở lại trên máy bạn](canvas/ModelPrivacy.png): hai phần chạy riêng của Dấu. Bộ gõ chạy trong sandbox, không có quyền mạng và bản phát hành không ghi gì theo từng phím; chỉ app Dấu kết nối mạng, để kiểm tra và tải bản cập nhật. Danh sách tương thích đi kèm app, không tải riêng (D7). Dưới hai phần đó có một dòng nói mã nguồn công khai trên GitHub theo GPLv3 (D6 (Phát hành)). Mục có thêm một dòng nói đúng cách trang đếm lượt xem: không cookie, không định danh người đọc, số liệu nằm ở Vercel, nơi đặt trang (D45). Nội dung giữ đúng D8 (Không telemetry) và N2 (Bộ gõ không có quyền mạng).
7. **Đo được** (`#measured`). Mục này chỉ hiện khi đã có số đo của bản đang cho tải về; trước đó trang ẩn cả mục, để trang không mở ra với một loạt ô trống. Câu dẫn nói đúng hai nhịp đo: test engine chạy trên mỗi commit, còn bài tải nặng chạy trước mỗi bản phát hành. Mỗi số ghi đúng thứ đã đo và ghi điều kiện đo ngay cạnh nó (N5).
   - Ô lớn duy nhất là số ứng dụng đã đo. Ô nói rõ danh sách gồm cả chỗ Dấu còn gõ sai và dẫn tới `docs/Compatibility.md`.
   - Bên dưới là một hàng nhỏ gồm ba số (trên điện thoại là danh sách ba dòng): số ca test engine; p99 thời gian bộ gõ xử lý một phím có thay chữ dưới tải nặng, kèm ngưỡng 20 ms, bản Debug, máy đo và ngày đo (D42); bộ nhớ (RSS) của tiến trình bộ gõ trong bài tải nặng, kèm ngưỡng 96 MB, bản đo, máy đo và ngày đo (D42). Số p99 không được gọi là độ trễ, vì nó không gồm thời gian của ứng dụng.
   - Một dòng nói bản nào vượt ngưỡng p99 hay bộ nhớ thì không được phát hành. Điều kiện này có bước tương ứng trong `docs/Releasing.md`. Mục không đặt tỷ lệ chữ đúng thành một số, vì D42 buộc chữ đúng ở mọi ô của bài tải nặng thì mới phát hành, nên tỷ lệ đó luôn trọn vẹn.
8. **Hỏi đáp** (`#faq`) có chín câu, mỗi câu là một khối `<details>`.
   - Chín câu hỏi về: Dấu có miễn phí không; Dấu có thu thập dữ liệu không; cần cấp quyền gì; Dấu khác bộ gõ có sẵn thế nào; chuyển từ bộ gõ khác sang ra sao; vì sao không có gõ tắt, viết hoa đầu câu hay chuyển mã; VNI gõ chữ số ra dấu và cách giữ chữ số bằng cách gõ đúp (D36 (VNI: chữ số thành dấu)); làm gì khi một ứng dụng không chọn được Dấu (D37 (Cài bộ gõ)); cách gỡ cài đặt.
   - Câu "Dấu khác bộ gõ có sẵn thế nào" trả lời bằng một câu dẫn lên mục 3, kèm danh sách ứng dụng đã kiểm chứng như ở mục 3.
9. **Tải về** (`#download`):
   - Mục này ghi phiên bản, ngày phát hành, dung lượng và yêu cầu hệ thống (bản macOS đã kiểm theo D1 (Nền tảng), không hứa bản chưa kiểm).
   - Khi bản đang cho tải là beta, dưới yêu cầu hệ thống có một dòng nói đó là bản beta nào. Dòng đó cũng nói khi có bản mới thì Dấu báo cho người dùng và hỏi trước khi cài, còn kênh Chính thức sẽ có sau (D7 (Cập nhật và loại bản dựng)). Số beta lấy lúc build từ tag trong đường dẫn tải của mục appcast mà nút "Tải về" trỏ tới, nên bản beta sau không cần sửa tay. Dòng chỉ nói "đầu tiên" khi số beta là 1 và ẩn khi bản đang cho tải là bản chính thức.
   - Mục có nút "Tải về (.dmg)" và nút "Lịch sử phiên bản". Nút "Lịch sử phiên bản" mở trang Releases của repo trên GitHub.
   - Lệnh Homebrew hiện khi `homebrewCask` bật, tức khi cask có thật trong tap; lệnh ghi ở D6 (Phát hành). Lệnh xuống dòng được và có nút "Sao chép".
   - Mục ghi mã SHA-256 của file tải về, cạnh cam kết "Bản tải về kiểm chứng được". Cam kết chỉ nói điều đúng với bản beta: GitHub Actions dựng từ mã công khai, ký bằng tài khoản Apple Developer miễn phí và chưa được Apple notarize, bản cập nhật qua Sparkle được kiểm bằng chữ ký EdDSA và người đọc đối chiếu SHA-256 với tệp đã tải. Cam kết không nhắc chứng thực nguồn gốc (artifact attestation), vì chưa làm (N5 (Chỉ hứa điều đã kiểm chứng)).
   - Một ô "Mở Dấu lần đầu" nằm dưới nút tải, trải hết bề ngang thẻ tải về, ghi ba bước Gatekeeper theo nhãn trong [`docs/research/ReleaseSigning.md`](research/ReleaseSigning.md), mục 3.2 và 3.3: trang Privacy & Security đã thấy bằng cả tiếng Anh và tiếng Việt, các hộp thoại đã thấy bằng tiếng Anh, còn chữ tiếng Việt của hộp thoại là giá trị tiếng Việt của chính macOS cho cùng các khoá. Ba bước trên trang dùng đúng lời của ghi chú bản phát hành (`scripts/release/release-notes-template.md`). Bản tiếng Việt ghi nhãn tiếng Việt kèm nhãn tiếng Anh trong ngoặc, bản tiếng Anh chỉ ghi nhãn tiếng Anh. Khi đã có cask, ô thêm một câu nói cài bằng Homebrew cũng qua ba bước đó (đã kiểm bằng một lượt `brew install` thật). Khi bản phát hành được notarize (D6), ô này và các câu "chưa được Apple notarize" phải bỏ hoặc sửa trong cùng lần chuyển; trang chưa có cờ dữ liệu cho việc đó.
   - Khi người đọc không dùng Mac, nút chính ở thanh điều hướng, hero và mục này đổi thành "Sao chép liên kết", kèm câu "Dấu chỉ chạy trên Mac. Mở lại trang này trên máy Mac để tải về." Trong mục này, câu đó lên đầu và "Tải về (.dmg)" thành nút phụ. Artboard điện thoại vẽ trạng thái này. Trang là trang tĩnh nên không gửi email.
10. **Góp sức** (`#contribute`):
   - Người đọc có thể góp công: báo lỗi, dùng thử bản mới khi có kênh Beta, góp mã nguồn, giới thiệu Dấu cho người khác. Các cách này nằm trên thẻ ủng hộ, để lời nhờ ủng hộ không đứng trước.
   - Thẻ ủng hộ (D39 (Ủng hộ dự án)) nói thẳng rằng Dấu do một người làm, tiền ủng hộ đến người đó như lời cảm ơn cho công sức và một phần dùng cho chi phí của Dấu. Thẻ nhắc lại rằng Dấu miễn phí trọn vẹn dù có ủng hộ hay không, và không dùng chữ "nhóm" hay "tổ chức".
   - Thẻ mục tiêu ghi tài khoản Apple Developer (99 USD/năm) và điều nó mang lại: bản được ký Developer ID và notarize nên mở ngay, không qua các bước Gatekeeper (D6 (Phát hành)). Thẻ chỉ ghi trạng thái "Đang gây quỹ", không có số tiền và không có thanh tiến độ. Trạng thái đọc từ `appleDeveloperAccount` trong `site/src/data/Distribution.json`; khi đã đủ, trường này đổi sang `funded` kèm ngày đăng ký và thẻ ghi "Đã đủ, đăng ký ngày …". Artboard chưa vẽ trạng thái đó.
   - Thẻ VietQR có bốn nút số tiền (20.000, 50.000, 100.000 và 200.000 ₫, không nút nào chọn sẵn), một ô nhập số tiền khác và một ô tên muốn hiện trong lời cảm ơn. Nút số tiền là `<button aria-pressed>`; bấm nút đang chọn thì bỏ chọn. Mã QR, dòng "Số tiền" và dòng "Nội dung chuyển khoản" đổi theo lựa chọn, và các dòng này nằm trong vùng `aria-live="polite"`. Chưa chọn gì thì mã là mã trơn và dòng "Số tiền" nhắc người đọc nhập số tiền trong ứng dụng ngân hàng.
   - Số tiền là số đồng nguyên. Ô nhập nhận cả "75.000" lẫn "75,000" vì dấu chấm, dấu phẩy và khoảng trắng đều là dấu ngăn cách và bị bỏ. Số 0, ô trống hoặc số quá 13 chữ số nghĩa là không có số tiền. Trang không đặt mức tối thiểu hay tối đa nào ngoài giới hạn của trường mã.
   - Tên người ủng hộ ghi vào nội dung chuyển khoản dạng chữ hoa không dấu, chỉ giữ chữ, số và dấu cách, tối đa 25 ký tự ("Nguyễn An" thành "NGUYEN AN"), vì ngân hàng chỉ nhận chữ không dấu. Nội dung chỉ có tên đó, không có tiền tố, vì D24 (Tên và định danh) không cho chữ "Dau" không dấu đứng trước người dùng. Người bảo trì tự khôi phục dấu khi thêm tên vào `Supporters.json`.
   - Mã QR dựng ngay trên trình duyệt bằng thư viện `uqr` (MIT, không phụ thuộc gói nào khác, nằm trong gói JS của trang), với mức sửa lỗi H. Khi người đọc chọn hay nhập, trang không gọi mạng. Mã vẽ theo kiểu mềm của artboard: chấm tròn, ba ô định vị là hình vuông bo góc, màu Mực trên nền trắng, vùng trống bốn ô, và biểu tượng ứng dụng ở giữa (`Resources/Brand/AppIcon.svg`) với một ô trống quanh nó; các ô nằm dưới biểu tượng không vẽ. Mã là SVG nhúng trong HTML, nên trang tạo trước (prerender) đã hiện sẵn mã trơn và trình duyệt tắt JavaScript vẫn quét được. Nút "Tải mã QR" cần JavaScript và lưu đúng mã đang hiện thành ảnh PNG rộng 1024 px, vẽ cùng một bố cục với SVG.
   - Nội dung mã theo hồ sơ VietQR của NAPAS trên chuẩn EMVCo Merchant-Presented Mode (bản 1.1, ngày 27/11/2020). Các trường lấy từ `vietQR` trong `Distribution.json` (mã ngân hàng 970415, số tài khoản, mã dịch vụ `QRIBFTTA`). Mã trơn tái hiện từng byte mã tĩnh ban đầu, gồm cả CRC `A676`; test `site/tests/VietQR.test.ts` giữ điều đó. Có số tiền hoặc nội dung thì điểm khởi tạo đổi từ `11` sang `12`, trường 54 ghi số tiền và trường 62 mục con 08 ghi nội dung. CRC là CRC-16/CCITT-FALSE tính trên cả chuỗi trước giá trị CRC, kể cả "6304".
   - Giới hạn độ dài lấy từ chuẩn: trường 54 tối đa 13 ký tự, trường 62 mục con 08 tối đa 25 ký tự, mỗi trường tối đa 99 ký tự. Trang của EMVCo mở được nhưng bản PDF của chuẩn phải qua biểu mẫu tải về, nên không đọc trực tiếp. Các giá trị trên đối chiếu với hai bản cài đặt mã nguồn mở: [`vietqr-generator`](https://github.com/trungthanh-tran/vietqr-generator/blob/main/CHANGELOG.md) (số tiền ≤ 13, nội dung ≤ 25, theo chuẩn NAPAS VietQR) và [`qris-lab`](https://github.com/YamamoJuan/qris-lab/blob/main/docs/EMVCO_REFERENCE.md) (trường 54 ≤ 13, trường 62 ≤ 99, mục con 08 ≤ 25, CRC-16/CCITT-FALSE với giá trị kiểm `29B1`). Test kiểm giá trị `29B1` và các giới hạn này.
   - Phần GitHub Sponsors ghi cùng một ý: khoản ủng hộ đến người làm Dấu, vì `codefastlabs` là tài khoản của chính người đó (D39).
   - Phần Cảm ơn liệt kê tên người ủng hộ, cùng danh sách với mục "Người ủng hộ" trong app và giải thích cách đồng ý được nêu tên (D39). Phần này chỉ nêu tên một người khi người đó đồng ý và không ghi số tiền. Khi chưa có người ủng hộ nào, trang ẩn phần tên và chỉ giữ câu cảm ơn cùng cách đồng ý.
   - Phần "Tiền ủng hộ đã dùng vào việc gì" là một bảng gồm ngày, khoản chi và số tiền. Bảng chỉ ghi khoản đã chi thật (D39, N5).
11. **Chân trang** nằm trên nền Than, có logo có viền và các liên kết tới mã nguồn, báo lỗi, lịch sử phiên bản, hướng dẫn gỡ và ủng hộ.

## Trang "Dấu khác các bộ gõ khác thế nào" (M10)

Trang này chưa có artboard. Mô hình [Đường đi của một phím](canvas/ModelKeyFlow.png) (N3, N2) thuộc trang này. Nội dung và nguồn nằm ở [`docs/Roadmap.md`](Roadmap.md), mục M10. Artboard phải có trước khi viết mã ([`Apps/Dau/CLAUDE.md`](../Apps/Dau/CLAUDE.md)).
