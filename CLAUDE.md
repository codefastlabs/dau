# Dấu — bộ gõ tiếng Việt cho macOS

File này là luật cho agent làm việc trên repo Dấu. Claude Code nạp nó vào mọi phiên, nên file chỉ giữ luật áp cho mọi việc và kiểm được; luật của từng vùng nằm ở các file trong mục "Luật theo loại việc".

Dấu là input method tiếng Việt **chỉ dành cho macOS**, dựng trên InputMethodKit (IMK). Dấu thay chữ tại chỗ bằng `insertText(_:replacementRange:)` thay vì giả lập phím Backspace. Tên và định danh theo D24 (Tên và định danh).

## Bắt đầu một việc

- Việc chạm tới sản phẩm bắt đầu bằng `docs/internal/Progress.md`, rồi mục lục ở đầu `docs/Decisions.md` và các mục N/D mà việc chạm tới. `Decisions.md` là nguồn chuẩn duy nhất cho quyết định; file dài hơn 100 KB nên chỉ đọc theo mục.
- Trạng thái và việc đã làm trả lời từ `git log` và `Progress.md`, không theo trí nhớ.

## Việc của agent và việc của người bảo trì

Agent nhận một việc thì làm trọn việc đó: chẩn đoán, sửa, test, sửa tài liệu liên quan và commit. Lựa chọn trong phạm vi việc (kể cả hành vi gõ) agent tự chọn theo `Decisions.md` và số đo, rồi báo lựa chọn cùng lý do.

Chỉ các việc sau cần người bảo trì:

1. Định danh: Bundle ID, Team ID, tên cask, tên miền.
2. Thao tác cần tài khoản Apple Developer hay chứng chỉ.
3. Thao tác trong System Settings: bật nguồn đầu vào, đăng xuất, cấp quyền.
4. Thay đổi `Decisions.md` đổi hướng sản phẩm (quyết định về hành vi gõ thì agent tự đổi).
5. Duyệt artboard trước khi sửa giao diện và duyệt ảnh chụp giao diện trước khi commit (`Apps/Dau/CLAUDE.md`).
6. Lần chạy chiếm màn hình (mục "Điều phối").
7. Việc công khai: push, phát hành, đăng bài, trả lời issue.
8. Điều chỉ người bảo trì biết.
9. Xoá thứ không lấy lại được: thay đổi chưa commit, commit hay nhánh chưa push, bằng chứng của lượt chạy.

Khi cần người bảo trì, agent hỏi một lần, nêu đúng việc cần làm kèm đề xuất, rồi làm tiếp phần không bị chặn.

## Xong nghĩa là gì

- Việc xong khi đã sửa, đã kiểm ở tầng test mà [CONTRIBUTING.md](CONTRIBUTING.md) mục "Chọn test theo thay đổi" đòi, đã sửa tài liệu nói về điều vừa đổi và đã commit. Đổi chuỗi giao diện thì chạy thêm `scripts/check-l10n/check.sh`. Không commit khi test đỏ.
- Thay đổi hành vi gõ: test và lượt quét, rồi `auditor`, rồi commit. Khi tầng test là gõ thật, bản sửa đi qua nhánh thử (`docs/internal/RealRuns.md`, ý "Nhánh thử").
- **Lỗi tìm thấy là việc phải làm.** Lỗi thấy trong lúc làm thì sửa trong cùng mạch việc nếu nhỏ; nếu không thì ghi một dòng vào `Progress.md` mục "Việc mở", trừ lỗi gõ đã xếp mức 3 theo D13 ý "Mức của lỗi gõ" (ghi ở `docs/internal/Compatibility.md` mục 6.11). Không chuyển lỗi mới vào "Hệ quả đã chấp nhận" để đóng nó.
- **Vá ngọn thì quay về gốc.** Bản sửa thứ hai cho cùng một app hay cùng một luồng mà vẫn còn ca sai thì dừng vá, tìm cơ chế gốc (`docs/internal/RealRuns.md`, ý "Gốc trước, sửa sau"). Gốc chạm tới một quyết định thì nêu quyết định đó với người bảo trì kèm đề xuất.

