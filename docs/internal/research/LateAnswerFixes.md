# Bốn kịch bản "app trả lời chậm": cơ chế và hướng sửa

Kịch bản A có ở Chrome thật khi trang bận và phím dồn; kịch bản B có ở trình soạn thảo của Cursor 3.30.14 và 3.31.15 (mục "Hiện trạng"). File này giữ cơ chế và hướng sửa ngắn gọn. Cơ chế của `CursorTracker` ở [`docs/internal/Architecture.md`](../Architecture.md) mục "App trả lời chậm"; số đo Cursor ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.4. Người góp mã đọc khi sửa hoặc đo trường hợp app trả lời chậm.

## Hiện trạng (20/12/2026)

- **Kịch bản A: D20 sau ⌫ khi app chậm từ 3 thao tác trở lên** (dạng bộ đệm Chromium). Ở nhịp người, Chrome thật khi trang bận trả lời lần đọc này đúng giờ (mục 4). Dấu dựng lại dạng bộ đệm Chromium tới lần cuối app trả lời đúng lúc, kể cả khi vị trí trùng vị trí theo dõi (mục 1.2). Nếu lần đọc này chỉ được chậm `humanPaceEdits` cộng `editsInBurst` thao tác, Chrome thật khi trang bận, ở 10 ms, có lượt ra "Hocj" ở "Hoc ⌫j": D20 không thêm dấu, nhưng chữ không hỏng (mục 1.1). Ở Chrome thật, các trường `typed_read_*` của log Debug cho thấy lần đọc này chậm 6 và 7 thao tác ở dạng bộ đệm, và Dấu chứng minh được cả hai ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.2; các trường ở [`docs/internal/Architecture.md`](../Architecture.md) mục "Thêm dấu cho từ đã gõ", ý "Log perf").
- **Kịch bản B: ô chỉ giữ từ trước con trỏ** (trình soạn thảo Cursor khi chế độ hỗ trợ trình đọc màn hình của Monaco tắt): Dấu dùng hệ vị trí riêng cho loại ô này (D11, ý "Ô chỉ giữ từ trước con trỏ"; cơ chế và thiết kế ở [`MonacoInput.md`](MonacoInput.md), số đo ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.4). Mục 2 chỉ dẫn tới đó.
- **Kịch bản C: trang bận, app chậm qua chỗ ngắt từ** (mục 3). Nếu hạn mức độ chậm của phép chứng minh về 0 ở mỗi chỗ ngắt từ, Chrome và Safari sai khi trang bận, cả ở nhịp người gõ nhanh. Ở phím thay chữ trong từ, Dấu cho app chậm mọi thao tác kể từ lần cuối nó trả lời đúng lúc (mục 3.3). Ba luật đi kèm mốc đó. Câu trả lời trùng vị trí theo dõi không được coi là đúng lúc khi các thao tác cuối không dời con trỏ (lỗi "được"). Lần đọc của D20 chậm quá phép chứng minh trong loạt phím dồn không neo vị trí theo dõi vào câu trả lời cũ. Vị trí neo đầu tiên là một mốc như câu trả lời đúng lúc (lỗi "mọot" ở đầu văn bản). Số đo Chrome trang bận ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.2. Khi phím gửi cách nhau 1–2 ms, Chrome và VS Code chậm hơn 256 thao tác; trong loạt phím dồn, Dấu coi câu trả lời từ trước mọi thao tác còn nhớ là chữ cũ dù không chứng minh được (mục 3.3). Safari là kịch bản D.
- **Kịch bản D: Safari (WebKit) để phím đi thẳng chờ trong hàng** (mục 5): khi trang chưa nhận kịp phím (phím dồn, trang bận), lần thay của bộ gõ tới trang trước các ký tự đi thẳng còn chờ, nên chữ của các phím đó dời chỗ. Bộ gõ tự chèn mọi ký tự engine để nguyên, ở mọi app (mục 5.3, N3). ⌫ giữ đi thẳng. Với ca ⌫ rồi phím dấu ngay sau khi trang bận, Dấu dùng ngoại lệ chờ ⌫ chưa áp của N3, hạn 20 ms, cho mọi app (mục 5.4). Số đo Safari ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.1.
- **Safari vừa mở đảo thứ tự hai phím đầu** (đo 06/12/2026, mục 5.5): khi hai phím đầu tới bộ gõ cách nhau dưới 1 ms, trang có thể nhận chữ của phím sau trước, "Chieeuf" ra "hCieeuf". Telex của Apple cũng hỏng như vậy. Mã WebKit không đảo thứ tự ở đường mặc định, nên chỗ đảo nằm trước WebKit (IMK, AppKit). Dấu không sửa ca này.
- Cursor không có nhãn "Đề xuất" (D13 (Gạch chân là đường lui cuối cùng)); số đo ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.4.

