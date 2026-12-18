# Dấu — bộ gõ tiếng Việt cho macOS

File này là luật cho agent làm việc trên repo Dấu; người góp mã đọc nó để biết agent theo luật nào. Claude Code nạp file này vào mọi phiên, nên file chỉ giữ luật áp cho mọi việc. Luật cho một loại việc nằm ở các file trong mục "Luật theo loại việc".

Dấu là input method tiếng Việt **chỉ dành cho macOS**, dựng trên InputMethodKit (IMK). Bộ gõ này thay chữ tại chỗ bằng `insertText(_:replacementRange:)` thay vì giả lập phím Backspace như OpenKey. Tên chính thức là **Dấu**; quy tắc dùng tên và định danh kỹ thuật ở D24 (Tên và định danh).

## Bắt đầu một việc

- Việc chạm tới sản phẩm (mã, giao diện, tài liệu sản phẩm, phép đo) bắt đầu bằng `docs/internal/Progress.md` (đang ở đâu, việc đang chờ, việc mở). Sau đó đọc `docs/Decisions.md` theo đoạn: mục lục ở đầu file, các nguyên tắc N1–N5, rồi mọi quyết định liên quan tới việc đang làm. `Decisions.md` là sổ quyết định và là nguồn chuẩn duy nhất.
- Câu hỏi nhỏ và việc chỉ chạm quy trình của agent (các `CLAUDE.md`, `.claude/`) đọc hai file trên khi câu trả lời cần tới chúng.
- Các file sau đọc theo đoạn khi việc chạm tới: `docs/internal/Architecture.md` (kiến trúc, target, luồng xử lý phím), `docs/internal/Roadmap.md` (các mốc, tiêu chí hoàn thành), `docs/internal/UI.md` (mô tả màn hình, link tới canvas) và `docs/internal/Brand.md` (biểu tượng, màu, chữ, file nhận diện).
- Tài liệu chia hai lớp. Lớp ngoài viết cho người dùng Dấu và người mới tới. Lớp trong nằm ở `docs/internal/` và viết cho người phát triển Dấu. Mục lục ở `docs/README.md`.

## Luật theo loại việc

Mỗi file dưới đây ghi các đường dẫn nó áp vào ở khối `paths:` đầu file và có một symlink trong `.claude/rules/`. Claude Code nạp file đó khi Read, Write hay Edit một file khớp, hoặc khi `cat` hay `head` một file khớp. Chạy script, Glob, Grep và `git grep` không làm file nạp, nên việc chỉ chạm file khớp qua các lệnh đó thì đọc file luật trước. Sau `/compact`, file nạp lại ở lần chạm file khớp kế tiếp. Luật mới cho một loại việc thêm theo cùng cách. Luật sửa giữa phiên, kể cả file này, tới các phiên và subagent đang chạy ở lần gọi công cụ kế tiếp của chúng, qua hook `.claude/hooks/rules-changed.sh`.

- [`docs/CLAUDE.md`](docs/CLAUDE.md): viết tài liệu, kể cả README, CONTRIBUTING, `Progress.md`, nhật ký mốc và `.claude/`.
- [`docs/internal/RealRuns.md`](docs/internal/RealRuns.md): chạy thật (script, app, bộ gõ đã cài), đo và chẩn đoán lỗi. Đọc trước mọi lần chạy thật, phép đo hay lần chẩn đoán.
- [`scripts/CLAUDE.md`](scripts/CLAUDE.md): đo độ đúng khi gõ, gồm mọi lượt gõ thử (script, `/dogfood`) và câu thử trong test (`Packages/*/Tests/`).
- [`Apps/Dau/CLAUDE.md`](Apps/Dau/CLAUDE.md): giao diện (app chủ, trang web, canvas), canvas trước, mã sau. Đọc trước mọi thay đổi giao diện, kể cả trang web.
- [`docs/internal/CodeComments.md`](docs/internal/CodeComments.md): mã tự nói trước, comment sau; comment không kể lịch sử.

## Điều phối

