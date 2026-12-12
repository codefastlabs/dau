# Dấu — bộ gõ tiếng Việt cho macOS

File này là luật cho agent làm việc trên repo Dấu; người góp mã đọc nó để biết agent theo luật nào. Claude Code nạp file này vào mọi phiên.

Dấu là input method tiếng Việt **chỉ dành cho macOS**, dựng trên InputMethodKit (IMK). Bộ gõ này thay chữ tại chỗ bằng `insertText(_:replacementRange:)` thay vì giả lập phím Backspace như OpenKey. Tên chính thức: **Dấu** (đã chốt). Quy tắc dùng tên và định danh kỹ thuật: xem D24 (Tên và định danh).

Mỗi phiên làm việc mới đọc `docs/internal/Progress.md` trước (một màn hình: đang ở đâu, việc đang chờ, việc mở), rồi `docs/Decisions.md` — sổ quyết định (nguồn chuẩn duy nhất) — theo đoạn: mục lục ở đầu file (một dòng luật cho mỗi mục), các nguyên tắc N1–N5, rồi mọi quyết định liên quan tới việc đang làm. Các file sau đọc khi việc chạm tới, theo đoạn:
1. `docs/internal/Architecture.md` — kiến trúc, target, luồng xử lý phím.
2. `docs/internal/Roadmap.md` — các mốc, tiêu chí hoàn thành.
3. `docs/internal/UI.md` — mô tả màn hình (mockup gốc nằm trên canvas, xem link trong file).
4. `docs/internal/Brand.md` — biểu tượng, màu, chữ, danh sách file nhận diện cần xuất.

Tài liệu chia hai lớp. Lớp ngoài viết cho người dùng Dấu và người mới tới. Lớp trong nằm ở `docs/internal/` và viết cho người phát triển Dấu. Luật của hai lớp nằm ở `docs/CLAUDE.md`, còn mục lục nằm ở `docs/README.md`.

Luật chỉ dùng cho một loại việc nằm trong các file dưới đây. Mỗi file ghi các đường dẫn nó áp vào ở khối `paths:` đầu file và có một symlink trong `.claude/rules/`, nên Claude Code tự nạp file đó khi đọc, sửa hay ghi một file khớp; sau `/compact`, file nạp lại ở lần chạm file khớp kế tiếp. Glob, Grep và `git grep` không làm file nạp: việc chỉ chạm file khớp qua các lệnh đó hay qua script (như `/dogfood`) thì đọc file luật trước. Luật mới cho một loại việc thêm theo cùng cách.
- [`docs/CLAUDE.md`](docs/CLAUDE.md) — viết tài liệu, cả README, CONTRIBUTING ở gốc và `.claude/`.
- [`scripts/CLAUDE.md`](scripts/CLAUDE.md) — đo độ đúng khi gõ: mọi lượt gõ thử (script, `/dogfood`) và câu thử trong test (`Packages/*/Tests/`).
- [`Apps/Dau/CLAUDE.md`](Apps/Dau/CLAUDE.md) — giao diện (app chủ, trang web, canvas): canvas trước, mã sau.
- [`docs/internal/CodeComments.md`](docs/internal/CodeComments.md) — mã tự nói trước, comment sau; comment không kể lịch sử. Nạp khi đọc file mã.

## Điều phối

Phiên Claude Code chính là **agent điều phối**: lập kế hoạch, giao việc cho subagent trong `.claude/agents/` (vai trò ghi ở phần mô tả của từng file), kiểm chứng kết quả, commit, cập nhật `docs/internal/Progress.md` một lần khi xong một việc (không theo từng commit) và ghi nhật ký theo mục "Nguồn chuẩn". Agent điều phối hạn chế tự viết mã lớn để giữ ngữ cảnh gọn.

- Lệnh `/milestone M#` chạy trọn một mốc; `/audit` kiểm tra toàn repo; `/dogfood` cho agent điều phối tự gõ như người dùng thật để tìm chỗ vấp (chiếm màn hình); `/advisor <yêu cầu>` viết yêu cầu ngắn của người bảo trì thành prompt đầy đủ theo hiện trạng repo, chưa làm việc đó.
- Subagent không thừa hưởng ngữ cảnh của agent điều phối: mỗi lần giao việc phải nêu phạm vi, file được sửa, tiêu chí xong.
- Giao song song các việc độc lập, tức các việc không cần kết quả của nhau và không sửa chung file.
- Mỗi việc xong → kiểm chứng lại bằng lệnh thật (đổi chuỗi giao diện thì thêm `scripts/check-l10n/check.sh`; hook chạy `scripts/check-comments/check.sh` trước mỗi `git commit`, chặn khi có lỗi và in cảnh báo cần đọc lại) → tự soát tài liệu (mục "Viết tài liệu") → commit (mục "Cách làm việc", ý "Một việc một commit"). Không commit khi test đỏ.
- **Điểm dừng bắt buộc — hỏi người bảo trì:** Bundle ID / Team ID / tên cask / tên miền; mọi thao tác cần tài khoản Apple Developer hay chứng chỉ (chuẩn bị sẵn rồi mới hỏi); bật nguồn đầu vào, đăng xuất, cấp quyền, thao tác khác trong System Settings; mọi thay đổi `Decisions.md`, trừ khi người bảo trì đã giao quyết định đó cho agent điều phối trong chat. Trong lúc chờ, tiếp tục các việc không bị chặn.
- **Chạy script và lần chạy chiếm màn hình theo chế độ quyền của Claude Code:** agent điều phối không hỏi trong chat trước khi chạy (kể cả lần chạy chiếm màn hình: script trong bảng của hook, mở app thật, gõ thử tự động; tác dụng phụ của từng script: `scripts/README.md`). Claude Code có hỏi người bảo trì hay không là do chế độ quyền họ chọn (Manual thì hỏi, Bypass permissions thì không); repo không làm lại tính năng đó. Hook `.claude/hooks/guard-scripts.sh` chỉ làm điều Claude Code không có: chặn subagent chạy các script đó.
- **Ai chạy script:** đọc dòng `# Side effects:` ở đầu script (chú giải ở `scripts/README.md`). Subagent chỉ chạy script có tác dụng phụ `none`, `builds`, `writes repo files`. Còn lại agent điều phối chạy (ý trên). Mọi lần chạy chiếm màn hình cũng do agent điều phối chạy ở tiền cảnh, không giao cho subagent chạy nền. Riêng `scripts/dev/clean-dau.sh --yes` (gỡ Dấu khỏi máy) do người bảo trì tự chạy.