## 1. Kịch bản A: D20 sau ⌫, app chậm từ 3 thao tác trở lên

### 1.1 Cơ chế

Chuỗi phím `Hoc ⌫` gõ dồn, trang bận, rồi `j`. Lần đọc của D20 ở `InPlaceComposer.addMarks` nhận câu trả lời từ bộ đệm Chromium: vị trí trang báo lần cuối cộng với dấu cách, là chữ chèn tại con trỏ mới nhất mà ⌫ vừa xoá.

- **Chậm 3:** trang mới áp tới "Ho". Bộ đệm ghi "c" rồi dấu cách cùng vào con trỏ của trang, nên chữ trước vị trí trả là "Ho " và vị trí đó trùng `CursorTracker.followed.caret`. Nếu chỉ chứng minh khi vị trí khác `followed.caret`, phép chứng minh không chạy. Chữ đọc được tận cùng là dấu cách nên không có từ, và kết quả là "Hocj".
- **Chậm 4 trở lên:** vị trí lùi sau `followed.caret`. Dấu cách đến sau phím trước 50–60 ms nên `editsInBurst` về 0 ở đó, còn ⌫ thuộc loạt phím dồn. Vì vậy giới hạn `humanPaceEdits` cộng `editsInBurst` chỉ là 3. Trên mô hình trang bận, lần đọc ở "j" chậm 7–18 thao tác; dựng lại đúng số thao tác đó thì mọi phép kiểm khác đều qua (log Debug: `typed_read_reject=limit`, `typed_read_lag` bằng độ chậm). Không chứng minh được thì `addMarks` không gieo từ (mục 3.3), nên kết quả là "Hocj".

Ba giả thuyết khác đã loại trên mô hình. Thứ nhất, thao tác xoá của ⌫ không dựng lại được vì không biết chữ bị xoá: ⌫ xoá dấu cách do bộ gõ chèn, nên chữ đó đã biết. Thứ hai, `editsSinceOnTimeAnswer` chưa có: ở mọi seed hỏng giá trị này là 14–25, không nhỏ hơn độ chậm. Thứ ba, `typedHere` từ chối: phép kiểm này chỉ từ chối khi chữ trước từ không do bộ gõ gõ (test `staleTypedWordReadInBurst`), còn ở chuỗi `edit` thì bộ gõ gõ mọi chữ. Lần đọc hỏng (`readUnavailable`, D20 "Phạm vi") cũng không phải nguyên nhân: mọi lần đọc đều trả chữ.

Ca "Hocj" ở app Claude do cơ chế khác ("một lần đọc hỏng trước đó", `failedReadLimit`).

### 1.2 Hướng đã chọn: dạng bộ đệm Chromium được dựng lại tới mốc đúng lúc

Ở lần đọc của D20 (`InPlaceComposer.answerForRead`, `CursorTracker.prove` với `cacheForm`), phép chứng minh có ba luật:

1. Dạng (b) của phép chứng minh (chữ đọc được kết thúc bằng chữ chèn tại con trỏ mới nhất, như bộ đệm Chromium) được dựng lại tới `editsSinceOnTimeAnswer` (`LatenessBudget.cacheReplayLimit`), qua cả chỗ ngắt từ. Dạng (a) giữ giới hạn `humanPaceEdits` cộng `editsInBurst`. Mọi phép kiểm chặt vẫn áp: khi vượt `humanPaceEdits`, mọi thao tác xoá phải biết chữ nó xoá và `typedHere` phải đạt.
2. Câu trả lời trùng `followed.caret` cũng qua phép chứng minh, chỉ ở dạng (b). Lần đọc này chính là lần đọc vốn có của D20, nên không thêm lời gọi nào.
3. Lần thay sau khi chứng minh được không tính là câu trả lời đúng lúc (`readProvedLate`). Vị trí của lần thay đó là `followed.caret` chứ không phải câu trả lời của app. Nếu tính như vậy thì `editsSinceOnTimeAnswer` về 0 trong khi app vẫn chậm, và lần thay đầu của từ sau sẽ rơi vào chữ trước ("Hêc tie", "nayê Học" trên mô hình).

Đánh giá:

- **Quyết định:** không trái N1–N5 hay D nào. D11 cho phép "số thao tác được chậm có giới hạn". Giới hạn ở đây là số thao tác kể từ lần cuối app trả lời đúng lúc, cũng là giới hạn của phím thay chữ trong từ. D11 cũng đã nói phép chứng minh dùng cho lần đọc của D20. D20 vẫn chỉ đặt dấu khi tin được chữ: Dấu không gieo từ chữ của chính nó khi chữ app trả không khớp.
- **Ràng buộc phải giữ:** khi tự sửa chính tả biến "car" thành "cả" ("carr", D20 "Từ hệ thống vừa sửa"), chữ app trả trùng đúng chữ bộ gõ có ba thao tác trước, ở dạng (a). Vì vậy dạng (a) giữ giới hạn `humanPaceEdits` cộng `editsInBurst`. Chữ do hệ thống sửa không kết thúc bằng chữ bộ gõ vừa chèn tại con trỏ đặt sau một trạng thái cũ của chữ. Chỉ bộ đệm Chromium trả như vậy. Ca ⌘A bộ gõ không thấy rồi gõ lại đúng từ cũ cũng ở dạng (a). Test: `autocorrectNotTakenForLate`, `retypedAfterUnseenSelectAll`, `appTextChangedAtFollowedCaret` và bộ "Từ hệ thống vừa sửa".
- **Còn lại:** lần đọc của D20 chậm quá giới hạn của dạng (a) vẫn ra "Hocj", chữ không hỏng. Ca này chỉ có trên mô hình ảnh chụp kiểu Firefox, chưa gặp ở app thật. Số đo Firefox thật khi trang bận nằm ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.2.

**Tin `typedBeforeCaret` thay cho chữ đọc được (không chọn).** Bỏ qua chữ app trả và dùng chữ Dấu đã gõ. Hướng này trái D20: D20 đọc chữ đang hiển thị. Ý "Từ hệ thống vừa sửa" cũng cần chữ thật. Ví dụ "cat" bị tự sửa thành "cắt", rồi ⌫ s: theo D20 phải tính trên "cắt", nhưng tin `typedBeforeCaret` thì tính trên "cat". Khi vị trí trùng `followed.caret`, chữ cũ của bộ đệm và chữ hệ thống vừa sửa không phân biệt được bằng vị trí.

**Nâng giới hạn cho mọi dạng (không chọn).** Nhận cả dạng (a) làm hỏng ca "carr" và ca ⌘A rồi gõ lại đúng các chữ cũ ở cùng chỗ (comment của `humanPaceEdits`).

## 2. Kịch bản B: ô chỉ giữ từ trước con trỏ

Cơ chế (ô textarea ẩn của Monaco chỉ giữ từ trước con trỏ, Chromium trả lời từ bản sao cập nhật chậm) và cách Dấu xử lý (Dấu tự tính chữ ô giữ từ chữ nó đã gửi, câu trả lời chỉ dùng để kiểm) nằm ở [`MonacoInput.md`](MonacoInput.md) mục 2, 3 và 6.

## 3. Kịch bản C: trang bận, app chậm qua chỗ ngắt từ

Hướng đã chọn ở mục 3.3; còn mở vài ca.

### 3.1 Cơ chế (Chrome)

- Trang bận (`--busy 300:1000`) làm Chrome trả vị trí chậm nhiều thao tác. Phím vẫn tới bộ gõ đều đặn (khoảng 17 ms một phím ở nhịp 10 ms); chỗ ngắt từ đến sau phím trước 50–60 ms.
- Nếu `CursorTracker.rebuild` chỉ cho app chậm tối đa `humanPaceEdits` cộng `editsInBurst` thao tác, hạn mức đó về 0 ở mỗi chỗ ngắt từ, vì `editsInBurst` chỉ đếm các phím đến cách nhau dưới `InPlaceComposer.settleInterval`, trong khi Chrome vẫn chậm.
- Log Debug (trường `read`, `tail`, `edits`, `burst`, `rebuilt`) của Chrome trang bận dưới hạn mức đó cho thấy mọi lần không chứng minh được đều có độ chậm lớn hơn `humanPaceEdits` + `burst` (chậm 10 khi `burst` 3, chậm 6 khi `burst` 0); chữ đọc được vẫn đủ 16 đơn vị và `tail` dài hơn nhiều. Không chứng minh được thì Dấu tin vị trí cũ của app, và chữ bị thay lùi về đó ("bạn gửi" ra "bạửigui").
- Safari khác: cơ chế riêng của WebKit, mục 5.

### 3.2 Các hướng không chọn

Mỗi hướng thử trên mô hình Chrome, VS Code và Firefox và, khi mô hình đạt, trên Chrome thật.

| Hướng | Kết quả |
|---|---|
| Bỏ `editsInBurst`, cho thử mọi thao tác đã ghi | Hỏng ba ca thật: ⌘A bộ gõ không thấy rồi gõ lại, log Cursor, tự sửa chính tả của hệ thống làm từ ngắn đi rồi D20. Ca ⌘A nay reset khi ⌘ nhả ra (D11, ý "Sau phím tắt"), nên chỉ còn hai ca sau là ràng buộc; hướng này chưa đo lại. |
| Đếm thao tác kể từ lần cuối app trả lời đúng lúc, cho mọi phím | Hỏng ca tự sửa chính tả ("carr", hệ thống sửa thành "cả", ⌫ r) |
| `editsInBurst` không về 0 ở quãng nghỉ khi lần trả lời gần nhất của app đang chậm | Mô hình độ chậm vật lý (mỗi phím chậm thêm tối đa một thao tác) vẫn hỏng, vì app có thể đúng lúc ở lần hỏi gần nhất rồi chậm dần qua các phím đi thẳng |