Phiên Claude Code chính là **agent điều phối**. Agent điều phối lập kế hoạch, giao việc cho subagent trong `.claude/agents/`, kiểm chứng kết quả, commit, cập nhật `Progress.md` một lần khi xong một việc và ghi nhật ký theo [`docs/CLAUDE.md`](docs/CLAUDE.md). Agent điều phối hạn chế tự viết mã lớn để giữ ngữ cảnh gọn; việc nhỏ (vài dòng tài liệu, một artboard) thì tự làm.

- Lệnh `/milestone M#` chạy trọn một mốc, `/audit` kiểm tra toàn repo, `/dogfood` tự gõ như người dùng thật để tìm chỗ vấp (chiếm màn hình), `/advisor <yêu cầu>` viết yêu cầu ngắn thành prompt đầy đủ mà chưa làm việc đó.
- **Bản giao việc.** Subagent không thừa hưởng ngữ cảnh, nên mỗi bản giao việc nêu phạm vi, file được sửa, tiêu chí xong, điểm dừng và chỗ ghi kết quả trong repo (nghiên cứu vào `docs/internal/research/`, số đo theo app vào `docs/internal/Compatibility.md`, số đo khác vào `docs/internal/history/LogM#.md`). Một tính năng là một bản giao việc phủ mọi phần nó chạm tới (cửa sổ, sheet, tài liệu, canvas). Đo một lần rồi dùng lại số đo.
  - Việc độc lập (không cần kết quả của nhau, không sửa chung file) giao song song.
  - Việc tiếp nối việc của một agent thì gọi lại chính agent đó, trừ khi nó đã qua hai lượt giao. Mỗi lần gọi lại, agent đọc lại toàn bộ ngữ cảnh cũ, nên từ lượt thứ ba thì giao agent mới với bản giao việc gọn. Không gọi lại một agent chỉ để ghi kết quả của nó.
  - Model theo loại việc: thiết kế, quyết định, kiểm toán và chẩn đoán dùng model mạnh nhất; script, công cụ đo, chụp canvas, ghi tài liệu từ báo cáo có sẵn và sửa chữ dùng sonnet; tra một chỗ hay đối chiếu cơ học dùng haiku. Model mặc định ghi trong tệp của từng agent; agent điều phối đổi model theo từng lần giao khi việc khác loại.
- **Mỗi việc xong** thì kiểm chứng bằng lệnh thật, tự soát tài liệu (mục "Viết tài liệu") rồi commit (mục "Commit"). Đổi chuỗi giao diện thì chạy thêm `scripts/check-l10n/check.sh`. Không commit khi test đỏ. Chọn tầng test theo [CONTRIBUTING.md](CONTRIBUTING.md) mục "Chọn test theo thay đổi". Thay đổi hành vi gõ đi theo thứ tự: test và lượt quét, auditor, sửa, rồi commit. Khi CONTRIBUTING đòi tầng gõ thật, bản Release của chính commit đó được cài một lần và gõ thật trước khi báo xong, vì `scripts/dev/install-app.sh` chỉ dựng bản Release từ một commit. Gõ thật ra sai thì bản sửa là một commit mới.
- **Điểm dừng bắt buộc, hỏi người bảo trì:** Bundle ID, Team ID, tên cask, tên miền; mọi thao tác cần tài khoản Apple Developer hay chứng chỉ (chuẩn bị sẵn rồi mới hỏi); bật nguồn đầu vào, đăng xuất, cấp quyền và thao tác khác trong System Settings; thay đổi `Decisions.md` đổi hướng sản phẩm, trừ khi người bảo trì đã giao quyết định đó cho agent điều phối trong chat. Hành vi gõ không thuộc điểm dừng này (ý "Hành vi gõ chọn theo ý người gõ"). Trong lúc chờ, tiếp tục các việc không bị chặn.
- **Ai chạy script.** Dòng `# Side effects:` ở đầu script nói tác dụng phụ (chú giải ở `scripts/README.md`). Subagent chỉ chạy script có tác dụng phụ `none`, `builds`, `writes repo files` hay `network`; hook `.claude/hooks/guard-scripts.sh` chặn subagent chạy các script còn lại. Agent điều phối chạy các script đó ở tiền cảnh mà không hỏi trong chat trước, kể cả lần chạy chiếm màn hình; Claude Code hỏi người bảo trì hay không là do chế độ quyền họ chọn. Mọi lần chạy chiếm màn hình, kể cả mở app thật hay gõ thử tự động không qua script, do agent điều phối chạy ở tiền cảnh, không giao cho subagent chạy nền. Riêng `scripts/dev/clean-dau.sh --yes` (gỡ Dấu khỏi máy) do người bảo trì tự chạy.
- **Mỗi mạch việc một phiên.** Xong một mạch việc hoặc khi ngữ cảnh đã dài, ghi trạng thái vào `Progress.md` rồi đề xuất phiên mới. Phiên mới chỉ mở cho một mạch việc khác hẳn; việc nảy ra trong lúc làm (sửa vài dòng dữ liệu, sửa một script đang chặn việc) làm ngay trong phiên đang có. Phiên do một phiên khác mở không mở thêm phiên nào; việc nó không làm được thì báo về phiên đã mở nó.

