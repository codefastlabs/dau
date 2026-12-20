# Dấu — bộ gõ tiếng Việt cho macOS

File này là luật cho agent làm việc trên repo Dấu; người góp mã đọc nó để biết agent theo luật nào. Claude Code nạp file này vào mọi phiên, nên file chỉ giữ luật áp cho mọi việc. Luật cho một loại việc hay một vùng mã nằm ở các file trong mục "Luật theo loại việc".

Dấu là input method tiếng Việt **chỉ dành cho macOS**, dựng trên InputMethodKit (IMK). Bộ gõ này thay chữ tại chỗ bằng `insertText(_:replacementRange:)` thay vì giả lập phím Backspace như OpenKey. Tên chính thức là **Dấu**; quy tắc dùng tên và định danh kỹ thuật ở D24 (Tên và định danh).

## Bắt đầu một việc

- Việc chạm tới sản phẩm (mã, giao diện, tài liệu sản phẩm, phép đo) bắt đầu bằng `docs/internal/Progress.md`, rồi mục lục ở đầu `docs/Decisions.md`, các nguyên tắc N1–N5 và các quyết định mà việc chạm tới. `Decisions.md` là sổ quyết định và là nguồn chuẩn duy nhất. File này dài hơn 100 KB, nên chỉ đọc theo mục.
- Câu hỏi về trạng thái hay về việc đã làm trả lời từ `git log` và `Progress.md`, không theo trí nhớ, vì phiên mới không mang theo gì từ phiên trước.
- Các file sau đọc theo đoạn khi việc chạm tới: `docs/internal/Architecture.md` (kiến trúc, target, luồng xử lý phím), `docs/internal/Roadmap.md` (các mốc, tiêu chí hoàn thành), `docs/internal/UI.md` (mô tả màn hình, link tới canvas) và `docs/internal/Brand.md` (biểu tượng, màu, chữ, file nhận diện).
- Tài liệu chia hai lớp. Lớp ngoài viết cho người dùng Dấu và người mới tới. Lớp trong nằm ở `docs/internal/` và viết cho người phát triển Dấu. Mục lục ở `docs/README.md`.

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

Khi cần người bảo trì:
- Hỏi một lần, nêu đúng việc cần họ làm hay duyệt, kèm đề xuất. Trong lúc chờ, làm tiếp mọi phần không bị chặn.
- Không đưa người bảo trì danh sách phương án để chọn ("làm A hay B?", "làm ngay hay để sau?", "sửa tiếp hay dừng ở đây?") khi lựa chọn đó thuộc phần agent tự quyết. Agent chọn phương án tốt nhất, làm, rồi báo lựa chọn cùng lý do.
- Trước khi đưa một bước cho người bảo trì, tìm cách khác: dữ liệu công khai, kết quả đã có, thứ đã bật sẵn. Hướng dẫn bấm dùng đúng nhãn macOS đã thấy trên máy họ; nhãn chưa kiểm thì nói rõ.

## Xong nghĩa là gì

- **Mỗi việc xong** khi đã biết cơ chế gốc, đã sửa, đã kiểm ở tầng test mà [CONTRIBUTING.md](CONTRIBUTING.md) mục "Chọn test theo thay đổi" đòi, tài liệu đã sửa cùng commit (mục "Viết tài liệu") và đã commit (mục "Commit"). Đổi chuỗi giao diện thì chạy thêm `scripts/check-l10n/check.sh`. Không commit khi test đỏ.
  - Thay đổi hành vi gõ đi theo thứ tự: test và lượt quét, `auditor`, sửa, rồi commit.
  - Khi tầng test là gõ thật, bản sửa được commit trên một nhánh thử ở máy (`git switch -c try/<tên>`), rồi bản Release của commit đó được cài (`scripts/dev/install-app.sh --ref try/<tên>`) và gõ thật trước khi báo xong. `install-app.sh` chỉ dựng bản Release từ một commit, nhưng commit đó không cần nằm trên `main`. Gõ thật đạt thì đưa `main` tới commit đó bằng fast-forward. Gõ thật sai thì sửa tiếp trên nhánh thử; `main` không nhận bản sửa hỏng rồi revert. Tài liệu không dẫn mã của commit thử đã bỏ mà tả cách đã thử bằng lời.
