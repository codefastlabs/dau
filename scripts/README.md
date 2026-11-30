# Scripts

Công cụ dòng lệnh để build, cài, kiểm và đo Dấu. Trang này dành cho người góp mã và agent khi viết hay chạy script, gồm thư mục nào chứa gì, phần đầu của mỗi script, nghĩa của từng tác dụng phụ và cách script in ra terminal. Ai được chạy script nào: [CLAUDE.md](../CLAUDE.md), mục "Điều phối".

## Thư mục

| Thư mục | Chứa |
|---|---|
| `scripts/build/` | bước build do `project.yml` gọi |
| `scripts/dev/` | cài, dọn, xem bản bộ gõ trên máy |
| `scripts/perf/` | đọc số đo từ nhật ký |
| `scripts/assets/` | sinh nguồn biểu tượng app (file Icon Composer chuẩn và bản phát triển) và xem thử bằng `ictool`, xuất ảnh xem trước GitHub, vẽ nền cửa sổ DMG, sinh ảnh template thanh menu |
| `scripts/selftest/` | thử trên app thật (chiếm màn hình hoặc đổi nguồn đầu vào): gõ thử một câu (`typing/`), ma trận gõ khi app bận và lượt đo khi cả máy bận (`load/`), cửa sổ Cài đặt, App Group |
| `scripts/check-l10n/` | kiểm String Catalog |
| `scripts/lib/` | công cụ dùng chung giữa các script (đọc và sửa appcast `appcast.sh`, hợp nhất SHA-256 của DMG vào `checksums.json` bằng `checksums.sh`, kiểm chữ ký Ed25519 của bản cập nhật bằng công cụ `EdSignature.swift`) |
| `.githooks/` | hook git của repo, ngoài `scripts/`: `pre-push` build `site/` trước khi đẩy commit có chạm thư mục đó; bật bằng `git config core.hooksPath .githooks`, `scripts/dev/doctor.sh` kiểm việc bật này |
| `scripts/research/` | công cụ cho tài liệu nghiên cứu: trích dữ liệu từ dự án khác (chỉ đọc file, không chạy mã của họ), so Dấu với bộ gõ có sẵn của macOS bằng cách gõ thật (`compare-ims/`, `terminal-underline/`), đo cách macOS nhớ nguồn đầu vào theo ô nhập (`input-source-memory/`) |
| `scripts/design/` | chụp canvas thiết kế thành bản trong repo (`docs/canvas/`) |
| `scripts/release/` | dựng bản phát hành: archive, ký (Apple Development của Personal Team không notarize, hoặc Developer ID và notarize), DMG, appcast, ghi chú bản phát hành (`release-notes-template.md`); kiểm bản build (`docs/internal/Releasing.md`). `build-release.sh` dựng một bản beta, chạy được không cần chứng chỉ (chế độ không ký); `promote-release.sh` biến beta cuối thành bản chính thức bằng cách sao tài sản của nó, không dựng lại; `check-release-gate.sh` (commit trong `origin/main`, workflow Test đã đạt) và `check-appcast.sh` (appcast nền có beta mới nhất; thẻ kênh beta; appcast quảng bá) chặn bản ký sai điều kiện; `test-appcast.sh` tự kiểm offline phần đọc và sửa appcast, kiểm khoá và chữ ký Ed25519, cùng phần hợp nhất `checksums.json`; `check-site-appcast.sh` so appcast mà `dau.codefastlabs.com` đang phục vụ với `site/appcast.xml` của một commit (từng byte) và kiểm header `Cache-Control`, chạy sau mỗi lần Vercel triển khai; `layout-dmg.sh` mở Finder nên chỉ chạy trên CI |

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
| `changes user settings` | ghi `defaults`, cài đặt App Group của người dùng hoặc tệp cài đặt của app khác (script tự trả lại khi xong, trừ khi ghi khác; ví dụ `typing/run.sh` với `webstorm`: `trusted-paths.xml` và `recentProjects.xml` của WebStorm, chỉ trả lại khi script tự mở WebStorm) |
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

- Mã thoát: 0 đạt; 1 lỗi hoặc kiểm không đạt; 2 gọi sai (tham số lạ, hai cờ không đi cùng nhau). Script có mã riêng thì ghi ở đầu file. Riêng hook `.claude/hooks/guard-scripts.sh` thoát 2 để chặn lệnh, theo quy ước hook của Claude Code.
- Màu chỉ có khi luồng đó là terminal; `NO_COLOR=1` tắt màu. Ghi ra file thì còn dấu, không có mã màu, nên vẫn grep được.
- Tên kỹ thuật (đường dẫn, lệnh, cờ, khoá, bundle ID, số D/N) giữ nguyên trong câu tiếng Việt.
- Không đi qua `log.sh`: dữ liệu cho máy đọc hay để so (TSV, JSON, bảng số, các dòng in theo cột); đầu ra của công cụ Swift mà script đọc lại; đầu ra của lệnh khác (`xcodebuild`, `git`, `codesign`).
- Chỉ `log.sh` in mã màu ANSI và dấu `==>`.
