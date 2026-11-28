---
description: Điều phối trọn một mốc trong docs/internal/Roadmap.md bằng các subagent, có kiểm toán trước khi đóng mốc
argument-hint: <M0..M10>
disable-model-invocation: true
---
Lệnh này cho agent điều phối chạy trọn mốc **$ARGUMENTS**, theo mục "Điều phối" trong `CLAUDE.md`:

1. Đọc `docs/internal/Progress.md`, `docs/Decisions.md`, mục $ARGUMENTS trong `docs/internal/Roadmap.md`. Nếu mốc trước chưa ĐẠT thì dừng và báo.
2. Chia mốc thành việc nhỏ, ghi kế hoạch vào `docs/internal/Progress.md`, mỗi việc một dòng (việc nào chạy song song được); bước xong chuyển sang nhật ký của mốc (`docs/internal/history/LogM#.md`).
3. Việc nhỏ và vừa agent điều phối tự làm; việc lớn giao subagent phù hợp, việc độc lập thì giao song song. Giao từ 3 agent trở lên trong một lượt thì báo người bảo trì số agent và mức nặng. Mỗi lần giao: nêu rõ phạm vi, file được sửa, tiêu chí xong.
4. Sau mỗi kết quả: đọc 5 mục báo cáo, chạy lại lệnh kiểm chứng (đổi chuỗi giao diện thì thêm `scripts/check-l10n/check.sh`), đọc lại tài liệu đã sửa và grep chỗ dẫn tới thứ đã đổi, commit nếu xanh. Mâu thuẫn hoặc câu hỏi mở thì ghi một dòng vào mục "Việc mở" của `docs/internal/Progress.md`.
5. Gọi `auditor` một lần khi mốc xong, rà cả **nội dung** `docs/` và `scripts/` (mâu thuẫn giữa các file, giả thiết ghi như sự thật, nhật ký có kết luận đã bị bác mà chưa đánh dấu, đường dẫn và số mục có dẫn tới). CHƯA ĐẠT thì giao sửa các mục "chặn", rồi kiểm toán lại chỉ trên danh sách đó; mục "ghi chú" vào nhật ký của mốc.
6. Đóng mốc theo `docs/internal/Roadmap.md` mục "Tiêu chí đóng mốc": tóm tắt mốc ở đầu nhật ký của mốc, dọn các dòng của mốc khỏi `docs/internal/Progress.md`, cập nhật `docs/Overview.md`, tóm tắt cho người bảo trì, liệt kê việc người bảo trì cần làm. Chỉ chuyển mốc tiếp khi không còn việc chờ người bảo trì chặn đường.