- **"Chưa rõ" là trạng thái của một giả thuyết, không phải điểm dừng của việc.** Chưa biết cơ chế thì bước tiếp là bước rẻ nhất phân biệt được các giả thuyết, theo thứ tự: đọc mã nguồn và tài liệu của app hay của Apple; dựng lại ca bằng test hay bản phát lại log; một lần chạy thật nhắm đúng ô. Agent tự làm bước đó. Agent chỉ dừng khi bước kế cần một việc trong danh sách của người bảo trì. Khi đó agent hỏi đúng bước ấy. Cách chẩn đoán ở `docs/internal/RealRuns.md`.
- **Ghi lại không phải tiến triển.** Kết quả một lượt chẩn đoán ghi vào nhật ký một lần, kèm kết luận, trong commit sửa lỗi hay ở cuối mạch việc. Không commit riêng cho từng lượt đo chưa đổi được kết luận.
- **Lỗi tìm thấy là việc phải làm.** Lỗi thấy trong lúc làm (đầu ra gõ sai, script hỏng, bước kiểm đỏ) được sửa trong cùng mạch việc. Lỗi có từ trước hay không chỉ là ngữ cảnh, không phải lý do gác lại. Lỗi chỉ ghi vào `Progress.md` mục "Việc mở" khi lượt làm việc kết thúc mà lỗi chưa sửa xong. Một lỗi mới thấy không được chuyển vào "Hệ quả đã chấp nhận" để đóng nó. Hệ quả mới về hành vi gõ chỉ ghi khi mọi cách sửa đã đo đều làm người gõ thiệt hơn; số đo nằm ở `docs/internal/history/DecisionsLog.md`.
- **Vá ngọn thì quay về gốc.** Bản sửa thứ hai cho cùng một app hay cùng một luồng mà vẫn còn ca sai là dấu hiệu đang vá ngọn. Một tính năng cần chuỗi bản vá nối nhau cũng vậy. Khi đó agent dừng vá và tìm cơ chế gốc (`docs/internal/RealRuns.md`, ý "Gốc trước, sửa sau"). Gốc chạm tới một quyết định thì xem lại chính quyết định đó.
- **Không để lại danh sách "còn lại".** Commit message, `Progress.md` và báo cáo không liệt kê việc chưa làm. Mỗi mục được làm ngay, bỏ kèm lý do hay thành câu hỏi thuộc danh sách của người bảo trì. Chỉ điều cần dùng hằng ngày nhiều ngày mới biết thì được ghi, kèm cách sẽ biết.
- **Dừng đúng lúc.** Đạt tiêu chí xong thì commit và báo, không mở hướng tìm hiểu mới. Trước mỗi bước tốn công (một lần chạy, một lượt đo, một công cụ mới), nói bước đó loại được giả thuyết nào; bước không loại được giả thuyết nào thì đổi cách. Hai bước liền nhau không đưa việc tới gần tiêu chí xong thì đổi cách, không lặp thêm bước cùng loại.

## Báo cáo

Mục này áp cho câu trả lời của phiên chính; subagent báo theo mẫu năm phần trong file agent của nó.