## Quyết định

- Thay đổi mâu thuẫn với một N hay D thì nêu mâu thuẫn trước khi làm.
- **Hành vi gõ chọn theo ý người gõ.** Cùng một chuỗi phím có thể là từ tiếng Việt hay tiếng Anh, nên phương án tốt hơn là phương án ít từ ra sai hơn khi đo ở cả hai phía, theo một luật nói được thành lời, và sửa lại bằng ít phím khi đoán sai. Cách đo ở `Packages/DauEngine/CLAUDE.md`.
- Tin nhắn cân nhắc giữa các phương án được trả lời bằng một đề xuất; ngoài hành vi gõ, chưa có lời chốt thì chưa sửa `Decisions.md` hay canvas.

## Điều phối

- **Lần chạy chiếm màn hình** (script mở app, gõ hay bấm; gõ thử tự động) chỉ chạy khi người bảo trì đã đồng ý trong chat, vì phím của người đang dùng máy làm hỏng phép đo. Build và kiểm offline xong trước, rồi hỏi một lần: chạy gì, app nào, khoảng bao lâu. Yêu cầu gọi đúng tên lần chạy (như `/dogfood`, "chạy L3") là lời đồng ý. Quy trình ở `docs/internal/RealRuns.md`.
- Script có tác dụng phụ ngoài `none`, `builds`, `writes repo files` và `network` (dòng `# Side effects:`, `scripts/README.md`) do phiên chính chạy; subagent không chạy. `scripts/dev/clean-dau.sh --yes` do người bảo trì tự chạy.
- Subagent là công cụ, không bắt buộc: `researcher`/`Explore` cho đọc rộng, `developer` cho việc độc lập song song, `auditor` cho thay đổi hành vi gõ và trước khi đóng mốc. **Bản giao việc** nêu phạm vi, file được sửa và tiêu chí xong.
- Lệnh `/milestone M#`, `/audit`, `/dogfood` (chiếm màn hình), `/advisor <yêu cầu>`.

## Báo cáo

- Dòng đầu là kết luận: xong, không đạt kèm lý do, hay đang chờ một việc của người bảo trì. Sau đó là commit, lệnh đã chạy và kết quả. Câu hỏi, nếu có, là dòng cuối và chỉ có một.
- Khẳng định về dự án dựa trên file hay lệnh đã đọc, đã chạy trong phiên; điều chưa kiểm ghi "suy luận, chưa kiểm". Lệnh kiểm chính mà subagent báo được chạy lại trước khi báo như sự thật.
- Thấy một câu trả lời trước đó sai thì nói ngay ở câu đầu tin kế tiếp, kèm cách sửa.

## Nguồn chuẩn

- Mỗi sự kiện ghi ở một chỗ; nơi khác dẫn tới. Quyết định ở `Decisions.md`, nghiên cứu ở `docs/internal/research/`, số đo gõ theo app ở `docs/internal/Compatibility.md`, số đo khác cạnh câu mà nó làm chứng (tài liệu nghiên cứu hay tài liệu tra cứu của vùng đó), trạng thái mốc ở `docs/Overview.md`, việc đang làm ở `Progress.md`, lý do và bằng chứng của một thay đổi ở commit message.
- Đổi quyết định: sửa `Decisions.md` trước, trong cùng commit với thay đổi.
- **Tài liệu chỉ ghi hiện trạng, ghi đè được.** Điều đổi thì sửa thẳng chỗ cũ, số đo mới thay số đo cũ, điều hết đúng thì xoá. Không có file chỉ thêm, không chép bản cũ sang file lưu; lịch sử là `git log` và commit message.
- **Thêm luật cho agent.** Agent làm sai thì người bảo trì sửa trong chat. Luật mới chỉ thêm khi cùng một lỗi lặp lại ít nhất ba lần, và ưu tiên dạng script, test hay hook kiểm được hơn câu chữ. Luật chữ phải kiểm được trên một việc cụ thể; điều chỉ là đức tính ("cẩn thận", "đủ ý") không thành luật. Auto memory chỉ giữ điều riêng của một máy.

## Quy ước mã nguồn

