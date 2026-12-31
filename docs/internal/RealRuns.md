---
paths:
  - "scripts/selftest/**"
  - "scripts/research/**"
  - "scripts/dev/**"
  - "scripts/design/**"
  - "scripts/release/**"
  - "build/**"
  - "Apps/DauInputMethod/**"
  - "Packages/DauInputMethodCore/**"
---
# Chạy thật, đo và chẩn đoán

Trang này là quy trình cho agent và người góp mã khi chạy thật (script, app, bộ gõ đã cài), khi đo và khi chẩn đoán lỗi. Ai được chạy lần chạy chiếm màn hình ghi ở [`CLAUDE.md`](../../CLAUDE.md) gốc, mục "Điều phối". Luật đo độ đúng khi gõ nằm ở [`scripts/CLAUDE.md`](../../scripts/CLAUDE.md).

## Nhìn app trước khi viết mã

Áp cho lỗi phụ thuộc vào cách app trả lời bộ gõ (tầng L2 trong [CONTRIBUTING.md](../../CONTRIBUTING.md) mục "Chọn test theo thay đổi"). Bản sửa cho lỗi loại này có hai lượt gõ thật:

1. **Lượt đầu, trước dòng mã đầu tiên.** Lượt này ngắn, chạy trên bản Debug của mã hiện tại, gõ đúng ca lỗi và một ca đối chứng. Nó cho biết lỗi có thật, app trả lời gì và người gõ gặp lỗi ở nhịp nào. Agent xin máy ngay khi đã có kịch bản gõ, không viết bản sửa trong lúc chờ. Lỗi chỉ hiện khi trang bị dừng nhân tạo hay phím bị dồn thì xếp mức theo D13 (Gạch chân là đường lui cuối cùng) ý "Mức của lỗi gõ" trước, rồi mới quyết định có sửa hay không.
2. **Lượt sau, khi bản sửa đã qua mọi bước kiểm offline.** Lượt này gộp mọi ô cần đo và chạy trên bản Release của nhánh thử.

Test đơn vị tái hiện được lỗi từ trạng thái của chính Dấu thì thay cho lượt đầu. Mô phỏng câu trả lời của app thì không: lỗi chỉ thấy trên ô giả là **nghi ngờ** (mục "Tính offline trước").

## Trước lần chạy

- Trước lượt kiểm bản sửa, build và kiểm offline xong. Máy bận thì vẫn chạy và ghi điều kiện cạnh số đo.
- Ghi bản đang đo bằng `scripts/dev/dau-version.sh`; bản đã cài phải chứa thay đổi đang kiểm.
- Ghi cách gõ trước và sau mỗi lượt (`typing_method`, `typing_method_mtime` trong `scripts/selftest/typing/typing-common.sh`); kết quả tách theo cách gõ.
- `caffeinate -d -i` chạy nền suốt việc. Máy khoá thì dừng và nhờ người bảo trì mở.
- Script không mở cửa sổ ở chỗ người đang dùng máy không thấy.
- Tài liệu thử bắt đầu trống, nên màn hình chỉ có câu vừa gõ. Ô đối chứng dùng lại kết quả cũ khi trùng mọi điều kiện ở [CONTRIBUTING.md](../../CONTRIBUTING.md), đoạn "Đáp án và bản gốc".

## Dọn sau mỗi lần chạy

Kể cả khi dừng giữa chừng: thoát app bình thường (không Force Quit), đóng tab và server localhost, trả clipboard, xoá file tạm không phải bằng chứng, rồi báo đã dọn gì.

- App lượt chạy mở thì thoát; app đã chạy sẵn thì giữ chạy, chỉ đóng cửa sổ hay tab lượt chạy mở; app đang ở trước lúc bắt đầu thì đưa lại lên trước. `scripts/selftest/typing/run.sh` tự làm việc này (`typing/app-state.sh`). Lần chạy không qua script đó thì ghi danh sách app đang chạy trước khi bắt đầu và dọn theo danh sách đó.
- Bằng chứng (log, chữ đọc lại, ảnh chụp trong `build/`) giữ lại; chỉ xoá khi người bảo trì yêu cầu. Báo cáo nêu đường dẫn thư mục bằng chứng.
- Khoá `defaults` có chữ `Dau` trả về giá trị đã ghi trước lần chạy; `DauPerfLog` có sẵn từ trước là của người bảo trì.
- Đổi bản cài chỉ bằng `scripts/dev/install-app.sh`, và chỉ khi lượt chạy cần bản khác hoặc người bảo trì yêu cầu. Phát triển và chẩn đoán dùng bản Debug (`--debug`). Bản Release dùng cho lượt chốt một bản sửa (mục "Nhánh thử"), lượt đo độ đúng trước phát hành và `/dogfood`. Chạy xong thì giữ nguyên bản đang cài, rồi báo đó là bản nào và của commit nào. Chỉ báo bộ gõ chạy lại bình thường khi đã gõ được trong một app mở từ trước lúc cài. Không xoá worktree `.claude/worktrees/release`.