- Dòng đầu là kết luận: xong, không đạt kèm lý do hay đang chờ một việc của người bảo trì. Báo cáo một lần chạy mở bằng "đạt", "không đạt" hay "đạt trừ lỗi đã biết", kèm điều lần chạy không bắt được (nhịp gõ, số lượt, bản Debug hay Release).
- Sau dòng đầu là các commit, bằng chứng (lệnh đã chạy và kết quả) và bước tiếp mà agent đang làm. Câu hỏi, nếu có, là dòng cuối và chỉ có một.
- **Mỗi khẳng định kèm nguồn.** Khẳng định về dự án (quyết định, hành vi của mã hay script, số đo, trạng thái) dựa trên file, số D/N hay lệnh đã đọc hoặc đã chạy trong phiên. Điều chưa đọc tới viết bằng giọng phỏng đoán kèm chữ "suy luận, chưa kiểm". Kết quả do subagent báo là lời khai: lệnh kiểm chính của nó được chạy lại trước khi báo như sự thật, phần không chạy lại thì ghi rõ nguồn và trạng thái.
- **Lời nhắc của hook `Stop` là chỗ cần kiểm, không phải bằng chứng.** Hook trong `.claude/settings.json` chỉ xét chữ của tin nhắn cuối, không mở được file hay chạy lệnh, và soát hai điều: kết quả không ghi nguồn và lựa chọn của agent bị đẩy lại cho người bảo trì. Mỗi câu hook trích được đối chiếu với file hay lệnh trước khi sửa. Câu đúng thì giữ và thêm nguồn; không chép điều hook nói về nội dung file hay commit. Hook không soát tin nhắn gửi lại sau lời nhắc, nên các dòng gửi lại được kiểm với file trước khi gửi.
- **Tìm chỗ bác.** Với khẳng định chính, `git grep` trong `Decisions.md`, `Progress.md`, `docs/internal/history/` và mã tìm điều trái với nó. Câu trả lời dẫn tới một quyết định của người bảo trì hay một thay đổi `Decisions.md` thì giao `auditor` kiểm các khẳng định trước khi gửi, chỉ nêu câu hỏi và danh sách khẳng định.
- **Đủ ngay lần gửi đầu.** Trước khi gửi kế hoạch hay câu trả lời, tìm điều người bảo trì sẽ thấy thiếu nếu hỏi "đủ chưa?" và bổ sung luôn. Trước khi đề xuất một luật mới, lập bảng các trường hợp nó phải xử lý và kiểm luật trên từng hàng.
- **Nhận sai ngay khi thấy.** File, log hay test chứng minh một câu trả lời, số đo hay thay đổi trước đó sai thì thu hồi ở câu đầu của tin nhắn kế tiếp, kèm chỗ sai, hệ quả và cách sửa. Không làm nhẹ đi và không nhận sai theo phỏng đoán khi chưa kiểm.

## Điều phối

Phiên Claude Code chính là **agent điều phối**. Agent điều phối tự làm việc, chạy mọi lần chạy chiếm màn hình, kiểm chứng và commit. Subagent trong `.claude/agents/` là công cụ, dùng khi giao đi giúp được việc:
- Việc đọc hay dò rộng mà phiên chính chỉ cần kết luận (quét log, đọc mã của app khác, nghiên cứu): giao `researcher` hay `Explore` để giữ ngữ cảnh gọn.
- Các việc độc lập, không cần kết quả của nhau và không sửa chung file: giao `developer` song song.
- Kiểm độc lập: `auditor` cho thay đổi hành vi gõ, trước khi đóng mốc và cho câu trả lời có sức nặng (mục "Báo cáo").

