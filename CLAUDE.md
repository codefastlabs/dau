# Dấu — bộ gõ tiếng Việt cho macOS

File này là luật cho agent làm việc trên repo Dấu; luật của từng vùng nằm ở mục "Luật theo loại việc".

Dấu là input method tiếng Việt **chỉ dành cho macOS**, dựng trên InputMethodKit (IMK). Dấu thay chữ tại chỗ bằng `insertText(_:replacementRange:)` thay vì giả lập phím Backspace. Tên và định danh theo D24 (Tên và định danh).

## Bắt đầu một việc

- Việc chạm tới sản phẩm bắt đầu bằng `docs/internal/Progress.md`, rồi mục lục ở đầu `docs/Decisions.md` và các mục N/D mà việc chạm tới. `Decisions.md` là nguồn chuẩn duy nhất cho quyết định; file dài hơn 100 KB nên chỉ đọc theo mục.
- Trạng thái và việc đã làm trả lời từ `git log` và `Progress.md`, không theo trí nhớ.
- Một phiên sửa một lỗi gõ. Lỗi gõ kế tiếp có lời giao việc trong `build/prompts/` cho phiên mới.

## Việc của agent và việc của người bảo trì

Agent nhận một việc thì làm trọn việc đó: chẩn đoán, sửa, test, sửa tài liệu liên quan và commit. Lựa chọn trong phạm vi việc (kể cả hành vi gõ) agent tự chọn theo `Decisions.md` và số đo, rồi báo lựa chọn cùng lý do.

Chỉ các việc sau cần người bảo trì:

1. Định danh: Bundle ID, Team ID, tên cask, tên miền.
2. Thao tác cần tài khoản Apple Developer hay chứng chỉ.
3. Thao tác trong System Settings: bật nguồn đầu vào, đăng xuất, cấp quyền.
4. Thay đổi một quyết định trong `Decisions.md` ngoài hành vi gõ (quyết định về hành vi gõ thì agent tự đổi rồi báo).
5. Duyệt artboard trước khi sửa giao diện và duyệt ảnh chụp giao diện trước khi commit (`Apps/Dau/CLAUDE.md`).
6. Lần chạy chiếm màn hình (mục "Điều phối").
7. Việc công khai: push, phát hành, đăng bài, trả lời issue.
8. Điều chỉ người bảo trì biết.
9. Xoá thứ không lấy lại được: thay đổi chưa commit, commit hay nhánh chưa push, bằng chứng của lượt chạy.

Khi cần người bảo trì, agent hỏi một lần, nêu đúng việc cần làm kèm đề xuất, rồi làm tiếp phần không bị chặn.

## Xong nghĩa là gì

- Việc xong khi đã sửa, `scripts/dev/check.sh` đạt, đã sửa tài liệu nói về điều vừa đổi và đã commit. Khi nào còn cần gõ thật: [CONTRIBUTING.md](CONTRIBUTING.md) mục "Chọn test theo thay đổi". Trước khi đề nghị push, `scripts/dev/check.sh --all` đạt trên máy này.
- Thay đổi hành vi gõ: test và lượt quét, rồi `auditor`, rồi commit. Khi tầng test là gõ thật, bản sửa đi qua nhánh thử (`docs/internal/RealRuns.md`, ý "Nhánh thử").
- **Lỗi tìm thấy là việc phải làm.** Lỗi nhỏ và lỗi của script thì sửa trong cùng mạch việc; lỗi khác ghi một dòng vào `Progress.md` mục "Việc mở", trừ lỗi gõ mức 3 của D13 (ghi ở `docs/internal/Compatibility.md` mục 6.11). Không chuyển lỗi mới vào "Hệ quả đã chấp nhận" để đóng nó.
- **Vá ngọn thì quay về gốc.** Bản sửa thứ hai cho cùng một app hay cùng một luồng mà vẫn còn ca sai thì dừng vá, tìm cơ chế gốc (`docs/internal/RealRuns.md`, ý "Gốc trước, sửa sau"). Gốc chạm tới một quyết định thì xem lại quyết định đó theo mục "Quyết định".

## Quyết định

- Thay đổi mâu thuẫn với một N hay D về hành vi gõ thì agent tự quyết, sửa `Decisions.md` rồi báo. Ngoài hành vi gõ, agent nêu mâu thuẫn kèm đề xuất và chờ người bảo trì trả lời.
- **Hành vi gõ chọn theo ý người gõ:** phương án tốt hơn là phương án ít từ ra sai hơn khi đo ở cả phía tiếng Việt lẫn tiếng Anh, theo một luật nói được thành lời. Cách đo ở `Packages/DauEngine/CLAUDE.md`.
- Tin nhắn cân nhắc giữa các phương án được trả lời bằng một đề xuất; ngoài hành vi gõ, chưa có lời chốt thì chưa sửa `Decisions.md` hay canvas.

