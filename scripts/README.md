# Scripts

Công cụ dòng lệnh để build, cài, kiểm và đo Dấu. Trang này dành cho người góp mã và agent khi viết hay chạy script, gồm thư mục nào chứa gì, phần đầu của mỗi script, nghĩa của từng tác dụng phụ và cách script in ra terminal. Ai được chạy script nào: [CLAUDE.md](../CLAUDE.md), mục "Điều phối".

## Thư mục

| Thư mục | Chứa |
|---|---|
| `scripts/build/` | bước build do `project.yml` gọi |
| `scripts/dev/` | cài, dọn, xem bản bộ gõ trên máy |
| `scripts/perf/` | đọc số đo từ nhật ký: `perf-report.sh` in thời gian theo app, `PerfReport.swift` tính số đo cho nó (tác dụng phụ `builds`) |
| `scripts/assets/` | sinh nguồn biểu tượng app (file Icon Composer chuẩn và bản phát triển) và xem thử bằng `ictool`, xuất ảnh xem trước GitHub, vẽ nền cửa sổ DMG, sinh ảnh template thanh menu |
| `scripts/selftest/` | thử trên app thật (chiếm màn hình hoặc đổi nguồn đầu vào): gõ thử một câu (`typing/run.sh`) và chạy lại bộ ca hồi quy `typing/regression-cases.tsv` trên nhiều app bằng `typing/regression.sh` (mỗi ô một lần gọi `run.sh`); ma trận gõ khi app bận và lượt đo khi cả máy bận (`load/`), cửa sổ Cài đặt, App Group |
| `scripts/check-l10n/` | kiểm String Catalog |
| `scripts/check-comments/` | kiểm comment trong mã theo `docs/internal/CodeComments.md` (diff đã stage, `--all`, `--range A..B`, `--paths`); `comments.awk` là bộ phân tích, `history-phrases.txt` là danh sách cụm từ kể lịch sử; hook `.claude/hooks/check-comments.sh` chạy nó trước mỗi `git commit` |
| `scripts/check-commit-msg/` | kiểm commit message: tiêu đề Conventional Commits tối đa 72 ký tự, dòng 2 trống, thân ngắn (`<file commit message>` cho hook `.githooks/commit-msg`, `--range A..B` để kiểm một khoảng commit) |
| `scripts/tests/` | test offline của script, thư viện và công cụ Swift trong `scripts/` (mục "Test offline của script"; tác dụng phụ `none` hoặc `builds`) |
| `scripts/lib/` | công cụ dùng chung giữa các script (đọc và sửa appcast `appcast.sh`, hợp nhất SHA-256 của DMG vào `checksums.json` bằng `checksums.sh`, kiểm chữ ký Ed25519 của bản cập nhật bằng công cụ `EdSignature.swift`, danh sách đường dẫn sản phẩm `product-paths.sh` cho `pending.sh` và `check-measurements.sh`, các hàm kiểm ca dùng chung cho test offline `test.sh`; tác dụng phụ `none`) |
| `.githooks/` | hook git của repo, ngoài `scripts/`: `commit-msg` chạy `scripts/check-commit-msg/check.sh` trên commit message (chặn khi lỗi, in cảnh báo); `pre-push` build `site/` trước khi đẩy commit có chạm thư mục đó; bật bằng `git config core.hooksPath .githooks`, `scripts/dev/doctor.sh` kiểm việc bật này |
| `scripts/research/` | công cụ cho tài liệu nghiên cứu: trích dữ liệu từ dự án khác (chỉ đọc file, không chạy mã của họ), so Dấu với bộ gõ có sẵn của macOS bằng cách gõ thật (`compare-ims/`, `terminal-underline/`, `terminal-unseen-keys/`), ghi thứ tự trang nhận chữ ở các phím đầu của Safari vừa mở (`safari-first-keys/`), đo cách macOS nhớ nguồn đầu vào theo ô nhập (`input-source-memory/`) |
| `scripts/design/` | chụp canvas thiết kế thành bản trong repo (`docs/canvas/`) |
| `scripts/release/` | dựng bản phát hành: archive, ký Developer ID và notarize, DMG, appcast, ghi chú bản phát hành (`notes/<phiên bản>.md` do người phát hành viết, `compose-notes.sh` ghép chúng với `release-notes-template.md` thành ghi chú GitHub và văn bản hộp thoại cập nhật Sparkle); kiểm bản build (`docs/internal/Releasing.md`). `build-release.sh` dựng một bản beta, chạy được không cần chứng chỉ (chế độ không ký); `promote-release.sh` biến beta cuối thành bản chính thức bằng cách sao tài sản của nó, không dựng lại; `publish.sh` công bố một bản đã dựng (công bố bản nháp, chép appcast và `checksums.json` vào `site/`, commit, đẩy, chờ Vercel, kiểm trang (appcast và mục "Đo được"), cập nhật cask; `--dry-run` chỉ nói sẽ làm gì); `check-release-gate.sh` (commit trong `origin/main`, workflow Test đã đạt) và `check-appcast.sh` (appcast nền có beta mới nhất; thẻ kênh beta; appcast quảng bá) chặn bản ký sai điều kiện; `check-site-appcast.sh` so appcast mà `dau.codefastlabs.com` đang phục vụ với `site/appcast.xml` của một commit (từng byte) và kiểm header `Cache-Control` cùng việc `docs/Overview.md` nêu bản mới nhất của appcast, chạy sau mỗi lần Vercel triển khai; `layout-dmg.sh` mở Finder nên chỉ chạy trên CI; `check-measurements.sh` (tác dụng phụ `none`: chỉ đọc git) kiểm số đo trong `site/src/data/measurements.json` mang tag của bản phát hành và đo trên đúng mã được tag (không có thay đổi sản phẩm từ commit đã đo tới commit được tag), chạy trong cổng của `build-release.sh` và trước khi commit số đo; `record-measurements.sh` (tác dụng phụ `writes repo files`) ghi số đo của một lần chạy `selftest/load/heavy.sh` vào `heavyLoad` của file đó và từ chối khi lần chạy phá D42, `heavy.sh --record TAG` gọi nó; `pending.sh` báo `main` lệch tag gần nhất bao nhiêu thay đổi sản phẩm và beta đã tới hạn chưa |