## Nhánh thử

Khi tầng test là gõ thật, bản sửa commit trên nhánh thử (`git switch -c try/<tên>`). Lượt chốt gõ bằng bản Release của nhánh (`scripts/dev/install-app.sh --ref try/<tên>`). Đạt thì đưa `main` tới commit đó bằng fast-forward; sai thì chẩn đoán bằng bản Debug và sửa tiếp trên nhánh thử, `main` không nhận bản hỏng rồi revert.

Commit `fix` chạm mã nguồn của bộ gõ (`Apps/DauInputMethod/Sources`, `Packages/DauInputMethodCore/Sources`) chỉ vào `main` khi có dòng `Typed:` trong thân commit. `scripts/check-typed-fix/check.sh` kiểm điều đó ở hai hook: `commit-msg` khi commit thẳng lên `main`, `pre-push` khi đẩy lên `main`. Có ba cách viết:

- `Typed: Zed 1.33.0, 3 of 3 right`: app, phiên bản và số lượt đúng trên tổng số lượt, trong chính commit sửa.
- `Typed: 15ef1f00 Grok Build 3.35.11, 9 of 9 right`: cùng nội dung, trong một commit sau đó, thường là commit ghi số đo. Cách này dùng khi mã của commit sửa đã nằm trong danh mục đột biến.
- `Typed: not needed, <lý do>`: kết quả của bản sửa không phụ thuộc cách app trả lời, như lỗi mà test đơn vị tái hiện được từ trạng thái của chính Dấu.

## Tính offline trước

- Câu hỏi trả lời được bằng test đơn vị hay số đã có thì không chạy app thật. Kiểm một bản sửa từ rẻ tới đắt: `scripts/dev/check.sh`, rồi một lần chạy thật gộp mọi ô cần đo. Một chuỗi phím ra chữ gì thì hỏi `scripts/check-typing-change/check.sh --keys`, không dựng chương trình thử riêng; cách gõ mà bộ chuỗi phím chưa có thì thêm vào `TypingChangeTests.swift`, để lần sau dùng lại được.
- Test đơn vị kiểm logic của Dấu từ trạng thái của Dấu. Ô giả chỉ làm một trong hai việc: trả lời ngay theo chữ đang có, hoặc phát lại câu trả lời đã ghi trong log của app thật, kèm chỗ dẫn tới lượt đo đó. Không dựng mô hình bên trong của app (bộ đệm trình duyệt, hàng phím, độ trễ của trang), kể cả trong bản thử tạm ở thư mục nháp: mô hình lệch khi app đổi bản mà không test nào báo. Hành vi của app đọc từ mã nguồn và tài liệu của app, rồi đo trên app thật.
- Kết quả trên ô giả nói về logic của Dấu, không nói về app. Lỗi phụ thuộc cách app trả lời mà chỉ thấy trên ô giả là **nghi ngờ**: ca đó vào lượt gõ thật kế tiếp, gõ đúng thì bỏ. Trong lúc chờ, nó là một dòng mang nhãn "nghi ngờ, chưa đo" ở [`Progress.md`](Progress.md) mục "Việc mở"; chi tiết, nếu có, nằm ở tài liệu nghiên cứu mà dòng đó dẫn tới. Nghi ngờ không làm bằng chứng trong commit và không phải lý do để viết mã, trừ lỗi hiếm đủ điều kiện ở mục "Tái hiện trên mã mới nhất". Lỗi của chính Dấu (sập, mất chữ hay sai chữ khi ô trả lời ngay và đúng) thì sửa ngay, không cần chờ gõ thật.
- Lỗi chỉ lộ ra khi chạy thật mà test đơn vị bắt được thì thêm test đó trong lượt sửa.
- Test có sẵn chạy bằng lệnh ghi ở đầu file của nó. Chương trình thử tự viết mà gõ nhiều chuỗi phím thì dựng ở bản Release ngay từ lượt đầu (`swift test -c release -Xswiftc -enable-testing`).
- Khẳng định về hiệu năng phải có số đo (os_signpost, Instruments, test hiệu năng).

## Bản thử không phải kết luận