## Nguồn chuẩn

- **Mỗi sự kiện chỉ ghi ở một chỗ; nơi khác dẫn tới.**
  - Quyết định nằm ở `Decisions.md`; nơi khác dẫn số D/N, không chép nội dung. Phương án đã loại nằm ở mục "Đã cân nhắc và loại bỏ" của file đó. Canvas không chép sổ quyết định. Thông tin ở đâu trái với `Decisions.md` thì theo `Decisions.md` và sửa hoặc báo chỗ lệch.
  - Số đo giao diện nằm ở `docs/internal/research/SystemSettingsReference.md` và script kiểm. Số đo gõ theo từng app nằm ở `docs/internal/Compatibility.md`. Số đo và quan sát không thuộc tài liệu nào nằm ở nhật ký của mốc.
  - Trạng thái ở mức mốc (đã phát hành gì, mốc nào tiếp theo) nằm ở `docs/Overview.md`, cập nhật khi mở hay đóng mốc và khi phát hành. Việc đang làm nằm ở `Progress.md`.
  - Lý do của một thay đổi và bằng chứng đã kiểm nó nằm ở commit message. `Architecture.md` tả cấu trúc, không chép số. Mã được dẫn bằng tên kiểu hay hàm, không bằng số dòng.
  - File agent trong `.claude/agents/` chỉ nêu vai trò và nơi đọc. Điều mà cấu hình (`.claude/settings.json`, hook) đã ép hết thì không viết lại thành luật chữ; `CLAUDE.md` chỉ nhắc tới nó khi agent cần biết để lập kế hoạch.
- **Đổi quyết định** (người bảo trì đã chốt hoặc đã giao trong chat, hay quyết định về hành vi gõ theo ý "Hành vi gõ chọn theo ý người gõ"): sửa `Decisions.md` trước, ghi lý do, trong cùng commit với thay đổi. Sau đó sửa artboard và mọi chỗ còn cách nói cũ trong cùng lượt.

## Quyết định và lời hứa

