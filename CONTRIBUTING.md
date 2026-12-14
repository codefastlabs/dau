# Đóng góp cho Dấu

Cảm ơn bạn muốn góp sức cho Dấu. Dấu là phần mềm tự do theo giấy phép GPLv3 ([LICENSE](LICENSE)). Mọi đóng góp gửi vào repo cũng theo giấy phép này.

## Trước khi bắt đầu

- Bạn hãy đọc [`docs/Decisions.md`](docs/Decisions.md) trước. Sổ này là nguồn chuẩn duy nhất cho các nguyên tắc (N) và quyết định (D). Dấu không nhận thay đổi trái với một mục trong sổ. Muốn đổi một quyết định thì bạn mở issue nêu lý do trước khi viết mã.
- Việc lớn như thêm tính năng, đổi hành vi gõ hay đổi giao diện cần một issue để thống nhất hướng làm trước. Lỗi nhỏ thì bạn gửi PR thẳng.
- [`docs/Overview.md`](docs/Overview.md) tóm tắt dự án. Kiến trúc và đường đi của một phím nằm ở [`docs/internal/Architecture.md`](docs/internal/Architecture.md).

## Chuẩn bị máy

- Bạn cần Xcode đúng bản ghi trong [`.xcode-version`](.xcode-version) và XcodeGen (`brew install xcodegen`). Chỉ có Command Line Tools thì không đủ, vì `swift test` hỏng khi build sạch do thiếu plugin `TestingMacros`.
- Mọi lệnh và script dùng bản Xcode mà `xcode-select` chọn. Nếu `xcode-select -p` trỏ tới Command Line Tools, bạn chọn Xcode một lần bằng `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`.
- Bạn nên chạy `scripts/dev/doctor.sh` trước tiên. Script liệt kê những gì máy còn thiếu kèm lệnh sửa và không đổi gì trên hệ thống.
- Bạn bật các hook của repo một lần bằng `git config core.hooksPath .githooks`. Hook `commit-msg` kiểm commit message, còn hook `pre-push` build trang trước mỗi lần đẩy có commit chạm `site/`.

## Chạy test

Không bộ test nào cần Apple ID.

| Phần | Lệnh |
|---|---|
| Engine: quy tắc gõ, đặt dấu, chính tả, khôi phục từ (`Packages/DauEngine`) | `swift test --package-path Packages/DauEngine` |
| Phần dùng chung (`Packages/DauShared`) | `swift test --package-path Packages/DauShared` |
| Logic của bộ gõ không cần InputMethodKit: định tuyến phím, theo dõi con trỏ, hai chế độ thay chữ (`Packages/DauInputMethodCore`) | `swift test --package-path Packages/DauInputMethodCore` |
| App chủ (`Apps/Dau`): cài bộ gõ, onboarding, cửa sổ Cài đặt dựng trong test và không hiện lên màn hình | `swift test --package-path Apps/Dau/Tests` |
| Script (`scripts/`): đọc và sửa appcast, khoá và chữ ký Ed25519, hợp nhất `checksums.json`, cắt log chẩn đoán theo ô, báo cáo thời gian xử lý phím (`perf-report.sh`), dọn cài đặt WebStorm sau lượt gõ thử | mọi file `scripts/tests/*-tests.sh`, mỗi file chạy riêng (ví dụ `scripts/tests/appcast-tests.sh`) |
| Trang web (`site/`): kiểu, lint, định dạng, test chuỗi, build và kiểm đầu ra | `pnpm --dir site install --frozen-lockfile`, rồi `pnpm --dir site typecheck`, `lint`, `format:check`, `test`, `build`. Bản Node và pnpm theo `site/package.json`. |

Test hiệu năng chạy trong mọi lần `swift test` với ngưỡng lỏng. Mọi khẳng định về hiệu năng cần số đo của bản Release, lấy bằng `swift test -c release --package-path Packages/DauEngine --filter Performance`.

## Build và cài bằng Team của bạn

Bộ gõ và app chủ dùng chung cài đặt qua một App Group. macOS chỉ chấp nhận App Group khi bản dựng ký bằng một Team ID thật, nên bản ký ad-hoc không chạy được. Personal Team miễn phí là đủ.

1. Bạn mở Xcode, vào Settings › Accounts và đăng nhập Apple ID. Xcode tạo Personal Team và chứng chỉ "Apple Development" khi cần.
2. Bạn chép file mẫu rồi điền Team ID vào. Team ID có ở Settings › Accounts hoặc ở trường `OU=` của chứng chỉ "Apple Development" trong Keychain Access.

   ```sh
   cp Config/Local.xcconfig.example Config/Local.xcconfig
   ```

   Git bỏ qua file này. Bạn đừng sửa Team trong `project.yml` hay `Config/Signing.xcconfig`.
3. Bạn build và cài Dấu.app vào `/Applications`:

   ```sh
   scripts/dev/install-app.sh
   ```

   Script sinh project, build bản Release (bộ gõ nằm trong app), kiểm bản build rồi đặt app vào `/Applications`. Bản Dấu.app cũ ở đó chuyển vào Thùng rác. Chỉ Dấu.app trong thư mục Applications mới cài và thay bộ gõ (D37 (Cài bộ gõ)), nên bản mở từ thư mục build không cài được.