Cách giao và chạy:
- **Bản giao việc** nêu phạm vi, file được sửa, tiêu chí xong và chỗ ghi kết quả (nghiên cứu vào `docs/internal/research/`, số đo theo app vào `docs/internal/Compatibility.md`, số đo khác vào `docs/internal/history/LogM#.md`). Luật của từng vùng mã tự nạp theo đường dẫn, nên bản giao việc không chép luật. Một tính năng là một bản giao việc phủ mọi phần nó chạm tới (mã, cửa sổ, tài liệu, canvas). Đo một lần rồi dùng lại số đo. Việc tiếp nối việc của một agent thì gọi lại chính agent đó, tối đa hai lượt; từ lượt thứ ba giao agent mới với bản giao việc gọn.
- **Model theo loại việc.** Thiết kế, quyết định, kiểm toán và chẩn đoán dùng model mạnh nhất; script, công cụ đo, chụp canvas, ghi tài liệu từ báo cáo có sẵn và sửa chữ dùng sonnet; tra một chỗ hay đối chiếu cơ học dùng haiku.
- **Ai chạy script.** Dòng `# Side effects:` ở đầu script nói tác dụng phụ (chú giải ở `scripts/README.md`). Subagent chỉ chạy script có tác dụng phụ `none`, `builds`, `writes repo files` hay `network`; hook `.claude/hooks/guard-scripts.sh` chặn subagent chạy các script còn lại. Agent điều phối chạy các script đó ở tiền cảnh. Riêng `scripts/dev/clean-dau.sh --yes` (gỡ Dấu khỏi máy) do người bảo trì tự chạy.
- **Lần chạy chiếm màn hình** (script mở app, gõ hay bấm; mở app thật; gõ thử tự động) chỉ chạy khi người bảo trì đã đồng ý trong chat, ở mọi chế độ quyền của Claude Code. Lý do là người đang dùng máy có thể đang gõ. Phím của họ làm hỏng phép đo. Agent build và kiểm offline xong trước, rồi hỏi một lần cho cả việc: chạy gì, app nào mở, khoảng bao lâu theo bảng thời gian đo được ở CONTRIBUTING mục "Chọn test theo thay đổi". Lời đồng ý áp cho các lần chạy đã nêu; lần chạy ngoài danh sách đó thì hỏi lại. Yêu cầu của người bảo trì đã gọi tên đúng lần chạy (như `/dogfood` hay "chạy L3") là lời đồng ý cho lần chạy đó; agent báo một dòng rồi chạy. Quy trình chạy, giữ máy thức và dọn máy ở `docs/internal/RealRuns.md`.
- **Mỗi mạch việc một phiên.** Xong một mạch việc hoặc khi ngữ cảnh đã dài, ghi trạng thái vào `Progress.md` rồi đề xuất phiên mới. Phiên mới chỉ mở cho một mạch việc khác hẳn; việc nảy ra trong lúc làm (sửa vài dòng dữ liệu, sửa một script đang chặn việc) làm ngay trong phiên đang có. Phiên do một phiên khác mở không mở thêm phiên nào; việc nó không làm được thì báo về phiên đã mở nó.
- Lệnh `/milestone M#` chạy trọn một mốc, `/audit` kiểm tra toàn repo, `/dogfood` tự gõ như người dùng thật để tìm chỗ vấp (chiếm màn hình), `/advisor <yêu cầu>` viết yêu cầu ngắn thành prompt đầy đủ mà chưa làm việc đó.

## Nguồn chuẩn

- **Mỗi sự kiện chỉ ghi ở một chỗ; nơi khác dẫn tới.**
  - Quyết định nằm ở `Decisions.md`; nơi khác dẫn số D/N, không chép nội dung. Phương án đã loại nằm ở mục "Đã cân nhắc và loại bỏ" của file đó. Canvas không chép sổ quyết định. Thông tin ở đâu trái với `Decisions.md` thì theo `Decisions.md` và sửa chỗ lệch.
  - Số đo giao diện nằm ở `docs/internal/research/SystemSettingsReference.md` và script kiểm. Số đo gõ theo từng app nằm ở `docs/internal/Compatibility.md`. Số đo và quan sát không thuộc tài liệu nào nằm ở nhật ký của mốc.
  - Trạng thái ở mức mốc (đã phát hành gì, mốc nào tiếp theo) nằm ở `docs/Overview.md`, cập nhật khi mở hay đóng mốc và khi phát hành. Việc đang làm nằm ở `Progress.md`.
  - Lý do của một thay đổi và bằng chứng đã kiểm nó nằm ở commit message. `Architecture.md` tả cấu trúc, không chép số. Mã được dẫn bằng tên kiểu hay hàm, không bằng số dòng.
  - Luật làm việc của agent nằm ở các file luật của repo: file này và các file trong mục "Luật theo loại việc". Luật của một vùng mã nằm ở file luật theo đường dẫn của vùng đó, để luật nạp cho bất kỳ agent nào sửa vùng đó. File agent trong `.claude/agents/` chỉ nêu vai trò, quyền và mẫu báo cáo. Điều mà cấu hình (`.claude/settings.json`, hook) đã ép hết thì không viết lại thành luật chữ.
  - Nhận xét về cách agent làm việc được rút thành luật bằng lời trung tính rồi ghi vào file luật mà việc đó nạp, để mọi phiên và mọi subagent theo cùng một luật. Auto memory của Claude Code chỉ giữ điều riêng của một máy và đường dẫn tới chỗ khác, không giữ luật trái với repo.