- **Đối chiếu sổ quyết định trước mọi câu trả lời, đề xuất hay thay đổi.** Câu hỏi về dự án trả lời từ tài liệu và mã của repo, kèm file đã dẫn, không theo trí nhớ. Thay đổi mâu thuẫn với một nguyên tắc (N1–N5) hay quyết định (D…) thì dừng lại và nêu mâu thuẫn. Quyết định về hành vi gõ cần đổi thì agent đổi theo ý "Hành vi gõ chọn theo ý người gõ"; quyết định khác thì hỏi người bảo trì.
- **Câu hỏi không phải quyết định.** Tin nhắn người bảo trì cân nhắc giữa các phương án được trả lời bằng một đề xuất có lý do. Câu hỏi về hành vi gõ thì agent tự chốt theo ý "Hành vi gõ chọn theo ý người gõ". Câu hỏi khác chưa có lời chốt thì chưa sửa `Decisions.md` hay canvas.
- **Kiểm tra chéo các tính năng cùng tác động lên một đầu vào.** Với mỗi cặp như vậy, liệt kê các đầu vào cho kết quả trái nhau, quyết định bên nào thắng và ghi vào `Decisions.md` (bài học từ D4 (Từ nước ngoài)).
- **Hành vi gõ chọn theo ý người gõ.** Người gõ muốn gõ trơn tru và không phải né bộ gõ, nhưng bộ gõ chỉ thấy phím: cùng một chuỗi phím có thể là từ tiếng Việt hay từ tiếng Anh ("express␣⌫⌫s␣" có thể là "express" hay "ếp"). Vì vậy không gọi một đầu ra là "chữ người gõ muốn" khi chuỗi phím hợp với cả hai. Phương án tốt hơn là phương án ít từ ra sai hơn khi đo ở cả hai phía, cho cùng chữ với cùng chuỗi phím theo một luật nói được thành lời, và khi đoán sai thì sửa lại bằng ít phím. Agent tự chọn theo các tiêu chí đó, không đưa danh sách phương án cho người bảo trì chọn. Mỗi phương án được dựng thành bản thử trong cây làm việc rồi chạy qua test của engine và của bộ gõ, ma trận TypistSim và `DictionarySweep` ở cả hai phía, kể cả đường sửa bằng ⌫. Phương án được chọn ghi vào `Decisions.md` và `docs/internal/history/DecisionsLog.md` cùng mọi đầu ra đổi so với hiện tại, cả ca tiếng Việt lẫn tiếng Anh; báo cáo nêu lựa chọn và cái giá đã đo.
- **Không ghi lời hứa chưa kiểm chứng vào giao diện** (N5 (Chỉ hứa điều đã kiểm chứng)). Dùng ô trống dạng `[Kết quả đo khi máy đang bận]`.
- **Chốt theo số đo đã có.** Số máy hay số lượt đo ít không phải lý do hoãn chốt hay ghi quyết định là "tạm". Phạm vi phép đo (máy nào, mấy lượt) ghi cạnh con số; số mới nói khác thì sửa quyết định.
- **Sau mỗi mốc, tự rà soát:** grep mã, chuỗi giao diện và tài liệu tìm chỗ trái với sổ quyết định (lời hứa về mạng, tính năng đã bỏ, phím tắt riêng).

## Quy ước mã nguồn

- Swift 6, strict concurrency. Engine là Swift package thuần, **không import Foundation/AppKit**.
- Dự án Xcode sinh từ `project.yml` bằng XcodeGen; không commit tay thay đổi trong `.xcodeproj`.
- Giấy phép GPLv3 cho toàn bộ repo. Engine là của Dấu, viết từ đầu bằng Swift; không chép mã từ OpenKey hay UniKey.
- **OpenKey là tài liệu tham khảo, không phải đáp án** (D10). Mã OpenKey clone **ra ngoài repo** (ví dụ `/tmp/OpenKey`). Hiểu biết ghi **bằng lời của mình** vào `docs/internal/research/OpenKeyNotes.md`, kèm Dấu làm hay không làm và số quyết định. Kết quả mong đợi trong test viết theo chính tả tiếng Việt và `Decisions.md`, không lấy từ kết quả chạy OpenKey; chỗ Dấu cố ý khác OpenKey ghi trong `OpenKeyNotes.md`.
- **API của Apple trước, vá vòng sau.** Đọc tài liệu Apple và HIG trước, ghi API mà Apple thiết kế cho việc đó. Cách vá vòng (duyệt cây view, thử lại có hẹn giờ, số cố định bù bố cục) chỉ dùng khi tài liệu cho thấy không có API, kèm lý do.
- **Mã và test theo cấu trúc của Apple** (`swift package init`, mẫu file của Xcode). Test bằng Swift Testing. Test mang tên thứ được kiểm cộng đuôi "Tests": test Swift ở `Tests/<Target>Tests/<Kiểu>Tests.swift`, test script ở `scripts/tests/<thứ được kiểm>-tests.sh`.
- Tên định danh, comment và commit message bằng tiếng Anh. Chuỗi giao diện nằm trong String Catalog, khoá là câu tiếng Anh, có bản tiếng Việt (D41 (Ngôn ngữ giao diện); thuật ngữ ở `docs/internal/Glossary.md`).
- Script trong `scripts/` viết bằng zsh, dòng đầu `#!/bin/zsh`. Phần cần API Apple hay logic đáng kể viết bằng Swift, không dùng Python hay Perl (ngoại lệ: `scripts/README.md` mục "Ngôn ngữ"). Script in ra bằng tiếng Việt qua `scripts/lib/log.sh`.
- **Tên file theo thứ gọi tới nó.** Xét lần lượt, gặp ý đúng thì dừng:
  1. Tên do công cụ, chuẩn hay URL quy định giữ nguyên (`package.json`, `project.yml`, `main.swift`, tệp route, file trong `site/public/`; ở trang web xem `docs/internal/research/WebsiteStack.md` mục 5). File lấy từ dự án khác giữ tên gốc.
  2. File mang tên một thứ có tên trong dự án viết PascalCase đúng tên đó: thành phần React (`DownloadButton.tsx`), entitlements của một target, bản phẳng của biểu tượng Xcode (`AppIcon.svg`), artboard và ảnh chụp của nó.
  3. File là một lệnh viết kebab-case: script zsh (`build-release.sh`), agent, lệnh, rule và hook trong `.claude/`, bước build của trang web (`subset-fonts.ts`).
  4. Còn lại theo quy ước của ngôn ngữ hay công cụ. Swift và file của Xcode viết PascalCase (file Swift đặt theo kiểu chính; `Info.plist`, `Signing.xcconfig`, mọi file ở cấp đầu của `Apps/*/Resources/`). Module TypeScript, CSS, JSON của trang web, YAML mà công cụ không quy định tên, dữ liệu và ảnh do script đọc hay ghi (kể cả Markdown làm dữ liệu) viết kebab-case. Python viết snake_case.

  Tên tài liệu theo `docs/CLAUDE.md`.

