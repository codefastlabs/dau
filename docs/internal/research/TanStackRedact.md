# TanStack Redact cho trang web

Tài liệu này đánh giá có nên dùng TanStack Redact cho trang web của Dấu (`site/`, TanStack Start bản React) hay không. Người bảo trì và người góp mã đọc trước khi đổi phần chạy React của trang. Cấu hình và số đo hiện tại của trang nằm ở [`WebsiteStack.md`](WebsiteStack.md), còn quyết định nằm ở [`Decisions.md`](../../Decisions.md) mục D45.

Mỗi khẳng định ghi rõ nguồn: **tài liệu** (URL ở mục "Nguồn"), **mã nguồn**, **đo** hoặc **suy luận**.

## Hiện trạng (20/12/2026)

**Kết luận.** Trang chưa nên dùng Redact. Đề xuất là chờ, xem lại khi có một trong các điều kiện ở mục 4.

- Redact không phải công cụ che hay ẩn dữ liệu. Redact là phần chạy thay cho React. Mã vẫn import `react` và `react-dom`, còn plugin Vite đổi chúng sang phần chạy nhỏ hơn của Redact (tài liệu). Trang của Dấu là trang tĩnh, không có dữ liệu riêng tư cần che (D45), nên câu hỏi thật là có nên đổi phần chạy React để giảm JS hay không.
- Lợi ích ước tính là bớt khoảng 43 KB gzip JS, vì phần chạy React của trang nặng 66,6 KB gzip, còn phần chạy mặc định của Redact cho Vite nặng 23,3 KB gzip. Con số này là suy luận từ số của Redact, chưa đo trên trang của Dấu. Trang đã đạt 100 cả bốn hạng mục Lighthouse ở `/` và `/en`, với LCP khoảng 0,9 s, TBT 0–3 ms và CLS 0 (đo ngày 01/12/2026, máy M1 Pro, Chrome 158 headless, 3 lượt mỗi trang, `pnpm lighthouse`). JS ít hơn không nâng được điểm nào.
- Rủi ro lớn hơn lợi ích. Redact ở bản 0.x và mới phát hành từ tháng 9/2026. Tài liệu của Redact ghi hiệu năng trên Safari và Firefox chưa kiểm. Người đọc trang tải bộ gõ cho Mac nên nhiều người mở bằng Safari (suy luận). Redact thay cả phần dựng HTML lúc prerender lẫn phần hydrate, nên một lỗi của Redact làm sai mọi trang dựng sẵn.
- Redact không trái chữ của quyết định nào, nhưng chạm tinh thần của D45 (mục 3). Nếu dùng Redact thì D45 cần ghi rõ trang chạy trên Redact.

## 1. Redact là gì

- **Mục đích.** Redact là phần chạy thay cho React với gói nhỏ hơn và cách dựng đồng bộ. Ứng dụng giữ nguyên thành phần, hook và câu import từ `react` (tài liệu, Overview và README).
- **Đánh đổi.** Redact dựng đồng bộ, không chia nhỏ thời gian và không ngắt được một lần dựng đang chạy. `useTransition` và `useDeferredValue` vẫn giữ nội dung cũ khi đang chờ, nhưng không có ưu tiên (tài liệu, Compatibility).
- **Phát hành.** Bản mới nhất là `@tanstack/redact@0.3.1` ngày 04/11/2026. Từ 0.1.5 (24/10) tới 0.3.1 (04/11) có 10 bản trong 12 ngày. Benchmark trong README đo trên 0.1.0 ngày 11/09/2026. Không trang nào ghi "alpha", "beta" hay "sẵn sàng cho production". Chỉ phần view transition gốc ghi là thử nghiệm. Redact dùng giấy phép MIT (tài liệu, GitHub Releases và README). Trang npm từ chối truy cập tự động, nên phiên bản trên npm chưa đối chiếu.
- **Ai đang dùng.** README ghi tannerlinsley.com đã chạy Redact ở production. Thay đổi chuyển tanstack.com sang Redact vẫn chờ duyệt (tài liệu, `benchmarks/RELEASE_0_1_0_SITES.md`).
- **Mạng.** Không trang nào nhắc tới telemetry, dịch vụ bên ngoài hay khoá API. Công cụ DevTools chỉ có ở bản phát triển và không có trong bản production (tài liệu).