## Đầu mỗi script

Mỗi script tự mô tả ở phần đầu file; không có bảng liệt kê riêng.

- Dòng chú thích đầu: script làm gì.
- `# Usage:`: cách gọi và mọi tuỳ chọn.
- `# Side effects:`: ngay sau dòng chú thích đầu, dùng đúng các từ trong bảng "Tác dụng phụ" dưới đây.

File `.swift` trong `scripts/` là công cụ do một script `.sh` biên dịch và chạy; nó hưởng tác dụng phụ của script gọi nó. File `.py` trong `scripts/research/external-tests/` (mục "Ngôn ngữ") cũng vậy: `compare.sh` và `extract.sh` gọi chúng. Script gọi một script khác hưởng mọi tác dụng phụ của script đó với đối số nó truyền. Tìm script gọi một công cụ: `grep -rn <tên file> scripts`. Tên file `.swift` viết PascalCase như mọi mã Swift của repo (`InputSource.swift`); tên công cụ biên dịch ra là một lệnh nên viết chữ thường nối gạch như script (`dau_swift_tool input-source …` ra `build/tools/input-source`).

## Tác dụng phụ

| Từ | Nghĩa |
|---|---|
| `none` | chỉ đọc; không ghi gì ngoài file tạm |
| `builds` | ghi vào `build/` hoặc thư mục tạm (biên dịch bằng xcodegen, xcodebuild, swiftc; xuất ảnh; tải file), không đổi file git theo dõi |
| `writes repo files` | ghi đè file git theo dõi trong repo (xem bằng `git diff`) |
| `installs input method` | thay bộ gõ trong `~/Library/Input Methods` (script không tự chép: Dấu.app vừa cài thay nó, D37 (Cài bộ gõ)) |
| `installs app` | chép Dấu.app vào `/Applications` và đăng ký với LaunchServices |
| `kills processes` | dừng tiến trình đang chạy (bộ gõ, Dấu.app, app do script tự mở) |
| `takes the screen` | mở app, gõ phím hoặc bấm chuột tự động: người đang dùng máy không dùng được máy trong lúc chạy |
| `changes input source` | chọn lại nguồn đầu vào hoặc bỏ Dấu khỏi nguồn đầu vào |
| `changes user settings` | ghi `defaults`, cài đặt App Group của người dùng hoặc tệp cài đặt của app khác (script tự trả lại khi xong, trừ khi ghi khác; ví dụ `typing/run.sh` với `webstorm`: WebStorm ghi dự án tạm của lượt chạy vào cài đặt của nó, và `typing/webstorm-cleanup.sh` chỉ gỡ được các mục đó khi WebStorm không chạy) |
| `deletes data` | xoá hoặc chuyển vào Thùng rác dữ liệu, bộ cài của Dấu |
| `network` | gọi tới máy chủ ngoài (tải một trang, một file) và không đổi gì ở đó; chỉ ghi file tạm |
| `changes GitHub` | tạo hoặc đổi thứ trên GitHub (bản nháp phát hành) bằng tài khoản đang đăng nhập `gh` |

