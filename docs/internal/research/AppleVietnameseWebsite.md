# Trang web tiếng Việt của Apple làm mẫu cho trang Dấu

Tài liệu này xét cách Apple dựng trang giới thiệu phần mềm trên apple.com/vn (bố cục, nhịp mục, chữ, hiệu ứng, phong cách) và cách nào hợp với trang web của Dấu. Người vẽ artboard cho trang và người duyệt artboard đọc tài liệu này trước khi lấy một cách làm của Apple làm lý do đổi trang.

Mỗi khẳng định ghi rõ nguồn: **đo** (đo trên trang của Apple, điều kiện ở mục 1), **macOS** (bảng chuỗi tiếng Việt của macOS trên máy), **repo** hoặc **suy luận**.

## Hiện trạng (05/12/2026)

**Kết luận.** Trang Dấu gần với Apple ở nhiều thứ đo được: thẻ bo góc 28 px, vùng nội dung rộng khoảng 1.120 px, nút dạng viên thuốc và thanh điều hướng dính ở mép trên. Trang Dấu lấy thêm bốn cách làm của Apple, xếp theo mức cần (mục 3):

1. **Nút tạm dừng cho hoạt ảnh lặp.** Tiêu chí 2.2.2 của WCAG (mức A) đòi có cách tạm dừng chuyển động tự chạy quá 5 giây. Hoạt ảnh gõ phím của trang Dấu lại lặp mãi. Apple đặt nút tạm dừng cạnh mọi băng trình chiếu tự chạy.
2. **Nội dung hiện dần khi cuộn tới.** Apple cho chữ và thẻ trồi lên 30 px khi chúng vào màn hình.
3. **Tiêu đề hai tông.** Apple viết vế đầu của tiêu đề bằng màu chữ chính, còn vế sau bằng màu xám.
4. **Khoảng đệm mục rộng hơn.** Apple đệm 144 px trên máy tính và 112 px trên điện thoại.

`Website.md` ghi cách trang Dấu làm từng ý theo artboard đã duyệt, gồm vị trí nút, thời gian hiện dần, màu vế sau và khoảng đệm. Những cách làm của Apple không hợp với Dấu nằm ở mục 4. Phần câu chữ nằm ở mục 5.

## 1. Nguồn và cách đo

Lần đo ngày 05/12/2026 đọc và đo ba trang trên apple.com/vn: trang macOS 27 (`/vn/os/macos/`), trang Các ứng dụng của Apple (`/vn/apps/`) và trang Quyền riêng tư (`/vn/privacy/`). Lần đo cũng đọc thêm chữ ở trang Mac (`/vn/mac/`). apple.com/vn không có trang riêng cho từng ứng dụng, vì `/vn/pages/` và `/vn/final-cut-pro/` đều chuyển về `/vn/apps/`. Vì vậy trang macOS 27 là mẫu gần nhất của một trang giới thiệu phần mềm.

Số đo lấy bằng `getComputedStyle` trong trình duyệt của app Claude, ở cửa sổ rộng 1.296 px và ở chế độ giả lập điện thoại 375 px. Chuỗi tiếng Việt của macOS 27.2.1, tổng cộng 2.148 chuỗi, đọc từ các bảng `.loctable` của ba app: Cài đặt hệ thống, Ghi chú và TextEdit. Tài liệu tả cách làm bằng lời của Dấu, không chép chữ hay hình của Apple.

## 2. Cách Apple dựng trang giới thiệu phần mềm

### 2.1. Bố cục và nhịp mục