### Tích hợp với TanStack Start

- Cách cài là thêm `@tanstack/redact` và giữ `react`, `react-dom` trong phụ thuộc (tài liệu, Installation).
- Trong `vite.config.ts`, cấu hình thêm `redact()` sau `tanstackStart()` và `viteReact()`, rồi đặt `ssr: { noExternal: true }`. Redact lo phần dựng HTML phía server và phần hydrate. Start vẫn lo route và server function (tài liệu, Start).
- Plugin có các tuỳ chọn `preset` (`full` mặc định hoặc `nano`), `features` để tắt từng phần (`portal`, `activity`, `fragmentRefs`, `hydration`, `classComponents`…), `environments` và `skip` (tài liệu, Vite plugin).
- Khi Redact dựng cả server lẫn trình duyệt, `useId` khớp nhau. Chỉ khi server chạy React gốc và trình duyệt chạy Redact thì phải hydrate bằng `identifierStrategy: 'react'` (tài liệu, Vite plugin). Trang của Dấu có dùng `useId` (mã nguồn `site/src/`).

### Phần Redact chưa có

- Redact chưa có `prerender` và `resume` của React (Fizz). Start dựng trang tĩnh bằng `renderRouterToStream`. Hàm này gọi API stream của `react-dom/server`, một API mà Redact có (mã nguồn `@tanstack/react-router`, `dist/esm/ssr/renderRouterToStream.js`). Vì vậy giới hạn này không chặn trang của Dấu (suy luận).
- Redact không có `ReactDOM.render`, `hydrate`, `unmountComponentAtNode` và `findDOMNode`. `cacheSignal` trả `null`. Lời gọi làm mới phía server ném lỗi. Server Components vẫn chạy trên React gốc (tài liệu, Compatibility). Trang của Dấu không dùng các API này.
- Hiệu năng trên Safari và Firefox, chế độ tab ẩn và hoạt ảnh gốc ở production chưa kiểm (tài liệu, Compatibility).

## 2. Trang của Dấu dùng gì

- **Phụ thuộc.** Trang dùng `@tanstack/react-start` 1.169.7, `@tanstack/react-router` 1.170.46, React 19.3.1, Vite 8 và Tailwind 4 qua `@tailwindcss/vite` (`site/package.json`). Trang prerender toàn bộ và không có server lúc chạy (`site/vite.config.ts`, D45).
- **Hook.** Mã trang dùng `useState`, `useEffect`, `useRef`, `useId` và `useSyncExternalStore`. Mã không dùng `Suspense`, `lazy`, `createPortal`, `flushSync` hay `useTransition` (mã nguồn, đếm bằng grep trên `site/src/`). Mọi hook này đều nằm trong danh sách Redact hỗ trợ.
- **JS.** Chunk lõi nặng 129,1 KB gzip và chunk route nặng 35,0 KB gzip (đo ngày 01/12/2026). Trong chunk lõi, `react-dom`, `react` và `scheduler` chiếm 66,6 KB gzip; router chiếm 30,2 KB gzip ([`WebsiteStack.md`](WebsiteStack.md) mục 1). Redact chỉ thay phần React, phần router giữ nguyên.
- **Dữ liệu cần che.** Trang không có biểu mẫu gửi đi, không có tài khoản và không gửi dữ liệu nhập ra ngoài. Mã QR ủng hộ dựng trên máy người đọc (D45). Không có chỗ nào cần một công cụ che dữ liệu.

## 3. Đối chiếu sổ quyết định