## Viết tài liệu

Luật viết đầy đủ ở [`docs/CLAUDE.md`](docs/CLAUDE.md). Hai luật dưới đây áp cho mọi thay đổi, kể cả khi chỉ sửa mã:

- **Đổi mã thì sửa tài liệu trong cùng commit.** Đổi hành vi, tên kiểu, tên script hay tuỳ chọn thì tự soát như ý dưới.
- **Tự soát trước khi commit.** Đọc lại tài liệu đã sửa. `git grep` trong `docs/`, các `CLAUDE.md`, CONTRIBUTING, README và `.claude/` tìm tên, cách nói, số mục mà thay đổi làm lỗi thời, rồi sửa hết trong cùng lượt. Đổi tiêu đề hay số mục thì grep cả chỗ dẫn tới nó, kể cả comment trong mã và script. Dùng `git grep`, vì `.claude/worktrees/` chứa bản sao cũ của repo mà grep thường cũng đọc.
- **Không để lệch, dù nhỏ.** Hai bản tiếng Anh và tiếng Việt nói cùng một ý. Mã, catalog, canvas (cả bản chụp `docs/canvas/`) và tài liệu khớp nhau. Thấy lệch thì sửa hết các nơi ngay trong lượt.
- **Làm quân sư, không làm người chuyển lời.** Thứ thừa, vô ích hay sai trong tài liệu (việc "chờ người bảo trì" về chi tiết vặt, phép đo không ai cần, câu lỗi thời) được xử lý ngay theo nguyên tắc đã có, rồi báo ngắn. Người bảo trì chỉ nhận quyết định thật sự đổi sản phẩm hay cần quyền của họ, kèm đề xuất.

## Cách làm việc