- Trang macOS 27 có chín mục. Mục mở đầu cao khoảng 1.000 px, có tiêu đề căn giữa nằm trên ảnh thiết bị cỡ lớn và nền đen (đo).
- Các mục sau mở bằng một dòng nhãn nhỏ, tiêu đề lớn căn trái và một đoạn dẫn, rồi tới thẻ (đo).
- Các mục xen kẽ nền đen (`#000`, `#1D1D1F`) và nền xám rất nhạt (`#F5F5F7`) (đo).
- Khoảng đệm trên của mục là 144 px ở máy tính và 112 px ở điện thoại. Trang Các ứng dụng dùng 87–128 px (đo).
- Vùng nội dung rộng 1.134 px ở cửa sổ 1.296 px, còn dải thẻ tràn ra hai mép (đo).
- Chiều cao mục theo nội dung, không theo chiều cao màn hình. Mọi mục có `min-height: 0`. Các quy tắc CSS dùng đơn vị `vh` hay `dvh` chỉ nằm ở thanh điều hướng chung. Ở cửa sổ 1.440 px, chín mục của trang macOS 27 cao 739–1.213 px và giữ nguyên chiều cao đó khi màn hình cao 900 hay 1.300 px. Mục ngắn nhất của trang macOS 27 cao bằng 0,82 lần màn hình 900 px. Trang Các ứng dụng có mục chỉ cao 519 và 592 px (đo).

### 2.2. Chữ

- Phông là SF Pro Display cho chữ lớn và SF Pro Text cho chữ thường (đo).
- Tiêu đề mục cỡ 48/52 px, đậm 600, còn ở điện thoại cỡ 32 px. Câu nổi bật trong thẻ cỡ 28/32 px. Chữ thường cỡ 17 px, chữ chú thích cỡ 12 px (đo).
- Tiêu đề hai tông có vế đầu màu `#1D1D1F` và vế sau màu `#86868B`, cùng cỡ 48 px. Ví dụ là chữ "Liên lạc." in đậm rồi một câu xám tiếp theo (đo, trang Các ứng dụng).
- Trong thẻ, tên tính năng in đậm đứng đầu đoạn rồi chữ thường chạy tiếp ngay sau, không xuống dòng (đo).

### 2.3. Thẻ và điều khiển

- Thẻ và khung ảnh bo góc 28 px. Trang macOS 27 có 29 phần tử rộng hơn 250 px bo đúng góc này (đo).
- Thẻ xếp thành dải cuộn ngang và bắt dính từng thẻ (`scroll-snap`). Dải có hai nút tròn để sang thẻ trước và thẻ sau. Ở điện thoại, mép thẻ kế tiếp lộ ra bên phải để báo còn thẻ (đo).
- Nút lọc và nút chính có dạng viên thuốc (bo 980 px). Nút đang chọn có nền `#1D1D1F` và chữ trắng (đo).
- Thanh điều hướng phụ dính ở mép trên khi cuộn. Các mục trong thanh là nút viên thuốc (đo).

### 2.4. Hiệu ứng

- **Hiện dần khi cuộn tới:** nhãn, tiêu đề, đoạn dẫn và thẻ ở dưới màn hình có `opacity: 0` và dịch xuống 30 px, rồi trồi lên khi vào màn hình (đo). Trang không dùng `animation-timeline` mà chạy hiệu ứng bằng JS. Phép đo không thấy quy tắc CSS nào dùng thuộc tính này.
- **Băng trình chiếu tự chạy:** mục "có gì mới" dành một thẻ lớn cho mỗi điểm nổi bật. Băng tự chuyển thẻ, có dãy chấm cho biết đang ở thẻ nào và có một nút tạm dừng. Trang Các ứng dụng cũng có nút tạm dừng cho băng ở đầu trang (đo).
- Trang macOS 27 có 20 khối `@keyframes`, khoảng 100 quy tắc `transition` và một video (đo).

### 2.5. Chuyển động theo tay cuộn

Đo ngày 26/12/2026 bằng Chrome 159 headless, cửa sổ 1440 × 900 px, trên 11 trang của apple.com. Một "màn hình" là chiều cao cửa sổ.