| Mục | Redact có trái không |
|---|---|
| D45, "không dùng API mà TanStack ghi là thử nghiệm" | Không trái chữ, vì tài liệu Redact không ghi cả thư viện là thử nghiệm. Tuy vậy bản 0.x, nhịp 10 bản trong 12 ngày và trình duyệt chưa kiểm cho thấy mức chín thấp hơn các phần TanStack Start mà trang đang dùng. Luật "chỉ dùng tính năng không ghi là thử nghiệm" ở [`WebsiteStack.md`](WebsiteStack.md) mục 7 có cùng mục đích. |
| D45, "TanStack Start bản React" | Mã trang vẫn viết bằng React, nhưng phần chạy không còn là React. Nếu dùng Redact, D45 cần ghi rõ điều này. |
| D45, "trang không gọi bên thứ ba" | Không trái. Redact không gọi mạng theo tài liệu. |
| N5 | Không liên quan, vì Redact không đổi chữ nào trên trang. |
| N1–N4 | Không liên quan, vì các nguyên tắc này áp cho bộ gõ và app chủ. |

Trang không dùng Deferred Hydration vì phần được là 6,1 KB JS khi hiệu năng đã là 100, còn phần mất là độ đúng của trang ([`WebsiteStack.md`](WebsiteStack.md) mục 1, "Phương án không dùng"). Redact có cùng dạng đánh đổi ở quy mô lớn hơn. Phần được khoảng 43 KB, nhưng phần có thể mất là mọi trang dựng sẵn.

## 4. Khi nào xem lại

Đề xuất xem lại Redact khi có ít nhất một trong các điều kiện dưới đây.

- Redact ra bản 1.0 hoặc tài liệu ghi rõ đã sẵn sàng cho production.
- Tài liệu của Redact ghi đã kiểm trên Safari. Cùng lúc đó, tanstack.com đã chạy Redact ở production.
- Trang của Dấu mất điểm hiệu năng Lighthouse hoặc TBT trên điện thoại giả lập tăng rõ vì JS, sau khi đã thử các cách giảm JS trong mã của trang.

### Các bước thử khi xem lại

Bản thử làm trên một nhánh riêng và không vào `main` khi chưa đổi D45.

1. Thêm `@tanstack/redact` với phiên bản ghim chính xác. Trong `site/vite.config.ts`, thêm `redact()` sau `viteReact()` và đặt `ssr: { noExternal: true }`.
2. Chạy `pnpm build`, `pnpm test`, `pnpm typecheck` và kiểm đầu ra như CI.
3. So HTML dựng sẵn của bản React và bản Redact theo từng file trong `dist/client/`. HTML khác nhau ở chỗ nào thì đọc kỹ chỗ đó trước khi đi tiếp.
4. Mở bản build trên Chrome và Safari. Kiểm nút tải ở trạng thái máy Mac và máy khác, nút sao chép, mã QR, dải theo mùa và liên kết đổi ngôn ngữ. Kiểm console không có lỗi hydrate và chính sách CSP không chặn gì.
5. Chạy `pnpm lighthouse` ở `/` và `/en` (trang chỉ có giao diện sáng, D45), rồi ghi JS gzip của chunk lõi so với bản React.
6. Ghi số đo vào [`WebsiteStack.md`](WebsiteStack.md). Nếu người bảo trì chọn dùng thì sửa D45 trong cùng commit với thay đổi mã.

## Nguồn

- TanStack Redact, Overview: https://tanstack.com/redact/latest/docs/overview
- TanStack Redact, Installation: https://tanstack.com/redact/latest/docs/installation
- TanStack Redact, TanStack Start: https://tanstack.com/redact/latest/docs/start
- TanStack Redact, Compatibility: https://tanstack.com/redact/latest/docs/compatibility
- TanStack Redact, Vite plugin: https://tanstack.com/redact/latest/docs/vite-plugin
- TanStack Redact, Feature flags: https://tanstack.com/redact/latest/docs/feature-flags
- TanStack Redact, Performance: https://tanstack.com/redact/latest/docs/performance
- README và Releases: https://github.com/TanStack/redact, https://github.com/TanStack/redact/releases