Điều rút ra: thời gian giữa hai phím đang làm hai việc. Việc thứ nhất là chặn các ca app đổi chữ (nhờ quãng nghỉ của người), việc thứ hai là giới hạn độ chậm chấp nhận được. Hướng đã chọn (mục 3.3) tách hai việc đó cho phím thay chữ trong từ.

### 3.3 Hướng đã chọn: mốc "app trả lời đúng lúc"

- Hai ca mơ hồ cho thấy chữ không đủ để phân biệt: sau ⌘A rồi gõ lại đúng mấy chữ cũ hay sau khi hệ thống sửa "car" thành "cả", chữ app đang có trùng một trạng thái cũ của chính bộ gõ. Cái phân biệt được là lần cuối app trả lời đúng `followed.caret`: lúc đó app đã có mọi thao tác, nên sau đó nó không thể thiếu xa hơn mốc ấy.
- `CursorTracker.LatenessBudget.editsSinceOnTimeAnswer` đếm số thao tác kể từ mốc đó. Ở phím thay chữ trong từ, `rebuild` cho thử tới số đó (nếu lớn hơn `humanPaceEdits` cộng `editsInBurst`), ở mọi nhịp. Phép kiểm từ đã hết hợp lệ giữ hạn mức `humanPaceEdits` cộng `editsInBurst`, lần đọc của D20 cũng giữ nó cho dạng (a), vì sau chỗ ngắt từ, ca "car" thành "cả" và ca app chậm ba thao tác để lại cùng một chữ ở cùng vị trí. Dạng (b) của lần đọc D20 được dựng lại tới mốc này (mục 1.2). Không chờ, không thêm lời gọi vào app.
- Mốc này không làm chậm phím có thay chữ: p99 khoảng 2 ms ở Chrome trang bận (máy M3 Max, chuỗi `edit`).
- Mốc này có ba luật đi kèm, mỗi luật chặn một ca đã gặp ở Chrome thật khi trang bận. Số đo ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.2.
  - **Câu trả lời trùng `followed.caret` chưa chắc là đúng lúc.** Phép thay không dời con trỏ (dấu trên một chữ, "u" thành "ư") cho cùng một vị trí dù app đã áp nó hay chưa. Bộ đệm Chromium cũng trả vị trí trang báo cộng chữ chèn tại con trỏ mới nhất, nên chữ đó cũng có thể còn thiếu. Vì vậy `answeredOnTime` để `editsSinceOnTimeAnswer` bằng số thao tác cuối mà câu trả lời đó không phân biệt được: các phép thay không dời con trỏ, cộng tối đa một chữ chèn tại con trỏ theo dạng bộ đệm Chromium. Nếu mọi câu trả lời trùng `followed.caret` đặt `editsSinceOnTimeAnswer` về 0, thì ở "dduwowjc", câu trả lời ở "o" chậm một thao tác (thiếu "ư") được coi là đúng lúc, rồi ở "j" app chậm ba thao tác mà `rebuild` chỉ cho dựng lại hai, và chữ ra "đụơc". Trên mô hình, với luật này mọi chuỗi độ chậm từ 0 tới 3 của "dduwowjc" (mỗi phím chậm thêm tối đa một thao tác, hai dạng bộ đệm, nhịp 17 và 60 ms) đều ra "được"; không có luật này, 533 và 1 573 chuỗi sai ở hai dạng.
  - **Lần đọc của D20 chậm quá phép chứng minh không neo vị trí.** Ở Chrome trang bận 10 ms, lần đọc của D20 ở "j" sau "Hoc ⌫" có thể trả vị trí sau "Ho", chậm hơn mức `rebuild` dựng lại được. Nếu `addMarks` neo `followed.caret` vào vị trí cũ đó, `typedBeforeCaret` bắt đầu lại và lần thay đầu của từ sau không chứng minh được app chậm, rồi thay vào chữ "o" của "Hoc" ("Hếcj tieng"). Vì vậy khi câu trả lời lùi sau `followed.caret`, phép chứng minh không qua và phím thuộc loạt phím dồn, `addMarks` giữ `followed.caret` và không gieo từ (D11, bất biến "vị trí có thể là vị trí cũ thì không ghi đè"; D20 "nếu không tin được chữ đó"). Phím bắt đầu từ mới, nên chữ ra "Hocj tiếng": D20 không áp ở lần đó nhưng chữ không hỏng. Sau một quãng nghỉ, Dấu vẫn neo vào câu trả lời, vì người dùng có thể đã bấm chuột mà IMK không báo.
  - **Vị trí neo đầu tiên là một mốc.** Ở Chrome thật, nhịp người gõ nhanh, trang bị chặn sau "Sáng nay ", nên ở "o" thứ hai của "mojot" app chậm 3 thao tác. Từ đầu văn bản app chưa trả lời đúng lúc lần nào, nên nếu không có luật này, `editsSinceOnTimeAnswer` chưa có, giới hạn chỉ là `humanPaceEdits` + `editsInBurst` = 2 và chữ ra "mọot". Khi `CursorTracker.anchor` nhận một vị trí mới (lần đọc của D20 hay phép kiểm từ đã hết hợp lệ khi chưa có `followed.caret`), `editsSinceOnTimeAnswer` bắt đầu từ 0: app vừa cho biết vị trí đó và chưa có thao tác nào của bộ gõ sau nó, như một câu trả lời đúng lúc. Phép dựng lại vượt `humanPaceEdits` vẫn phải qua `typedHere` và phải biết chữ bị xoá. Trên mô hình trang bận khắc nghiệt, với cả ba luật 22 trên 96 seed hỏng, so với 62 khi không có luật nào và 38 khi chỉ có hai luật đầu; không seed nào đúng khi không có luật bị hỏng khi có luật.