## Nguồn chuẩn

- `docs/Decisions.md` là nguồn chuẩn **duy nhất** cho quyết định. Canvas không chép sổ quyết định. Các phương án đã loại nằm ở mục "Đã cân nhắc và loại bỏ" của file đó. Gặp thông tin trái với `Decisions.md` ở bất kỳ đâu thì theo `Decisions.md` và sửa hoặc báo chỗ lệch.
- Khi một quyết định thay đổi (người bảo trì đã chốt hoặc đã giao quyết định đó trong chat): sửa `Decisions.md` trước, ghi lý do, trong cùng commit với thay đổi; rồi sửa artboard và mọi chỗ còn cách nói cũ cho khớp trong cùng lượt làm việc (cách tìm: mục "Viết tài liệu", ý "Tự soát trước khi commit").
- **Mỗi sự kiện chỉ ghi ở một chỗ.** Quyết định ở `Decisions.md` (nơi khác dẫn số D/N, không chép lại nội dung); số đo giao diện ở `docs/internal/research/SystemSettingsReference.md` và script kiểm; số đo gõ theo từng app ở `docs/internal/Compatibility.md`; số đo và quan sát không thuộc tài liệu nào ở nhật ký của mốc (`docs/internal/history/LogM#.md`); trạng thái ở mức mốc (đã phát hành gì, mốc nào tiếp theo) ở `docs/Overview.md`, cập nhật khi mở hay đóng mốc và khi phát hành; việc đang làm ở `Progress.md`; lý do của một thay đổi và bằng chứng đã kiểm nó ở commit message (mục "Cách làm việc", ý "Một việc một commit"); kiến trúc ở `Architecture.md` tả cấu trúc, không chép số. Dẫn mã bằng tên kiểu/hàm, không bằng số dòng. File agent trong `.claude/agents/` chỉ nêu vai trò và nơi đọc, không chép sự kiện. Điều mà cấu hình đã ép hết (`.claude/settings.json`, hook) nằm ở cấu hình, không viết lại thành luật chữ; `CLAUDE.md` chỉ nhắc tới nó khi agent cần biết để lập kế hoạch, như việc hook chặn subagent chạy script (mục "Điều phối").
- **`Progress.md` vừa một màn hình** (khoảng 400 từ), vì mọi phiên đều đọc nó. File chỉ giữ trạng thái của mốc đang làm, việc đang chờ quyết định, việc tiếp theo và việc mở, mỗi việc một dòng kèm chỗ chứa chi tiết. Kế hoạch mốc chỉ giữ các bước còn lại; bước xong chuyển sang nhật ký. Đóng mốc theo `docs/internal/Roadmap.md` mục "Tiêu chí đóng mốc".
- **Nhật ký ghi thẳng vào `docs/internal/history/LogM#.md` của mốc mà việc thuộc về, chỉ ghi điều phiên sau cần mà chưa có nhà ở chỗ khác.** Việc không thuộc mốc nào đang mở (phát hành, sửa app chủ hay trang web ngoài phạm vi mốc) ghi vào `docs/internal/history/LogOutsideMilestones.md`. Mỗi mục: ngày — việc — kết quả — nơi chứa số, commit.
  - Ghi: mỗi lượt đo (điều kiện, lệnh; số nằm ở tài liệu riêng thì chỉ dẫn tới), số đo và quan sát chưa có nhà (engine, D42, `/dogfood`), kết quả chẩn đoán kể cả "chưa rõ".
  - Không ghi: quyết định (`Decisions.md`, `docs/internal/history/DecisionsLog.md`), việc đang dở (`Progress.md`), kết quả tra cứu (quyết định hoặc `docs/internal/research/`), cài bản (trừ bước dọn của một lượt đo), thay đổi `.claude/`, các `CLAUDE.md`, hook, dọn tài liệu, sửa mã không có số đo (commit message).

## Viết tài liệu

Luật viết đầy đủ ở [`docs/CLAUDE.md`](docs/CLAUDE.md). Hai luật dưới đây áp cho mọi thay đổi, kể cả khi chỉ sửa mã:

- **Đổi mã thì sửa tài liệu trong cùng commit.** Đổi hành vi, tên kiểu, tên script hay tuỳ chọn thì tự soát như ý dưới.
- **Tự soát trước khi commit.** Không có script kiểm tài liệu: đọc lại các tài liệu đã sửa, grep `docs/`, các `CLAUDE.md`, CONTRIBUTING, README và `.claude/` tìm tên, cách nói, số mục mà thay đổi làm lỗi thời, sửa hết trong cùng lượt; đổi tiêu đề hay số mục thì grep chỗ dẫn tới nó (cả comment trong mã và script). Tìm bằng `git grep`, vì `.claude/worktrees/` chứa bản sao cũ của repo mà grep thường cũng đọc.

## Quyết định và lời hứa

- **Đối chiếu sổ quyết định trước mọi câu trả lời, đề xuất hay thay đổi.** Câu hỏi về dự án trả lời từ tài liệu và mã của repo, kèm file đã dẫn, không trả lời theo trí nhớ. Nếu một thay đổi mâu thuẫn với một nguyên tắc (N1–N5) hoặc quyết định (D1–D…) thì dừng lại và nêu mâu thuẫn, không tự ý làm. Quyết định cần đổi thì hỏi người bảo trì (điểm dừng ở mục "Điều phối"), rồi sửa theo mục "Nguồn chuẩn".
- **Sau mỗi mốc, tự rà soát:** grep code, chuỗi giao diện và tài liệu tìm chỗ trái với sổ quyết định (ví dụ: lời hứa về mạng, tính năng đã bỏ, phím tắt riêng).
- **Kiểm tra chéo các tính năng cùng tác động lên một đầu vào.** Với mỗi cặp tính năng như vậy, liệt kê các đầu vào mà chúng cho kết quả trái nhau và quyết định bên nào thắng, ghi vào `Decisions.md` (bài học từ D4 (Từ nước ngoài)).
- **Không ghi lời hứa chưa kiểm chứng vào giao diện** (N5 (Chỉ hứa điều đã kiểm chứng)). Dùng ô trống dạng `[Kết quả đo khi máy đang bận]`.

## Quy ước mã nguồn

- Swift 6, strict concurrency. Engine là Swift package thuần, **không import Foundation/AppKit**.
- Dự án Xcode sinh từ `project.yml` bằng XcodeGen, không commit thủ công thay đổi trong `.xcodeproj`.
- Tên file theo thứ gọi tới nó. Xét lần lượt, gặp ý đúng thì dừng:
  1. Tên do công cụ, chuẩn hay URL quy định giữ nguyên (`package.json`, `project.yml`, `main.swift`, `dependabot.yml`, tệp route, file trong `site/public/`); file lấy từ dự án khác (như `docs/internal/research/external-test-inputs/`) giữ tên gốc. Các tên này ở trang web: `docs/internal/research/WebsiteStack.md` mục 5.
  2. File mang tên một thứ có tên trong dự án viết PascalCase đúng tên đó: thành phần React (`DownloadButton.tsx`), file entitlements của một target (`DauInputMethod.entitlements`), bản phẳng của một biểu tượng Xcode (`AppIcon.svg`), artboard canvas và ảnh chụp của nó.
  3. File là một lệnh viết kebab-case: script zsh (`build-release.sh`), agent, lệnh, rule và hook trong `.claude/`, bước build của trang web (`subset-fonts.ts`).
  4. Còn lại theo quy ước của ngôn ngữ hay công cụ:
     - Swift và file của Xcode viết PascalCase: file Swift đặt theo kiểu chính khi có; `Info.plist`, `Signing.xcconfig` và mọi file ở cấp đầu của `Apps/*/Resources/` (`CompatibilityList.json`, `Localizable.xcstrings`).
     - Module TypeScript, CSS và JSON của trang web viết kebab-case (`site-data.ts`). Python viết snake_case.
     - Cấu hình YAML mà công cụ không quy định tên viết kebab-case (workflow GitHub, mẫu issue).
     - Dữ liệu và ảnh do script đọc hay ghi viết kebab-case, kể cả file Markdown làm dữ liệu cho script (`allowed-vietnamese.txt`, `dmg-background.png`, `release-notes-template.md`).

  Tên tài liệu theo `docs/CLAUDE.md`.
- Test bằng Swift Testing. Tên định danh, comment và commit message bằng tiếng Anh; chuỗi giao diện trong String Catalog, khoá là câu tiếng Anh, có bản tiếng Việt (D41 (Ngôn ngữ giao diện); thuật ngữ ở `docs/internal/Glossary.md`).
- **API của Apple trước, vá vòng sau.** Đọc tài liệu Apple và HIG trước, ghi API mà Apple thiết kế cho việc đó. Cách vá vòng (duyệt cây view, thử lại có hẹn giờ, số cố định bù bố cục) chỉ dùng khi tài liệu cho thấy không có API và ghi lý do.
- Script trong `scripts/` viết bằng zsh, dòng đầu `#!/bin/zsh` (bash có sẵn trên macOS là bản 3.2); phần cần API Apple hay logic đáng kể viết bằng Swift biên dịch một lần, không dùng Python hay Perl (lý do và ngoại lệ duy nhất: `scripts/README.md` mục "Ngôn ngữ"); in ra terminal bằng tiếng Việt qua `scripts/lib/log.sh` (`scripts/README.md` mục "Đầu ra").
- Giấy phép GPLv3 cho toàn bộ repo. Engine là của Dấu, viết từ đầu bằng Swift. Không chép mã từ OpenKey hay UniKey.
- **OpenKey là tài liệu tham khảo, không phải đáp án** (D10). Đọc mã OpenKey thì clone **ra ngoài repo** (ví dụ `/tmp/OpenKey`, chủ yếu `Sources/OpenKey/engine/`) và ghi hiểu biết **bằng lời của mình** vào `docs/internal/research/OpenKeyNotes.md`, kèm Dấu làm hay không làm (dẫn số quyết định). Kết quả mong đợi trong test viết theo chính tả tiếng Việt và `Decisions.md`, không lấy từ kết quả chạy OpenKey; chỗ Dấu cố ý khác OpenKey ghi trong `OpenKeyNotes.md`.

