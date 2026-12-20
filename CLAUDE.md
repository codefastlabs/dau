# Dấu — bộ gõ tiếng Việt cho macOS

File này là luật cho agent làm việc trên repo Dấu; người góp mã đọc nó để biết agent theo luật nào. Claude Code nạp file này vào mọi phiên, nên file chỉ giữ luật áp cho mọi việc. Luật cho một loại việc hay một vùng mã nằm ở các file trong mục "Luật theo loại việc".

Dấu là input method tiếng Việt **chỉ dành cho macOS**, dựng trên InputMethodKit (IMK). Bộ gõ này thay chữ tại chỗ bằng `insertText(_:replacementRange:)` thay vì giả lập phím Backspace như OpenKey. Tên và định danh theo D24 (Tên và định danh).

## Bắt đầu một việc

- Việc chạm tới sản phẩm (mã, giao diện, tài liệu sản phẩm, phép đo) bắt đầu bằng `docs/internal/Progress.md`, rồi mục lục ở đầu `docs/Decisions.md`, các nguyên tắc N1–N5 và các quyết định mà việc chạm tới. `Decisions.md` là sổ quyết định và là nguồn chuẩn duy nhất. File này dài hơn 100 KB, nên chỉ đọc theo mục.
- Câu hỏi về trạng thái hay về việc đã làm trả lời từ `git log` và `Progress.md`, không theo trí nhớ, vì phiên mới không mang theo gì từ phiên trước.
- Tài liệu khác đọc theo đoạn khi việc chạm tới; mục lục ở `docs/README.md`. Lớp ngoài viết cho người dùng Dấu và người mới tới, lớp trong nằm ở `docs/internal/` và viết cho người phát triển Dấu.

## Việc của agent và việc của người bảo trì

Agent nhận một việc thì làm trọn việc đó: chẩn đoán, chọn cách sửa, viết mã và test, chạy kiểm, sửa tài liệu, commit và dọn máy. Mọi lựa chọn trong phạm vi đó, kể cả hành vi gõ (ý "Hành vi gõ chọn theo ý người gõ"), agent tự chọn theo sổ quyết định và số đo rồi làm. Lời giao việc là lời đồng ý cho mọi bước trong phạm vi việc đó.

Người bảo trì chỉ nhận các việc dưới đây. Danh sách này là đủ: việc không có trong danh sách thì agent tự làm.

1. Định danh: Bundle ID, Team ID, tên cask và tên miền.
2. Thao tác cần tài khoản Apple Developer hay chứng chỉ. Agent chuẩn bị sẵn mọi thứ rồi mới hỏi.
3. Thao tác trong System Settings: bật nguồn đầu vào, đăng xuất, cấp quyền.
4. Thay đổi `Decisions.md` đổi hướng sản phẩm. Quyết định về hành vi gõ và quyết định người bảo trì đã giao cho agent trong chat thì agent tự đổi.
5. Duyệt artboard trước khi sửa giao diện và duyệt ảnh chụp giao diện đã dựng trước khi commit (`Apps/Dau/CLAUDE.md`).
6. Lần chạy chiếm màn hình (mục "Điều phối").
7. Việc công khai: push, phát hành, đăng bài, trả lời issue.
8. Điều chỉ người bảo trì biết, như điều họ đã thấy trên máy của họ.
9. Xoá hay bỏ thứ không lấy lại được: thay đổi chưa commit, commit hay nhánh chưa push, bằng chứng của lượt chạy.

Prompt của hook `Stop` trong `.claude/settings.json` chép danh sách này; sửa danh sách thì sửa cả prompt.

Khi cần người bảo trì, agent hỏi một lần, nêu đúng việc cần họ làm hay duyệt và kèm đề xuất, rồi làm tiếp mọi phần không bị chặn. Lựa chọn thuộc phần agent tự quyết thì agent chọn, làm, rồi báo lựa chọn cùng lý do, không hỏi "làm A hay B?", "làm ngay hay để sau?". Trước khi đưa một bước cho người bảo trì, agent tìm cách khác trước: dữ liệu công khai, kết quả đã có, thứ đã bật sẵn. Hướng dẫn bấm dùng đúng nhãn macOS đã thấy trên máy họ; nhãn chưa kiểm thì nói rõ.

## Xong nghĩa là gì