- **Trong loạt phím dồn, câu trả lời từ trước mọi thao tác Dấu còn nhớ là chữ cũ.** Khi phím gửi bằng CGEvent cách nhau 1–2 ms, Chrome và VS Code trả cùng một vị trí cũ gần đầu văn bản suốt loạt phím. Phép chứng minh chỉ qua tới khi app chậm hơn `FollowedText.editLimit` thao tác; không có luật này, sau đó Dấu tin vị trí cũ và thay gần đầu văn bản ("Sáng" ra "éáng"). Trong loạt phím dồn, câu trả lời không chứng minh được vẫn thay ở `followed.caret`, ở đầu từ lẫn giữa từ, khi nó nằm trước mọi chỗ các thao tác còn nhớ chạm tới và đã có thao tác bị bỏ vì vượt `editLimit` (kind `late_burst`), trừ khi chữ trước câu trả lời kết thúc bằng trọn từ đang gõ. Câu trả lời và chữ trùng lần vừa chứng minh chậm thì không chứng minh lại (kind `late_same`). Cơ chế ở [`docs/internal/Architecture.md`](../Architecture.md) mục "App trả lời chậm"; số đo ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.2, 5.3 và 5.5.
  - Dạng rộng hơn (không chọn), mọi câu trả lời lùi sau `followed.caret` mà không chứng minh được, làm Chrome và VS Code đúng ở 5, 2 và 1 ms nhưng làm Terminal sai gấp đôi số từ ở 2 ms (02/12/2026, máy M1 Pro, chuỗi `std`: 26 và 26 từ, so với 13 và 13 của bản Release khi đó). Ở Terminal, câu trả lời lùi sau vị trí theo dõi 4–40 thao tác, lịch sử còn đủ mà chữ đọc được không khớp các thao tác, tức chữ của app trái với điều Dấu đã gửi (mục 6.8 của [`docs/internal/Compatibility.md`](../Compatibility.md)). Vì vậy luật chỉ áp khi lịch sử không còn với tới câu trả lời.
  - Dạng `late_guess` không giới hạn (không chọn): khi `keyInBurst`, Dấu tin vị trí nó theo dõi ở lần thay đầu của từ, dù app chậm bao nhiêu. Ở Chrome trang bận 5–20 ms, hướng này giảm tổng khoảng cách chỉnh sửa từ 176 xuống 129 (18 ô) và trang rảnh vẫn đúng 27/27. Hướng này không chọn vì trên mô hình, khi app tự xoá ô nhập giữa loạt phím, Dấu thay ra ngoài chữ của app (test `noResyncWhenFast`). Luật đã chọn không áp ở ca đó, vì lịch sử còn với tới câu trả lời.
- Còn lại: mô hình trang bận khắc nghiệt hơn ô đo thật (chậm ngay từ đầu văn bản, trước mọi mốc). Với bộ đệm Chromium, mọi seed của mô hình đó đều đúng. Với mô hình ảnh chụp, 10 trên 48 seed ra "Hocj" ở "Hoc ⌫j" khi lần đọc của D20 chậm quá giới hạn của dạng (a) (mục 1.2), không hỏng chữ. Không app thật nào cho thấy ca này. Lỗi riêng của Safari ở mục 5.

### 3.4 Cách dựng lại

