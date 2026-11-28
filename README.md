<p align="center">
  <img src="Resources/Brand/AppIcon.svg" width="128" alt="Biểu tượng Dấu">
</p>

<h1 align="center">Dấu</h1>

<p align="center"><strong>Bộ gõ tiếng Việt tự nhiên và chuẩn xác cho macOS.</strong></p>

<p align="center">Hoàn toàn miễn phí · Mã nguồn mở · Thiết kế riêng cho macOS</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/canvas/SettingsDark.png">
    <img src="docs/canvas/SettingsTyping.png" width="720" alt="Cửa sổ Cài đặt của Dấu, trang Gõ phím: xem trước &quot;hoaf binhf, tieengs Vieetj&quot; thành &quot;hoà bình, tiếng Việt&quot;">
  </picture>
</p>

---

Người gõ tiếng Việt trên Mac thường phải chọn một trong hai đường. Bộ gõ có sẵn của macOS còn những chỗ gõ chưa đúng. Bộ gõ bên thứ ba đòi quyền can thiệp vào hệ thống rồi xoá và gõ lại chữ bằng phím giả. Dấu đặt dấu đúng chính tả và cài vào macOS như một bàn phím, nên bạn không phải chọn.

- **Đúng chính tả.** Dấu có ba kiểu gõ là Telex, VNI và Telex đơn giản. Bạn chọn kiểu đặt dấu mới (hoà, thuý) hoặc kiểu cũ (hòa, thúy). Khi một từ đã sai chính tả, Dấu ngừng biến đổi từ đó chứ không đoán thay bạn.[^1] Trong một lượt gõ thử 60 câu văn xuôi trên Safari và Chrome, Dấu gõ đúng 677 trên 678 từ.[^2]
- **Gõ phím dấu ở đâu trong từ cũng được.** Chuỗi `tuongw` ra "tương", chuỗi `hoaf` ra "hoà". Dấu thanh tự dời về đúng chỗ khi bạn gõ thêm nguyên âm.[^3]
- **Thêm dấu cho từ đã gõ.** Gõ `ej` ngay sau từ "viet" đã gõ sẽ ra "việt". Phím ⌫ xoá chữ cái cuối và đặt lại dấu, ví dụ "hoà" thành "hò".[^4]
- **Gõ câu xen tiếng Anh mà không chuyển bàn phím.** Từ nào không phải âm tiết tiếng Việt hợp lệ thì Dấu trả lại đúng các phím bạn đã gõ khi từ kết thúc, không cần từ điển. Gõ đúp phím dấu giữ chữ gốc, ví dụ `carr` ra "car".[^5]
- **Cài như một bàn phím.** Dấu nằm trong Cài đặt hệ thống › Bàn phím › Nguồn đầu vào như bàn phím ABC. Bạn chuyển Việt/Anh bằng phím tắt hay menu nguồn đầu vào của macOS và không phải cấp quyền Trợ năng. Dấu thay chữ tại chỗ qua API nhập liệu của Apple, không giả lập phím Backspace.[^6]
- **Chữ bạn gõ không rời khỏi máy.** Phần gõ chữ chạy trong sandbox của macOS và không có quyền mạng. Dấu không gửi dữ liệu sử dụng nào đi. Bản cài chính thức không ghi phím bạn bấm, lúc bạn gõ hay ứng dụng bạn dùng.[^7]
- **Không làm lại việc macOS đã làm.** Muốn gõ tắt cả cụm từ, bạn dùng Thay thế văn bản của macOS. Dấu không có bảng mã cũ, quảng cáo hay bản trả phí. Mọi quy tắc gõ và lý do nằm trong [`docs/Decisions.md`](docs/Decisions.md).

## Cài bản beta

