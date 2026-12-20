---
paths:
  - "docs/**"
  - "README.md"
  - "CONTRIBUTING.md"
  - ".claude/**"
---
# Viết tài liệu

Trang này là luật viết cho mọi tài liệu của repo (`docs/`, README và CONTRIBUTING ở gốc, `.claude/`), dành cho agent và người góp mã khi viết hay sửa tài liệu. Hai luật áp cho mọi thay đổi nằm ở [`CLAUDE.md`](../CLAUDE.md) gốc, mục "Viết tài liệu". Luật thứ nhất là đổi mã thì sửa tài liệu trong cùng commit, luật thứ hai là tự soát trước khi commit. Mỗi sự kiện ghi ở đâu thì xem mục "Nguồn chuẩn" cũng ở file gốc đó. Văn bản trong `.claude/` viết bằng tiếng Anh theo D44 (Văn xuôi tiếng Việt), nên các luật về văn tiếng Việt ở trang này không áp cho chúng.

Tài liệu mục nhanh hơn mã, vì không có test nào đỏ khi nó sai. Các luật dưới đây giữ cho nó ít, đúng và theo kịp mã.

- **Mỗi trang viết cho một người đọc có thật.** Repo công khai, nên mọi file là bộ mặt của Dấu. Người đọc là một trong bốn nhóm: người dùng Dấu, người góp mã, người bảo trì, hoặc agent làm việc trên repo (`CLAUDE.md`, `.claude/`). Mỗi trang mở đầu bằng một, hai câu nói trang là gì và ai đọc nó khi nào. Câu nào người đọc đó không cần thì bỏ hoặc chuyển tới trang của người cần.
- **Hai lớp tài liệu.** Lớp cho người dùng và người mới tới gồm `README.md`, [`docs/Overview.md`](Overview.md) và mục lục của [`docs/Decisions.md`](Decisions.md). `Overview.md` vừa một màn hình, ghi Dấu là gì, đang ở đâu, tiếp theo là gì và các quyết định chính, mỗi quyết định một dòng kèm liên kết. Chi tiết cho người phát triển Dấu (quy trình, số đo, nghiên cứu, nhật ký) nằm trong `docs/internal/`. Trước khi thêm chữ vào lớp ngoài, hỏi người đọc lớp đó có cần không; không cần thì chữ đó vào `docs/internal/`.
- **Giọng của dự án.** Mọi tài liệu, kể cả mục nhật ký, viết như dự án tự nói ("Dấu thay chữ tại chỗ…") hoặc thành câu luật trung tính. Chủ ngữ là Dấu, mã, script, phép đo hay người đọc, không có ngôi thứ nhất và không có người kể chuyện.
  - Tài liệu không kể quá trình làm ra nó. Không viết "phiên chính", "phiên sau", "lượt làm việc", tên agent, số bước của kế hoạch mốc, "chủ dự án" hay ai đã chạy một lệnh. Một phép đo ghi điều kiện và kết quả ("Đo ngày 23/11/2026, máy M1 Pro, Chrome 158: đúng 3/3"), không ghi ai đo hay ai cho phép đo.
  - "Người dùng" chỉ người dùng Dấu. Người quyết định cho dự án là "người bảo trì", chỉ nhắc tới khi vai trò đó là một phần của luật (như danh sách việc của người bảo trì trong `CLAUDE.md` gốc).
  - Ai quyết và quyết ngày nào chỉ ghi ở [`docs/internal/history/DecisionsLog.md`](internal/history/DecisionsLog.md), dạng changelog có ngày. `Decisions.md` và tài liệu tra cứu không ghi ngày chốt.
  - Lần thử hỏng của chính quy trình (script gõ nhầm ô, lần chạy dừng giữa chừng) không ghi. Bài học thành cách làm đúng ở đầu script hay trong quy trình. Lỗi làm một số đo không dùng được thì ghi một câu cạnh số đó. Hành vi của app mà phép đo tìm ra là kết quả và được giữ.
  - Đường dẫn `build/` của một lần chạy cụ thể và log thô không vào tài liệu, vì người đọc không mở được chúng. Lệnh để chạy lại và thư mục mà script ghi kết quả thì ghi.
  - Khi viết lại văn bản cũ, kể cả nhật ký trong `docs/internal/history/`, giữ nguyên sự kiện, số đo, ngày, lệnh, mã commit và mọi câu nói điều chưa kiểm. Chỉ bỏ phần kể quy trình.