- Test: `LateAnswerTests` và `LateBackspaceMarkTests` chạy lại các câu trả lời đã ghi trong log của Chrome trang bận ("được", "mọot", "Hếcj tieng", lần đọc của D20 chậm 6 và 7 thao tác). `LateBurstTests` chạy câu `edit` với câu trả lời cũ gần đầu văn bản suốt loạt phím, như Chrome và VS Code ở 1 ms.
- Chạy thật: `scripts/selftest/typing/run.sh --busy 300:1000 --delay 10 --keys "$(scripts/selftest/load/run.sh --text edit --print keys)" --expect "$(scripts/selftest/load/run.sh --text edit --print expect)" --out <dir> --apps chrome`, bản Debug; dòng `replace` trong `<dir>/chrome.perf.log` có các con số của phép chứng minh, còn dòng `key` của phím có lần đọc D20 có các trường `typed_read_*`. Nhịp người: `--delay 40 --jitter 20 --word-pause 150`.

## 4. Số đo ngoài đời

- Chrome, trang bận (`scripts/selftest/load/run.sh --apps chrome --loads busy --text edit --runs 3`), 100 ± 30 ms một phím, bản Debug của mã ngày 17/11/2026, máy M1: thay tại chỗ đúng 3/3. Ở "Hoc ⌫j", lần đọc của D20 có vị trí app trả bằng vị trí Dấu theo dõi ở cả 3 lượt (không chậm thao tác nào) và D20 ra "Học". Gạch chân ra "Hocj" 3/3: gạch chân không thêm dấu được cho từ đã chốt ([`docs/internal/Compatibility.md`](../Compatibility.md) mục 6.8).
- Kiểm hồi quy cho mục 1.2: chạy lại lệnh trên với `--runs 1`, lệnh chạy thật ở mục 3.4 (10 ms, trang bận) và `scripts/selftest/typing/run.sh --delay 5 --apps vscodefile`.

## 5. Kịch bản D: Safari (WebKit) để phím đi thẳng chờ trong hàng

Nếu bộ gõ để ký tự đi thẳng, Safari 27.2 sai cả khi trang rảnh lúc gửi cả chuỗi `std` một lần (3/3, 18/11/2026, máy M1 Pro). Số đo của cách đang dùng ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.1.

### 5.1 Cơ chế

Đọc trong mã WebKit (nhánh main, 22/11/2026, `WebViewImpl::keyDown/keyUp` và `WebPageProxy::handleKeyboardEvent`; chưa biết Safari 27.2 khác tới đâu):

- Mọi sự kiện phím (nhấn và nhả, bộ gõ đã xử lý hay chưa) đều vào `keyEventQueue` của tiến trình giao diện. Hàng này gửi trang mỗi lần một sự kiện, sự kiện sau chỉ gửi khi trang đã xử lý xong sự kiện trước (`keyEventHandlingCompleted`). Chỉ phím mà bộ gõ trả NO mới mang chữ tới trang.
- `insertText` của bộ gõ (`insertTextAsync`), `selectedRange` (`getSelectedRangeAsync`) và lần đọc chữ (`attributedSubstringForCharacterRangeAsync`) gửi tới trang ngay, không qua hàng đó. Trang trả vị trí và chữ của chính nó lúc nhận tin, không từ bộ đệm.
- Trang áp `replacementRange` lên chữ nó đang có lúc nhận tin, không có số phiên bản để nhận ra lời gọi cũ (`WebPage::insertTextAsync`).
- Cờ `InputMethodUsesCorrectKeyEventOrder` (gửi lời gọi của bộ gõ kèm sự kiện phím, giữ thứ tự) có trong mã nhưng tắt mặc định (`status: unstable`).

Nên khi bộ gõ để một ký tự đi thẳng, ký tự đó chờ trong hàng khi trang chưa nhận kịp, còn lời gọi sau của bộ gõ tới trang trước nó. Phép chứng minh app chậm của D11 coi app áp mọi thứ theo thứ tự (đúng với Chromium và Firefox theo mã nguồn của chúng, [`docs/internal/Architecture.md`](../Architecture.md) mục "App trả lời chậm"); ở Safari nó vẫn qua, Dấu thay ở vị trí theo dõi, nhưng vùng thay tới trang khi các ký tự đi thẳng chưa có ở đó. Các ký tự ấy rơi ra sau chữ vừa thay; mỗi lần thay sau đặt con trỏ ở cuối vùng thay, trước chúng, nên chúng bị đẩy dần về cuối văn bản.

### 5.2 Khác Chrome ở đâu

Chrome khi trang bận trả vị trí cũ nhưng áp phím và lời gọi của bộ gõ theo đúng thứ tự, nên thay ở vị trí theo dõi là đúng (mục 3). Ở Safari cùng hành động đó sai khi còn ký tự đi thẳng. Từ một câu trả lời, bộ gõ không biết phần nào trong các thao tác app chưa áp là phím đi thẳng còn chờ trong hàng của WebKit, phần nào đã tới trang.

### 5.3 Hướng đã chọn: bộ gõ tự chèn ký tự, cho mọi app