Bản beta đầu tiên `v0.1.0-beta.1` ra ngày 28/11/2026. Bạn tải DMG ở [dau.codefastlabs.com](https://dau.codefastlabs.com) hoặc cài bằng Homebrew:

```sh
brew install --cask codefastlabs/tap/dau
```

Bản beta ký bằng tài khoản Apple Developer miễn phí và Apple chưa notarize nó, nên Gatekeeper chặn lần mở đầu tiên. Trang tải về ghi cách cho phép mở. Dấu nhắm tới macOS 14 trở lên, nhưng tới nay mới kiểm trên macOS 27 với máy Apple silicon và macOS 15 với máy Intel.[^8] Các ứng dụng đã thử và giới hạn đã biết nằm ở [`docs/internal/Compatibility.md`](docs/internal/Compatibility.md).

Để báo lỗi gõ, bạn mở issue trên GitHub và ghi tên ứng dụng, kiểu gõ cùng chuỗi phím đã gõ. Đừng dán nội dung riêng tư vào issue.

## Dành cho nhà phát triển

Cách build, cài bằng Apple ID cá nhân và chạy test nằm ở [CONTRIBUTING.md](CONTRIBUTING.md). Dấu đang ở đâu, việc tiếp theo và các quyết định chính nằm ở [`docs/Overview.md`](docs/Overview.md). Thư mục [`docs/internal/`](docs/internal/) giữ chi tiết làm việc như kiến trúc, số đo, nghiên cứu và nhật ký.

## Giấy phép

Dấu phát hành theo giấy phép GNU General Public License v3.0 (GPLv3). Toàn văn nằm trong [LICENSE](LICENSE).

[^1]: Theo D15 (Cài đặt mặc định), D29 (Telex đơn giản) và D30 (Kiểm tra chính tả). Test `TonePlacementTests`, `VNITests` và `SpellingTests` ở [`Packages/DauEngine/Tests`](https://github.com/codefastlabs/dau/tree/main/Packages/DauEngine/Tests) kiểm hành vi này.
[^2]: Lượt đo ngày 09/11/2026 trên macOS 27.2, gõ Telex, mỗi phím cách nhau 30 ms, không chấm vị trí dấu thanh. Từ sai duy nhất là "taxi" ra "tãi", vì "tãi" là âm tiết hợp lệ và D4 (Từ nước ngoài) cho tiếng Việt thắng. Điều kiện và giới hạn: [`CompetitorComparison.md`](https://github.com/codefastlabs/dau/blob/main/docs/internal/research/CompetitorComparison.md), mục 1.
[^3]: Theo D28 (Đặt dấu tự do), kiểm bằng `TonePlacementTests` ở [`Packages/DauEngine/Tests`](https://github.com/codefastlabs/dau/tree/main/Packages/DauEngine/Tests).
[^4]: Theo D20 (Thêm dấu cho từ đã gõ) và D32 (Backspace). Thêm dấu cho từ đã gõ không áp ở ứng dụng bạn đã bật gạch chân (D13), như Ghostty mà Dấu đề xuất bật gạch chân (D43). Nguồn: [`docs/Decisions.md`](https://github.com/codefastlabs/dau/blob/main/docs/Decisions.md).
[^5]: Theo D4 (Từ nước ngoài) và D26 (Gõ đúp phím dấu). Cùng lượt đo với [^2], Dấu xử lý đúng 184 trên 188 từ ở câu trộn tiếng Việt và tiếng Anh. Trong 105 từ tiếng Anh và từ khoá lập trình có phím dấu Telex, Dấu giữ nguyên 88 từ, sai 7 từ và 10 từ trùng âm tiết tiếng Việt hợp lệ. Ứng dụng bật tự sửa chính tả của macOS có thể sửa từ vừa gõ sau phím cách, với mọi bộ gõ. Bạn hoàn tác bằng ⌘Z. Số liệu: [`CompetitorComparison.md`](https://github.com/codefastlabs/dau/blob/main/docs/internal/research/CompetitorComparison.md), mục 1.
[^6]: Theo D2 (Chuyển Việt/Anh) và N4 (Không tự đổi cài đặt hệ thống). Thay chữ tại chỗ không cần quyền Trợ năng, kể cả ở Chrome, VS Code và Terminal. Nguồn: [`docs/Decisions.md`](https://github.com/codefastlabs/dau/blob/main/docs/Decisions.md), mục N4.
[^7]: Theo N2 (Bộ gõ không có quyền mạng) và D8 (Không telemetry) trong [`docs/Decisions.md`](https://github.com/codefastlabs/dau/blob/main/docs/Decisions.md).
[^8]: Theo D1 (Nền tảng) và N5 (Chỉ hứa điều đã kiểm chứng) trong [`docs/Decisions.md`](https://github.com/codefastlabs/dau/blob/main/docs/Decisions.md).