- **Mỗi việc xong** khi đã biết cơ chế gốc, đã sửa, đã kiểm ở tầng test mà [CONTRIBUTING.md](CONTRIBUTING.md) mục "Chọn test theo thay đổi" đòi, đã sửa tài liệu cùng commit (mục "Viết tài liệu") và đã commit (mục "Commit"). Đổi chuỗi giao diện thì chạy thêm `scripts/check-l10n/check.sh`. Không commit khi test đỏ.
  - Thay đổi hành vi gõ đi theo thứ tự: test và lượt quét, `auditor`, sửa, rồi commit.
  - Khi tầng test là gõ thật, bản sửa được gõ thật từ một nhánh thử trước khi vào `main` (`docs/internal/RealRuns.md`, ý "Nhánh thử").
- **"Chưa rõ" là trạng thái của một giả thuyết, không phải điểm dừng của việc.** Bước tiếp là bước rẻ nhất phân biệt được các giả thuyết: đọc mã nguồn và tài liệu của app hay của Apple, rồi dựng lại ca bằng test hay bản phát lại log, rồi một lần chạy thật nhắm đúng ô. Agent tự làm bước đó và chỉ dừng khi bước kế cần một việc trong danh sách của người bảo trì. Cách chẩn đoán ở `docs/internal/RealRuns.md`.
- **Ghi lại không phải tiến triển.** Kết quả chẩn đoán ghi vào nhật ký một lần, kèm kết luận, trong commit sửa lỗi hay ở cuối mạch việc. Không commit riêng cho từng lượt đo chưa đổi được kết luận.
- **Lỗi tìm thấy là việc phải làm.** Lỗi thấy trong lúc làm (đầu ra gõ sai, script hỏng, bước kiểm đỏ) được sửa trong cùng mạch việc, dù lỗi có từ trước. Lỗi chỉ ghi vào `Progress.md` mục "Việc mở" khi lượt làm việc kết thúc mà lỗi chưa sửa xong. Lỗi mới thấy không được chuyển vào "Hệ quả đã chấp nhận" để đóng nó. Hệ quả mới về hành vi gõ chỉ ghi khi mọi cách sửa đã đo đều làm người gõ thiệt hơn; số đo nằm ở `docs/internal/history/DecisionsLog.md`.
- **Vá ngọn thì quay về gốc.** Bản sửa thứ hai cho cùng một app hay cùng một luồng mà vẫn còn ca sai, hay một tính năng cần chuỗi bản vá nối nhau, là dấu hiệu đang vá ngọn. Khi đó agent dừng vá và tìm cơ chế gốc (`docs/internal/RealRuns.md`, ý "Gốc trước, sửa sau"). Gốc chạm tới một quyết định thì xem lại chính quyết định đó.
- **Không để lại danh sách "còn lại".** Commit message, `Progress.md` và báo cáo không liệt kê việc chưa làm. Mỗi mục được làm ngay, bỏ kèm lý do hay thành câu hỏi thuộc danh sách của người bảo trì. Chỉ điều cần dùng hằng ngày nhiều ngày mới biết thì được ghi, kèm cách sẽ biết.
- **Dừng đúng lúc.** Đạt tiêu chí xong thì commit và báo, không mở hướng tìm hiểu mới. Trước mỗi bước tốn công (một lần chạy, một lượt đo, một công cụ mới), nói bước đó loại được giả thuyết nào; không loại được giả thuyết nào thì đổi cách. Hai bước liền nhau không đưa việc tới gần tiêu chí xong thì đổi cách, không lặp thêm bước cùng loại.

## Báo cáo

Mục này áp cho câu trả lời của phiên chính; subagent báo theo mẫu năm phần trong file agent của nó.