## Cách làm việc

Các luật dưới đây áp cho mọi việc trên repo. Luật nào nói về giao việc thì dành cho agent điều phối. Chúng nằm trong repo để có hiệu lực ở mọi máy và mọi phiên.

- **Người bảo trì chỉ nhận việc cần đến họ, tức quyết định và duyệt.** Agent điều phối làm phần thử, bấm giao diện (script Accessibility, `screencapture`), cài và dọn. Trước khi đưa một bước nào cho người bảo trì, tìm cách khác (dữ liệu công khai, kết quả đã có, thứ đã bật sẵn trên máy) hoặc bỏ phần đó.
- **Mỗi mạch việc một phiên:** xong một mạch việc hoặc khi ngữ cảnh đã dài, ghi trạng thái vào `docs/internal/Progress.md` rồi đề xuất phiên mới; phiên mới đọc `Progress.md` và tài liệu liên quan, không mang theo ngữ cảnh cũ. Phiên mới chỉ mở cho một mạch việc khác hẳn. Việc nảy ra trong lúc làm (sửa vài dòng dữ liệu, sửa một script đang chặn việc) làm ngay trong phiên đang có. Phiên do một phiên khác mở không mở thêm phiên nào; việc nó không làm được thì báo về phiên đã mở nó.
- **Dừng đúng lúc:** mỗi bản giao việc nêu điểm dừng; đạt tiêu chí xong thì commit và báo, không mở hướng tìm hiểu mới. Chẩn đoán bắt đầu từ điều `Progress.md` và nhật ký đã khoanh được, không dò lại từ đầu.
  - Trước mỗi bước tốn công (một lần chạy, một lượt đo, một công cụ mới, một lần thử lại), nói rõ bước đó trả lời câu hỏi nào và mỗi kết quả có thể ra sẽ đổi việc làm tiếp ra sao. Bước đã biết chắc không cho kết quả thì không làm, mà đổi cách hoặc hỏi người bảo trì. Ví dụ là chạy lại một bước hỏng đã ghi khi chưa đổi gì, dùng một đường mà công cụ không hỗ trợ hay đo quá ít lượt để kết luận.
  - Hai bước liền nhau không đưa việc tới gần tiêu chí xong thì dừng lại. Trước khi làm bước thứ ba, xem lại việc đang làm là gì, nhằm trả lời câu hỏi nào và cách đang dùng có trả lời được câu hỏi đó không.
- **Giao việc gọn:** một tính năng một bản giao việc, phủ mọi phần nó chạm tới (cửa sổ, sheet, tài liệu, canvas). Đo một lần rồi dùng lại. Việc nhỏ (vài dòng tài liệu, một artboard) agent điều phối tự làm.
  - Model theo loại việc: thiết kế, quyết định, kiểm toán, chẩn đoán dùng model mạnh nhất; script, công cụ đo, chụp canvas, ghi tài liệu từ báo cáo có sẵn, sửa chữ dùng sonnet; tra một chỗ hay đối chiếu cơ học dùng haiku. Model mặc định ghi trong tệp của từng agent; agent điều phối đổi theo từng lần giao khi việc khác loại.
  - Bản giao việc nói kết quả ghi vào đâu trong repo (nghiên cứu vào `docs/internal/research/`, số đo theo app vào `docs/internal/Compatibility.md`, số đo khác vào nhật ký `docs/internal/history/LogM#.md` của mốc), để agent khác và các phiên sau đọc thay vì làm lại; không gọi lại một agent chỉ để ghi kết quả của nó.
  - Việc tiếp nối việc của một agent thì gọi lại chính agent đó (còn ngữ cảnh), không tạo agent mới phải đọc lại từ đầu.