## Điều phối

- **Lần chạy chiếm màn hình** (script mở app, gõ hay bấm; gõ thử tự động) chỉ chạy khi người bảo trì đã đồng ý trong chat, vì phím của người đang dùng máy làm hỏng phép đo. Lỗi phụ thuộc cách app trả lời cần một lượt ngắn để thấy lỗi trước khi viết mã và một lượt kiểm sau khi build và kiểm offline xong. Trước mỗi lượt, agent hỏi một lần: chạy gì, app nào, khoảng bao lâu. Yêu cầu gọi đúng tên lần chạy (như `/dogfood`, "chạy L3") là lời đồng ý. Quy trình ở `docs/internal/RealRuns.md`.
- Script có tác dụng phụ ngoài `none`, `builds`, `writes repo files` và `network` (dòng `# Side effects:`, `scripts/README.md`) do phiên chính chạy; subagent không chạy. `scripts/dev/clean-dau.sh --yes` do người bảo trì tự chạy.
- **Việc nặng chạy lần lượt, không song song, và phiên chính chạy một lần** khi các phần đã gộp xong: `scripts/dev/check.sh`, rồi lượt quét từ điển. Trọn danh mục đột biến, việc nặng nhất, chỉ chạy ở `scripts/dev/check.sh --all`, sau khi `auditor` và lượt gõ thật đã đạt. Mỗi việc dùng hai tới ba lõi và không chạy cạnh một `auditor` đang build; việc nào chiếm cả máy là lỗi của script và phải sửa. Người bảo trì báo máy nóng hay chậm thì dừng mọi việc nặng ngay. Subagent chỉ chạy test của gói hay script nó sửa.
- `auditor` chạy cho thay đổi hành vi gõ và trước khi đóng mốc, sau hai việc nặng trên. Nó đọc kết quả của chúng thay vì chạy lại, rồi tự thử các ca lân cận. Bản giao việc cho nó nêu nơi giữ kết quả, giờ phải báo và nhiều nhất ba câu hỏi ưu tiên. Sau hai lần CHƯA ĐẠT liên tiếp, một hook chặn lượt thứ ba (`docs/internal/RealRuns.md`, ý "Gốc trước, sửa sau"). Bản giao việc cho subagent nêu phạm vi, file được sửa và tiêu chí xong.

## Báo cáo

- Dòng đầu là kết luận: xong, không đạt kèm lý do, hay đang chờ một việc của người bảo trì. Sau đó là commit, lệnh đã chạy và kết quả. Câu hỏi, nếu có, là dòng cuối và chỉ có một.
- **Mỗi con số và mỗi kết luận về dự án có nguồn đọc trong phiên** (file, lệnh, log), kể cả điều tưởng là hiểu biết chung như tốc độ gõ hay cách một app chạy, vì repo thường đã đo điều đó. Không có nguồn thì kiểm trước khi gửi, hoặc ghi "suy luận, chưa kiểm". Lệnh kiểm chính mà subagent báo được chạy lại trước khi báo như sự thật.
- Thấy một câu đã báo sai, kể cả khi chỉ sửa nó trong tài liệu, thì nói ngay ở câu đầu tin kế tiếp, kèm cách sửa.

## Nguồn chuẩn

- Mỗi sự kiện ghi ở một chỗ; nơi khác dẫn tới. Quyết định ở `Decisions.md`, nghiên cứu ở `docs/internal/research/`, số đo gõ theo app ở `docs/internal/Compatibility.md`, số đo khác cạnh câu mà nó làm chứng, trạng thái mốc ở `docs/Overview.md`, việc đang làm ở `Progress.md`, lý do và bằng chứng của một thay đổi ở commit message.
- Đổi quyết định: sửa `Decisions.md` trước, trong cùng commit với thay đổi.
- **Tài liệu chỉ ghi hiện trạng, ghi đè được.** Điều đổi thì sửa thẳng chỗ cũ, số đo mới thay số đo cũ, điều hết đúng thì xoá. Lịch sử là `git log` và commit message.
- **Thêm luật cho agent** chỉ khi cùng một lỗi lặp lại ít nhất ba lần, ưu tiên dạng script, test hay hook kiểm được hơn câu chữ. Luật chữ phải kiểm được trên một việc cụ thể. Auto memory chỉ giữ cách người bảo trì muốn agent làm việc và điều riêng của một máy. Luật của dự án nằm trong repo; hai bên khác nhau thì repo thắng.

