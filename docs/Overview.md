# Tổng quan

Trang này cho người mới tới Dấu: Dấu là gì, đang ở đâu, tiếp theo là gì và các quyết định chính. Mỗi mục dẫn tới tài liệu có chi tiết.

## Dấu là gì

Dấu là bộ gõ tiếng Việt miễn phí, mã nguồn mở (GPLv3), chỉ dành cho macOS. Dấu cài vào macOS như một bàn phím và thay chữ tại chỗ qua InputMethodKit, không giả lập phím Backspace. Engine viết từ đầu bằng Swift.

## Đang ở đâu

- Bản beta mới nhất là `v0.1.0-beta.2`, ra ngày 01/12/2026 trên GitHub Releases; bản đầu tiên `v0.1.0-beta.1` ra ngày 28/11/2026. Các bản beta ký bằng Personal Team và chưa notarize.
- Trang [dau.codefastlabs.com](https://dau.codefastlabs.com) cho tải DMG và phát bản cập nhật cho Sparkle. Lệnh cài bằng Homebrew là `brew install --cask codefastlabs/tap/dau`.
- Các mốc M0 tới M6 đã xong, gồm engine, bộ gõ, app Cài đặt, onboarding, cài và gỡ, hiệu năng dưới tải. Giao diện có tiếng Việt và tiếng Anh.
- Dấu đã kiểm trên macOS 27 với máy Apple silicon và macOS 15 với máy Intel.

## Tiếp theo

- M7 (Phát hành) đã xong phần beta. Trước bản chính thức đầu tiên, bản phát hành chuyển sang ký Developer ID và notarize. M8 (Website) còn lượt kiểm toán trước khi đóng.
- M9 (Đa ngôn ngữ) làm nốt phần tiếng Anh. M10 (Học cách gõ) thêm phần học gõ trong app và trang so sánh các bộ gõ.
- Sau beta, Dấu cần thử trên macOS 14 và macOS 26 và đo nốt các ứng dụng còn lại.
- Google Docs còn gõ sai khi thay tại chỗ vì trang báo sai vị trí con trỏ. Đây là giới hạn đã biết.
- Trình soạn thảo WebStorm mất khôi phục từ nước ngoài và cần đo lại với bản hiện tại.
- Trên Safari khi trang bận, phím gõ ngay sau ⇧⌥← có thể không thay vùng chọn.

## Quyết định chính

- [N1](Decisions.md#n1-không-làm-lại-việc-hệ-thống-đã-có): việc macOS đã làm thì Dấu không làm lại.
- [N2](Decisions.md#n2-bộ-gõ-không-có-quyền-mạng): bộ gõ không có quyền mạng.
- [N4](Decisions.md#n4-không-tự-đổi-cài-đặt-hệ-thống): Dấu chỉ đổi cài đặt hệ thống khi người dùng bấm nút làm việc đó.
- [N5](Decisions.md#n5-chỉ-hứa-điều-đã-kiểm-chứng): Dấu chỉ hứa điều đã kiểm chứng.
- [D1](Decisions.md#d1-nền-tảng): Dấu nhắm tới macOS 14 trở lên, là binary universal và chỉ hứa phiên bản macOS đã kiểm.
- [D2](Decisions.md#d2-chuyển-việtanh): Dấu chỉ có chế độ tiếng Việt. Tiếng Anh gõ bằng bàn phím của macOS.
- [D3](Decisions.md#d3-không-macro-chỉ-unicode-dựng-sẵn): Dấu không có macro hay bảng mã cũ.
- [D4](Decisions.md#d4-từ-nước-ngoài): từ không phải tiếng Việt trở lại đúng các phím đã gõ, không cần từ điển.
- [D6](Decisions.md#d6-phát-hành): Dấu phát hành DMG trên GitHub và cask Homebrew, không lên App Store.
- [D7](Decisions.md#d7-cập-nhật-và-loại-bản-dựng): Sparkle cập nhật qua kênh Beta và kênh Chính thức.
- [D8](Decisions.md#d8-không-telemetry): Dấu không gửi gì đi.
- [D13](Decisions.md#d13-gạch-chân-là-đường-lui-cuối-cùng): Dấu thay chữ tại chỗ. Gạch chân chỉ có ở app mà người dùng tự bật.
- [D15](Decisions.md#d15-cài-đặt-mặc-định): mặc định là Telex và đặt dấu kiểu mới.
- [D30](Decisions.md#d30-kiểm-tra-chính-tả): từ đã sai chính tả thì Dấu ngừng biến đổi.
- [D39](Decisions.md#d39-ủng-hộ-dự-án): Dấu nhận ủng hộ tự nguyện và vẫn miễn phí trọn vẹn.

Danh sách đầy đủ nằm ở [mục lục của `Decisions.md`](Decisions.md#mục-lục).

## Đọc thêm

- [README](../README.md) giới thiệu Dấu và cách cài.
- [CONTRIBUTING](../CONTRIBUTING.md) ghi cách build và chạy test.
- [`Decisions.md`](Decisions.md) là sổ quyết định, nguồn chuẩn cho mọi quy tắc.
- [`internal/`](README.md#tài-liệu-làm-việc--docsinternal) là tài liệu cho người phát triển Dấu (người góp mã, người bảo trì và agent làm việc trên repo): tra cứu, nghiên cứu và lịch sử. Theo dõi dự án không cần đọc thư mục này.
