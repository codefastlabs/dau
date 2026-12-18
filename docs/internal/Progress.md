# Tiến độ

Người phát triển Dấu đọc file này đầu tiên để biết dự án đang ở đâu: mốc đang làm, việc chờ quyết định, việc tiếp theo và việc mở. Nhật ký nằm ở `docs/internal/history/LogM#.md`, các mốc ở [`Roadmap.md`](Roadmap.md).

## Trạng thái hiện tại

M7 (Phát hành) và M8 (Website) đóng ngày 01/12/2026; tóm tắt ở đầu [`LogM7.md`](history/LogM7.md) và [`LogM8.md`](history/LogM8.md). Bản đã phát hành mới nhất ghi ở [`Overview.md`](../Overview.md) mục "Đang ở đâu". M11 (Gõ đúng sau beta) đang làm từ 01/12/2026, theo [`Roadmap.md`](Roadmap.md) mục M11. Nhật ký của mốc nằm ở [`LogM11.md`](history/LogM11.md). Chuyển sang Developer ID đóng ngày 12/12/2026; tóm tắt ở đầu [`LogOutsideMilestones.md`](history/LogOutsideMilestones.md), nơi cũng ghi việc ngoài mốc như phát hành beta. M12 (Chuẩn bị bản chính thức) là mốc tiếp theo sau M11.

## Việc tiếp theo

- M11: cơ chế Return ở Zed đã đọc từ mã nguồn (Zed xử lý Return bằng phím tắt trước khi tới bộ gõ); tiếp theo là đọc cơ chế Tab ở Sublime, rồi sửa và đo lại ([`Compatibility.md`](Compatibility.md) mục 5.13). Thứ tự các mốc sau M11 nằm ở [`Roadmap.md`](Roadmap.md) mục "Thứ tự các mốc còn lại".
- Trang web (ngoài mốc): trang theo canvas mới đã triển khai, cả `/` và `/en` ([`Website.md`](Website.md)).

## Việc mở

API IMK giúp được từng việc: [`IMKCapabilities.md`](research/IMKCapabilities.md) mục 4.

1. M11: Return ngay sau một từ khôi phục sai ở Zed (Return không tới bộ gõ) và Tab sau từ khôi phục sai ở Sublime; WebStorm đã sửa theo D4 ý "Ô chọn rồi gõ" ([`Compatibility.md`](Compatibility.md) mục 5.9, 5.13). Cursor còn ca "đeeuf" chưa rõ cơ chế (không gặp lại trong 10 lượt trên 3.32.10) và thế hoà ở đầu văn bản; ca vùng thay còn chọn đã sửa ([`MonacoInput.md`](research/MonacoInput.md) mục 6.7).
2. M11: số ca khác theo lớp của bộ test ngoài cần dựng lại được từ repo ([`Roadmap.md`](Roadmap.md) mục M11).
3. M11: Safari khi trang bận sai ca mũi tên rồi thêm dấu (`arrow-edit`, cả bản Release), vì sau nhiều phím di chuyển liền nhau Dấu không còn vị trí để chờ ([`Compatibility.md`](Compatibility.md) mục 5.1).
4. M11: Chrome ở 1 ms có lượt thay nhầm chữ đầu câu khi câu trả lời cũ kéo dài quá 256 thao tác Dấu nhớ (bản Release sai 2/10). Chưa có lượt sai nào có log, nên giai đoạn 2 chưa chạy ([`ChromeStaleAnswerPastEditLimit.md`](research/ChromeStaleAnswerPastEditLimit.md) mục 17).
5. M11: từ tiếng Anh đọc lại qua D20 rồi gõ lại phần đã xoá có thể ra sai. Lượt quét đường sửa (`DictionarySweepTests.englishEditSweep`, `DAU_DICT=1`) trên 93.052 từ tìm ra ba nhóm, và cả ba nhóm đã có ở mã trước khi lượt quét này có mặt.
   - Chữ cái gõ sát bắt đầu từ mới và D4 không khôi phục âm tiết hợp lệ, nên từ ra chữ lai ("their␣⌫⌫⌫ir␣" → "theỉ"). Nhóm này có 5.161 lượt, 3.969 lượt còn dấu.
   - Từ có phím kép bị xoá đúng một chữ rồi gõ lại chữ đó thì ra bản dựng có dấu ("defense␣⌫⌫e␣" → "dến"). Nhóm này có 94 lượt, 93 lượt còn dấu.
   - Hai lượt làm mất chữ: "goossens␣⌫⌫⌫⌫⌫⌫ssens␣" → "goosens" và "oroonoko␣⌫⌫⌫⌫⌫⌫onoko␣" → "onoko".

   Đáp án của mọi lượt là chính từ đã gõ. Các phương án sửa được đo theo `CLAUDE.md` gốc, ý "Đề xuất đổi hành vi gõ kèm số đo của chính nó".
6. M11: ở VS Code 10 ms, cách gõ mọi ca trong một cửa sổ sai ca `select-word` 2/6 lượt, còn cách mở lại cửa sổ cho từng ô và Telex của Apple không sai; nguyên nhân chưa rõ ([`TypingTestAppReuse.md`](research/TypingTestAppReuse.md) mục 4.1). Bộ hồi quy giữ cách mở lại cửa sổ cho từng ô và chỉ chạy đủ trước khi phát hành hay khi macOS hoặc app lên bản chính mới ([`CONTRIBUTING.md`](../../CONTRIBUTING.md) mục "Chọn test theo thay đổi").

Việc mở của các mốc sau và việc chưa gắn mốc nằm ở [`Roadmap.md`](Roadmap.md). Google Docs thay tại chỗ sai là giới hạn đã biết ([`Compatibility.md`](Compatibility.md) mục 5.10). Chrome bận có lượt mất chữ đầu khi gõ đè sau ⌘A; log và chữ đọc lại cho thấy Chrome áp ⌘A sau vài chữ gõ sau nó, nhưng điều này chưa đối chiếu mã nguồn Chrome ([`Compatibility.md`](Compatibility.md) mục 5.2).