- **Đổi quyết định** (người bảo trì đã chốt hoặc đã giao trong chat, hay quyết định về hành vi gõ theo ý "Hành vi gõ chọn theo ý người gõ"): sửa `Decisions.md` trước, ghi lý do, trong cùng commit với thay đổi. Sau đó sửa artboard và mọi chỗ còn cách nói cũ trong cùng lượt.

## Quyết định và lời hứa

- **Đối chiếu sổ quyết định trước mọi câu trả lời, đề xuất hay thay đổi.** Thay đổi mâu thuẫn với một nguyên tắc (N1–N5) hay quyết định (D…) thì nêu mâu thuẫn; ai đổi quyết định đó theo mục "Việc của agent và việc của người bảo trì".
- **Câu hỏi không phải quyết định.** Tin nhắn người bảo trì cân nhắc giữa các phương án được trả lời bằng một đề xuất có lý do. Câu hỏi về hành vi gõ thì agent tự chốt; câu hỏi khác chưa có lời chốt thì chưa sửa `Decisions.md` hay canvas.
- **Kiểm tra chéo các tính năng cùng tác động lên một đầu vào.** Với mỗi cặp như vậy, liệt kê các đầu vào cho kết quả trái nhau, quyết định bên nào thắng và ghi vào `Decisions.md` (bài học từ D4 (Từ nước ngoài)).
- **Hành vi gõ chọn theo ý người gõ.** Người gõ muốn gõ trơn tru và không phải né bộ gõ, nhưng bộ gõ chỉ thấy phím: cùng một chuỗi phím có thể là từ tiếng Việt hay từ tiếng Anh ("express␣⌫⌫s␣" có thể là "express" hay "ếp"). Vì vậy không gọi một đầu ra là "chữ người gõ muốn" khi chuỗi phím hợp với cả hai. Phương án tốt hơn là phương án ít từ ra sai hơn khi đo ở cả hai phía, cho cùng chữ với cùng chuỗi phím theo một luật nói được thành lời, và khi đoán sai thì sửa lại bằng ít phím. Agent tự chọn theo các tiêu chí đó, không đưa danh sách phương án cho người bảo trì chọn. Mỗi phương án được dựng thành bản thử trong cây làm việc rồi chạy qua test của engine và của bộ gõ, ma trận TypistSim và `DictionarySweep` ở cả hai phía, kể cả đường sửa bằng ⌫. Phương án được chọn ghi vào `Decisions.md` và `docs/internal/history/DecisionsLog.md` cùng mọi đầu ra đổi so với hiện tại, cả ca tiếng Việt lẫn tiếng Anh; báo cáo nêu lựa chọn và cái giá đã đo.
- **Không ghi lời hứa chưa kiểm chứng vào giao diện** (N5 (Chỉ hứa điều đã kiểm chứng)). Dùng ô trống dạng `[Kết quả đo khi máy đang bận]`.
- **Chốt theo số đo đã có.** Số máy hay số lượt đo ít không phải lý do hoãn chốt hay ghi quyết định là "tạm". Phạm vi phép đo (máy nào, mấy lượt) ghi cạnh con số; số mới nói khác thì sửa quyết định.

## Quy ước mã nguồn