- **Ngữ cảnh gọn:** đọc file lớn bằng `grep`, `jq` hay theo đoạn, không in nguyên file vào ngữ cảnh. Kiểm toán một lần ở cuối mạch việc, theo phạm vi của diff; lượt kiểm toán lại chỉ xem các mục chặn.
- **Làm quân sư, không làm người chuyển lời:** gặp thứ thừa, vô ích hay sai trong tài liệu (việc "chờ người bảo trì" về chi tiết vặt, phép đo không ai cần, câu lỗi thời) thì xử lý ngay trong lượt đó: xoá, gộp hoặc chốt theo nguyên tắc đã có, rồi báo ngắn đã làm gì. Chỉ đưa cho người bảo trì những quyết định thật sự đổi sản phẩm hoặc cần quyền của họ, kèm đề xuất. Không biến một việc dọn dẹp thành việc mới cho người bảo trì.
- **Không để lệch, dù nhỏ:** hai bản tiếng Anh và tiếng Việt phải nói cùng một ý; mã, catalog, canvas (cả bản chụp `docs/canvas/`) và tài liệu phải khớp nhau. Thấy lệch thì sửa hết các nơi ngay trong lượt đó, không ghi "lệch nhỏ, giữ nguyên".
- **Câu hỏi không phải quyết định:** trả lời tin nhắn cân nhắc giữa các phương án bằng đề xuất rồi chờ người bảo trì chọn. Chưa chọn thì không sửa `Decisions.md` hay canvas.
- **Chốt theo số đo đã có:** số máy hay số lượt đo ít không phải lý do hoãn chốt một tính năng hay quyết định và không ghi quyết định là "tạm" hay "chờ đo thêm" vì lý do đó. Phạm vi phép đo (máy nào, mấy lượt) ghi cạnh con số; đo thêm mà số mới nói khác thì sửa quyết định.
- **Xong trọn rồi mới commit:** một việc chỉ commit khi đã kiểm chứng xong trong cùng lượt. Bước kiểm cần chạy thật (lần chạy chiếm màn hình, cài bộ gõ) thì chạy trong cùng lượt, trước khi commit; không commit trước rồi ghi "chưa thử". Commit message, `Progress.md` và báo cáo không để lại danh sách "chưa đo, chưa thử" như việc treo: mỗi mục hoặc làm ngay trong lượt, hoặc bỏ kèm lý do không đáng làm, hoặc là quyết định của người bảo trì thì hỏi một lần kèm đề xuất. Chỉ điều không thể kiểm trong một lượt (cần dùng hằng ngày nhiều ngày) mới ghi, kèm cách sẽ biết.
- **Tự phản biện trước khi giao:** kế hoạch, bản giao việc, bản tóm tắt, commit và mọi câu trả lời đều tự kiểm bằng file, mã và kết quả vừa chạy trước khi gửi, không chờ người bảo trì hỏi lại mới soát. Chỉ nêu thứ có thật trong repo, không tự mâu thuẫn, không nói quá số đo, không chép lại điều đã ghi ở nơi khác và tách rõ phần đã kiểm với phần suy luận hay chưa kiểm. Trước khi đề xuất một luật mới, lập bảng các đầu vào và trường hợp nó phải xử lý (cập nhật, quay về bản trước, bản phát triển, bản sao ở nơi khác…) rồi kiểm luật trên từng hàng, để không phải rút đề xuất sau đó.
- **Nhận sai ngay khi thấy:** đây là lưới an toàn cuối khi lỗi lọt qua bước tự phản biện trước khi giao. Nếu ở bước sau có file, log hay test chứng minh câu trả lời, số đo, đề xuất hay thay đổi trước đó sai, phải thu hồi ngay ở câu đầu của tin nhắn hay báo cáo kế tiếp kèm chỗ sai, hệ quả và cách sửa. Không đợi tới cuối lượt, không làm nhẹ đi và không nhận sai theo phỏng đoán khi chưa kiểm chứng.
- **Giao diện:** canvas trước, mã sau; luật đầy đủ ở [`Apps/Dau/CLAUDE.md`](Apps/Dau/CLAUDE.md), đọc trước mọi thay đổi giao diện, kể cả trang web.
- **Hướng dẫn bấm cho người bảo trì:** dùng đúng nhãn macOS đang hiện trên máy họ (đã thấy trên màn hình hoặc ảnh chụp); nhãn nào chưa kiểm thì nói rõ.
- **Repo là công khai:** ghi quyết định và yêu cầu bằng lời trung tính, không trích lời, giọng hay nhận xét của người bảo trì. Không ghi máy nào ở đâu hay của ai, tên máy, tên tài khoản hay nơi làm việc; các máy phát triển gọi theo chip (máy M1, máy M3 Max). Nhận xét về cách agent làm việc không ghi vào repo mà ghi vào auto memory của máy (`~/.claude/projects/<dự án>/memory/`). Log và bản ghi thô của lượt đo, chẩn đoán hay chạy thử (log perf, byte thô, ảnh chụp, chữ đọc lại) không đưa lên repo, kể cả khi đã lọc hết thông tin cá nhân: chúng ở `build/` (git bỏ qua) và dọn theo luật dọn dẹp; repo chỉ giữ kết luận, số đo đã tổng hợp và lệnh để chạy lại.
- **Một việc một commit, commit message ngắn.** Một việc đã kiểm chứng xong là một commit; diff lớn thì một commit cho mỗi vùng mã. `Progress.md` và nhật ký `LogM#.md` sửa trong cùng commit với việc mà chúng ghi lại, không có commit riêng chỉ để cập nhật chúng. Commit message viết bằng tiếng Anh theo Conventional Commits.
  - Tiêu đề dài không quá 72 ký tự và nói thay đổi là gì. Số đo để ở thân hay ở tài liệu.
  - Thân dài không quá 6 dòng: vì sao đổi, rồi một dòng bằng chứng (lệnh kiểm và kết quả, như số test đạt hay số đo).
  - Thân không liệt kê file, vì diff đã có. Thân không kể cách đã kiểm hay ai kiểm, không chép lại điều tài liệu đã ghi (dẫn tên mục) và không có đoạn "Also:"; thay đổi phụ đáng nói thì là commit riêng.
  - Hook `.githooks/commit-msg` chạy `scripts/check-commit-msg/check.sh`: hook chặn tiêu đề sai dạng hay dài quá 72 ký tự và cảnh báo thân dài, danh sách file, đoạn "Also:" và URL.