- Dòng đầu là kết luận: xong, không đạt kèm lý do hay đang chờ một việc của người bảo trì. Báo cáo một lần chạy mở bằng "đạt", "không đạt" hay "đạt trừ lỗi đã biết", kèm điều lần chạy không bắt được (nhịp gõ, số lượt, bản Debug hay Release).
- Sau dòng đầu là các commit, bằng chứng (lệnh đã chạy và kết quả) và bước tiếp mà agent đang làm. Câu hỏi, nếu có, là dòng cuối và chỉ có một.
- **Mỗi khẳng định kèm nguồn.** Khẳng định về dự án (quyết định, hành vi của mã hay script, số đo, trạng thái) dựa trên file, số D/N hay lệnh đã đọc hoặc đã chạy trong phiên. Điều chưa đọc tới viết bằng giọng phỏng đoán kèm chữ "suy luận, chưa kiểm". Kết quả do subagent báo là lời khai: lệnh kiểm chính của nó được chạy lại trước khi báo như sự thật, phần không chạy lại thì ghi rõ nguồn và trạng thái.
- **Lời nhắc của hook `Stop` là chỗ cần kiểm, không phải bằng chứng.** Hook chỉ đọc chữ của tin nhắn cuối. Mỗi câu hook trích được đối chiếu với file hay lệnh trước khi sửa; câu đúng thì giữ và thêm nguồn. Hook không soát tin nhắn gửi lại, nên các dòng gửi lại được kiểm với file trước khi gửi.
- **Tìm chỗ bác.** Với khẳng định chính, `git grep` trong `Decisions.md`, `Progress.md`, `docs/internal/history/` và mã tìm điều trái với nó. Câu trả lời dẫn tới một quyết định của người bảo trì hay một thay đổi `Decisions.md` thì giao `auditor` kiểm các khẳng định trước khi gửi, chỉ nêu câu hỏi và danh sách khẳng định.
- **Đủ ngay lần gửi đầu.** Trước khi gửi kế hoạch hay câu trả lời, tìm điều người bảo trì sẽ thấy thiếu nếu hỏi "đủ chưa?" và bổ sung luôn. Trước khi đề xuất một luật mới, lập bảng các trường hợp nó phải xử lý và kiểm luật trên từng hàng.
- **Nhận sai ngay khi thấy.** File, log hay test chứng minh một câu trả lời, số đo hay thay đổi trước đó sai thì thu hồi ở câu đầu của tin nhắn kế tiếp, kèm chỗ sai, hệ quả và cách sửa. Không làm nhẹ đi và không nhận sai theo phỏng đoán khi chưa kiểm.

## Điều phối

Phiên Claude Code chính là **agent điều phối**: tự làm việc, chạy mọi lần chạy chiếm màn hình, kiểm chứng và commit. Subagent trong `.claude/agents/` là công cụ, dùng khi giao đi giúp được việc. Việc đọc hay dò rộng mà phiên chính chỉ cần kết luận giao `researcher` hay `Explore`. Các việc độc lập, không sửa chung file giao `developer` song song. Kiểm độc lập giao `auditor`: thay đổi hành vi gõ, trước khi đóng mốc và câu trả lời có sức nặng (mục "Báo cáo").

- **Bản giao việc** nêu phạm vi, file được sửa, tiêu chí xong và chỗ ghi kết quả (mục "Nguồn chuẩn"). Luật của từng vùng mã tự nạp theo đường dẫn, nên bản giao việc không chép luật. Một tính năng là một bản giao việc phủ mọi phần nó chạm tới (mã, cửa sổ, tài liệu, canvas). Đo một lần rồi dùng lại số đo. Việc tiếp nối việc của một agent thì gọi lại chính agent đó, tối đa hai lượt; từ lượt thứ ba giao agent mới với bản giao việc gọn.
- **Model theo loại việc.** Thiết kế, quyết định, kiểm toán và chẩn đoán dùng model mạnh nhất. Script, công cụ đo, chụp canvas, ghi tài liệu từ báo cáo có sẵn và sửa chữ dùng sonnet. Tra một chỗ hay đối chiếu cơ học dùng haiku.
- **Ai chạy script.** Script có tác dụng phụ ngoài `none`, `builds`, `writes repo files` và `network` (dòng `# Side effects:`, chú giải ở `scripts/README.md`) do agent điều phối chạy ở tiền cảnh; hook `.claude/hooks/guard-scripts.sh` chặn subagent chạy chúng. Riêng `scripts/dev/clean-dau.sh --yes` (gỡ Dấu khỏi máy) do người bảo trì tự chạy.
- **Lần chạy chiếm màn hình** (script mở app, gõ hay bấm; mở app thật; gõ thử tự động) chỉ chạy khi người bảo trì đã đồng ý trong chat, ở mọi chế độ quyền của Claude Code, vì phím của người đang dùng máy làm hỏng phép đo. Agent build và kiểm offline xong trước, rồi hỏi một lần cho cả việc: chạy gì, app nào mở, khoảng bao lâu theo bảng thời gian ở CONTRIBUTING mục "Chọn test theo thay đổi". Lời đồng ý chỉ áp cho các lần chạy đã nêu. Yêu cầu đã gọi tên đúng lần chạy (như `/dogfood` hay "chạy L3") là lời đồng ý cho lần chạy đó; agent báo một dòng rồi chạy. Quy trình chạy và dọn máy ở `docs/internal/RealRuns.md`.
- **Mỗi mạch việc một phiên.** Xong một mạch việc hoặc khi ngữ cảnh đã dài, ghi trạng thái vào `Progress.md` rồi đề xuất phiên mới. Phiên mới chỉ mở cho một mạch việc khác hẳn; việc nảy ra trong lúc làm thì làm ngay trong phiên đang có. Phiên do một phiên khác mở không mở thêm phiên nào; việc nó không làm được thì báo về phiên đã mở nó.
- Lệnh `/milestone M#` chạy trọn một mốc, `/audit` kiểm tra toàn repo, `/dogfood` tự gõ như người dùng thật (chiếm màn hình), `/advisor <yêu cầu>` viết yêu cầu ngắn thành prompt đầy đủ.