Hook `.claude/hooks/guard-scripts.sh` canh các script có tác dụng phụ làm phiền người đang dùng máy (mọi từ ngoài `none`, `builds`, `writes repo files`), theo bảng ghi rõ trong hook (script nào, với đối số nào): subagent gọi thì bị chặn; agent điều phối chạy được. Claude Code có hỏi người bảo trì trước hay không là do chế độ quyền của nó (`CLAUDE.md`, mục "Điều phối"). Hook không đọc dòng `# Side effects:`: đổi tác dụng phụ của một script thì sửa cả bảng ấy.

## Ngôn ngữ

Dấu viết bằng Swift, nên script chỉ dùng thứ có sẵn khi đã cài Xcode:

- **zsh** cho phần điều phối: gọi lệnh, đọc tham số, in kết quả.
- **Swift** cho phần cần API của Apple (Accessibility, nguồn đầu vào, pasteboard, vẽ ảnh) hoặc có logic đáng kể (đọc JSON, plist, so văn bản tiếng Việt). Script gọi bản đã biên dịch qua `dau_swift_tool` (`scripts/lib/swift-tool.sh`), không chạy `swift file.swift`: chạy kiểu thông dịch thì mỗi lần mất khoảng một giây để biên dịch lại.
- **Công cụ có sẵn của macOS**: `defaults`, `plutil`, `PlistBuddy`, `awk`, `sed`, `osascript`. AppleScript là cách duy nhất để điều khiển app khác.

Không dùng Python, Perl hay Ruby: bản `python3` trên máy là của Command Line Tools, cũ và không được hứa giữ lâu dài, còn người đóng góp cho một dự án Swift không cần đọc thêm ngôn ngữ khác. Ngoại lệ duy nhất là `scripts/research/external-tests/`: công cụ đọc file test của dự án khác cho tài liệu nghiên cứu, không chạm vào máy hay sản phẩm, giữ nguyên bằng Python.

## Viết script zsh

- Dòng đầu `#!/bin/zsh` (bash có sẵn trên macOS là bản 3.2).
- Mỗi script chạy riêng, tức không phải file nạp bằng `source` trong `scripts/lib/`, có dòng `set` với `-u` và `-o pipefail`. Cờ `-u` coi biến chưa đặt là lỗi. Cờ `-o pipefail` làm cả pipeline hỏng khi một lệnh giữa pipeline hỏng.
- `-e` chỉ bật ở script dừng ngay khi có lỗi. Script gom lỗi rồi báo một lượt (ví dụ `clean-dau.sh`, `typing/run.sh`) để `-e` tắt và tự kiểm mã thoát.
- Dưới `pipefail`, `grep -q` ở cuối pipeline có thể làm lệnh trước nó hỏng vì SIGPIPE: so trong shell (`[[ $(lệnh) == *mẫu* ]]`) hoặc dùng `grep -c`.
- Script dùng bản Xcode mà `xcode-select` chọn, không đặt `DEVELOPER_DIR` và không viết cứng đường dẫn Xcode. Công cụ nằm trong Xcode thì tìm bằng `xcrun --find`, hoặc từ `xcode-select -p` khi `xcrun` không thấy nó (như `ictool` của Icon Composer). `dev/doctor.sh` báo khi `xcode-select` chưa trỏ tới Xcode.
- Chờ một trạng thái bằng `scripts/lib/wait.sh`, không bằng `sleep` cố định. `sleep` chỉ còn ở chỗ không có gì để đọc, kèm chú thích lý do.
- ShellCheck không đọc zsh nên không có chú thích `# shellcheck`.

