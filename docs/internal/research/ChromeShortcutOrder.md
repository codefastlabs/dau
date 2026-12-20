# Phím tắt ⌘ ở Chrome chạy sau các phím gõ tiếp

Trang này ghi cơ chế chung của nhóm lỗi phím tắt có ⌘ ở Chrome và hướng sửa đề xuất. Người đọc là người góp mã khi sửa hay đo ⌘A, ⌘Z, ⌘⇧Z ở Chrome. Số đo nằm ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.2 và đoạn "⌘A giữa từ và ⌘ không tới bộ gõ" ở đầu mục 5.

## Hiện trạng (20/12/2026)

- Ba lỗi có chung một gốc. Chrome chỉ gửi lệnh SelectAll, Undo hay Redo cho trang khi trang đã xử lý xong phím tắt và trả phím về, còn chữ bộ gõ chèn sau phím tắt đi tới trang ngay. Khi trang bận hay phím dồn, các chữ đó tới trang trước lệnh (mục 1).
- Ba lỗi đó là: ⌘A rồi gõ đè mất phần đầu từ khi trang bận (Compatibility mục 5.2), ⌘Z, ⌘⇧Z rồi gõ sai ở 10 ms, và lần hỏi `selectedRange` thừa khi ⌘ nhả ra ([`Progress.md`](../Progress.md), việc mở 8 và 9).
- Bản sao sự kiện ⌘ mà bộ gõ thấy sau phím tắt tới sau lúc Chrome đã gửi lệnh cho trang. Vì vậy bản sao là mốc cho biết chữ chèn từ lúc đó trở đi sẽ tới trang sau lệnh (mục 1.3).
- Bản thử chèn cả từ thay vùng chọn bằng một vùng thay cụ thể không đạt (mục 3). Hướng đề xuất là giữ chữ tới bản sao rồi chèn tại con trỏ (mục 4); hướng này chưa làm.
- Mã đọc là Chromium nhánh main ngày 20/12/2026 (commit `aa748682`, bản 162.0.8229.0). Bản đo là Chrome 159; chỗ khác nhau giữa hai bản chưa kiểm.

## 1. Cơ chế

### 1.1 Lệnh của phím tắt chỉ gửi khi trang trả phím về

Trên macOS, Blink không gán ⌘A, ⌘Z, ⌘⇧Z. Trình duyệt gửi phím cho trang ngay, không chờ trang trả lời phím trước (`InputRouterImpl::SendKeyboardEvent`). Khi trang trả phím về là chưa xử lý, `RenderWidgetHostImpl::OnKeyboardEventAck` đưa phím cho `UnhandledKeyboardEventHandler`, rồi `-[CommandDispatcher redispatchKeyEvent:]` gửi lại sự kiện gốc bằng `[NSApp sendEvent:]`. Mục menu chạy ngay trong lời gọi đó, và `-selectAll:` gửi SelectAll cho trang. Undo và Redo đi cùng đường.

### 1.2 Thứ tự trong trang

Chữ của bộ gõ (`ImeCommitText`), phím và lệnh SelectAll, Undo, Redo đi chung một đường ống mojo; interface của lệnh gắn vào đường ống của phím để giữ thứ tự (`input_handler.mojom`). Ở trang, cả ba vào cùng hàng `MainThreadEventQueue`, và phím không bao giờ bị gộp. Vì vậy trang áp chúng đúng theo thứ tự trình duyệt gửi. Lỗi nằm ở chỗ lệnh chỉ được gửi khi trang trả phím tắt về. `insertText(_:replacementRange:)` có vùng thay gọi `ImeCommitText` ngay, trước cả phím đang xử lý. Mọi chữ bộ gõ chèn trước lúc đó tới trang trước lệnh. Phím của bàn phím U.S. cũng vậy (suy luận, chưa đo).

### 1.3 Bản sao sự kiện ⌘ mà bộ gõ thấy

Chrome gửi cả sự kiện bổ trợ cho trang như một phím (`BaseView -flagsChanged:`). Khi trang trả sự kiện đó về, `CommandDispatcher` gửi lại nó, kể cả loại `NSEventTypeFlagsChanged`. Chrome không đưa sự kiện bổ trợ cho bộ gõ ở bước nào. Bản sao tới bộ gõ trong `-[NSApplication sendEvent:]` của AppKit, trước khi cửa sổ nhận sự kiện (suy luận, chưa kiểm). Trang trả phím theo thứ tự nhận. Lệnh SelectAll gửi trong lần trả phím A, còn bản sao ⌘ nhả gửi trong lần trả ⌘ nhả, sau đó. Khi bản sao ⌘ nhả tới bộ gõ, lệnh đã ở trong hàng của trang. Lý do sự kiện ⌘ nhấn đầu tiên không tới bộ gõ chưa rõ; mã Chromium không có ngoại lệ cho nó.