- **Mỗi mục trong `Decisions.md` là luật cộng một, hai câu lý do.** Mục gồm luật (đủ mọi vế ràng buộc, mỗi vế nhiều nhất một ví dụ), hệ quả đã chấp nhận nếu có, **Vì sao** một hay hai câu và **Xem thêm**. Số đo, ví dụ thêm, phương án đã so và lịch sử theo ngày nằm ở `DecisionsLog.md` dưới cùng số mục hoặc ở tài liệu nghiên cứu.
- **Chỉ ghi điều mã không tự nói.** Quyết định và lý do (`Decisions.md`), cấu trúc và luồng giữa các thành phần (`Architecture.md`), cách dùng (README, CONTRIBUTING), kết luận nghiên cứu. Chi tiết đổi theo mã (giá trị hằng số, các bước bên trong một hàm, tuỳ chọn của script) nằm trong mã (tên, kiểu, và comment khi mã không tự nói được; [`docs/internal/CodeComments.md`](internal/CodeComments.md), ý "Mã tự nói trước, comment sau") hay đầu script; tài liệu dẫn tên kiểu, hàm, script.
- **Ghi hiện trạng, không ghi nhật ký.** File tra cứu chỉ giữ điều đang đúng. Khi một lỗi được sửa hay một kết luận đổi, cùng commit đó sửa mọi chỗ tra cứu còn nói theo kết luận cũ (`Progress.md`, `Compatibility.md`, mục "Hiện trạng" và thân bài nghiên cứu, `Roadmap.md`); tìm bằng `git grep` theo chuỗi phím, đầu ra sai và tên ca. Nhật ký trong `docs/internal/history/` giữ nguyên theo ngày; người đọc lấy mục mới nhất, và một câu trong nhật ký không phải trạng thái hiện tại. Lỗi chập chờn chưa gặp lại thì ghi "chưa tái hiện sau N lượt", không ghi "đúng" hay "đã sửa" (`docs/internal/RealRuns.md`, ý "Tái hiện trên mã mới nhất"). Việc xong thì xoá kế hoạch và danh sách bước của nó, kết quả thay vào chỗ câu hỏi; diễn biến theo lượt, theo ngày vào nhật ký của mốc (`docs/internal/history/LogM#.md`), không vào file tra cứu.
- **Thứ tự theo người đọc.** Mở đầu bằng mục đích và kết luận. Kết quả nằm cạnh câu hỏi nó trả lời. Phần quan trọng viết trước. Phần đã dừng hoặc để sau viết ở cuối.
- **Câu đủ ý** (D44 (Văn xuôi tiếng Việt)). Mọi tài liệu, trừ `.claude/`, viết bằng câu tiếng Việt tự nhiên, rõ ràng, chính xác, nói trọn một việc và có đầy đủ chủ ngữ cùng vị ngữ. Nhiều ý ngang hàng thì mỗi ý viết thành một câu riêng. Gạch đầu dòng khi các ý đó ngang hàng; mỗi gạch là một câu đủ ý, không phải cụm danh từ cộc lốc. Các câu nối tiếp nhau thì viết thành đoạn văn. Không rút câu đến mức người đọc phải tự điền động từ hoặc tự nối các vế. Khi viết lại hoặc viết mới, giữ tối đa ý nghĩa gốc: không thêm bớt sự kiện, không đổi số đo, không đổi thuật ngữ trong `Glossary.md`.
- **Văn tiếng Việt, không văn dịch** (D44). Câu viết theo cú pháp tiếng Việt, không dịch khuôn câu tiếng Anh. Luật áp cho tài liệu lẫn chuỗi giao diện tiếng Việt. Nguồn, số đo và cặp ví dụ trước/sau nằm ở [`docs/internal/research/VietnameseProse.md`](internal/research/VietnameseProse.md).
  - *Luôn sửa.*
    1. Chuỗi liệt kê không có dấu phẩy trước "và", "hoặc", "hay". Viết "A, B và C", không viết "A, B, và C".
    2. Hai vế chung một chủ ngữ thì không đặt dấu phẩy trước "và", "hoặc". Ví dụ: "Dấu tự đặt dấu vào đúng chỗ và dời dấu khi từ dài thêm."
    3. Hai vế có chủ ngữ riêng thì tách thành hai câu. Dấu phẩy trước "và" chỉ giữ ở chỗ bỏ nó đi làm câu đọc nhầm.
    4. Không viết "được … bởi X" hay "bị … bởi X". Câu viết ở dạng chủ động, X làm chủ ngữ.
    5. Tiêu đề và nhãn chỉ viết hoa chữ đầu và tên riêng, không viết hoa mọi chữ kiểu tiếng Anh.
    6. Không chồng thì như "đã đang", "sẽ đang".
  - *Thường sửa, đọc cả câu rồi mới sửa.*
    7. Bỏ "được" thừa. Viết "Nhật ký chuyển sang `docs/internal/history/`", không viết "Nhật ký đã được chuyển sang `docs/internal/history/`". "Được" chỉ giữ khi nó mang nghĩa "có thể" hay "được phép" hoặc khi bỏ nó làm câu mơ hồ.
    8. Dùng thẳng động từ, không danh hoá bằng "việc", "sự", "tiến hành", "thực hiện".
    9. Không mở câu bằng "Nó" hay "Điều này" để chỉ cả câu trước. Câu nêu lại chủ ngữ thật.
    10. Ý phụ dài viết thành câu riêng, không chen giữa câu trong ngoặc đơn.
    11. Mỗi câu có nhiều nhất một dấu hai chấm.
    12. Không dùng "đến từ" để chỉ nguồn gốc.
  - *Chỉ sửa khi câu nặng nề.* Các lối này gồm "là một", "các", "những", "một" thừa trước danh từ; "của" chồng nhiều tầng; "Với X," ở đầu câu; "trong khi" dịch từ "while"; "của bạn" lặp lại; từ tiếng Anh chêm vào khi đã có từ Việt thông dụng. Thuật ngữ trong `Glossary.md` giữ nguyên.
  - *Vẫn đúng, không sửa.* Câu "Nếu …," không có "thì" vẫn đúng, dấu phẩy trước "nhưng" và "rồi" cũng vậy.