## Test offline của script

- Test offline của một script, thư viện hay công cụ Swift trong `scripts/` nằm ở `scripts/tests/` và tên là `<thứ được kiểm>-tests.sh`, theo cách Apple đặt tên test (`CLAUDE.md` gốc, mục "Quy ước mã nguồn"). Thứ được kiểm viết kebab-case, như `cell-log-tests.sh` cho `CellLog.swift`. Tiền tố `check-` dành cho công cụ kiểm thứ thật: bản build, appcast đang phục vụ, commit message, lần gửi phím thật.
- Test chạy trên dữ liệu dựng tay trong thư mục tạm, không mạng, không hiện cửa sổ, nên tác dụng phụ chỉ là `none` hoặc `builds`.
- Mỗi ca đi qua `scripts/lib/test.sh`: `expect_eq`, `expect_status`, `expect_same_file`, rồi `test_done` in số ca và dòng cuối. Tên ca bằng tiếng Việt, nói hành vi được kiểm.
- Mã thoát: 0 mọi ca đạt; 1 có ca không đạt; 2 không chạy được ca nào (công cụ không biên dịch được).
- Workflow Test chạy mọi file `scripts/tests/*-tests.sh`, nên test mới không cần thêm vào workflow. Lệnh chạy ở `CONTRIBUTING.md`, mục "Chạy test".

## Đầu ra

Mọi script in ra terminal bằng tiếng Việt, qua các hàm của `scripts/lib/log.sh` (nạp bằng `source`), để mọi script trông như nhau:

```
==> Build Release universal (scheme Dau)
    kiến trúc: arm64 x86_64
✓ Chữ ký hợp lệ, không có quyền mạng (N2)
! Bộ gõ đã cài (fa954b8) khác repo (416eddd)
    cài lại bằng scripts/dev/install-app.sh
✗ Bản build không phải universal (D1)
==> Xong · 2 phút 14 giây
```

| Hàm | Dấu | Luồng | Dùng khi |
|---|---|---|---|
| `log_step` | `==>` | stdout | bắt đầu một bước |
| `log_detail` | 4 dấu cách | stdout | chi tiết của bước đang chạy |
| `log_ok` | `✓` | stdout | một điều kiện đạt |
| `log_warn` | `!` | stderr | có điều cần xem, script chạy tiếp |
| `log_error` | `✗` | stderr | lỗi; script gọi tự quyết dừng hay không |
| `log_hint` | 4 dấu cách | stderr | cách xử lý cảnh báo hay lỗi ngay trên |
| `log_die` | `✗` | stderr | lỗi rồi thoát (mã mặc định 1) |
| `log_done` | `==>` | stdout | dòng cuối của script chạy xong, kèm thời gian từ lúc bắt đầu |

- Mã thoát: 0 đạt; 1 lỗi hoặc kiểm không đạt; 2 gọi sai (tham số lạ, hai cờ không đi cùng nhau). Script có mã riêng thì ghi ở đầu file. Script đo độ đúng khi gõ (`selftest/typing/run.sh` và các script gọi nó) giữ mỗi mã một nghĩa: 1 là đọc lại được chữ mà chữ khác đáp án, 2 là không chạy được (lỗi chuẩn bị hay gọi sai), 3 và 4 là lượt chạy dừng (kiểm tra trước khi gõ, nguồn đầu vào), 5 là không có kết quả (không đọc lại được chữ), 6 là lượt chạy chưa dọn xong thứ nó đã tạo (tài liệu, ghi chú, app nó mở, tiến trình gửi phím). Mã 6 thắng mọi mã khác và đi kèm tên từng thứ còn sót. Riêng hook `.claude/hooks/guard-scripts.sh` thoát 2 để chặn lệnh, theo quy ước hook của Claude Code.
- Màu chỉ có khi luồng đó là terminal; `NO_COLOR=1` tắt màu. Ghi ra file thì còn dấu, không có mã màu, nên vẫn grep được.
- Tên kỹ thuật (đường dẫn, lệnh, cờ, khoá, bundle ID, số D/N) giữ nguyên trong câu tiếng Việt.
- Không đi qua `log.sh`: dữ liệu cho máy đọc hay để so (TSV, JSON, bảng số, các dòng in theo cột); đầu ra của công cụ Swift mà script đọc lại; đầu ra của lệnh khác (`xcodebuild`, `git`, `codesign`).
- Đầu ra của `xcodebuild` ghi vào `build/logs/`, không ra terminal. Khi build lỗi, `scripts/lib/build.sh` in các dòng lỗi và đường dẫn tới log.
- Chỉ `log.sh` in mã màu ANSI và dấu `==>`.