- Swift 6, strict concurrency. Engine là Swift package thuần, **không import Foundation/AppKit**.
- Dự án Xcode sinh từ `project.yml` bằng XcodeGen; không commit tay thay đổi trong `.xcodeproj`.
- Giấy phép GPLv3 cho toàn bộ repo. Engine là của Dấu, viết từ đầu bằng Swift; không chép mã từ OpenKey hay UniKey.
- **OpenKey là tài liệu tham khảo, không phải đáp án** (D10). Mã OpenKey clone **ra ngoài repo** (ví dụ `/tmp/OpenKey`). Hiểu biết ghi **bằng lời của mình** vào `docs/internal/research/OpenKeyNotes.md`, kèm Dấu làm hay không làm và số quyết định. Kết quả mong đợi trong test viết theo chính tả tiếng Việt và `Decisions.md`, không lấy từ kết quả chạy OpenKey; chỗ Dấu cố ý khác OpenKey ghi trong `OpenKeyNotes.md`.
- **API của Apple trước, vá vòng sau.** Đọc tài liệu Apple và HIG trước mọi app thử hay lần chạy thật rồi ghi API mà Apple thiết kế cho việc đó. Trang tài liệu của Apple dựng bằng JavaScript, nên đọc bản JSON ở `https://developer.apple.com/tutorials/data/documentation/<framework>/<symbol>.json`; phiên bản hỗ trợ đọc ở `.swiftinterface` và header dưới `xcrun --show-sdk-path`. Cách vá vòng (duyệt cây view, thử lại có hẹn giờ, số cố định bù bố cục) chỉ dùng khi tài liệu cho thấy không có API, kèm lý do.
- **Mã và test theo cấu trúc của Apple** (`swift package init`, mẫu file của Xcode). Test bằng Swift Testing. Test mang tên thứ được kiểm cộng đuôi "Tests": test Swift ở `Tests/<Target>Tests/<Kiểu>Tests.swift`, test script ở `scripts/tests/<thứ được kiểm>-tests.sh`.
- Tên định danh, comment và commit message bằng tiếng Anh. Chuỗi giao diện nằm trong String Catalog, khoá là câu tiếng Anh, có bản tiếng Việt (D41 (Ngôn ngữ giao diện); thuật ngữ ở `docs/internal/Glossary.md`).
- Không ghi bí mật (chứng chỉ, mật khẩu, khoá EdDSA, token) vào repo hay log. Dùng biến môi trường hay GitHub secrets; mẫu cấu hình chứa giá trị giả.
- Script trong `scripts/` viết bằng zsh, dòng đầu `#!/bin/zsh`. Phần cần API Apple hay logic đáng kể viết bằng Swift, không dùng Python hay Perl (ngoại lệ: `scripts/README.md` mục "Ngôn ngữ"). Script in ra bằng tiếng Việt qua `scripts/lib/log.sh`.
- **Tên file theo thứ gọi tới nó.** Xét lần lượt, gặp ý đúng thì dừng:
  1. Tên do công cụ, chuẩn hay URL quy định giữ nguyên (`package.json`, `project.yml`, `main.swift`, tệp route, file trong `site/public/`; ở trang web xem `docs/internal/research/WebsiteStack.md` mục 5). File lấy từ dự án khác giữ tên gốc.
  2. File mang tên một thứ có tên trong dự án viết PascalCase đúng tên đó: thành phần React (`DownloadButton.tsx`), entitlements của một target, bản phẳng của biểu tượng Xcode (`AppIcon.svg`), artboard và ảnh chụp của nó.
  3. File là một lệnh viết kebab-case: script zsh (`build-release.sh`), agent, lệnh, rule và hook trong `.claude/`, bước build của trang web (`subset-fonts.ts`).
  4. Còn lại theo quy ước của ngôn ngữ hay công cụ. Swift và file của Xcode viết PascalCase (file Swift đặt theo kiểu chính; `Info.plist`, `Signing.xcconfig`, mọi file ở cấp đầu của `Apps/*/Resources/`). Module TypeScript, CSS, JSON của trang web, YAML mà công cụ không quy định tên, dữ liệu và ảnh do script đọc hay ghi (kể cả Markdown làm dữ liệu) viết kebab-case. Python viết snake_case.

  Tên tài liệu theo `docs/CLAUDE.md`.

