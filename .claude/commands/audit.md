---
description: Gọi auditor kiểm tra toàn repo với docs/Decisions.md
disable-model-invocation: true
---
Gọi subagent `auditor` kiểm tra toàn bộ repo (hoặc phạm vi: $ARGUMENTS). Auditor chỉ đọc; phiên chính ghi kết luận vào nhật ký của mốc (`docs/internal/history/LogM#.md`) và việc phải sửa vào mục "Việc mở" của `docs/internal/Progress.md`, mỗi việc một dòng. Không sửa gì khác trong lượt này.
