---
paths:
  - "**/*.swift"
  - "**/*.sh"
  - "**/*.{ts,tsx,js,mjs,css}"
  - "**/*.{yml,yaml,xcconfig}"
---
# Mã tự nói và comment

Trang này là luật cho agent và người góp mã khi viết hay sửa mã và comment. Các quy ước mã khác nằm ở [`CLAUDE.md`](../../CLAUDE.md) gốc, mục "Quy ước mã nguồn".

- **Mã tự nói trước, comment sau.** Trước khi viết comment, đưa ý vào mã. Tên nói điều nó giữ hay làm, kèm đơn vị khi có. Một khái niệm có kiểu riêng thay vì nhiều `Int?` cùng một đoạn giải thích. Comment chia đoạn trong hàm được thay bằng hàm con có tên. Ví dụ hành vi nằm trong test có tên tả hành vi đó, không nằm trong comment. Comment chỉ giữ điều mã không nói được: ràng buộc từ bên ngoài (macOS hay một app làm cách hiển nhiên sai), lý do của một lựa chọn không hiển nhiên, số D/N.
  - Comment tài liệu (`///`) mở bằng một câu tóm tắt. Đoạn sau chỉ thêm khi người gọi cần nó để dùng đúng.
  - Không chép số đo, bảng ca theo từng app hay diễn giải nghiên cứu vào comment; dẫn mục tài liệu thay vào đó. Tên app chỉ nêu khi chính app đó là ràng buộc, một ví dụ là đủ.
  - Comment dài hơn đoạn mã nó tả là dấu hiệu mã cần đặt tên hay tách lại, không phải dấu hiệu cần thêm comment.
- **Comment tả mã đang có và vì sao, không kể lịch sử.** Phép thử: người lần đầu đọc file, không có lịch sử commit, có hiểu mã tốt hơn nhờ comment không.
  - Không viết bản trước làm gì ("used to", "as before", "old behaviour", "after the fix"); diễn biến ở commit message. Bản trước sai thế nào thì viết thành hệ quả ở hiện tại ("otherwise …").
  - Không mang ngữ cảnh của phiên làm việc: ngày, tên lượt đo, mốc (M#, "step 2"), mã commit, đường dẫn `build/`, "canvas version N", ý kiến của người bảo trì. Số đo cần nguồn thì dẫn mục tài liệu và ghi phiên bản macOS hay app; ca thật minh hoạ thì giữ một ví dụ chữ.
  - Một lý do ghi một chỗ, ở kiểu hay hàm chủ của nó; nơi khác dẫn tên. Không chép tài liệu vào comment, không ghi "unit tested in …".
  - Không bao biện ("on purpose", "safe because"): ràng buộc thật viết thành câu khẳng định. Dẫn quyết định bằng số D/N; lựa chọn cấp mã chỉ giữ một câu về ràng buộc khiến cách khác không dùng được.
  - Nhãn giao diện trích bằng khoá tiếng Anh của String Catalog, như trong mã.
- **Sửa mã thì viết lại comment theo hiện trạng.** Khi sửa một hàm hay một kiểu, đọc lại comment của nó và viết lại cho đúng mã sau khi sửa, không thêm câu vào cuối comment cũ. Comment dài thêm sau mỗi lần sửa là dấu hiệu cần tách hàm hay đặt một kiểu riêng.
- **Kiểm trước khi commit.** `scripts/check-comments/check.sh` kiểm comment trong diff đang stage. Script chặn những lỗi kiểm được bằng máy: ngày có năm, mã commit, đường dẫn tới một lượt chạy trong `build/`, số mốc (M#) và cụm từ kể lịch sử. Script cảnh báo, kèm vị trí, những chỗ cần đọc lại: comment dài, câu comment trùng với câu đã có ở chỗ khác và diff có tỉ lệ comment cao.
