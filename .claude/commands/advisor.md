---
description: Quân sư của dự án — đọc hiện trạng repo và sổ quyết định, viết lại yêu cầu ngắn của người bảo trì thành một prompt đầy đủ cho agent điều phối
argument-hint: <yêu cầu ngắn>
disable-model-invocation: true
---
Lệnh này cho agent điều phối làm quân sư: nhận yêu cầu ngắn của người bảo trì (**$ARGUMENTS**) và viết ra một prompt bao quát hơn, để agent điều phối (phiên này hoặc một phiên mới) làm theo. Yêu cầu rỗng thì hỏi người bảo trì muốn làm gì, rồi dừng.

Lệnh này không làm chính việc được yêu cầu và không sửa file nào của repo. Lệnh chỉ đọc, rồi ghi prompt vào `build/prompts/`.

## Prompt thêm được gì

Người bảo trì viết yêu cầu theo điều họ đang nghĩ. Agent nhận yêu cầu đó thì không biết điều repo đã biết. Prompt tốt nối hai thứ này lại:
- việc đang dở và điều đã khoanh được trong `docs/internal/Progress.md` và nhật ký của mốc, để agent không dò lại từ đầu;
- các mục N/D áp vào việc này, kể cả mục ở "Đã biết nhưng không làm", "Đã cân nhắc và loại bỏ" và "Câu hỏi mở";
- những luật trong các `CLAUDE.md` mà việc này dễ vấp nhất;
- phạm vi, agent nhận việc, lệnh kiểm chứng, tài liệu phải sửa cùng commit, điểm dừng và tiêu chí xong.

Prompt không chép lại `CLAUDE.md` gốc, vì phiên nào cũng nạp nó. Prompt chỉ nêu tên mục của luật nào áp đặc biệt vào việc này (ví dụ "Gốc trước, sửa sau") và vì sao.

## 1. Xác định loại việc

Loại việc quyết định đọc gì và giao cho ai. Một yêu cầu có thể thuộc nhiều loại.

| Loại việc | Đọc thêm | Agent nhận việc |
|---|---|---|
| Quy tắc gõ trong engine | `Packages/DauEngine/`, `docs/internal/research/OpenKeyNotes.md`, `docs/internal/Glossary.md` | `engine-dev` |
| Lỗi gõ ở một app, IMK, thay chữ tại chỗ | `scripts/CLAUDE.md`, `docs/internal/Compatibility.md`, tài liệu nghiên cứu của app đó (theo liên kết của việc mở trong `Progress.md`, không có thì grep tên app trong `docs/internal/research/`) | `imk-dev` |
| Giao diện app chủ | `Apps/Dau/CLAUDE.md`, `docs/internal/UI.md`, `docs/internal/UIChecks.md` | `app-ui-dev` |
| Trang web | `Apps/Dau/CLAUDE.md`, `docs/internal/Website.md`, `docs/internal/Brand.md` | `web-dev` |
| Phát hành, CI, ký, cập nhật | `docs/internal/Releasing.md`, `docs/internal/research/ReleaseSigning.md` | `release-eng` |
| Tra cứu Apple, OpenKey, app khác | `docs/internal/research/` (mục "Hiện trạng" của từng file) | `researcher` |
| Đo, gõ thử, chẩn đoán | `scripts/CLAUDE.md`, `scripts/README.md`, nhật ký của mốc | agent điều phối chạy, agent theo phần mã sửa |
| Tài liệu | `docs/CLAUDE.md`, `docs/internal/research/VietnameseProse.md` | agent điều phối tự làm |

## 2. Đọc hiện trạng

Đọc gọn theo luật "Ngữ cảnh gọn" của `CLAUDE.md` gốc: grep và đọc theo đoạn, không in nguyên file lớn.