### 1.4 Vùng chọn sau ⌘A, ⌘Z, ⌘⇧Z

`selectedRange` của Chrome trả từ bộ nhớ đệm của trình duyệt. Trang báo vùng chọn mới sau khi áp SelectAll (`UpdateState::kIsSelectingRange`). Undo và Redo chạy với `UpdateState::kNone`. Khi đó `WebLocalFrameImpl::DidChangeSelection` không báo gì, cho tới khi một sự kiện nhập sau đó đổi vùng chọn. Sau ⌘Z, ⌘⇧Z, câu trả lời của Chrome có thể cũ trong thời gian không giới hạn, chứ không chỉ trong lúc trang bận. Chrome chỉ tự đoán trước vị trí ở `insertText` không có vùng thay và ở `setMarkedText`.

### 1.5 Chữ đánh dấu làm Chrome bỏ ⌘A

Khi ô có chữ đánh dấu, Chrome không gửi phím thật mà gửi phím giả `0xE5` với `skip_if_unhandled`. Phím giả không được gửi lại, nên mục menu không chạy và ⌘A mất. Vì vậy Telex của Apple, bộ gõ dùng chữ đánh dấu, ra "Hôm nay trời đẹpChúc mừng" ở ca ⌘A khi trang bận. Ô đối chứng này không cho biết bộ gõ chèn chữ ngay thì ra gì.

## 2. Log của lượt sai

Ở lượt sai trên bản Debug `a57eddd` (`--busy 900:1000`), bản sao ⌘ nhả tới sau ba chữ "Chu". Phím "c" kế tiếp nhận vùng chọn `0,19`, tức "Hôm nay trời đẹpChu", nên SelectAll đã áp sau ba chữ đó. Phím "c" đi thẳng và gõ đè cả vùng chọn, nên chữ ra "cs mừng". Ở lượt đúng, vùng chọn ở phím đầu sau bản sao là `0,16`, tức SelectAll đã áp trước "C".

## 3. Bản thử đã đo

Bản thử ở nhánh `try/chrome-cmd-copy` tách bản sao theo trạng thái ⌘ trên bàn phím và không hỏi `selectedRange` ở đó. Ở phím đầu sau bản sao, khi vùng chọn kết thúc bằng cả từ đang gõ, nó chèn cả từ cùng phím bằng `insertText` với chính vùng chọn làm vùng thay. Ngày 20/12/2026 (máy M3 Max, Chrome 159, `--busy 900:1000`), bản thử đúng 1/6 lượt, còn bản Debug `a57eddd` đúng 0/3. Cả năm lượt sai của bản thử hỏng thêm từ sau. Sau lần chèn có vùng thay, câu trả lời kế tiếp của Chrome là `0,4` (vùng chữ vừa chèn còn chọn) hay `1,0`, và bước dựng lại từ theo chữ đọc được (D11) đã tin các câu trả lời đó.

## 4. Hướng đề xuất: giữ chữ tới bản sao

Sau một phím tắt có ⌘ mà bộ gõ thấy, ở ô đã gửi bản sao trong lần kích hoạt này, Dấu nhận các phím ký tự nhưng chưa chèn. Khi bản sao ⌘ nhả tới, Dấu chèn chữ của từ đang gõ tại con trỏ (`NSNotFound`) trong một lần `insertText`. Theo mục 1.2, chữ đó tới trang sau SelectAll, Undo hay Redo. Chrome tự đoán trước vị trí cho lần chèn không có vùng thay, và lần chèn đó làm trang báo vùng chọn (mục 1.4). Bản sao không tới trong một hạn ngắn hay phím không phải ký tự tới thì Dấu chèn như thường. Ở trang rảnh, bản sao tới trước phím kế tiếp nên người gõ không thấy chậm. Ở trang bận, trang không vẽ gì cho tới lúc áp xong. Hướng này không theo tên app (D5): Dấu học lối gửi bản sao như học loại ô. Nó thay cho cách viết lại phần đầu từ của D11 ý "Sau phím tắt" ở ô gửi bản sao.

## 5. Cần đo

- Một bản Debug ghi thời điểm của bản sao ⌘ nhả so với lúc Chrome gửi SelectAll, và lý do sự kiện ⌘ nhấn đầu tiên không tới bộ gõ.
- Bàn phím U.S. ở ca ⌘A khi trang bận, để biết chữ gõ thẳng có mất phần đầu như mục 1.2 suy ra không.