## Quy ước mã nguồn

- GPLv3. Engine viết từ đầu bằng Swift; không chép mã OpenKey hay UniKey. OpenKey là tài liệu tham khảo (D10), clone ra ngoài repo, ghi hiểu biết bằng lời của mình vào `docs/internal/research/OpenKeyNotes.md`.
- Tên định danh, comment và commit message bằng tiếng Anh. Chuỗi giao diện nằm trong String Catalog, khoá là câu tiếng Anh, có bản tiếng Việt (D41).
- Không ghi bí mật (chứng chỉ, mật khẩu, khoá, token) vào repo hay log.

## Viết tài liệu

- Đổi hành vi, tên kiểu, tên script hay tuỳ chọn thì `git grep` tên cũ trong `docs/`, các `CLAUDE.md`, CONTRIBUTING, README, `.claude/` và sửa trong cùng commit (`git grep`, vì `.claude/worktrees/` chứa bản sao cũ).
- **Repo là công khai.** Viết bằng lời trung tính, không trích lời người bảo trì, không ghi tên máy, tên tài khoản hay nơi làm việc; máy gọi theo chip (máy M1, máy M3 Max). Log thô ở `build/` (git bỏ qua).

## Commit

- Một việc đã kiểm chứng là một commit; `Progress.md` và tài liệu ghi số đo sửa cùng commit với việc chúng ghi.
- Thân commit: vì sao đổi, rồi một dòng bằng chứng (lệnh và kết quả). Hook `.githooks/commit-msg` kiểm phần còn lại của dạng. Commit `fix` chạm mã bộ gõ cần thêm dòng `Typed:` mới vào được `main` (`docs/internal/RealRuns.md`, ý "Nhánh thử").
- Sửa commit chưa push thì gộp vào nó (`git commit --fixup` + `git rebase --autosquash`), trừ commit đã ghi ở cột `fix` của `scripts/check-mutants/*.tsv`. Không viết lại `main` đã push.
- Commit khi subagent đang chạy dùng `git commit --only <paths>`.

## Luật theo loại việc

Claude Code nạp các file dưới đây khi công cụ Read, Edit hay Write chạm file khớp khối `paths:` của nó (symlink trong `.claude/rules/`). Grep, `git grep`, chạy script và đọc hay sửa file bằng Bash không nạp chúng, nên **đọc và sửa file bằng Read và Edit**, hoặc đọc file luật của vùng trước.

- [`docs/CLAUDE.md`](docs/CLAUDE.md): viết tài liệu, kể cả `Progress.md` và `.claude/`.
- [`docs/internal/RealRuns.md`](docs/internal/RealRuns.md): chạy thật, đo và chẩn đoán lỗi.
- [`scripts/CLAUDE.md`](scripts/CLAUDE.md): đo độ đúng khi gõ.
- [`Packages/DauEngine/CLAUDE.md`](Packages/DauEngine/CLAUDE.md): engine và cách chọn giữa các bản thử của hành vi gõ.
- [`Apps/DauInputMethod/CLAUDE.md`](Apps/DauInputMethod/CLAUDE.md): bộ gõ và `DauInputMethodCore`.
- [`Apps/Dau/CLAUDE.md`](Apps/Dau/CLAUDE.md): giao diện của app chủ và luật chung của giao diện.
- [`docs/canvas/CLAUDE.md`](docs/canvas/CLAUDE.md): canvas và trang web.
- [`docs/internal/CodeConventions.md`](docs/internal/CodeConventions.md) (kể cả mục "Tên file", đọc trước khi đặt tên file mới) và [`docs/internal/CodeComments.md`](docs/internal/CodeComments.md): quy ước mã và comment.

## Lệnh thường dùng

Mọi script ở [`scripts/README.md`](scripts/README.md); mọi bộ test ở [CONTRIBUTING.md](CONTRIBUTING.md) mục "Chạy test".

- `xcodegen generate` — sinh `Dau.xcodeproj`.
- `scripts/dev/doctor.sh` — máy thiếu gì để build, test, chạy Dấu.
- `scripts/dev/install-app.sh` — script cài duy nhất (D37): không tham số là Release của HEAD, `--main`, `--ref <commit>`, `--debug`. Cài bản nào, khi nào: `docs/internal/RealRuns.md`, ý "Dọn sau mỗi lần chạy".
- `scripts/dev/check.sh` — mọi bước kiểm mà thay đổi hiện tại cần, trước commit; `--all` trước khi push.
- `scripts/check-typing-change/check.sh --keys "Quans↩windows "` — chuỗi phím đó ra chữ gì ở bản cũ và bản đang sửa.