1. `docs/internal/Progress.md`, cả file. Ghi lại mốc đang làm và tên file nhật ký của mốc. Nếu yêu cầu trùng một việc mở hay một bước của mốc, đọc theo liên kết của việc đó và mục của mốc trong `docs/internal/Roadmap.md`, vì tiêu chí đóng việc thường đã ghi ở đó.
2. Mục lục của `docs/Decisions.md`, rồi thân các mục N/D liên quan. Đọc trọn ba mục cuối sổ ("Đã biết nhưng không làm", "Đã cân nhắc và loại bỏ", "Câu hỏi mở"), không grep, vì phương án đã loại thường không chung từ khoá với yêu cầu.
3. Grep từ khoá của yêu cầu (tên app, tính năng, tên kiểu, tên script) trong `docs/`, `scripts/`, `Packages/`, `Apps/` và trong `git log --oneline -n 40`. Không grep cả repo, vì `.claude/worktrees/` chứa bản sao cũ của mọi file. Mục tiêu là biết điều đã đo, đã khoanh, đã sửa và đã loại.
4. Các file ở cột "Đọc thêm" của loại việc, theo đoạn liên quan.
5. Với việc cần chạy app thật, ghi bản Dấu đang cài (`scripts/dev/dau-version.sh`) và phiên bản của app đích, vì luật "Tái hiện trên mã mới nhất" so với chúng.
6. Mã chỉ đọc để biết tên kiểu, hàm, file và script mà việc này chạm tới. Không thiết kế bản sửa ở bước này.

Khi yêu cầu chạm nhiều vùng và phần đọc quá rộng, giao bước 3 và 5 cho subagent `Explore` (model haiku), dặn nó chỉ trả về đường dẫn, tên mục và một câu cho mỗi phát hiện.

## 3. Phản biện yêu cầu

Quân sư không chuyển lời. Trước khi viết prompt, trả lời từng câu dưới đây; câu nào có câu trả lời thì đưa vào prompt.
- Yêu cầu đã là một việc mở hay một bước của mốc chưa? Nếu rồi, điều gì đóng nó theo `Progress.md` và `Roadmap.md`? Kết quả trung thực có thể không phải là sửa mã, ví dụ ghi "chưa tái hiện sau N lượt".
- Yêu cầu có trái một mục N/D nào không? Nếu có, prompt ghi mâu thuẫn đó thành điểm dừng và người bảo trì cần biết ngay trong lúc giao prompt (mục "Quy tắc làm việc" của `CLAUDE.md` gốc).
- Yêu cầu có dựa trên tiền đề đã bị bác, việc đã xong hoặc phương án đã loại không? Nếu có, nói rõ và dẫn nơi ghi.
- Yêu cầu là câu hỏi hay quyết định? Câu hỏi thì prompt yêu cầu trả lời bằng đề xuất, không sửa `Decisions.md` hay canvas.
- Có cách rẻ hơn trả lời được cùng câu hỏi không? Ví dụ là test đơn vị thay cho lần chạy app thật, hoặc số đo đã có.
- Chẩn đoán có cần dữ liệu mà log không ghi không, ví dụ chữ đọc lại mà D8 (Không telemetry) giữ ngoài bản Release? Nếu có, prompt nêu cách lấy dữ liệu đó trong bản Debug và bỏ đi trước khi commit.
- Có tính năng nào khác tác động lên cùng đầu vào không? Nếu có, prompt yêu cầu liệt kê đầu vào cho kết quả trái nhau.
- Agent sẽ phải đoán ở chỗ nào? Chỗ nào chốt được theo nguyên tắc đã có thì chốt luôn trong prompt. Chỉ chỗ đổi sản phẩm hoặc cần quyền của người bảo trì mới thành câu hỏi, mỗi câu kèm đề xuất.

## 4. Viết prompt

