<!-- Template of the notes of a release, filled by scripts/release/compose-notes.sh (docs/internal/Releasing.md).
     The releaser writes the bullets of "What's new in this build" in scripts/release/notes/<version>.md.
     The script replaces the marker lines notes:en, notes:vi and changelog with the bullets and the changelog link,
     and limits:en, limits:vi with the known limits of the build, or with nothing when the notes file has none.
     The part between the gatekeeper markers is kept only while the build is not notarized (D6).
     Its macOS labels: docs/internal/research/ReleaseSigning.md, sections 3.2 and 3.3.
     The claims in "What Dấu does" are the ones README.md makes (N5). -->
**Tiếng Việt**

Dấu là bộ gõ tiếng Việt cho macOS. Tải DMG bên dưới, mở ra và kéo Dấu vào thư mục Ứng dụng (Applications). Dấu cần macOS 14 trở lên.

**Dấu làm được gì**

- Dấu có ba kiểu gõ là Telex, VNI và Telex đơn giản. Dấu đặt mỗi dấu vào đúng nguyên âm theo chính tả, theo kiểu đặt dấu mới (hoà) hoặc kiểu cũ (hòa).
- Dấu thêm dấu cho một từ đã gõ: bạn đặt con trỏ ngay sau từ đó rồi gõ phím dấu.
- Bạn gõ được từ tiếng Anh xen giữa câu tiếng Việt mà không phải chuyển bàn phím.
- Dấu cài vào macOS như một bàn phím (một nguồn đầu vào) và thay chữ tại chỗ. Dấu không cần quyền Trợ năng (Accessibility).
- Phần gõ chữ của Dấu không có quyền truy cập mạng.

Xem thêm tại https://dau.codefastlabs.com/#features.

**Có gì mới trong bản này**

<!-- notes:vi -->
<!-- limits:vi -->
<!-- gatekeeper:begin -->

Bản này ký bằng tài khoản Apple Developer miễn phí và chưa được Apple notarize, nên Gatekeeper của macOS chặn nó ở lần mở đầu tiên. Để cho phép mở một lần:

1. Mở Dấu trong thư mục Ứng dụng (Applications). macOS báo “Dấu” chưa được mở (“Dấu” Not Opened): bấm **Xong** (Done).
2. Mở **Cài đặt hệ thống › Quyền riêng tư & Bảo mật** (System Settings › Privacy & Security). Ở mục **Bảo mật** (Security), cạnh dòng “Dấu” đã bị chặn để bảo vệ máy Mac của bạn (“Dấu” was blocked to protect your Mac), bấm **Vẫn mở** (Open Anyway).
3. Ở hộp thoại **Mở “Dấu”?** (Open “Dấu”?), bấm **Vẫn mở** (Open Anyway), rồi xác nhận bằng Touch ID hoặc tên và mật khẩu của quản trị viên.
<!-- gatekeeper:end -->

Khi bạn mở Dấu và có bản mới, Dấu báo cho bạn và hỏi trước khi cài.

Các ứng dụng đã kiểm, kể cả những ứng dụng còn giới hạn đã biết, nằm trong danh sách ở https://dau.codefastlabs.com/#typing-table.

**English**

Dấu is a Vietnamese input method for macOS. Download the DMG below, open it and drag Dấu to Applications. Dấu needs macOS 14 or later.

**What Dấu does**

- Dấu has three typing methods (Telex, VNI and Simple Telex). It puts each mark on the right vowel by spelling, in the new style (hoà) or the old style (hòa).
- Dấu adds marks to a word you already typed: put the cursor right after the word and type the mark key.
- You can type English words in the middle of a Vietnamese sentence without switching keyboards.
- Dấu installs in macOS as a keyboard (an input source) and replaces text in place. It needs no Accessibility permission.
- The typing part of Dấu has no network access.

More at https://dau.codefastlabs.com/#features.

**What's new in this build**

<!-- notes:en -->
<!-- limits:en -->
<!-- gatekeeper:begin -->

This build is signed with a free Apple Developer account and is not notarized by Apple, so macOS Gatekeeper blocks it the first time you open it. To allow it once:

1. Open Dấu from Applications. macOS shows “Dấu” Not Opened: click **Done**.
2. Open **System Settings › Privacy & Security**. Under **Security**, next to the line “Dấu” was blocked to protect your Mac, click **Open Anyway**.
3. In **Open “Dấu”?**, click **Open Anyway**, then confirm with Touch ID or an administrator’s name and password.
<!-- gatekeeper:end -->

When you open Dấu and a new build is out, Dấu tells you and asks before installing it.

Apps checked with Dấu, including those with known limits, are listed at https://dau.codefastlabs.com/#typing-table.

<!-- changelog -->