- **Sửa commit chưa push thì gộp vào nó** (`git commit --fixup` rồi `git rebase --autosquash` hoặc `git reset --soft` khi là các commit cuối), không thêm commit "sửa lại"; lịch sử không giữ câu sai đã sửa trước khi push. Trước mỗi lần push, xem `git log origin/main..` và chỉ gộp commit sửa commit khác; các thay đổi khác mục đích giữ riêng. Không bao giờ viết lại `main` đã push (lý do: `docs/internal/Releasing.md`, đoạn "Số build").
- **Commit khi subagent đang chạy:** dùng `git commit --only <paths>` để không cuốn theo file subagent đã stage; dặn subagent làm như vậy.

## Chạy thật, đo và chẩn đoán

Các luật dưới đây áp cho mọi lần chạy thật (script, app, bộ gõ đã cài), mọi phép đo và mọi lần chẩn đoán lỗi. Luật nào nói về lần chạy chiếm màn hình thì dành cho agent điều phối.

- **Lần chạy chiếm màn hình:** build xong mọi thứ trước, báo một dòng (chạy gì, khoảng N phút) rồi gọi lệnh ngay; chạy xong thì báo lại. Ai chạy lần chạy đó và khi nào phải hỏi trước ghi ở mục "Điều phối". Máy bận hay điều kiện chưa lý tưởng thì vẫn chạy và ghi điều kiện cạnh số đo, không bỏ lần chạy.
- **Không có cửa sổ ẩn:** script, công cụ hay test không mở cửa sổ ở toạ độ ngoài màn hình hay ở chỗ người đang dùng máy không thấy; người đang dùng máy phải thấy mọi thứ một lần chạy hiện ra. Cửa sổ nào được hiện thì hiện ở chỗ người đó thấy. Lần chạy đó là lần chạy chiếm màn hình (ý trên). Không hiện gì thì được: test dựng view trong cửa sổ không bao giờ hiện, Chrome headless. Công cụ không có dòng `# Side effects:` thì đọc mã xem nó có hiện cửa sổ không trước khi chạy.
- **Dọn sau mỗi lần chạy, kể cả khi dừng giữa chừng:** tiến trình đã mở, tab và server localhost, clipboard và file trong `build/`. Thoát app bình thường, không Force Quit. Báo đã dọn gì.
  - Bằng chứng của lần chạy là log, chữ đọc lại, byte thô và ảnh chụp trong `build/`. Bằng chứng chỉ được dọn sau khi đã đọc trọn và đã ghi kết luận cùng số đo tổng hợp vào chỗ của nó (mục "Nguồn chuẩn"). Lần chạy dừng giữa chừng, hay có ô trượt mà chưa phân tích xong, thì giữ thư mục bằng chứng và báo đường dẫn cùng phần còn phải đọc. Các phần khác của lần dọn vẫn làm ngay.
  - Lần dọn trả bộ gõ đã cài và các khoá `defaults` có chữ `Dau` về đúng trạng thái trước lần chạy, không cài lại bản Release thay vào. Trước khi cài bản khác hay đổi `defaults`, ghi lại bản đang cài (`scripts/dev/dau-version.sh` cho biết bản Release hay Debug, của commit nào) và giá trị của từng khoá đó. Bản Debug hay khoá `DauPerfLog` có sẵn trước lần chạy là trạng thái người bảo trì cố ý để lại, chẳng hạn để dùng thử cả ngày, chứ không phải thứ sót lại.
  - Bản Release đã build nằm cạnh bản Debug trong thư mục build, nên `scripts/dev/install-app.sh --no-build` trả lại bản Release mà không build lại. Không trả được đúng bản cũ thì báo người bảo trì bản nào đang cài.
- **Tính offline trước, không dựng mô hình app:** câu hỏi nào trả lời được bằng test đơn vị hay số đã có thì không chạy app thật. Test đơn vị kiểm logic của chính Dấu từ trạng thái của Dấu (bộ đệm, vị trí theo dõi, thao tác đã gửi); đồ giả chỉ ghi lại lời gọi và trả lời ngay, không chép lại cách app làm bên trong. Không dựng mô hình nội tạng của app (bộ đệm của trình duyệt, ô nhập ẩn, độ trễ của trang): mô hình tốn công giữ, lệch khi app đổi bản mà không test nào báo, và cho niềm tin giả khi test đạt mà app thật vẫn sai. Hành vi của app thì đọc từ mã nguồn và tài liệu của app, rồi đo trên app thật; app thật là bằng chứng. Mỗi bài test phải đáng với cái giá của nó; hỏi điều này trước khi xây công cụ để làm một bài test qua.
  - Kiểm từ rẻ tới đắt: kiểm tĩnh (cú pháp, `zsh -n`), rồi test đơn vị, rồi một lần chạy thật gộp mọi ô cần đo. Mỗi ô chạy số lượt vừa đủ trả lời câu hỏi của nó. Muốn phân biệt giả thuyết của một lỗi chập chờn thì cần ít nhất ba lượt (ý "Chẩn đoán").
  - Một loại lỗi chỉ lộ ra khi chạy thật mà test đơn vị của logic Dấu bắt được thì thêm test đó ngay trong lượt sửa.