Luật ghi ở [`docs/Decisions.md`](../../Decisions.md) N3 (ý 2 và đoạn "Vì sao Dấu tự chèn ký tự"). Ký tự mà engine để nguyên (chữ, số, dấu câu, dấu cách, phím không kèm ⌘, ⌃, ⌥) do bộ gõ chèn bằng `insertText` tại con trỏ (NSNotFound), như phím chỉ thêm chữ ở cuối từ. Mọi thao tác chữ đi cùng một đường, theo thứ tự. `selectedRange` trả vị trí đã có mọi lời gọi trước nó. Ở chế độ gạch chân, ký tự chốt chữ đi cùng chữ chốt trong một `insertText`. Áp cho mọi app, không theo bundle ID, vì Dấu không xử lý riêng theo app.

Cái giá: thêm một `insertText` cho mỗi ký tự đó. N3 vẫn tối đa một lần cho mỗi phím; bảng "phím nào gọi gì" ở [`docs/internal/Architecture.md`](../Architecture.md) ghi đường này. Trang web nhận ký tự đó như phím bộ gõ đã xử lý. Theo mã WebKit, `keydown` có `keyCode` 229, `key` vẫn là chữ thật, không có `keypress` và chữ tới trước `keydown`, nên `preventDefault` ở `keydown` không chặn được chữ. Chưa đo trên trang thật.

Các hướng khác không chọn:

| Hướng | Cách làm | Vì sao không chọn |
|---|---|---|
| Tự chèn chỉ ở Safari theo bundle ID | Như hướng đã chọn nhưng chỉ khi nhận ra Safari. | Đúng ở các ô đã đo, nhưng phải nhận ra app theo bundle ID (app khác nhúng WKWebView như Mail không có cách) và tạo một ngoại lệ theo app, trong khi Dấu không xử lý riêng theo app. |
| Không thay ở vị trí theo dõi trong Safari khi app chậm từ hai phím đi thẳng trở lên | Coi như không chứng minh được (lệch, D11): reset, phím tự bắt đầu từ mới. | Chữ không bị xáo, nhưng từ đó mất dấu ("viết" ra chữ không dấu hay dở dang). Thêm một ngoại lệ theo app vào D11. |
| Chờ Safari bắt kịp | Hỏi lại `selectedRange` tới khi bằng vị trí theo dõi, có giới hạn thời gian. | Thêm lời gọi (trái N3), bộ gõ đứng chờ trong lúc trang bị chặn (tới 300 ms trong ô đo), là cách vá vòng có hẹn giờ. |
| Giữ nguyên | Chỉ xảy ra khi trang Safari không nhận kịp phím; người dùng gặp lỗi tự bật gạch chân (D13). | Safari trang bận ở nhịp người gõ nhanh sai 3/3 lượt, mỗi lượt một từ (đo 18/11/2026). |

### 5.4 ⌫

⌫ giữ đi thẳng (D32: lệnh xoá của chính app bỏ chữ cuối) ở mọi app. Lý do: Chromium tự chạy lệnh xoá cho ⌫ dù bộ gõ đã nhận phím, kể cả khi `insertText` có vùng thay (gửi ngay, không phải "chữ chờ chèn"), còn Safari thì không; nên tự xoá cho mọi app sẽ xoá hai lần ở Chromium.

Vì ⌫ đi thẳng, khi trang Safari bận nó có thể chờ trong hàng và bị lời gọi kế vượt. Nếu không chờ, phím dấu ngay sau ⌫ không được thêm cho từ trước ("Hoc ⌫j" ra "Hocj", "khoong⌫g" ra "khôngg kó"): lúc j đọc chữ cho D20, Safari trả vị trí hơn vị trí Dấu theo dõi 1 (⌫ chưa áp), rồi lần đọc không cho chữ dùng được, nên j bắt đầu từ mới. Chữ không bị xáo nhưng D20 không áp: đây là lỗi của Dấu (Telex của Apple không có D20 nên không dùng để so).

