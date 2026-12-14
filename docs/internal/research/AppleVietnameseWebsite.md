# Trang web tiếng Việt của Apple làm mẫu cho trang Dấu

Tài liệu này xét cách Apple dựng trang giới thiệu phần mềm trên apple.com/vn (bố cục, nhịp mục, chữ, hiệu ứng, phong cách) và cách nào hợp với trang web của Dấu. Người vẽ artboard cho trang và người duyệt artboard đọc trước khi lấy một cách làm của Apple làm lý do đổi trang.

Mỗi khẳng định ghi rõ nguồn: **đo** (đo trên trang của Apple, điều kiện ở mục 1), **macOS** (bảng chuỗi tiếng Việt của macOS trên máy), **repo** hoặc **suy luận**.

## Hiện trạng (05/12/2026)

**Kết luận.** Trang Dấu đã gần với Apple ở nhiều thứ đo được: thẻ bo góc 28 px, vùng nội dung rộng khoảng 1.120 px, nút dạng viên thuốc, thanh điều hướng dính ở mép trên. Có bốn cách làm của Apple đáng đem vào trang Dấu, xếp theo mức cần (mục 3):

1. **Nút tạm dừng cho hoạt ảnh lặp.** Hoạt ảnh gõ phím của trang Dấu lặp mãi và trang không có nút dừng. Tiêu chí 2.2.2 của WCAG (mức A) đòi một cách tạm dừng cho chuyển động tự chạy quá 5 giây. Apple đặt nút tạm dừng cạnh mọi băng trình chiếu tự chạy.
2. **Nội dung hiện dần khi cuộn tới.** Apple cho chữ và thẻ trồi lên 30 px khi chúng vào màn hình.
3. **Tiêu đề hai tông.** Apple viết vế đầu của tiêu đề bằng màu chữ chính, vế sau bằng màu xám.
4. **Khoảng đệm mục rộng hơn.** Apple đệm 144 px trên máy tính và 112 px trên điện thoại; trang Dấu đệm 96 px.

Trang Dấu đã làm cả bốn ý, theo artboard đã duyệt. Cách làm cụ thể (vị trí nút, thời gian hiện dần, màu vế sau) ghi ở `Website.md`. Những cách làm của Apple không hợp với Dấu nằm ở mục 4, câu chữ ở mục 5.

## 1. Nguồn và cách đo

Ngày 05/12/2026, đọc và đo ba trang trên apple.com/vn: trang macOS 27 (`/vn/os/macos/`), trang Các ứng dụng của Apple (`/vn/apps/`) và trang Quyền riêng tư (`/vn/privacy/`); đọc chữ thêm ở trang Mac (`/vn/mac/`). apple.com/vn không có trang riêng cho từng ứng dụng: `/vn/pages/` và `/vn/final-cut-pro/` chuyển về `/vn/apps/`, nên trang macOS 27 là mẫu gần nhất của một trang giới thiệu phần mềm.

Số đo lấy bằng `getComputedStyle` trong trình duyệt của app Claude, cửa sổ rộng 1.296 px và giả lập điện thoại 375 px. Chuỗi tiếng Việt của macOS 27.2.1 đọc từ các bảng `.loctable` của ba app: Cài đặt hệ thống, Ghi chú và TextEdit (2.148 chuỗi). Tài liệu tả cách làm bằng lời của Dấu, không chép chữ hay hình của Apple.

## 2. Cách Apple dựng trang giới thiệu phần mềm

### 2.1. Bố cục và nhịp mục

- Trang macOS 27 có chín mục. Mục mở đầu cao khoảng 1.000 px: tiêu đề căn giữa nằm trên ảnh thiết bị cỡ lớn, nền đen (đo).
- Các mục sau mở bằng một dòng nhãn nhỏ, tiêu đề lớn căn trái và một đoạn dẫn, rồi tới thẻ (đo).
- Mục xen kẽ nền đen (`#000`, `#1D1D1F`) và nền xám rất nhạt (`#F5F5F7`) (đo).
- Khoảng đệm trên của mục là 144 px ở máy tính và 112 px ở điện thoại. Trang Các ứng dụng dùng 87–128 px (đo).
- Vùng nội dung rộng 1.134 px ở cửa sổ 1.296 px; dải thẻ thì tràn ra hai mép (đo).
- Chiều cao mục theo nội dung, không theo chiều cao màn hình. Mọi mục có `min-height: 0`, và các quy tắc CSS dùng đơn vị `vh` hay `dvh` chỉ nằm ở thanh điều hướng chung. Ở cửa sổ 1.440 px, chín mục của trang macOS 27 cao 739–1.213 px, giữ nguyên khi màn hình cao 900 hay 1.300 px. Mục ngắn nhất của trang macOS 27 bằng 0,82 lần màn hình 900 px; trang Các ứng dụng có mục chỉ cao 519 và 592 px (đo).