| Trang và hiệu ứng | Số đo |
|---|---|
| macOS 27, iPhone 18 Pro: khối hiện dần | Trồi lên 30 px trong khoảng 0,7 giây, hiện dần trong khoảng 0,9 giây, đường cong `cubic-bezier(.455,.03,.515,.955)`. Các khối cách nhau 150 ms. Bắt đầu khi mép trên của khối tới khoảng 88% chiều cao cửa sổ. Chạy một lần. |
| AirPods Pro 3, iPhone 18 Pro, Vision Pro: cảnh ghim | Cảnh đứng yên trong 1,5, 1,2 và 0,67 màn hình. Hình trong cảnh đi theo tay cuộn, không trễ. |
| AirPods Pro 3: câu chú thích trong cảnh | Hiện trong 0,15 màn hình, giữ 0,3, mờ trong 0,15. |
| Điện thoại (390 × 844 px) | AirPods Pro và iPhone 18 Pro giữ nguyên chiều dài cảnh ghim. Khối hiện dần giữ nguyên khoảng cách và thời lượng. |
| Giảm chuyển động | AirPods Pro và iPhone 18 Pro bỏ cảnh ghim. Ở trang macOS, mọi khối ở trạng thái cuối ngay từ đầu. |

Không trang nào trong số đó dùng `animation-timeline`; Apple chạy các cảnh này bằng JS. Trang Dấu dùng cùng khoảng cách, thời lượng và một cảnh ghim dài 1,3 màn hình, nhưng bằng CSS, vì hình của Dấu là chữ và phím chứ không phải video ([`WebsiteStack.md`](WebsiteStack.md) mục 6). Các khối của Dấu cách nhau 80 ms thay vì 150 ms, để thẻ thứ tư trong hàng không phải chờ gần nửa giây.

## 3. Bốn cách làm trang Dấu lấy từ Apple

Mục này ghi vì sao trang Dấu lấy từng cách làm và các ràng buộc khi làm. Cách làm cụ thể nằm ở `Website.md`.

### 3.1. Nút tạm dừng cho hoạt ảnh lặp

- **Lý do:** các hình minh hoạ gõ phím chạy bằng CSS và lặp mãi (`step-end infinite` trong `site/src/models/Frames.tsx`). Vì hoạt ảnh lặp không dừng, chuyển động kéo dài quá 5 giây dù một vòng ngắn hay dài. Trang còn có nhiều hình chạy cùng lúc (repo).
- **Chuẩn:** tiêu chí 2.2.2 (Tạm dừng, dừng, ẩn) của WCAG 2.2, mức A, đòi có cách để người đọc tạm dừng thông tin chuyển động tự chạy quá 5 giây và chạy song song với nội dung khác. Cài đặt giảm chuyển động của hệ thống không thay cho cách đó, vì người đọc phải đổi cả máy. Ý này là suy luận từ tiêu chí, chưa có bên thứ ba kiểm.
- **Cách của Apple:** Apple đặt một nút tròn nhỏ cạnh băng trình chiếu. Nút này đổi giữa tạm dừng và phát.
- **Ràng buộc của Dấu:** khi tạm dừng, hình đứng ở khung cuối, giống khi bật giảm chuyển động. Hoạt ảnh của trang chỉ dùng CSS nhưng vẫn tạm dừng được bằng một lớp hay một thuộc tính trên phần tử gốc. Nút cần nhãn trợ năng và vùng bấm 44 px.

### 3.2. Nội dung hiện dần khi cuộn tới

- **Lợi:** trang có nhịp. Mắt người đọc đi theo từng mục khi cuộn.
- **Ràng buộc của Dấu:** trang là HTML tĩnh đạt 100 điểm Lighthouse (`WebsiteStack.md`). Hiệu ứng không được làm ẩn nội dung khi JS chưa chạy, không áp cho hero (phần tử lớn nhất trên màn hình đầu), tắt khi bật giảm chuyển động và chỉ dùng `transform` với `opacity` để không xô bố cục.
- **Cách làm:** trang dùng `IntersectionObserver` với lớp CSS chỉ gắn khi JS đã chạy (`site/src/components/reveal.ts`). Cách dùng CSS `animation-timeline: view()` không cần JS, nhưng khối sẽ lùi lại khi người đọc cuộn ngược, nên trang chỉ dùng nó cho cảnh ghim của mục Cách hoạt động.
- **Rủi ro:** trang Dấu đã có nhiều hoạt ảnh gõ phím, nên thêm chuyển động khi cuộn có thể làm trang rối (suy luận).

### 3.3. Tiêu đề hai tông