Bản thử (bundle đổi ID, app thử) phải tái hiện một hành vi đã biết của Dấu trước khi tin kết quả; quan sát trên bản thử ghi riêng một mục có nhãn. Đọc trạng thái ở chỗ người dùng nhìn thấy, không chỉ qua TIS.

## Tái hiện trên mã mới nhất

- Lỗi lấy từ tài liệu hay lượt đo cũ thì chạy lại ô đó với mã và app hiện tại trước khi sửa; test đơn vị tái hiện được thì thay cho lần chạy lại.
- Chạy lại không gặp thì ghi "chưa tái hiện sau N lượt". Lỗi gặp 1 lần trong k lượt cần khoảng 3k lượt sạch mới nói được là đã hết (độ tin 95%).
- Lỗi hiếm chưa tái hiện vẫn sửa được khi: cơ chế đã đọc ra từ mã nguồn hay tài liệu của app, có test đơn vị dựng đúng trạng thái đó, và bản Debug ghi một trường log khi đường sửa chạy.

## Bằng chứng

- Ô sai: đọc `<app>.digest.txt` trước (chữ lệch từ đâu, các phím quanh đó, bộ gõ đã xoá và chèn gì), rồi mới tới `<app>.perf.log`.
- Kết luận về một lần chạy dựa trên đầu ra còn đọc được. Log rỗng hay đọc lại hỏng thì ghi "không đo được" kèm lý do.
- Câu phủ định ("không có lỗi") cần đếm trên toàn bộ đầu ra (`grep -c` cả file), không trên đầu ra đã cắt.
- Dòng `==> ok` không thay cho việc đọc khối `--- tóm tắt`.
- Chỉ ghi là lỗi hay giới hạn những gì đã thấy ở app thật.

## Chẩn đoán

Trước khi bắt đầu, và mỗi khi phạm vi nở ra, nêu ai gặp lỗi và gặp thường tới đâu khi gõ bình thường; lỗi người dùng báo đi trước. Lỗi xuất hiện ngay sau một thay đổi của Dấu (mã, script, bước dọn) thì nghi thay đổi đó trước, rồi mới tới app.

Nêu hai, ba giả thuyết và mỗi giả thuyết dự đoán gì cho từng quan sát; bước tiếp là bước rẻ nhất loại được một giả thuyết, bắt đầu từ mã nguồn và tài liệu của app. Chạy thẳng ô phân biệt được các giả thuyết, kèm đối chứng, thay vì cả ma trận. Chạy lại một bước đã hỏng chỉ khi đã đổi thứ giúp phân biệt giả thuyết (bản sửa, log, điều kiện đối chứng). Lỗi chập chờn cần ít nhất ba lượt có đối chứng; không đổ cho người đang dùng máy.

## Gốc trước, sửa sau

Không sửa một lỗi khi chưa biết cơ chế gốc: ở lỗi gõ là app đưa cho bộ gõ chữ gì, theo hệ vị trí nào, đổi khi nào và vì sao. Trước khi viết bản sửa, nêu hai thiết kế, trong đó một thiết kế làm cho bản sửa không còn cần, rồi so bằng một phép đo nhỏ. Lỗi do một luật của Dấu chạy nhầm thì trước hết đếm trong log các lượt gõ thật, theo từng loại ô, xem luật đó đã có lần nào chạy đúng ở loại ô đang sai chưa. Chưa có lần nào thì luật không áp ở cả loại ô đó, thay vì sửa một dạng của nó. Luật mới nói được bằng một câu là chạy khi nào; ca còn ngờ thì để ngoài bản sửa.

Dấu hiệu đang vá ngọn là bản sửa thứ hai cho cùng một luồng vẫn còn ca sai, hoặc bản sửa chỉ khớp đúng các trường log vừa thấy. Khoảng 100 dòng xử lý ca riêng cũng là dấu hiệu đó. Khi đó dừng sửa và tìm gốc; gốc chạm tới một quyết định thì xem lại quyết định đó.

Hai lần `auditor` liên tiếp kết luận CHƯA ĐẠT cũng là dấu hiệu đó. Hook `.claude/hooks/audit-rounds.sh` chặn lượt kiểm thứ ba của cùng một việc, kể cả khi giao cho loại agent khác; mỗi nhánh git là một việc, nên việc mới bắt đầu ở nhánh mới cắt từ `main`, kể cả khi hai lần bác xảy ra trên `main`. Agent báo người bảo trì hai lần bác vì gì, câu hỏi thiết kế nằm sau chúng và một đề xuất; hook mở lại khi người bảo trì trả lời "audit tiếp".