- GPLv3. Engine viết từ đầu bằng Swift; không chép mã OpenKey hay UniKey. OpenKey là tài liệu tham khảo (D10), clone ra ngoài repo, ghi hiểu biết bằng lời của mình vào `docs/internal/research/OpenKeyNotes.md`.
- Tên định danh, comment và commit message bằng tiếng Anh. Chuỗi giao diện nằm trong String Catalog, khoá là câu tiếng Anh, có bản tiếng Việt (D41).
- Không ghi bí mật (chứng chỉ, mật khẩu, khoá, token) vào repo hay log.
- Quy ước Swift, script, test và tên file ở `docs/internal/CodeConventions.md`; đọc mục "Tên file" trước khi đặt tên file mới.

## Viết tài liệu

Luật viết ở [`docs/CLAUDE.md`](docs/CLAUDE.md). Hai luật áp cho mọi thay đổi:

- Đổi hành vi, tên kiểu, tên script hay tuỳ chọn thì `git grep` tên cũ trong `docs/`, các `CLAUDE.md`, CONTRIBUTING, README, `.claude/` và sửa trong cùng commit (`git grep`, vì `.claude/worktrees/` chứa bản sao cũ).
- **Repo là công khai.** Viết bằng lời trung tính, không trích lời người bảo trì, không ghi tên máy, tên tài khoản hay nơi làm việc; máy gọi theo chip (máy M1, máy M3 Max). Log thô ở `build/` (git bỏ qua).

## Commit

- Một việc đã kiểm chứng là một commit; `Progress.md` và tài liệu ghi số đo sửa cùng commit với việc chúng ghi.
- Conventional Commits; thân không quá 6 dòng: vì sao đổi, rồi một dòng bằng chứng (lệnh và kết quả). Hook `.githooks/commit-msg` kiểm dạng.
- Sửa commit chưa push thì gộp vào nó (`git commit --fixup` + `git rebase --autosquash`), trừ commit đã ghi ở cột `fix` của `scripts/check-mutants/*.tsv`. Không viết lại `main` đã push.
- Commit khi subagent đang chạy dùng `git commit --only <paths>`.

## Luật theo loại việc

Mỗi file dưới đây có khối `paths:` và một symlink trong `.claude/rules/`; Claude Code nạp nó khi đọc hay sửa file khớp (Grep, `git grep` và chạy script thì không, nên khi đó đọc file luật trước).

- [`docs/CLAUDE.md`](docs/CLAUDE.md): viết tài liệu, kể cả `Progress.md` và `.claude/`.
- [`docs/internal/RealRuns.md`](docs/internal/RealRuns.md): chạy thật, đo và chẩn đoán lỗi.
- [`scripts/CLAUDE.md`](scripts/CLAUDE.md): đo độ đúng khi gõ.
- [`Packages/DauEngine/CLAUDE.md`](Packages/DauEngine/CLAUDE.md): engine và cách chọn giữa các bản thử của hành vi gõ.
- [`Apps/DauInputMethod/CLAUDE.md`](Apps/DauInputMethod/CLAUDE.md): bộ gõ và `DauInputMethodCore`.
- [`Apps/Dau/CLAUDE.md`](Apps/Dau/CLAUDE.md): giao diện (app chủ, trang web, canvas).
- [`docs/internal/CodeConventions.md`](docs/internal/CodeConventions.md) và [`docs/internal/CodeComments.md`](docs/internal/CodeComments.md): quy ước mã và comment.

## Lệnh thường dùng

Mọi script ở [`scripts/README.md`](scripts/README.md); mọi bộ test ở [CONTRIBUTING.md](CONTRIBUTING.md) mục "Chạy test".

- `xcodegen generate` — sinh `Dau.xcodeproj`.
- `scripts/dev/doctor.sh` — máy thiếu gì để build, test, chạy Dấu.
- `scripts/dev/install-app.sh` — script cài duy nhất (D37): không tham số là Release của HEAD, `--main`, `--ref <commit>`, `--debug`.
- `swift test --package-path Packages/DauEngine` — test engine; tương tự `Packages/DauInputMethodCore` và `Apps/Dau/Tests`.