## Nguồn chuẩn

- **Mỗi sự kiện chỉ ghi ở một chỗ; nơi khác dẫn tới.**
  - Quyết định nằm ở `Decisions.md`, kể cả phương án đã loại (mục "Đã cân nhắc và loại bỏ"); nơi khác dẫn số D/N, không chép nội dung. Thông tin ở đâu trái với `Decisions.md` thì theo `Decisions.md` và sửa chỗ lệch.
  - Nghiên cứu nằm ở `docs/internal/research/`. Số đo giao diện nằm ở `docs/internal/research/SystemSettingsReference.md` và script kiểm. Số đo gõ theo từng app nằm ở `docs/internal/Compatibility.md`. Số đo và quan sát khác nằm ở nhật ký của mốc (`docs/internal/history/LogM#.md`).
  - Trạng thái ở mức mốc nằm ở `docs/Overview.md`, cập nhật khi mở hay đóng mốc và khi phát hành. Việc đang làm nằm ở `Progress.md`.
  - Lý do của một thay đổi và bằng chứng đã kiểm nó nằm ở commit message. `Architecture.md` tả cấu trúc, không chép số. Mã được dẫn bằng tên kiểu hay hàm, không bằng số dòng.
  - Luật làm việc của agent nằm ở file này và các file trong mục "Luật theo loại việc". Luật của một vùng mã nằm ở file luật theo đường dẫn của vùng đó. File agent trong `.claude/agents/` chỉ nêu vai trò, quyền và mẫu báo cáo. Điều mà cấu hình (`.claude/settings.json`, hook) đã ép hết thì không viết lại thành luật chữ.
  - Nhận xét về cách agent làm việc được rút thành luật bằng lời trung tính rồi ghi vào file luật mà việc đó nạp. Auto memory của Claude Code chỉ giữ điều riêng của một máy và đường dẫn tới chỗ khác, không giữ luật trái với repo.
- **Đổi quyết định** (người bảo trì đã chốt hoặc đã giao trong chat, hay quyết định về hành vi gõ): sửa `Decisions.md` trước, ghi lý do, trong cùng commit với thay đổi. Sau đó sửa artboard và mọi chỗ còn cách nói cũ trong cùng lượt.

## Quyết định và lời hứa