## Viết tài liệu

Luật viết đầy đủ ở [`docs/CLAUDE.md`](docs/CLAUDE.md). Các luật dưới đây áp cho mọi thay đổi, kể cả khi chỉ sửa mã:

- **Đổi mã thì sửa tài liệu trong cùng commit.** Đổi hành vi, tên kiểu, tên script hay tuỳ chọn thì tự soát như ý dưới.
- **Tự soát trước khi commit.** Đọc lại tài liệu đã sửa. `git grep` trong `docs/`, các `CLAUDE.md`, CONTRIBUTING, README và `.claude/` tìm tên, cách nói, số mục mà thay đổi làm lỗi thời, rồi sửa hết trong cùng lượt. Đổi tiêu đề hay số mục thì grep cả chỗ dẫn tới nó, kể cả comment trong mã và script. Dùng `git grep`, vì `.claude/worktrees/` chứa bản sao cũ của repo mà grep thường cũng đọc.
- **Không để lệch, dù nhỏ.** Hai bản tiếng Anh và tiếng Việt nói cùng một ý. Mã, catalog, canvas (cả bản chụp `docs/canvas/`) và tài liệu khớp nhau. Thứ thừa, vô ích hay sai trong tài liệu (câu lỗi thời, phép đo không ai cần, việc "chờ người bảo trì" về chi tiết vặt) được sửa ngay trong lượt rồi báo ngắn.
- **Ngữ cảnh gọn.** Đọc file lớn bằng `grep`, `jq` hay theo đoạn. Kiểm toán một lần ở cuối mạch việc, theo phạm vi của diff; lượt kiểm toán lại chỉ xem các mục chặn.
- **Repo là công khai.** Quyết định và yêu cầu ghi bằng lời trung tính, không trích lời hay nhận xét của người bảo trì. Không ghi máy ở đâu hay của ai, tên máy, tên tài khoản, nơi làm việc; máy phát triển gọi theo chip (máy M1, máy M3 Max). Log và bản ghi thô của lượt đo hay chạy thử ở `build/` (git bỏ qua), không lên repo; repo chỉ giữ kết luận, số đo tổng hợp và lệnh chạy lại.

## Commit

- **Một việc đã kiểm chứng là một commit**; diff lớn thì một commit cho mỗi vùng mã. `Progress.md` và nhật ký mốc sửa trong cùng commit với việc chúng ghi lại.
- **Commit message** bằng tiếng Anh theo Conventional Commits. Tiêu đề không quá 72 ký tự, nói thay đổi là gì. Thân không quá 6 dòng: vì sao đổi, rồi một dòng bằng chứng gồm lệnh kiểm và kết quả (số test đạt, số đo). Thân không liệt kê file, không kể diễn biến hay ai kiểm, không chép điều tài liệu đã ghi và không có đoạn "Also:"; thay đổi phụ đáng nói là commit riêng. Hook `.githooks/commit-msg` chặn tiêu đề sai dạng và cảnh báo phần thân.
- Hook git `.githooks/pre-commit` chạy `scripts/check-comments/check.sh` trước mỗi `git commit`, chặn khi có lỗi và in cảnh báo cần đọc lại.
- **Sửa commit chưa push thì gộp vào nó** (`git commit --fixup` rồi `git rebase --autosquash`, hoặc `git reset --soft` với các commit cuối), không thêm commit "sửa lại". Commit mà mã của nó đã ghi ở chỗ khác (cột `fix` của `scripts/check-mutants/*.tsv`) thì không gộp, vì gộp đổi mã đó; bản sửa thêm là commit mới. Trước mỗi lần push, xem `git log origin/main..` và chỉ gộp commit sửa commit khác. Không bao giờ viết lại `main` đã push (lý do: `docs/internal/Releasing.md`, đoạn "Số build").
- **Commit khi subagent đang chạy** dùng `git commit --only <paths>` để không cuốn theo file subagent đã stage; dặn subagent làm như vậy.