- **Tài liệu nghiên cứu (`docs/internal/research/`) có mục "Hiện trạng" ở đầu, ghi ngày.** Kết luận đổi thì sửa thẳng vào mục đó và vào thân bài, không viết thêm mục "Đính chính" ở cuối.
- **Tên tài liệu viết như tiêu đề.** File chuẩn ở gốc repo và `README.md`, `CLAUDE.md` của từng thư mục viết hoa toàn bộ, vì GitHub và Claude Code tìm chúng theo đúng tên đó (`README.md`, `CONTRIBUTING.md`, `LICENSE`). Mọi tài liệu khác viết PascalCase, từ viết tắt giữ hoa (`docs/Decisions.md`, `docs/internal/UIChecks.md`, `docs/internal/research/SwiftUIWindowAPI.md`). GitHub hiện tên file như tiêu đề trang, và liên kết từ bên ngoài trỏ vào đường dẫn đó, nên tên tài liệu ít khi đổi. Đổi tên file thì sửa mọi chỗ dẫn trong cùng commit, kể cả trong `docs/internal/history/`. Tên file mã và dữ liệu, kể cả file Markdown mà script đọc làm dữ liệu, đặt theo [`docs/internal/CodeConventions.md`](internal/CodeConventions.md), mục "Tên file".
- **Viết cho GitHub.** Tài liệu công khai trên GitHub: file trong repo dẫn bằng liên kết bấm được (``[`docs/Decisions.md`](docs/Decisions.md)``); chú thích cuối trang dùng URL đầy đủ (GitHub không đổi liên kết tương đối ở đó); thoát `|` trong bảng; chuỗi `<…>` để trong backtick.

## `Progress.md` và nhật ký mốc

- **`Progress.md` vừa một màn hình** (khoảng 400 từ), vì mọi phiên làm việc trên sản phẩm đều đọc nó. File chỉ giữ trạng thái của mốc đang làm, việc đang chờ quyết định, việc tiếp theo và việc mở, mỗi việc một dòng kèm chỗ chứa chi tiết. Kế hoạch mốc chỉ giữ các bước còn lại; bước xong chuyển sang nhật ký. Đóng mốc theo `docs/internal/Roadmap.md` mục "Tiêu chí đóng mốc".
- **Nhật ký ghi thẳng vào `docs/internal/history/LogM#.md` của mốc mà việc thuộc về, chỉ ghi điều phiên sau cần mà chưa có nhà ở chỗ khác.** Việc không thuộc mốc nào đang mở (phát hành, sửa app chủ hay trang web ngoài phạm vi mốc) ghi vào `docs/internal/history/LogOutsideMilestones.md`. Mỗi mục gồm ngày, việc, kết quả, nơi chứa số và commit.
  - Nhật ký ghi mỗi lượt đo (điều kiện, lệnh; số nằm ở tài liệu riêng thì chỉ dẫn tới), số đo và quan sát chưa có nhà (engine, D42, `/dogfood`) và kết quả chẩn đoán, kể cả "chưa rõ".
  - Nhật ký không ghi quyết định (`Decisions.md`, `docs/internal/history/DecisionsLog.md`), việc đang dở (`Progress.md`), kết quả tra cứu (quyết định hoặc `docs/internal/research/`), việc cài bản (trừ bước dọn của một lượt đo), thay đổi `.claude/`, các `CLAUDE.md`, hook, việc dọn tài liệu và sửa mã không có số đo (những thứ này ở commit message).