- **Đối chiếu sổ quyết định trước mọi câu trả lời, đề xuất hay thay đổi.** Thay đổi mâu thuẫn với một nguyên tắc (N1–N5) hay quyết định (D…) thì nêu mâu thuẫn; ai đổi quyết định đó theo mục "Việc của agent và việc của người bảo trì".
- **Câu hỏi không phải quyết định.** Tin nhắn người bảo trì cân nhắc giữa các phương án được trả lời bằng một đề xuất có lý do. Câu hỏi về hành vi gõ thì agent tự chốt; câu hỏi khác chưa có lời chốt thì chưa sửa `Decisions.md` hay canvas.
- **Hành vi gõ chọn theo ý người gõ.** Bộ gõ chỉ thấy phím: cùng một chuỗi phím có thể là từ tiếng Việt hay từ tiếng Anh ("express␣⌫⌫s␣" có thể là "express" hay "ếp"). Vì vậy không gọi một đầu ra là "chữ người gõ muốn" khi chuỗi phím hợp với cả hai. Phương án tốt hơn là phương án ít từ ra sai hơn khi đo ở cả hai phía, cho cùng chữ với cùng chuỗi phím theo một luật nói được thành lời, và khi đoán sai thì sửa lại bằng ít phím. Agent tự chọn theo các tiêu chí đó. Cách dựng, đo và ghi các bản thử ở `Packages/DauEngine/CLAUDE.md`.
- **Chốt theo số đo đã có.** Số máy hay số lượt đo ít không phải lý do hoãn chốt hay ghi quyết định là "tạm". Phạm vi phép đo (máy nào, mấy lượt) ghi cạnh con số; số mới nói khác thì sửa quyết định.

## Quy ước mã nguồn

- Giấy phép GPLv3 cho toàn bộ repo. Engine là của Dấu, viết từ đầu bằng Swift; không chép mã từ OpenKey hay UniKey.
- OpenKey là tài liệu tham khảo, không phải đáp án (D10). Mã OpenKey clone **ra ngoài repo**; hiểu biết ghi bằng lời của mình vào `docs/internal/research/OpenKeyNotes.md`.
- Tên định danh, comment và commit message bằng tiếng Anh. Chuỗi giao diện nằm trong String Catalog, khoá là câu tiếng Anh, có bản tiếng Việt (D41 (Ngôn ngữ giao diện)).
- Không ghi bí mật (chứng chỉ, mật khẩu, khoá EdDSA, token) vào repo hay log. Dùng biến môi trường hay GitHub secrets; mẫu cấu hình chứa giá trị giả.
- Quy ước Swift, Xcode, script, test và tên file ở `docs/internal/CodeConventions.md`. File đó chỉ tự nạp khi đã chạm một file mã, nên trước khi đặt tên cho một file mới thì đọc mục "Tên file" của nó.

## Viết tài liệu

Luật viết đầy đủ ở [`docs/CLAUDE.md`](docs/CLAUDE.md). Các luật dưới đây áp cho mọi thay đổi, kể cả khi chỉ sửa mã:

- **Đổi mã thì sửa tài liệu trong cùng commit.** Đổi hành vi, tên kiểu, tên script hay tuỳ chọn thì tự soát như ý dưới.
- **Tự soát trước khi commit.** Đọc lại tài liệu đã sửa. `git grep` trong `docs/`, các `CLAUDE.md`, CONTRIBUTING, README và `.claude/` tìm tên, cách nói, số mục mà thay đổi làm lỗi thời, kể cả chỗ dẫn tới tiêu đề vừa đổi, rồi sửa hết trong cùng lượt. Dùng `git grep`, vì `.claude/worktrees/` chứa bản sao cũ của repo mà grep thường cũng đọc.
- **Không để lệch, dù nhỏ.** Bản tiếng Anh và bản tiếng Việt nói cùng một ý. Mã, catalog, canvas (cả bản chụp `docs/canvas/`) và tài liệu khớp nhau. Câu lỗi thời, phép đo không ai cần hay việc "chờ người bảo trì" về chi tiết vặt được sửa ngay trong lượt rồi báo ngắn.
- **Ngữ cảnh gọn.** Đọc file lớn bằng `grep`, `jq` hay theo đoạn. Kiểm toán một lần ở cuối mạch việc, theo phạm vi của diff; lượt kiểm toán lại chỉ xem các mục chặn.
- **Repo là công khai.** Quyết định và yêu cầu ghi bằng lời trung tính, không trích lời hay nhận xét của người bảo trì. Không ghi máy ở đâu hay của ai, tên máy, tên tài khoản, nơi làm việc; máy phát triển gọi theo chip (máy M1, máy M3 Max). Log và bản ghi thô ở `build/` (git bỏ qua); repo chỉ giữ kết luận, số đo tổng hợp và lệnh chạy lại.

## Commit