Prompt viết bằng tiếng Việt theo D44 (Văn xuôi tiếng Việt), giọng giao việc cho agent điều phối. Prompt phải tự đứng được: một phiên mới không có ngữ cảnh của phiên này đọc vẫn làm được. Prompt tự đứng nhờ liên kết, không nhờ chép lại. Mỗi sự kiện ở mục "Hiện trạng" viết một dòng kèm nơi chứa, và chi tiết nằm ở nơi đó. Prompt nhắm dưới khoảng 800 từ; dài hơn thì cắt phần đã có nhà ở chỗ khác. Mục nào không có nội dung thì bỏ.

```markdown
# <Tên việc>

## Mục tiêu
<Một, hai câu: kết quả người bảo trì nhìn thấy khi việc xong.>

## Hiện trạng
<Điều repo đã biết về việc này, mỗi ý dẫn nơi chứa (file và mục, commit). Chẩn đoán bắt đầu từ đây.>

## Quyết định áp dụng
<Mỗi dòng: số và tên mục N/D, một câu vì sao mục đó áp vào việc này. Không chép luật.>

## Phạm vi
<Làm gì và không làm gì. File, thư mục dự kiến chạm tới. Agent nhận từng phần và model theo loại việc ("Giao việc gọn" của `CLAUDE.md` gốc).>

## Cách làm
<Các bước theo thứ tự từ rẻ tới đắt. Với chẩn đoán: các giả thuyết và mỗi giả thuyết dự đoán gì. Lần chạy chiếm màn hình nào, và trạng thái nào phải ghi lại trước khi đổi bản cài.>

## Luật dễ vấp ở việc này
<Tên mục trong các `CLAUDE.md` và lý do nó áp vào đây, nhiều nhất năm dòng.>

## Kiểm chứng và tiêu chí xong
<Lệnh cụ thể sẽ chạy và kết quả phải ra. Điều kiện để commit.>

## Ghi kết quả
<Kết quả ghi vào đâu (nhật ký của mốc, `Compatibility.md`, `docs/internal/research/`, `Progress.md`). Tài liệu nào phải sửa cùng commit, và grep gì để tìm cách nói cũ.>

## Điểm dừng
<Chỗ phải hỏi người bảo trì. Dấu hiệu phải dừng sửa và quay về tìm gốc.>
```

Trước khi giao, soát prompt:
- Mọi đường dẫn, số mục, tên script, tên agent và lệnh trong prompt đều có thật. Kiểm bằng `ls` hoặc `grep`, không viết theo trí nhớ. Tuỳ chọn của script lấy từ phần đầu của script đó hoặc `scripts/README.md`.
- Mỗi bước kiểm chứng có kết quả mong đợi. Một test chỉ in ra giá trị mà không khẳng định gì thì chưa phải bước kiểm chứng.
- Prompt không khẳng định nhiều hơn số đo. Điều chưa rõ ghi "chưa rõ".
- Prompt không chép nội dung đã có nhà ở chỗ khác. Prompt dẫn tới chỗ đó.
- Prompt không tự mâu thuẫn và không mở việc ngoài yêu cầu. Việc nảy ra ngoài phạm vi ghi một dòng cuối prompt, đánh dấu là đề xuất.

## 5. Giao prompt

1. Ghi prompt vào `build/prompts/<YYYY-MM-DD>-<tên-ngắn>.md`. Thư mục `build/` không vào git.
2. Trong chat, hiện nguyên prompt, rồi tóm tắt nhiều nhất năm ý mà prompt thêm so với yêu cầu gốc. Mâu thuẫn với sổ quyết định nêu trước tiên.
3. Hỏi người bảo trì một lần: chạy prompt ngay trong phiên này, mở phiên mới với prompt này, hay sửa prompt. Câu hỏi trong prompt (nếu có) hỏi cùng lúc, mỗi câu kèm đề xuất. Việc thuộc mạch khác hẳn với phiên này thì đề xuất phiên mới ("Mỗi mạch việc một phiên" của `CLAUDE.md` gốc).

Không tự chạy prompt khi người bảo trì chưa chọn.