### Bảng các bước

Script người bảo trì tự chạy trong Terminal, chạy lâu và qua vài bước dài, chia lần chạy thành các bước bằng `log_plan` và `log_phase`. Hiện có `dev/install-app.sh`, `dev/doctor.sh`, `dev/clean-dau.sh` và `release/build-release.sh`; `dev/dau-version.sh` chạy dưới một giây nhưng cũng in theo các hàng, khung và danh sách việc này ở terminal, còn bảng cũ giữ cho chế độ dòng thường. Ở `doctor.sh`, mỗi khu vực kiểm là một bước. Ở `clean-dau.sh`, mỗi nhóm dấu vết là một bước (`log_phase_info`) với số mục tìm thấy và việc `--yes` sẽ làm; `--list` in từng đường dẫn cả khi chạy trong terminal. Mỗi bước kết thúc bằng một dòng kết quả kèm thời gian, và lần chạy kết thúc bằng `log_receipt`:

```
 Dấu  0.1.0  e84e60a · Release · universal → /Applications
────────────────────────────────────────────────────────────
✓ Build        Dau.app Release, commit e84e60a        22 giây
✓ Kiểm         chữ ký hợp lệ · universal (D1) · …      1 giây
✓ Cài          bản cũ → Thùng rác, bản mới đã đăng…    0 giây
✓ Bộ gõ        đã thay bộ gõ đã cài bằng bản nằm…      2 giây
```

- Khi stdout là terminal có màu và không có biến `CI`, hàng của bước đang chạy có biểu tượng xoay và được vẽ lại tại chỗ. Lần chạy kết thúc bằng một thanh thời gian chia theo bước và một khung tóm tắt. Script do agent chạy in đầu ra cho agent (mục dưới). Script do CI chạy, hoặc chạy với `NO_COLOR=1` hay qua pipe, in các dòng `==>`, `✓`, `!` như mọi script khác, nên vẫn grep được.
- Trên GitHub Actions (`GITHUB_ACTIONS=true`), mỗi bước là một nhóm `::group::` gập lại được, dòng kết quả nằm ngay sau nhóm, và `log_phase_fail` thêm một dòng `::error::`. `release/build-release.sh` còn ghi bảng sản phẩm vào `GITHUB_STEP_SUMMARY`, hiện ở trang của lần chạy.
- Trong lúc một bước chạy, chỉ `log.sh` được ghi ra terminal. Script bắt đầu ra của mọi lệnh mà bước đó gọi, và chỉ in nó khi lệnh lỗi; nếu không, dòng của lệnh đó chen vào giữa hàng đang vẽ. Các dòng cảnh báo, lỗi và gợi ý mà script in trong lúc bước chạy hiện dưới hàng của bước khi bước kết thúc, sau rãnh `│`.
- Việc người dùng phải làm tay (lệnh sửa của `doctor.sh`, phần `clean-dau.sh` không xoá được) in bằng `log_todo` dưới khung, không nằm trong khung: mỗi việc có số thứ tự và lý do, lệnh in đậm nằm riêng một dòng, nên chép lệnh không dính viền khung và không bị cắt ở terminal hẹp. Khi có điều cần xem, `install-app.sh` chỉ tới `dev/dau-version.sh` theo cách này thay vì in cả bảng; chế độ dòng thường vẫn in bảng.
- `log_die` và `log_phase_fail` kết thúc hàng của bước bằng `✗`. Khi script thoát lúc một bước còn mở, kể cả khi `set -e` dừng script, `log.sh` cũng kết thúc hàng đó bằng `✗ … dừng` kèm các dòng bước đó đã in, nên không còn biểu tượng xoay nào sót lại.