- **Một việc đã kiểm chứng là một commit**; diff lớn thì một commit cho mỗi vùng mã. `Progress.md` và nhật ký mốc sửa trong cùng commit với việc chúng ghi lại.
- **Commit message** theo Conventional Commits; tiêu đề nói thay đổi là gì. Thân không quá 6 dòng: vì sao đổi, rồi một dòng bằng chứng gồm lệnh kiểm và kết quả. Thân không liệt kê file, không kể diễn biến hay ai kiểm, không chép điều tài liệu đã ghi; thay đổi phụ đáng nói là commit riêng. Hook `.githooks/commit-msg` kiểm dạng của message.
- **Sửa commit chưa push thì gộp vào nó** (`git commit --fixup` rồi `git rebase --autosquash`, hoặc `git reset --soft` với các commit cuối), không thêm commit "sửa lại". Commit mà mã của nó đã ghi ở cột `fix` của `scripts/check-mutants/*.tsv` thì không gộp, vì gộp đổi mã đó. Trước mỗi lần push, xem `git log origin/main..` và chỉ gộp commit sửa commit khác. Không bao giờ viết lại `main` đã push (`docs/internal/Releasing.md`, đoạn "Số build").
- **Commit khi subagent đang chạy** dùng `git commit --only <paths>` để không cuốn theo file subagent đã stage; dặn subagent làm như vậy.

## Luật theo loại việc

Mỗi file dưới đây ghi các đường dẫn nó áp vào ở khối `paths:` đầu file và có một symlink trong `.claude/rules/`. Claude Code nạp file đó khi Read, Write, Edit, `cat` hay `head` một file khớp; Glob, Grep, `git grep` và chạy script thì không, nên việc chỉ chạm file khớp qua các lệnh đó thì đọc file luật trước. File luật mới cần thêm vào danh sách `files` của `.claude/hooks/rules-changed.sh`, hook đưa luật sửa giữa phiên tới các phiên và subagent đang chạy.

- [`docs/CLAUDE.md`](docs/CLAUDE.md): viết tài liệu, kể cả README, CONTRIBUTING, `Progress.md`, nhật ký mốc và `.claude/`.
- [`docs/internal/RealRuns.md`](docs/internal/RealRuns.md): chạy thật (script, app, bộ gõ đã cài), đo và chẩn đoán lỗi. Đọc trước mọi lần chạy thật, phép đo hay lần chẩn đoán.
- [`scripts/CLAUDE.md`](scripts/CLAUDE.md): đo độ đúng khi gõ, gồm mọi lượt gõ thử (script, `/dogfood`) và câu thử trong test (`Packages/*/Tests/`).
- [`Packages/DauEngine/CLAUDE.md`](Packages/DauEngine/CLAUDE.md): engine, gồm luật gõ, test của nó và cách chọn giữa các bản thử của hành vi gõ.
- [`Apps/DauInputMethod/CLAUDE.md`](Apps/DauInputMethod/CLAUDE.md): bộ gõ (InputMethodKit) và `DauInputMethodCore`.
- [`Apps/Dau/CLAUDE.md`](Apps/Dau/CLAUDE.md): giao diện (app chủ, trang web, canvas), canvas trước, mã sau. Đọc trước mọi thay đổi giao diện, kể cả trang web.
- [`docs/internal/CodeConventions.md`](docs/internal/CodeConventions.md): quy ước Swift, Xcode, script, test và tên file.
- [`docs/internal/CodeComments.md`](docs/internal/CodeComments.md): mã tự nói trước, comment sau; comment không kể lịch sử.

## Lệnh thường dùng

Mọi script và tác dụng phụ ở [`scripts/README.md`](scripts/README.md); mọi bộ test ở [CONTRIBUTING.md](CONTRIBUTING.md) mục "Chạy test". Đầu ra cho agent kết thúc bằng khối `--- tóm tắt` và dòng `==> ok|warn|fail` (`scripts/README.md` mục "Đầu ra cho agent").

- `brew install xcodegen && xcodegen generate` — sinh `Dau.xcodeproj`.
- `scripts/dev/doctor.sh` — máy thiếu gì để build, test, chạy Dấu, kèm lệnh sửa.
- `scripts/dev/install-app.sh` — script cài duy nhất (D37 (Cài bộ gõ)): không tham số là bản Release của HEAD, `--main` là của `origin/main`, `--ref <commit>` là của commit khác, `--debug` là bản Debug của cây làm việc.
- `swift test --package-path Packages/DauEngine` — test engine; `Packages/DauInputMethodCore` cho logic của bộ gõ, `Apps/Dau/Tests` cho app chủ.