**Hướng đã chọn: chờ ⌫ chưa áp, cho mọi app** (N3, ý "Ngoại lệ sau ⌫ chưa áp"; lý do ở [`docs/Decisions.md`](../../Decisions.md) N3 đoạn "Vì sao ngoại lệ sau ⌫ chưa áp"). Khi `selectedRange` đầu tiên sau ⌫ trả đúng vị trí Dấu theo dõi cộng số đơn vị ⌫ xoá, Dấu hỏi lại tới khi app áp ⌫ hoặc hết hạn 20 ms, trong khoảng xét 0,3 s sau ⌫. Đo 22/11/2026 (máy M3 Max, [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.1, đoạn "Trang bận và ⌫"): ở Safari ⌫ áp trong khoảng 3 ms và trang bận đúng 3/3 ở hai ô; ở Chrome câu trả lời không đổi trong lúc chờ nên mỗi lần chờ hết hạn sau 21–22 ms và chữ không đổi. Mô hình WebKit đầy đủ trang bận và phím dồn: 0/40 sai.

Các cách khác không chọn:

- Dấu tự xoá ⌫ ở mọi app: ứng dụng Chromium vẫn chạy lệnh xoá của nó sau `insertText` có vùng thay, nên xoá hai lần. Vùng thay gửi trang ngay, nên không phải "chữ chờ chèn" khiến Chromium bỏ phím gốc.
- Dấu tự xoá ⌫ chỉ ở Safari: cần nhận ra app, trái N3 (không có ngoại lệ theo app). Bản thử của hướng này cũng cho thấy Safari bỏ qua `insertText` với chuỗi rỗng ("không" ⌫ g ra "khôngg" 4/4 lượt), nên thao tác xoá phải thay hai ký tự cuối bằng ký tự đầu.
- Coi lần đọc của D20 thấy ⌫ chưa áp là app chậm và thay ở vị trí Dấu theo dõi: ở Chromium, ⌫ áp trước lần thay nên đúng; ở WebKit, ⌫ đang chờ được áp sau lần thay, xoá ký tự cuối của vùng vừa thay ("Họ "). Hai app cần hai vùng thay khác nhau cho cùng một câu trả lời.
- Chờ ⌫ với hạn 0,3 s: mọi lần chờ ở Chrome hết hạn sau 402–414 ms và các phím dồn lại sau lúc đứng làm sai chữ ở từ khác, nên hạn là 20 ms (D42).

### 5.5 Safari vừa mở đảo thứ tự hai phím đầu

**Kết luận:** khi Safari vừa mở, hai phím đầu có thể bị giữ lại rồi tới bộ gõ gần như cùng lúc. Khi đó trang có thể nhận chữ của phím sau trước chữ của phím trước, nên "Chieeuf" ra "hCieeuf". Telex của Apple cũng hỏng như vậy trong cùng điều kiện, nên lỗi không nằm ở Dấu. Dấu không sửa ca này. Số đo ở [`docs/internal/Compatibility.md`](../Compatibility.md) mục 5.1.

**Điều kiện đo được.** Ở mọi lượt hỏng, hai phím đầu tới bộ gõ cách nhau dưới 1 ms theo mốc giờ của `NSEvent` (0,12–0,95 ms), dù bên gửi cách nhau 50 ms. Ở mọi lượt đạt, khoảng cách đó từ 5 ms trở lên. Khi Safari đã chạy sẵn, phím dồn dưới 1 ms không đảo thứ tự, kể cả khi phím trước có hỏi `selectedRange`. Một lần kích hoạt lại sát phím đầu không phải điều kiện cần, vì có lượt hỏng mà lần kích hoạt cuối cách phím đầu 1,26 s.

**Chữ tới trang ngược thứ tự, không phải trang dời con trỏ.** Trang của `scripts/research/safari-first-keys/run.sh` ghi `beforeinput`, `input`, `keydown` và `selectionchange` của ô. Ở các lượt hỏng, trang nhận `beforeinput` của "h" trước, con trỏ tới 1, rồi mới nhận "C", con trỏ tới 2. Dấu đã gọi `insertText("C")` rồi mới gọi `insertText("h")`. Mọi `keydown` có `keyCode` 229 và không có `keypress`, tức Safari chạy đường mặc định của WebKit.

**Mã WebKit không đảo thứ tự ở đường mặc định.** Mã đọc là nhánh main ngày 06/12/2026 (commit `0e5ccd1`). Chưa biết bản trong Safari 27.2 khác main tới đâu. `WebViewImpl::interpretKeyEvent` gửi phím cho bộ gõ bằng `handleEventByInputMethod:completionHandler:` (bất đồng bộ). `WebViewImpl::insertText` gửi chữ của bộ gõ tới trang ngay bằng `insertTextAsync` khi hàng `m_collectedKeypressCommands` rỗng, và hàng này chỉ có phần tử khi cờ `InputMethodUsesCorrectKeyEventOrder` bật. Cờ này có `defaultValue: false`. `WebPage::insertTextAsync` chèn ngay tại vùng chọn hiện có. Vì vậy trang áp các lời gọi theo đúng thứ tự chúng tới luồng chính của Safari. Chỗ đảo thứ tự nằm trước WebKit, ở cách IMK và AppKit đưa lời gọi của bộ gõ tới Safari. Phần đó không có mã nguồn để đọc.

**Hệ quả cho bộ gõ.** Một `selectedRange` gọi ở phím sau có thể thấy chữ của phím trước chưa tới trang, nhưng hỏi thêm ở mỗi phím chỉ chèn chữ trái N3 (Ít lời gọi vào ứng dụng đích). Ca này chỉ có ở hai phím đầu của một Safari vừa mở, và Telex của Apple cũng gặp, nên Dấu không thêm lời gọi đó.
