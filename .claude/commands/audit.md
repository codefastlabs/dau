---
description: Gọi auditor kiểm tra toàn repo với docs/Decisions.md
disable-model-invocation: true
---
Gọi subagent `auditor` kiểm tra toàn bộ repo (hoặc phạm vi: $ARGUMENTS). Auditor chỉ đọc; phiên chính ghi kết luận và danh sách việc phải sửa vào `docs/internal/Progress.md`. Không sửa gì khác trong lượt này.