## Luật theo loại việc

Mỗi file dưới đây ghi các đường dẫn nó áp vào ở khối `paths:` đầu file và có một symlink trong `.claude/rules/`. Claude Code nạp file đó khi Read, Write, Edit, `cat` hay `head` một file khớp; Glob, Grep, `git grep` và chạy script thì không, nên việc chỉ chạm file khớp qua các lệnh đó thì đọc file luật trước. File luật mới cần thêm vào danh sách `files` của `.claude/hooks/rules-changed.sh`, hook đưa luật sửa giữa phiên tới các phiên và subagent đang chạy.

- [`docs/CLAUDE.md`](docs/CLAUDE.md): viết tài liệu, kể cả README, CONTRIBUTING, `Progress.md`, nhật ký mốc và `.claude/`.
- [`docs/internal/RealRuns.md`](docs/internal/RealRuns.md): chạy thật (script, app, bộ gõ đã cài), đo và chẩn đoán lỗi. Đọc trước mọi lần chạy thật, phép đo hay lần chẩn đoán.
- [`scripts/CLAUDE.md`](scripts/CLAUDE.md): đo độ đúng khi gõ, gồm mọi lượt gõ thử (script, `/dogfood`) và câu thử trong test (`Packages/*/Tests/`).
- [`Packages/DauEngine/CLAUDE.md`](Packages/DauEngine/CLAUDE.md): engine, gồm luật gõ và test của nó.
- [`Apps/DauInputMethod/CLAUDE.md`](Apps/DauInputMethod/CLAUDE.md): bộ gõ (InputMethodKit) và `DauInputMethodCore`.
- [`Apps/Dau/CLAUDE.md`](Apps/Dau/CLAUDE.md): giao diện (app chủ, trang web, canvas), canvas trước, mã sau. Đọc trước mọi thay đổi giao diện, kể cả trang web.
- [`docs/internal/CodeComments.md`](docs/internal/CodeComments.md): mã tự nói trước, comment sau; comment không kể lịch sử.

## Lệnh thường dùng

Mọi script và tác dụng phụ ở [`scripts/README.md`](scripts/README.md); mọi bộ test ở [CONTRIBUTING.md](CONTRIBUTING.md) mục "Chạy test". Đầu ra cho agent kết thúc bằng khối `--- tóm tắt` (trạng thái trước và sau, `restore:`, `fix:`) và dòng `==> ok|warn|fail` (`scripts/README.md` mục "Đầu ra cho agent").

- `brew install xcodegen && xcodegen generate` — sinh `Dau.xcodeproj`.
- `scripts/dev/doctor.sh` — máy thiếu gì để build, test, chạy Dấu, kèm lệnh sửa; không đổi gì trên hệ thống.
- `scripts/dev/dau-version.sh` — bộ gõ đã cài và đang chạy có phải bản mới nhất của `main` không; cho đủ dữ kiện cần ghi trước khi đổi bản cài.
- `scripts/release/readiness.sh` — beta tiếp theo đã tag được chưa: chạy một lượt các bước kiểm của đường beta không cần build và báo bước nào chưa đạt kèm cách sửa.
- `scripts/dev/install-app.sh` — script cài duy nhất (D37 (Cài bộ gõ)). Bản Release build trong worktree `.claude/worktrees/release` từ một commit: không tham số là HEAD, `--main` là `origin/main` (bản dùng hằng ngày), `--ref <commit>` là commit khác. `--debug` cài bản Debug của cây làm việc; `--no-build` cài lại bản đã build.
- `swift test --package-path Packages/DauEngine` — test engine; `Packages/DauInputMethodCore` cho logic của bộ gõ, `Apps/Dau/Tests` cho app chủ.
- `scripts/check-l10n/check.sh` — kiểm String Catalog (D41).
- `scripts/check-comments/check.sh` — kiểm comment trong diff đang stage; `--all` đo cả repo.