### Đầu ra cho agent

`log.sh` chọn chế độ một lần: `DAU_OUTPUT=live|agent|plain` nếu có đặt; nếu không, shell có `CLAUDECODE` hoặc `AI_AGENT` (shell mà Claude Code hay agent khác chạy lệnh) nhận đầu ra cho agent, terminal có màu nhận bảng, còn lại (CI, pipe, file) nhận dòng thường. Đầu ra cho agent nhằm một điều: agent đọc ít mà đủ để làm tiếp và dọn dẹp theo [`CLAUDE.md`](../CLAUDE.md), mục "Dọn sau mỗi lần chạy".

```
✓ Build: Dau.app Release, commit 6be15e1 · 31 giây
✓ Kiểm: chữ ký hợp lệ · universal (D1) · không quyền mạng (N2) · không get-task-allow
--- tóm tắt
before: 9aa2bff · Release
after: 6be15e1 · Release
restore: scripts/dev/install-app.sh --no-build   (bản Release trong build/ là bản trước)
==> ok · Đã cài Dấu.app · 34 giây
```

- Mỗi bước là một dòng `<dấu> <tên bước>: <kết quả>`, không có dòng `==>` mở đầu. Các dòng `✓` của bước được đếm thành "(N điều kiện đạt)"; dòng chi tiết chỉ hiện khi bước kết thúc bằng `!` hay `✗`. Cảnh báo, lỗi và gợi ý in ngay lúc xảy ra, nên script dừng giữa chừng vẫn để lại chúng.
- Khối `--- tóm tắt` (`log_facts`) ghi dữ kiện agent cần dưới dạng `khoá: giá trị`, khoá viết bằng ASCII để grep: trạng thái trước và sau, thứ đã đổi, cách trả lại kèm điều kiện, đường dẫn log, lệnh sửa (`fix:`). `dev/dau-version.sh` ở chế độ này in toàn dữ kiện thay cho bảng: bộ gõ đã cài, Dấu.app, bản Release và bản Debug trong `build/` (thứ `--no-build` sẽ cài), tiến trình, chứng chỉ, các khoá `defaults` `Dau*`, kết luận.
- Dòng cuối luôn là `==> ok|warn|fail · …`: `warn` khi lần chạy có cảnh báo, `fail` khi có lỗi. Mức tệ nhất nằm trong một tệp gắn với `$$` của tiến trình đã nạp `log.sh` (`${TMPDIR}/dau-log-worst.<pid>`), nên cảnh báo hay lỗi in trong subshell (`got="$(hàm)"`) vẫn đổi được dòng cuối; một script con chạy riêng có tệp và mức của riêng nó. Script thoát với mã khác 0 mà chưa in dòng đó thì `log.sh` in `==> fail · dừng, mã thoát N`. Với `set -e`, zsh không chạy `zshexit_functions` nên `log.sh` làm việc đó trong `TRAPZERR`, chạy ngay trước khi zsh dừng script; lệnh `trap … EXIT` của script (dọn dẹp) chạy sau dòng đó, nên chữ nó in ra nằm sau dòng `==>`.
- Script đo (`selftest/typing/run.sh`, `selftest/load/*`, `research/compare-ims`, `research/terminal-underline`, `research/terminal-unseen-keys`, `research/safari-first-keys`, `selftest/typing/typed-word-docs.sh`) ghi vào khối tóm tắt `evidence:` (thư mục giữ chữ đọc lại và log, không xoá khi lượt chạy dừng, trượt hay không có kết quả) và ba số `pass:`, `wrong:`, `no_result:`. Ô không có kết quả không tính vào hai số kia. `research/compare-ims` chấm điểm từng từ chứ không xét đạt hay trượt theo ô, nên nó ghi `scored:` (số ô đã chấm) thay cho `pass:` và `wrong:`.
- Không có mã màu và không vẽ lại. Lệnh con (xcodebuild, codesign, hdiutil) ghi vào log hoặc chỉ hiện khi lỗi, như ở terminal. Danh sách dài in số đếm; `clean-dau.sh --list` in từng đường dẫn.