4. Lần đầu trên một máy, bạn mở Dấu trong `/Applications`, bấm "Bật Dấu" rồi bấm Allow trong hộp thoại của macOS. Bạn không cần đăng xuất. Nếu không bật được, bạn làm theo màn "Chưa bật được Dấu" của app. Script không cài bộ gõ lần đầu và không bật gì (N4 (Không tự đổi cài đặt hệ thống)).
5. Những lần sau, bạn chỉ cần chạy lại `scripts/dev/install-app.sh`. Dấu.app vừa cài tự thay bộ gõ đã cài và giữ nguyên danh sách nguồn đầu vào bạn đã bật.

Script chỉ build bản Release từ một commit, nên khi cây làm việc còn thay đổi chưa commit thì script dừng. Với `--debug`, script cài bản Debug của cây làm việc, kể cả thay đổi chưa commit. Bản Debug là bản duy nhất ghi nhật ký theo từng phím để đo (D8 (Không telemetry)); cách đo nằm ở [`docs/internal/Compatibility.md`](docs/internal/Compatibility.md) mục 4. Với `--no-build`, script cài lại bản Release đã build mà không build lại. Để gõ hằng ngày, bạn hãy dùng bản Release.

Bản bạn tự dựng là bản phát triển (D7 (Cập nhật và loại bản dựng)). Sparkle không chạy trong bản này. Bản phát hành chỉ do quy trình phát hành trên CI tạo ra (`scripts/release/`, `.github/workflows/release.yml`, [`docs/internal/Releasing.md`](docs/internal/Releasing.md)).

Lỗi ký, lỗi App Group hay chứng chỉ bị thu hồi có cách xử lý ở [`docs/internal/Troubleshooting.md`](docs/internal/Troubleshooting.md).

## Gỡ và quay về bản phát hành

- Trên một máy chỉ có một bản Dấu, vì bản phát triển và bản phát hành có cùng Bundle ID (D37). Bản bạn dựng thay bản Dấu đang cài.
- Muốn quay về bản phát hành, bạn cài lại từ DMG trên [dau.codefastlabs.com](https://dau.codefastlabs.com) hoặc bằng `brew install --cask codefastlabs/tap/dau`. Nếu Dấu hiện banner "Cài lại", bạn bấm nút đó, vì bộ gõ đã cài mang Team ID của bạn.
- Muốn gỡ, bạn dùng "Gỡ cài đặt" trong Dấu (D16 (Bảo trì và gỡ cài đặt)).
- `scripts/dev/clean-dau.sh --dry-run` chỉ liệt kê mọi dấu vết của Dấu trên máy (chạy không tham số cũng liệt kê rồi thoát 2).

## Quy ước

- Quy ước mã nguồn nằm ở [CLAUDE.md](CLAUDE.md), mục "Quy ước mã nguồn", cách viết comment ở [`docs/internal/CodeComments.md`](docs/internal/CodeComments.md). Trước khi commit, bạn chạy `scripts/check-comments/check.sh` để kiểm comment trong diff đang stage. Mã, comment và commit viết bằng tiếng Anh. Engine không chép mã từ OpenKey hay UniKey.
- Mỗi việc là một commit, theo [Conventional Commits](https://www.conventionalcommits.org/), ví dụ `feat:`, `fix:`, `docs:`. Tiêu đề dài không quá 72 ký tự. Thân ngắn, nói vì sao đổi và đã kiểm bằng gì, không liệt kê file đã sửa.
- `Dau.xcodeproj` sinh từ `project.yml`. Bạn sửa `project.yml` và không sửa hay commit `.xcodeproj`.
- Giao diện dùng thành phần của macOS và bố cục theo System Settings (D9 (Giao diện)). Nội dung từng màn hình nằm ở [`docs/internal/UI.md`](docs/internal/UI.md). Muốn đổi giao diện thì bạn mở issue kèm ảnh chụp hoặc bản phác thảo trước.
- Chuỗi giao diện nằm trong String Catalog, khoá là câu tiếng Anh và có bản tiếng Việt (D41 (Ngôn ngữ giao diện)). Thuật ngữ nằm ở [`docs/internal/Glossary.md`](docs/internal/Glossary.md). Chuỗi không hứa điều chưa kiểm chứng (N5 (Chỉ hứa điều đã kiểm chứng)). `scripts/check-l10n/check.sh` kiểm các chuỗi này.
- Tài liệu viết theo [`docs/CLAUDE.md`](docs/CLAUDE.md) và D44 (Văn xuôi tiếng Việt). Cách đo độ đúng khi gõ nằm ở [`scripts/CLAUDE.md`](scripts/CLAUDE.md), cách viết script ở [`scripts/README.md`](scripts/README.md).

## Gửi PR

- Mọi test liên quan phải xanh.
- Phần mô tả PR nói bạn đã thử gì và thử ở đâu: ứng dụng nào, bản macOS nào, kiểu gõ nào.

## Báo lỗi gõ

Bạn mở issue và ghi tên ứng dụng, bản macOS, kiểu gõ (Telex, VNI hay Telex đơn giản) cùng chuỗi phím đã gõ. Đừng dán nội dung riêng tư vào issue.