### 2.2. Chữ

- Phông là SF Pro Display cho chữ lớn và SF Pro Text cho chữ thường (đo).
- Tiêu đề mục 48/52 px, đậm 600, ở điện thoại 32 px. Câu nổi bật trong thẻ 28/32 px. Chữ thường 17 px. Chữ chú thích 12 px (đo).
- Tiêu đề hai tông: vế đầu màu `#1D1D1F`, vế sau màu `#86868B`, cùng cỡ 48 px, như kiểu "Liên lạc." đậm rồi một câu xám tiếp theo (đo, trang Các ứng dụng).
- Trong thẻ, tên tính năng in đậm đứng đầu đoạn rồi chữ thường chạy tiếp ngay sau, không xuống dòng (đo).

### 2.3. Thẻ và điều khiển

- Thẻ và khung ảnh bo góc 28 px; trang macOS 27 có 29 phần tử rộng hơn 250 px bo đúng góc này (đo).
- Thẻ xếp thành dải cuộn ngang, bắt dính từng thẻ (`scroll-snap`), có hai nút tròn trước và sau. Ở điện thoại, mép thẻ kế tiếp lộ ra bên phải để báo còn thẻ (đo).
- Nút lọc và nút chính dạng viên thuốc (bo 980 px); nút đang chọn nền `#1D1D1F`, chữ trắng (đo).
- Thanh điều hướng phụ dính ở mép trên khi cuộn, các mục là nút viên thuốc (đo).

### 2.4. Hiệu ứng

- **Hiện dần khi cuộn tới:** nhãn, tiêu đề, đoạn dẫn và thẻ ở dưới màn hình có `opacity: 0` và dịch xuống 30 px, rồi trồi lên khi vào màn hình (đo). Trang không dùng `animation-timeline`; hiệu ứng chạy bằng JS (đo: không có quy tắc CSS nào dùng thuộc tính này).
- **Băng trình chiếu tự chạy:** mục "có gì mới" là một thẻ lớn cho mỗi điểm nổi bật, tự chuyển, có dãy chấm cho biết đang ở thẻ nào và một nút tạm dừng. Trang Các ứng dụng cũng có nút tạm dừng cho băng ở đầu trang (đo).
- Trang macOS 27 có 20 khối `@keyframes`, khoảng 100 quy tắc `transition` và một video (đo).
- Apple xử lý giảm chuyển động (`prefers-reduced-motion`) thế nào thì chưa đo. Các bảng CSS đọc được không có quy tắc nào cho giảm chuyển động, nên phần đó có thể nằm trong JS (suy luận).

## 3. Đề xuất cho trang Dấu

### 3.1. Nút tạm dừng cho hoạt ảnh lặp (đã làm)

- **Hiện trạng của Dấu:** các hình minh hoạ gõ phím chạy bằng CSS và lặp mãi (`step-end infinite` trong `site/src/models/Frames.tsx`). Vì hoạt ảnh lặp không dừng, chuyển động kéo dài quá 5 giây dù một vòng ngắn hay dài. Trang có nhiều hình chạy cùng lúc và không có nút dừng. Người bật giảm chuyển động trong macOS chỉ thấy khung cuối (repo).
- **Chuẩn:** tiêu chí 2.2.2 (Tạm dừng, dừng, ẩn) của WCAG 2.2, mức A, đòi một cách cho người đọc tạm dừng thông tin chuyển động tự chạy quá 5 giây và chạy song song với nội dung khác. Cài đặt giảm chuyển động của hệ thống không thay cho cách đó, vì người đọc phải đổi cả máy (suy luận từ tiêu chí; chưa có bên thứ ba kiểm).
- **Cách của Apple:** một nút tròn nhỏ cạnh băng trình chiếu, đổi giữa tạm dừng và phát.
- **Cách cho Dấu:** một nút tạm dừng chung cho mọi hoạt ảnh của trang, hoặc một nút cho mỗi hình. Khi tạm dừng, hình đứng ở khung cuối, giống khi bật giảm chuyển động. Trang CSS-only vẫn làm được bằng `animation-play-state` gắn vào một lớp trên phần tử gốc. Nút cần nhãn trợ năng và vùng bấm 44 px. Chọn một nút chung hay mỗi hình một nút là việc của artboard.

### 3.2. Nội dung hiện dần khi cuộn tới (đã làm)