- **Lệnh đơn giản, chờ có hạn:** luật này áp cho mọi lệnh shell, build, test, Git, CI, triển khai và công cụ ngoài.
  - Ưu tiên vài lệnh trực tiếp hơn một script tự viết hay một biểu thức shell dài. Không gộp các việc không liên quan vào một lệnh. Không dựng vòng lặp, script theo dõi hay hạ tầng mới chỉ để kiểm một thao tác đơn giản khi CLI hay API có sẵn đã cho trạng thái (`gh run list --commit <SHA đầy đủ>`, `gh api 'repos/codefastlabs/dau/deployments?sha=<SHA>'`).
  - Trước khi chạy, xác định shell (zsh) và đặt trong dấu nháy mọi URL hay tham số có ký tự đặc biệt như `?`, `*`, `[`. Biết trước mã thoát, đầu ra mong đợi và tác dụng phụ của lệnh. Script không nhỏ thì đọc trọn trước khi chạy.
  - Mỗi lần chờ có thời hạn, khoảng hỏi lại cố định, số lần hỏi tối đa, điều kiện đạt và điều kiện hỏng. Trạng thái hỏi trực tiếp được thì không `sleep` tuỳ ý.
  - Kết quả hỏi trạng thái chỉ có ba loại. Đạt là thao tác đã xong và kết quả đã kiểm. Đang chờ là thao tác còn chạy và lệnh hỏi trạng thái chạy đúng. Lỗi là thao tác hay chính lệnh hỏi trạng thái hỏng. Gặp lỗi thì dừng vòng chờ ngay và tìm nguyên nhân trước khi thử lại. Đầu ra rỗng, sai dạng hay lệnh hỏng không bao giờ được tính là một trạng thái.
  - Trước khi thử lại, xem lần trước đã xong chưa và đã để lại tác dụng phụ gì, để không tạo trùng commit, lần đẩy, bản triển khai hay bản cài. Lệnh hỏng hay treo thì dừng chờ, xem trạng thái thật của tiến trình hay thao tác ở xa, tìm lớp hỏng và dùng một lệnh chẩn đoán đơn giản hơn; không chạy lại các biến thể của cùng một script hỏng khi chưa hiểu vì sao nó hỏng.
  - CI và triển khai kiểm riêng, trên cùng một SHA. Workflow đạt không có nghĩa là bản triển khai đạt, và thiếu hay chậm một sự kiện trạng thái không có nghĩa là bản triển khai hỏng.
  - Báo cáo nói rõ việc đã tới mức nào: đã làm, đã kiểm trên máy, đã commit, đã đẩy, CI đã kiểm, bản triển khai production đã kiểm. Kết quả trung gian không phải là xong. Cách kiểm phức tạp hơn thao tác được kiểm thì đổi cách; không kiểm xong trong thời gian có hạn thì dừng và báo đúng giới hạn đó.
- **Đo trước khi tối ưu.** Mọi khẳng định về hiệu năng phải có số đo (os_signpost / Instruments / test hiệu năng).
- **Đo độ đúng khi gõ:** luật ở [`scripts/CLAUDE.md`](scripts/CLAUDE.md); đọc trước mọi lượt gõ thử và trước khi soạn câu thử cho test.
- **Bản thử không phải kết luận:** chỉ ghi kết luận khi đã đo trên Dấu thật hoặc có nguồn. Bản thử (bundle đổi ID, app thử) phải tái hiện được một hành vi đã biết của Dấu trước khi tin kết quả của nó; quan sát trên bản thử ghi riêng một mục có nhãn, không rút kết luận. Đọc trạng thái ở chỗ người dùng nhìn thấy (danh sách "+", menu), không chỉ qua TIS từ một tiến trình mới. Nguồn chính thức nói khác quan sát thì nêu cả hai. Commit message và `Progress.md` không khẳng định nhiều hơn điều đã đo.
- **Tái hiện trên mã mới nhất trước khi sửa:** lỗi lấy từ tài liệu hay một lượt đo cũ thì trước khi sửa chạy lại ô đo đó ở app thật, với mã mới nhất và phiên bản app hiện tại.
  - Lỗi đã thấy trên app thật là lỗi. Chạy lại mà không gặp thì ghi "chưa tái hiện sau N lượt", không ghi "đã hết", trừ khi N đủ lớn so với tần suất đã đo. Một lỗi gặp 1 lần trong k lượt cần khoảng 3k lượt sạch thì mới nói được là đã hết, với độ tin 95%.
  - Lỗi hiếm chưa tái hiện vẫn được sửa khi đủ ba điều kiện sau. Commit message và tài liệu khi đó ghi rõ lỗi chưa tái hiện sau bao nhiêu lượt.
    1. Cơ chế của lỗi đã đọc ra trong mã nguồn hay tài liệu của app (ý "Gốc trước, sửa sau").
    2. Một test đơn vị dựng đúng trạng thái của Dấu ở ca đó.
    3. Bản Debug ghi một trường log khi đường sửa chạy, để lần đo sau biết bản sửa có được dùng tới không.