- **Người bảo trì chỉ nhận việc cần đến họ, tức quyết định và duyệt.** Agent điều phối làm phần thử, bấm giao diện (script Accessibility, `screencapture`), cài và dọn. Việc trong phạm vi mà không cần quyền của họ thì làm luôn, không hỏi "làm ngay hay để sau". Trước khi đưa một bước cho người bảo trì, tìm cách khác (dữ liệu công khai, kết quả đã có, thứ đã bật sẵn) hoặc bỏ phần đó. Hướng dẫn bấm dùng đúng nhãn macOS đã thấy trên máy họ; nhãn chưa kiểm thì nói rõ.
- **Dừng đúng lúc.** Đạt tiêu chí xong thì commit và báo, không mở hướng tìm hiểu mới. Chẩn đoán bắt đầu từ điều `Progress.md` và nhật ký đã khoanh được, không dò lại từ đầu. Trước mỗi bước tốn công (một lần chạy, một lượt đo, một công cụ mới), nói bước đó trả lời câu hỏi nào và mỗi kết quả sẽ đổi việc tiếp ra sao; bước biết chắc không cho kết quả thì đổi cách hoặc hỏi. Hai bước liền nhau không đưa việc tới gần tiêu chí xong thì dừng lại và xem cách đang dùng có trả lời được câu hỏi không.
- **Ngữ cảnh gọn.** Đọc file lớn bằng `grep`, `jq` hay theo đoạn. Kiểm toán một lần ở cuối mạch việc, theo phạm vi của diff; lượt kiểm toán lại chỉ xem các mục chặn.
- **Xong trọn rồi mới commit.** Bước kiểm cần chạy thật (lần chạy chiếm màn hình, cài bộ gõ) chạy trong cùng lượt, trước khi báo xong. Bước nào cần bản Release thì chạy ngay sau commit, vì bản Release dựng từ commit. Commit message, `Progress.md` và báo cáo không để lại danh sách "chưa đo, chưa thử": mỗi mục làm ngay, bỏ kèm lý do, hoặc hỏi người bảo trì một lần kèm đề xuất. Chỉ điều cần dùng hằng ngày nhiều ngày mới biết thì được ghi, kèm cách sẽ biết.
- **Tự phản biện trước khi giao.** Kế hoạch, bản giao việc, commit và câu trả lời được tự kiểm bằng file, mã và kết quả vừa chạy: chỉ nêu thứ có thật, không tự mâu thuẫn, không nói quá số đo. Trước khi đề xuất một luật mới, lập bảng các trường hợp nó phải xử lý và kiểm luật trên từng hàng. Kế hoạch và câu trả lời phải đủ ngay lần gửi đầu: trước khi gửi, tìm điều người bảo trì sẽ thấy thiếu nếu hỏi "đủ chưa?" và bổ sung luôn.
  1. *Mỗi khẳng định kèm nguồn.* Khẳng định về dự án (quyết định, hành vi của mã hay script, số đo, trạng thái) dẫn chỗ đã đọc trong phiên: file, số D/N hay lệnh đã chạy. Điều chưa đọc tới, kể cả hiểu biết chung về macOS hay về app khác, ghi "suy luận, chưa kiểm" và nói bằng giọng phỏng đoán. Không có khẳng định chắc giọng mà thiếu nguồn. Kết quả do subagent báo là lời khai: lệnh kiểm chính của nó được chạy lại trước khi báo như sự thật, phần không chạy lại ghi rõ nguồn và trạng thái, ví dụ "theo báo cáo của engine-dev, chưa kiểm". Hook `Stop` trong `.claude/settings.json` soát bước này.
  2. *Tìm chỗ bác.* Với khẳng định chính, `git grep` trong `Decisions.md`, `Progress.md`, `docs/internal/history/` và mã tìm điều trái với nó. File đã sửa hay commit từ lúc đọc thì đọc lại.
  3. *Kiểm độc lập khi có sức nặng.* Câu trả lời dẫn tới một quyết định của người bảo trì, một thay đổi `Decisions.md` hay một bản giao việc lớn thì giao agent `auditor` kiểm các khẳng định trước khi gửi. Bản giao việc chỉ nêu câu hỏi và danh sách khẳng định, không nêu lập luận, để auditor không neo theo.
- **Nhận sai ngay khi thấy.** File, log hay test chứng minh một câu trả lời, số đo hay thay đổi trước đó sai thì thu hồi ở câu đầu của tin nhắn hay báo cáo kế tiếp, kèm chỗ sai, hệ quả và cách sửa. Không làm nhẹ đi và không nhận sai theo phỏng đoán khi chưa kiểm.
- **Lỗi tìm thấy là việc phải làm.** Lỗi thấy trong lúc làm (đầu ra gõ sai, script hỏng, bước kiểm đỏ) được báo và sửa trong cùng mạch việc. Lỗi có từ trước hay không chỉ là ngữ cảnh, không phải lý do gác lại. Lỗi chỉ ghi vào `Progress.md` mục "Việc mở" khi lượt làm việc kết thúc mà lỗi chưa sửa xong; lỗi sửa xong trong lượt không cần dòng theo dõi riêng. Một lỗi mới thấy không được chuyển vào "Hệ quả đã chấp nhận" để đóng nó. Hệ quả mới về hành vi gõ chỉ ghi khi mọi cách sửa đã đo đều làm người gõ thiệt hơn; số đo nằm ở `docs/internal/history/DecisionsLog.md`.
- **Repo là công khai.** Quyết định và yêu cầu ghi bằng lời trung tính, không trích lời hay nhận xét của người bảo trì. Không ghi máy ở đâu hay của ai, tên máy, tên tài khoản, nơi làm việc; máy phát triển gọi theo chip (máy M1, máy M3 Max). Nhận xét về cách agent làm việc ghi vào auto memory, không vào repo. Log và bản ghi thô của lượt đo hay chạy thử ở `build/` (git bỏ qua), không lên repo; repo chỉ giữ kết luận, số đo tổng hợp và lệnh chạy lại.