- **Lợi:** trang có nhịp, mắt theo từng mục khi cuộn.
- **Ràng buộc của Dấu:** trang là HTML tĩnh đạt 100 điểm Lighthouse (`WebsiteStack.md`). Hiệu ứng không được làm ẩn nội dung khi JS chưa chạy, không áp cho hero (phần tử lớn nhất trên màn hình đầu), tắt khi bật giảm chuyển động và chỉ dùng `transform` với `opacity` để không xô bố cục.
- **Cách làm:** CSS `animation-timeline: view()` không cần JS và trình duyệt không hỗ trợ thì nội dung hiện ngay. Trình duyệt nào hỗ trợ thì cần kiểm trước khi chọn (chưa kiểm). Cách thứ hai là `IntersectionObserver` với lớp CSS chỉ gắn khi JS đã chạy.
- **Rủi ro:** trang Dấu đã có nhiều hoạt ảnh gõ phím; thêm chuyển động khi cuộn có thể làm trang rối (suy luận).

### 3.3. Tiêu đề hai tông (đã làm)

- **Lợi:** một tiêu đề nói được hai ý mà không thêm dòng phụ.
- **Ràng buộc của Dấu:** màu vế sau phải đạt tương phản 3:1 trên nền Giấy, vì đó là chữ lớn (D45 (Trang web)). Trang dùng màu Tro `#6E6E73` trong `Brand.md`, đạt 4,5:1. Tiêu đề hiện tại của các mục có cần vế thứ hai không là câu hỏi về chữ, không chỉ về màu.

### 3.4. Khoảng đệm mục rộng hơn (đã làm)

- **Hiện trạng của Dấu:** phần lớn mục đệm 96 px trên và dưới ở mọi cỡ màn hình (repo).
- **Đề xuất:** thử 128–144 px ở máy tính và giữ 96–112 px ở điện thoại trên artboard, rồi xem trang có thoáng hơn mà không quá dài. Trang Dấu có chín mục, nên mỗi 32 px thêm là khoảng 600 px chiều dài trang (suy luận).

## 4. Cách làm của Apple không hợp với Dấu

- **Mục nền đen xen kẽ:** nền của Dấu là Giấy và màu nhấn là Mực (D25 (Nhận diện)). Trang Dấu chỉ có giao diện sáng như trang của Apple (D45), nhưng mục nền đen không thuộc bảng màu của Dấu.
- **Ảnh thiết bị cỡ lớn, video, ảnh chụp ứng dụng:** trang Dấu không dùng ảnh chụp app mà vẽ hình minh hoạ bằng HTML, CSS và SVG (`Website.md`).
- **Dải thẻ cuộn ngang:** dải giấu phần lớn thẻ ngoài màn hình và cần JS cho nút trước, sau. Mục Một ngày cùng Dấu có bốn thẻ nên dùng lưới hai cột; mục Ứng dụng Dấu và Bắt đầu, mỗi trang là một cửa sổ app lớn, dùng dải vuốt ngang ([`docs/internal/Website.md`](../Website.md)).
- **Phông SF Pro:** giấy phép của Apple chỉ cho dùng SF Pro để làm mockup giao diện (`Brand.md`, mục "Chữ"). Trang Dấu dùng Be Vietnam Pro.
- **Logo và nhận diện của Apple:** nút tải không dùng logo Apple (`Website.md`). Trang Dấu học cách dựng, không chép hình hay chữ.

## 5. Câu chữ

Câu chữ của apple.com/vn không nên làm mẫu cho trang Dấu:

- **Tên giao diện của macOS lấy từ macOS, không lấy từ apple.com/vn.** Trang web của Apple viết hoa mọi chữ trong tên tính năng ("Cài Đặt Hệ Thống"), còn macOS 27 hiện "Cài đặt hệ thống" (macOS). D38 (Chữ trên giao diện) buộc tên khớp với thứ người dùng thấy trên máy, nên trang Dấu đang viết đúng.
- **Kiểu đặt dấu thanh:** trong 2.148 chuỗi tiếng Việt của macOS, "xóa" có 163 lần, "khóa" 77 lần, "tùy" 37 lần, còn "xoá", "khoá", "tuỳ" không có lần nào. Riêng vần "oà" thì ngược lại: "hoà" có 12 lần, "hòa" không có lần nào (macOS). Dấu viết kiểu mới, khớp mặc định của D15 (Cài đặt mặc định), và giữ kiểu đó. Nhãn của macOS có các vần này thì chép đúng từng chữ như macOS hiện.
- **Văn dịch và lời hứa:** câu của Apple hay mở bằng "Và", "Giờ đây", có "đến từ" và nhiều câu bị động, là các lối D44 (Văn xuôi tiếng Việt) bảo sửa. Trang cũng có nhiều câu khẳng định tuyệt đối và một bảng so Safari với Chrome, trái N5 (Chỉ hứa điều đã kiểm chứng) và quy tắc không gọi tên sản phẩm khác của `Website.md`.
- **Điều đáng học:** Apple đặt một dòng điều kiện ngắn ngay dưới lời hứa, chẳng hạn tính năng chỉ có bằng tiếng Anh. Mục "Đo được" và ô "Dấu khi máy đang bận" của trang Dấu đã làm vậy.