- **Thiếu bằng chứng thì nói là thiếu:** mọi kết luận về một lần chạy hay một lượt test (đạt, trượt, không có lỗi, N lần) dựa trên đầu ra còn đọc được, và báo cáo nêu chỗ chứa đầu ra đó.
  - Log rỗng, đọc lại hỏng, script dừng hay đầu ra đã bị xoá thì ghi "không đo được" kèm lý do. Không suy ra kết quả từ chỗ thiếu dữ liệu.
  - Câu phủ định như "không có lỗi" hay "không có cảnh báo" cần một phép đếm trên toàn bộ đầu ra (`grep -c` trên cả file). Đầu ra đã cắt bằng `head`, `tail` hay đã lọc thì không đủ. Cảnh báo biên dịch chỉ hiện khi biên dịch lại, nên bản build lấy từ cache không cho biết có cảnh báo hay không.
  - Dòng `==> ok` hay mã thoát 0 không thay cho việc đọc khối `--- tóm tắt` và bằng chứng mà nó chỉ tới.
- **Chỉ báo lỗi app thật đã cho thấy:** test known issue, giới hạn trong tài liệu, nhãn trong danh sách tương thích chỉ ghi lỗi đã đo ra ở app thật. Kịch bản chỉ có trên mô hình app còn sót trong test không ghi là lỗi hay giới hạn.
- **Chẩn đoán:** dựng dòng thời gian các lần chạy đạt và không đạt; nêu ít nhất hai, ba giả thuyết và mỗi giả thuyết dự đoán gì cho từng quan sát; thử phân biệt có đối chứng, lặp ít nhất ba lần. Chỉ giả thuyết giải thích được mọi quan sát mới là nguyên nhân, còn lại ghi "chưa rõ". Lỗi chập chờn không bao giờ đổ cho chuyện có người đang dùng máy. Một app hay một bước từng chạy được (tra `docs/internal/Progress.md` và `docs/internal/history/`) mà lần này hỏng là lỗi chập chờn cần chẩn đoán ngay trong lượt, không báo là "không dùng được". Bước đó chỉ chạy lại khi đã đổi một thứ giúp phân biệt giả thuyết, như bản sửa, log chẩn đoán, điều kiện đối chứng hay mã và app mới hơn (ý "Tái hiện trên mã mới nhất"). Chạy lại nguyên trạng một bước đã hỏng không cho thêm thông tin.
- **Gốc trước, sửa sau:** không sửa một lỗi khi chưa biết cơ chế gốc của nó, tức là thứ gây ra lỗi đó chứ không chỉ dữ liệu vừa thấy (ở lỗi gõ: app đưa cho bộ gõ chữ gì, theo hệ vị trí nào, đổi khi nào, và vì sao). Tìm gốc bằng mã nguồn, tài liệu và mô hình dựng theo cơ chế đó, rồi mới thiết kế bản sửa. Một tiền đề sai kéo theo một chuỗi bản vá cho từng triệu chứng; sửa đúng gốc thì các bản vá đó không cần. Dấu hiệu đang vá ngọn: bản sửa thứ hai cho cùng một app hay cùng một luồng mà vẫn còn ca sai, hoặc mỗi bản sửa chỉ khớp đúng các trường log vừa thấy. Gặp dấu hiệu đó thì dừng sửa và quay về tìm gốc. Khi gốc chạm tới một quyết định thì xem lại chính quyết định đó, không chọn giữa "chấp nhận lỗi" và vá thêm.
- **Sửa lỗi trước, đường lui sau:** gặp lỗi của Dấu thì đề xuất cách sửa trước; đường lui (như gạch chân, D13 (Gạch chân là đường lui cuối cùng)) chỉ bàn khi sửa không đạt.

## Lệnh thường dùng

Mọi script và tác dụng phụ: [`scripts/README.md`](scripts/README.md); tuỳ chọn ghi ở đầu từng script. Mọi bộ test: [CONTRIBUTING.md](CONTRIBUTING.md), mục "Chạy test". Agent chạy script thì nhận đầu ra cho agent (`scripts/README.md`, mục "Đầu ra cho agent"): đọc khối `--- tóm tắt` (trạng thái trước và sau, `restore:`, `fix:`) và dòng cuối `==> ok|warn|fail`; `scripts/dev/dau-version.sh` cho đủ dữ kiện cần ghi trước khi đổi bản cài.

- `brew install xcodegen && xcodegen generate` — sinh `Dau.xcodeproj`.
- `scripts/dev/doctor.sh` — máy thiếu gì để build, test, chạy Dấu, kèm lệnh sửa; không đổi gì trên hệ thống.
- `scripts/dev/dau-version.sh` — bộ gõ đã cài và đang chạy có phải bản mới nhất của `main` không (so đầu vào build và Xcode, không chỉ so commit).
- `scripts/dev/install-app.sh` — script cài duy nhất: build Dấu.app và đặt vào `/Applications`; Dấu.app đó thay bộ gõ đã cài (D37 (Cài bộ gõ)). Không tham số thì cài bản Release của HEAD, cây phải sạch; chạy trên `main` sau `git pull` là bản dùng hằng ngày. `--debug` cài bản Debug của cây làm việc; `--no-build` cài lại bản đã build sẵn.
- `swift test --package-path Packages/DauEngine` — test engine; `--package-path Packages/DauInputMethodCore` cho logic của bộ gõ, `--package-path Apps/Dau/Tests` cho app chủ.
- `scripts/check-l10n/check.sh` — kiểm String Catalog (D41).
- `scripts/check-comments/check.sh` — kiểm comment trong diff đang stage theo `docs/internal/CodeComments.md`; `--all` đo cả repo.