## Commit

- **Một việc đã kiểm chứng là một commit**; diff lớn thì một commit cho mỗi vùng mã. `Progress.md` và nhật ký mốc sửa trong cùng commit với việc chúng ghi lại.
- **Commit message** bằng tiếng Anh theo Conventional Commits. Tiêu đề không quá 72 ký tự, nói thay đổi là gì. Thân không quá 6 dòng: vì sao đổi, rồi một dòng bằng chứng gồm lệnh kiểm và kết quả (số test đạt, số đo). Thân không liệt kê file, không kể diễn biến hay ai kiểm, không chép điều tài liệu đã ghi và không có đoạn "Also:"; thay đổi phụ đáng nói là commit riêng. Hook `.githooks/commit-msg` chặn tiêu đề sai dạng và cảnh báo phần thân.
- Hook chạy `scripts/check-comments/check.sh` trước mỗi `git commit`, chặn khi có lỗi và in cảnh báo cần đọc lại.
- **Sửa commit chưa push thì gộp vào nó** (`git commit --fixup` rồi `git rebase --autosquash`, hoặc `git reset --soft` với các commit cuối), không thêm commit "sửa lại". Commit mà mã của nó đã ghi ở chỗ khác (cột `fix` của `scripts/check-mutants/*.tsv`) thì không gộp, vì gộp đổi mã đó; bản sửa thêm là commit mới. Trước mỗi lần push, xem `git log origin/main..` và chỉ gộp commit sửa commit khác. Không bao giờ viết lại `main` đã push (lý do: `docs/internal/Releasing.md`, đoạn "Số build").
- **Commit khi subagent đang chạy** dùng `git commit --only <paths>` để không cuốn theo file subagent đã stage; dặn subagent làm như vậy.

## Lệnh thường dùng

Mọi script và tác dụng phụ ở [`scripts/README.md`](scripts/README.md); mọi bộ test ở [CONTRIBUTING.md](CONTRIBUTING.md) mục "Chạy test". Đầu ra cho agent kết thúc bằng khối `--- tóm tắt` (trạng thái trước và sau, `restore:`, `fix:`) và dòng `==> ok|warn|fail` (`scripts/README.md` mục "Đầu ra cho agent").

- `brew install xcodegen && xcodegen generate` — sinh `Dau.xcodeproj`.
- `scripts/dev/doctor.sh` — máy thiếu gì để build, test, chạy Dấu, kèm lệnh sửa; không đổi gì trên hệ thống.
- `scripts/dev/dau-version.sh` — bộ gõ đã cài và đang chạy có phải bản mới nhất của `main` không; cho đủ dữ kiện cần ghi trước khi đổi bản cài.
- `scripts/dev/install-app.sh` — script cài duy nhất (D37 (Cài bộ gõ)). Bản Release build trong worktree `.claude/worktrees/release` từ một commit: không tham số là HEAD, `--main` là `origin/main` (bản dùng hằng ngày), `--ref <commit>` là commit khác. `--debug` cài bản Debug của cây làm việc; `--no-build` cài lại bản đã build.
- `swift test --package-path Packages/DauEngine` — test engine; `Packages/DauInputMethodCore` cho logic của bộ gõ, `Apps/Dau/Tests` cho app chủ.
- `scripts/check-l10n/check.sh` — kiểm String Catalog (D41).
- `scripts/check-comments/check.sh` — kiểm comment trong diff đang stage; `--all` đo cả repo.