- **Lợi:** một tiêu đề nói được hai ý mà không thêm dòng phụ.
- **Ràng buộc của Dấu:** màu vế sau phải đạt tương phản 3:1 trên nền Giấy, vì đó là chữ lớn (D45 (Trang web)). Trang dùng màu Tro `#6E6E73` trong `Brand.md`, đạt 4,5:1. Mỗi mục có cần vế thứ hai không là câu hỏi về chữ, không chỉ về màu.

### 3.4. Khoảng đệm mục rộng hơn

- **Lý do:** nếu đệm 96 px trên và dưới ở mọi cỡ màn hình thì mục của trang Dấu hẹp hơn mục của Apple.
- **Ràng buộc của Dấu:** trang có chín mục, nên mỗi 32 px thêm là khoảng 600 px chiều dài trang (suy luận). Trang lấy đúng mức của Apple, 112 px ở điện thoại và 144 px ở máy tính (`Website.md`).

## 4. Cách làm của Apple không hợp với Dấu

- **Mục nền đen xen kẽ:** nền của Dấu là Giấy và màu nhấn là Mực (D25 (Nhận diện)). Trang Dấu chỉ có giao diện sáng như trang của Apple (D45), nhưng mục nền đen không thuộc bảng màu của Dấu.
- **Ảnh thiết bị cỡ lớn, video và ảnh chụp ứng dụng:** trang Dấu không dùng ảnh chụp app mà vẽ hình minh hoạ bằng HTML, CSS và SVG (`Website.md`).
- **Dải thẻ cuộn ngang:** dải giấu phần lớn thẻ ngoài màn hình và cần JS cho nút trước, sau. Mục Tính năng có bốn thẻ nên dùng lưới hai cột. Ở mục Bắt đầu và mục Cài đặt, mỗi trang là một cửa sổ app lớn, nên hai mục này dùng dải vuốt ngang ([`docs/internal/Website.md`](../Website.md)).
- **Phông SF Pro:** giấy phép của Apple chỉ cho dùng SF Pro để làm mockup giao diện (`Brand.md`, mục "Chữ"). Trang Dấu dùng Be Vietnam Pro.
- **Logo và nhận diện của Apple:** nút tải không dùng logo Apple (`Website.md`). Trang Dấu học cách dựng, không chép hình hay chữ.

## 5. Câu chữ

Câu chữ của apple.com/vn không nên làm mẫu cho trang Dấu:

- **Tên giao diện của macOS lấy từ macOS, không lấy từ apple.com/vn.** Trang web của Apple viết hoa mọi chữ trong tên tính năng ("Cài Đặt Hệ Thống"), còn macOS 27 hiện "Cài đặt hệ thống" (macOS). D38 (Chữ trên giao diện) buộc tên khớp với thứ người dùng thấy trên máy, nên trang Dấu đang viết đúng.
- **Kiểu đặt dấu thanh:** trong 2.148 chuỗi tiếng Việt của macOS, "xóa" có 163 lần, "khóa" 77 lần, "tùy" 37 lần, còn "xoá", "khoá", "tuỳ" không có lần nào. Riêng vần "oà" thì ngược lại, vì "hoà" có 12 lần còn "hòa" không có lần nào (macOS). Dấu viết kiểu mới và giữ kiểu đó. Kiểu này khớp mặc định của D15 (Cài đặt mặc định). Nhãn của macOS có các vần này thì chép đúng từng chữ như macOS hiện.
- **Văn dịch và lời hứa:** câu của Apple thường mở bằng "Và" hoặc "Giờ đây". Trang cũng hay dùng "đến từ" và có nhiều câu bị động. D44 (Văn xuôi tiếng Việt) bảo sửa các lối này. Trang cũng có nhiều câu khẳng định tuyệt đối và một bảng so Safari với Chrome. Hai điều này trái N5 (Chỉ hứa điều đã kiểm chứng) và trái quy tắc không gọi tên sản phẩm khác của `Website.md`.
- **Điều đáng học:** Apple đặt một dòng điều kiện ngắn ngay dưới lời hứa, chẳng hạn dòng ghi tính năng chỉ có bằng tiếng Anh. Mục "Gõ thử" của trang Dấu đã làm vậy.
