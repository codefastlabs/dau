# Figma nhận chữ của bộ gõ thế nào

Trang này giải thích vì sao thay tại chỗ hỏng trên vùng thiết kế của Figma và ghi các cách gửi chữ đã thử. Người góp mã đọc trước khi đổi cách Dấu gõ vào Figma. Số đo theo ô nằm ở [`Compatibility.md`](../Compatibility.md) mục 5.15.

## Hiện trạng (25/12/2026)

- **Lỗi nằm ở phía Figma.** Trang nhận đúng vùng cần thay và ô ẩn nhận phím thay đúng, nhưng phần vẽ lên vùng thiết kế không xoá chữ cũ (mục 1). Lỗi này tạo lại được bằng lệnh của trình duyệt, không cần bộ gõ (mục 2).
- **Chưa có cách gửi nào để Dấu thay đúng hai ký tự ở đó.** Ba cách đã thử đều sai (mục 3).
- **Gạch chân gõ đúng** trên vùng thiết kế, nên Figma mang nhãn "Đề xuất" (D13 (Gạch chân là đường lui cuối cùng)).

Các phép đo dưới đây chạy ngày 25/12/2026 trên máy M1 Pro, macOS 27.3.1, bản web của Figma trong Chrome 159.0.8154.113, 120 ms giữa hai phím, mỗi ca một lượt. Bản web có cùng lỗi với app Figma 126.13.7. Mã trang của Figma chưa đọc, nên các luật dưới đây rút ra từ quan sát.

## 1. Trang nhận được gì

Lớp chữ trên vùng thiết kế nhận phím qua một `div` ẩn `contenteditable`, rộng 1 px, không dùng EditContext. Bảng dưới là lúc phím "w" đổi "troi" thành "trơi", ghi từ sự kiện của trang:

| Nơi | Trước | Sau |
|---|---|---|
| `beforeinput` | `insertText`, chữ "ơi", vùng thay phủ "oi" | |
| Ô ẩn | "Hôm troi" | "Hôm trơi" (đúng) |
| Vùng thiết kế | "Hôm troi" | "Hôm troiơi" (sai) |

- Dấu hỏi vị trí thì Chrome trả lời theo ô ẩn. Ô ẩn thay đúng nên câu trả lời giống hệt ở một ô nhập thường, và Dấu không biết vùng thiết kế đã sai.
- Khi tạo lớp chữ mới, ô ẩn vẫn giữ chữ của lớp trước, nằm sau con trỏ. Chữ đọc được ở ô ẩn vì vậy có thể không phải chữ của lớp đang gõ.

## 2. Tạo lại lỗi không cần bộ gõ

Gõ "troi" bằng bố cục U.S. vào một lớp chữ, chọn hai ký tự cuối trong ô ẩn bằng `Selection.setBaseAndExtent`, rồi gọi `document.execCommand("insertText", false, "ơi")`. Ô ẩn thành "trơi", còn vùng thiết kế hiện "troiơi" (1/1).

## 3. Các cách gửi đã thử

Các cách này chạy trên bản thử của Dấu, gõ "Hoom nay troiwf ddepj quas "; cách cuối gõ thêm "hoc ⌫j " và ra "hocọc". Mã thử không giữ lại. Ở hai cách giữa, vị trí con trỏ lệch sau lần thay hỏng nên phím "f" đi nguyên.

| Cách gửi khi thay "oi" bằng "ơi" | Trang nhận được | Vùng thiết kế |
|---|---|---|
| Một `insertText` có vùng thay (cách của Dấu) | "ơi" thay "oi" | "troiơiời đepẹp" |
| `setMarkedText` có vùng thay rồi `insertText` ngay trong cùng phím | "ơi" chèn tại con trỏ, không có vùng thay và không có sự kiện soạn chữ | "troiơif đepẹp" |
| `insertText` rỗng cho từng ký tự cuối, rồi thay ký tự còn lại bằng "ơi" | chỉ có "ơi" thay "o"; lần xoá bằng chuỗi rỗng không tới trang | "troiơif đepẹp" |
| "ơ" thay "oi", rồi chèn "i" | "ơ" thay "oi", rồi "i" | "troơiời đepẹp" |

- Khi chữ gửi vào dài hai ký tự, Figma không xoá gì, kể cả khi vùng thay chỉ có một ký tự. Suy luận từ đó, chưa gõ: hai dấu cách liền nhau (D47 (Hai dấu cách thành dấu chấm)) ra "xong . " thay vì "xong. ". Kiểm bằng cách gõ "xong" và hai dấu cách trên vùng thiết kế khi thay tại chỗ.
- Khi chữ gửi vào dài một ký tự và vùng thay cũng một ký tự, Figma thay đúng ("ô", "đ", "á").
- Khi chữ gửi vào dài một ký tự mà vùng thay có hai ký tự, Figma xoá một ký tự ở một lần ("ơ") và không xoá gì ở ba lần ("ờ", "ẹ", "ọ"). Chưa rõ vì sao.
