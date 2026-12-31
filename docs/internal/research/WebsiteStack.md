# Công nghệ cho trang web (M8)

Tài liệu này ghi cách dựng trang web của Dấu bằng TanStack Start bản React. Trang là trang tĩnh, có hai ngôn ngữ và triển khai trên Vercel. Nội dung trang nằm ở [`docs/internal/Website.md`](../Website.md), nhận diện nằm ở [`docs/internal/Brand.md`](../Brand.md), còn mốc và tiêu chí xong nằm ở [`docs/internal/Roadmap.md`](../Roadmap.md) mục M8. Người góp mã đọc tài liệu này trước khi sửa mã trang web ở `site/`.

Mỗi khẳng định ghi rõ nguồn của nó: **đo** (điều kiện ở mục "Điều kiện đo"), **tài liệu** hay **mã nguồn** (URL ở mục "Nguồn") hoặc **suy luận** (ghi rõ tại chỗ).

## Hiện trạng (20/12/2026)

**Kết luận.**

- TanStack Start bản React dựng trang tải về thành HTML tĩnh. Trang thử đầy đủ có thẻ mô tả, favicon, màu đã sửa tương phản, nút tải nhận ra máy không phải Mac và chính sách CSP. Trang này đạt 100 ở cả bốn hạng mục Lighthouse, cả trên điện thoại lẫn máy tính (đo, mục 1).
- Trang thật trong `site/` dựng theo tài liệu này và đạt 100 ở cả bốn hạng mục Lighthouse trên điện thoại, ở trang chủ hai ngôn ngữ và bốn trang riêng. Lượt đo gần nhất: 31/12/2026, máy M1 Pro, Chrome 159 headless, 3 lượt mỗi trang, `pnpm lighthouse`. LCP là 0,8–0,9 s (trang Hướng dẫn 1,1 s vì có ảnh cửa sổ app), thời gian chặn tối đa 10 ms, CLS tối đa 0,002. Trang chỉ có chế độ sáng (D45).
- Phần JS tối thiểu của một trang React hydrate là phần chạy của React (66,6 KB gzip) cộng router của TanStack (30,2 KB gzip). Tuỳ chọn cấu hình của router và Vite không giảm được phần này (đo).
- Trang hydrate cả trang theo mặc định, không dùng Deferred Hydration (`Hydrate`). `Hydrate` chỉ bớt 6,1 KB JS khi hiệu năng đã là 100. API này còn thử nghiệm và có lỗi mở làm mất HTML dựng sẵn (mục 1).
- `site/dist/` phải nằm trong `.gitignore`. Tailwind tự dò nguồn và chỉ bỏ qua những gì git bỏ qua (mục 4).
- Nhánh `main` chỉ có một ruleset cấm force-push và xoá nhánh, không đòi CI xanh (`gh api repos/codefastlabs/dau/rules/branches/main`). Bước "Công bố" của quy trình phát hành đẩy thẳng lên `main`. Vì vậy CI không chặn được một commit hỏng trước khi nó tới `main`. Lớp chặn thật là Vercel giữ bản triển khai cũ khi build hỏng (mục 3).

**Cách trang dựng.**

| # | Phần | Cách làm |
|---|---|---|
| 1 | JS | Hydrate cả trang theo mặc định của TanStack Start, không dùng API thử nghiệm. |
| 2 | Hai ngôn ngữ | Bản tiếng Việt ở `/`, bản tiếng Anh ở `/en`. Route `/{-$locale}/` với `trailingSlash: 'never'` và `autoSubfolderIndex: false`. `x-default` trỏ về `/en`. Chuỗi lưu trong từ điển TypeScript có kiểu. Mã mục (`#day`, `#download`…) bằng tiếng Anh và giống nhau ở hai bản. |
| 3 | Vercel | `vercel.json` với `framework: null`, đầu ra `dist/client`, `cleanUrls`, `trailingSlash: false`, header bảo mật và header không cache lâu cho `appcast.xml`. Trang có bốn lớp bảo vệ: Vercel giữ bản cũ khi build hỏng, Deployment Checks nếu gói tài khoản có, hook `pre-push` build trang trên máy và bước so byte appcast sau mỗi lần triển khai. |
| 4 | Tailwind, phông | Mọi màu của artboard là token trong `@theme`. `site/dist/` nằm trong `.gitignore`. Trang tự phục vụ Be Vietnam Pro, giữ đủ năm độ đậm của artboard và cắt phông theo mọi chữ của trang trước khi build. |
| 5 | Công cụ, CI | Workflow `site.yml` chạy trên `ubuntu-latest` các bước kiểm kiểu, oxlint, oxfmt, build, kiểm đầu ra, bấm thử đường tải về, cuộn thử chuyển động và Lighthouse CI. Node và pnpm ghim trong `package.json`. Dependabot cập nhật phụ thuộc. |
| 6 | Tương tác nhỏ | Các tương tác viết bằng React. Trang nhận ra máy không phải Mac bằng `userAgentData` hoặc bằng chuỗi User-Agent kèm `maxTouchPoints`, và nhận ra điện thoại bằng màn hình cảm ứng kèm bảng chia sẻ của hệ thống. Liên kết thường dùng để đổi ngôn ngữ. |
| 7 | Rủi ro | Trang ghim phiên bản chính xác, gộp cập nhật hằng tuần, tự kiểm đầu ra build và so appcast trên tên miền với `origin/main`. |
| 8 | Repo, dữ liệu | Trang nằm trong repo của Dấu, ở `site/`. Mọi số và lời hứa trên trang đọc lúc build từ file dữ liệu trong repo. Ô chưa có nguồn giữ dạng `[…]`. |

**Việc trong bảng điều khiển Vercel.** Mọi việc này nằm ở bước "Vercel" của [`docs/internal/Releasing.md`](../Releasing.md), gồm Root Directory, Deployment Checks, Web Analytics và tạo GitHub Deployment. Lý do của từng việc nằm ở mục 3 và mục 5. Trang chạy ở `dau.codefastlabs.com`. Web Analytics và GitHub Deployment đã bật (28/11/2026). Deployment Checks chỉ có khi gói tài khoản có tính năng này (mục 3, "Cách bảo vệ").

## Điều kiện đo

Mọi số đo lấy trên máy M3 Max chạy macOS 27.2.1, ngày 24/11/2026.

- **Phần mềm.** Node 26.1.0, pnpm 12.21.0, `@tanstack/react-start` 1.169.7, `@tanstack/react-router` 1.170.46, React 19.3.1, Vite 8.3.8 (rolldown), Tailwind 4.3.5 (qua `@tailwindcss/vite`), TypeScript 7.0.2, `@fontsource/be-vietnam-pro` 5.3.0, oxlint 1.95.0 và oxfmt 0.80.0.
- **Trang đo.** Trang đo dựng lại bằng React phần thân artboard phần trên trang tải về, từ đầu trang tới mục Cách gõ dấu theo thứ tự lúc đo (683 phần tử), kèm CSS của artboard. Trang chủ thật ngắn hơn trang đo, vì phần chi tiết nằm ở các trang riêng ([`docs/internal/Website.md`](../Website.md)).
- **Bản dựng.** `pnpm build` với `tanstackStart({ prerender: { enabled: true, crawlLinks: true, failOnError: true } })`, không dùng Nitro.
- **Lighthouse.** Một server tĩnh trên localhost phục vụ thư mục `dist/client` và nén brotli như một CDN. Lighthouse 13.6.0 chạy bằng CLI với Chrome 158 headless. Cấu hình mặc định giả lập điện thoại Android (mạng chậm, CPU chậm 4 lần). `--preset=desktop` giả lập máy tính với chuỗi User-Agent của Mac. Mỗi biến thể chạy 3 lần. Bảng ghi trung vị. Cột "JS" là số byte JS tải về (brotli).
- **CPU chậm 10 lần.** `benchmarkIndex` của máy là 3900, gần gấp đôi máy để bàn mạnh trong bảng của Lighthouse. Theo bảng đó, muốn giả lập điện thoại tầm trung từ máy này thì nhân CPU chậm khoảng 10 lần. Các biến thể chính chạy thêm một lượt với `--throttling.cpuSlowdownMultiplier=10`.
- **Hành vi lúc chạy.** Một đoạn script chèn vào bản sao của HTML rồi mở bằng Chrome headless. Đoạn đó ghi các mục LCP, nút DOM của `<h1>` có bị thay không, lỗi console, vi phạm CSP, trạng thái nhận máy của nút tải và chữ còn đủ hay không.
- **Lighthouse CI trên `ubuntu-latest`.** Lighthouse CI đã chạy trên máy này ngày 24/11/2026 (workflow Site, commit `d46be93`). Máy chạy của GitHub chậm hơn máy đo, nên ngưỡng ở mục 5 kèm cả ngưỡng LCP, TBT và CLS ngoài điểm số.

## 1. JS và kết quả Lighthouse

### Trang thử đầy đủ

Trang thử gồm nội dung artboard, thẻ mô tả, thẻ Open Graph, favicon SVG, màu đã sửa tương phản và nút tải thật (mục 6). Server phục vụ trang với các header bảo mật và chính sách CSP của mục 3.

| Trạng thái | Hiệu năng | Trợ năng | Thực hành tốt | SEO | LCP | TBT | CLS | JS (KB, brotli) |
|---|---|---|---|---|---|---|---|---|
| Điện thoại, máy không phải Mac | 100 | 100 | 100 | 100 | 0,86 s | 0 ms | 0 | 103,5 |
| Máy tính, máy Mac | 100 | 100 | 100 | 100 | 0,31 s | 0 ms | 0,032 | 103,5 |

- **Trạng thái của nút tải (đo).** Lighthouse giả lập điện thoại với chuỗi User-Agent Android. Ảnh chụp cuối của Lighthouse cho thấy nút ở thanh điều hướng và hero là "Sao chép liên kết" (3/3 lượt). Với `--preset=desktop`, chuỗi User-Agent là Mac và nút giữ "Tải về".
- **CLS 0 ở trạng thái không phải Mac (đo).** Nút đổi chữ sau khi hydrate nhưng giữ cùng khung, nên không gây dịch chuyển. Câu cảnh báo trong mục tải về chèn thêm sau khi hydrate, nhưng mục đó nằm ngoài màn hình lúc tải.
- **CLS 0,032 ở máy tính (đo).** Lighthouse ghi dịch chuyển ở mục Cách hoạt động với nguyên nhân "Web font loaded" (3/3 lượt). Phông thay phông dự phòng (`font-display: swap`) làm khối chữ đổi chiều cao. Con số dưới ngưỡng 0,1 và không làm điểm hiệu năng giảm. Trên điện thoại, dịch chuyển này nằm ngoài màn hình lúc tải.
- **Phông** tải về 170,6 KB với bộ phông đầy đủ của Fontsource. Mục 4 giảm phần này.

### Thành phần gói

Bản dựng tải hai file JS. Chunk lõi `index-*.js` nặng 341,1 KB (110,2 KB gzip). Chunk route chứa nội dung trang nặng 78,5 KB (12,1 KB gzip). Bảng dưới chia kích thước theo gói, dựa trên sourcemap.

| Gói | KB gzip |
|---|---|
| `react-dom` (bản production) | 62,1 |
| Nội dung trang | 12,0 |
| `@tanstack/router-core` | 20,1 |
| `seroval` và `seroval-plugins` | 8,8 |
| `@tanstack/react-router` | 6,2 |
| `react` | 3,0 |
| `@tanstack/start-client-core` | 2,4 |
| `@tanstack/history`, `@tanstack/store`, `use-sync-external-store` | 3,9 |
| `scheduler` | 1,5 |
| Mã của trang (`src/`) | 0,9 |

Mỗi gói nén riêng, nên tổng hơi lớn hơn số gzip của cả chunk.

- **React.** `react-dom`, `react` và `scheduler` cộng lại là 66,6 KB gzip. Mọi trang React hydrate đều cần phần này.
- **Router.** `router-core`, `react-router`, `history`, `store` và `use-sync-external-store` cộng lại là 30,2 KB gzip. `RouterProvider` cần phần này để hydrate trang của TanStack Start.
- **Start.** `seroval`, `seroval-plugins` và `start-client-core` cộng lại là 11,2 KB gzip. Mã `hydrateStart.ts` luôn gắn `ServerFunctionSerializationAdapter` vào router, kể cả khi trang không có server function. Không có tuỳ chọn tắt bước này.
- **Cấu hình.** Rolldown đã tree-shake phần router không dùng và đã minify. Tắt `scrollRestoration`, đổi `build.target` hay đổi trình minify không đổi kích thước (đo).

Trang hydrate cả trang (chưa có nút tải thật) đạt hiệu năng 100 với LCP 0,86 s khi CPU chậm 4 lần. Khi CPU chậm 10 lần, trang vẫn đạt 100 với TBT 61 ms (đo).

### Phương án không dùng

- **Deferred Hydration** (`<Hydrate when={never()}>` bọc các mục không tương tác). Trình biên dịch của Start tách mỗi vùng `Hydrate` thành một chunk mà trình duyệt không bao giờ tải. JS giảm còn 96,3 KB, LCP còn 0,78 s và hiệu năng vẫn 100 (đo). Phương án này không dùng vì phần được nhỏ, còn phần mất là độ đúng của trang:
  - Tài liệu ghi "Deferred hydration is experimental".
  - Mã `hydration/never.tsx` lấy bản chép `innerHTML` làm fallback của `Suspense`. Ngay sau khi hydrate, nút DOM của vùng bị thay bằng nút mới. Khi phần tử LCP nằm trong vùng đó, LCP giả lập lên 2,7–2,9 s (đo).
  - Theo issue #8778 (mở), vùng `Hydrate` mất HTML dựng sẵn khi một context phía trên đổi giá trị trước khi cổng mở.
  - Theo issue #8668 (mở), `<Hydrate when={never()}>` không hiện gì khi gắn sau một lần điều hướng phía client.
- **TanStack Redact** (phần chạy thay cho React). Phương án này chưa dùng. Lý do và điều kiện xem lại nằm ở [`TanStackRedact.md`](TanStackRedact.md).
- **React Server Components** (`tanstackStart({ rsc: { enabled: true } })`, tài liệu ghi là thử nghiệm). JS chỉ bớt 1,9 KB (100,5 so với 102,4 KB). HTML tăng 14 KB gzip (từ 12,1 lên 26,1 KB) vì chứa payload Flight. LCP là 0,93 s (đo).

## 2. Hai ngôn ngữ

### Đường dẫn và ngôn ngữ mặc định

- **Bản tiếng Việt ở `/`, bản tiếng Anh ở `/en`.** Route đặt ở `src/routes/{-$locale}/index.tsx` theo hướng dẫn i18n của TanStack Router, khớp cả `/` lẫn `/en`. `beforeLoad` ném `notFound()` khi tham số khác `en`.
- **Prerender cả hai trang.** Trang `/` có liên kết tới `/en`, nên `crawlLinks` tự tìm ra trang tiếng Anh. Đầu ra gồm `dist/client/index.html` và `dist/client/en.html` (đo).
- **Không gạch chéo cuối.** `trailingSlash: 'never'` trong `createRouter` cho liên kết, đường dẫn prerender, `canonical` và sitemap cùng là `/en`. `prerender.autoSubfolderIndex: false` ghi trang thành `en.html` thay vì `en/index.html`. Prerender dò thẳng `/en`, không qua chuyển hướng nào (đo).
- **`<html lang>`.** `shellComponent` của route gốc đọc tham số bằng `useParams({ strict: false })`. Trang `/` có `lang="vi"`, trang `/en` có `lang="en"` (đo).
- **`x-default` trỏ về `/en`.** D41 (Ngôn ngữ giao diện) cho Dấu dùng tiếng Anh khi không có ngôn ngữ nào khớp. Google dùng `x-default` cho người đọc có ngôn ngữ không khớp bản nào.
- **Không tự chuyển theo ngôn ngữ trình duyệt.** Trang tĩnh không có server lúc chạy.
- **App mở trang theo ngôn ngữ của app.** Mọi liên kết từ app tới trang chọn `/` khi `Bundle.main.preferredLocalizations.first` là `vi` và chọn `/en` trong mọi trường hợp khác (D41). Ví dụ, nút "Ủng hộ…" của D39 (Ủng hộ dự án) mở `/#contribute` hoặc `/en#contribute`.

### Mã mục

Mã mục viết bằng tiếng Anh và giống nhau ở hai bản, để liên kết từ app và từ tài liệu dùng chung một mã. Danh sách trang và mã mục nằm ở `src/data/site-map.ts`. Mục đã chuyển khỏi trang chủ vẫn mở được bằng địa chỉ cũ nhờ `src/data/moved-marks.ts`; Vercel không chuyển hướng được việc này, vì phần sau `#` không tới máy chủ. Theo issue #8516 (mở), liên kết dạng `/#section` bị prerender dò như một trang riêng. Liên kết trong trang chủ vì vậy viết `#section`, còn liên kết từ app viết đường dẫn đầy đủ và không đi qua prerender. Các trang khác có liên kết dạng `/#section` và `/guide#section`, và nút tải dẫn tới `/downloading#start`; `prerender.filter` trong `vite.config.ts` bỏ mọi đường dẫn có `#`, còn bước kiểm đầu ra xoá chúng khỏi sitemap.

### Thẻ trong `<head>`

Một hàm dùng chung (`localizedHead(path, locale, messages)`, file `src/i18n/head.ts`) dựng mọi thẻ phụ thuộc đường dẫn. Bản tiếng Việt của `path` là chính `path`. Bản tiếng Anh là `/en` cộng `path`, trừ trang chủ là `/en`. Nhờ vậy, trang so sánh của M10 (`/compare` và `/en/compare`, đường dẫn tiếng Anh ở cả hai bản) dùng lại cùng hàm.

- `canonical` trỏ về chính trang. `alternate` có `hreflang` cho `vi`, `en` và `x-default`. Hai bản trỏ qua lại nhau, đúng yêu cầu của Google là mỗi bản liệt kê chính nó và mọi bản khác.
- Open Graph gồm `og:site_name` là "Dấu" (D24 (Tên và định danh)), `og:locale` (`vi_VN` hoặc `en_US`), `og:locale:alternate` (bản còn lại), `og:url` (bằng `canonical`), `og:title`, `og:description` và `og:image`.
- Ảnh Open Graph hiện có chữ tiếng Việt (artboard `docs/canvas/src/OgImage.dc.html`: "Bộ gõ tiếng Việt cho macOS"). Bản `/en` dùng ảnh riêng `og-image-en.png`, chụp từ cùng artboard với chữ lấy từ `en.ts` (`site/tools/export-images.ts`). Bản `/` giữ `og-image.png`.

### Sitemap và `robots.txt`

- Tuỳ chọn `sitemap: { enabled: true, host: 'https://dau.codefastlabs.com' }` sinh `dist/client/sitemap.xml` gồm trang chủ và bốn trang riêng ở cả hai ngôn ngữ (đo). Trang `/downloading` khai báo `sitemap: { exclude: true }` và mang thẻ `noindex`, vì trang chỉ có nghĩa sau khi bấm nút tải. Google coi `hreflang` trong thẻ `<link>`, trong header HTTP và trong sitemap là ba cách tương đương, nên thẻ trong `<head>` là đủ.
- Bước kiểm đầu ra xoá `<lastmod>` khỏi sitemap. Start đặt `lastmod` bằng ngày build cho mọi trang (mã `build-sitemap.js`). Google chỉ dùng `lastmod` khi nó đúng và kiểm được, nên ngày build sai còn tệ hơn không có.
- Plugin còn ghi `pages.json` vào `dist/client`. Bước kiểm đầu ra xoá file này.
- `public/robots.txt` cho phép mọi trang và có dòng `Sitemap: https://dau.codefastlabs.com/sitemap.xml`.

### Lưu chuỗi

Chuỗi lưu trong hai file `vi.ts` và `en.ts`. `vi.ts` xuất đối tượng `vi` và kiểu `Messages` dẫn từ khoá của nó. `en.ts` viết `export const en = { … } satisfies Messages`.

- Khi bản tiếng Anh thiếu một khoá, `tsc --noEmit` báo `TS2741`. Khi thừa một khoá, `tsc` báo `TS2353` (đo).
- Từ điển không bắt được chuỗi rỗng. Một test nhỏ kiểm mọi giá trị khác rỗng.
- Hai file đặt cạnh nhau và cùng thứ tự khoá, để người duyệt bản dịch đọc song song.

Trang không dùng Paraglide JS 3.2.2 (dựng theo ví dụ `start-i18n-paraglide` của TanStack) vì ba lý do đo được:

- JS nặng hơn 7,6 KB (brotli), trong đó `urlpattern-polyfill` chiếm 5,8 KB gzip.
- Khi bản tiếng Anh thiếu một câu, build vẫn đạt. Trang tiếng Anh hiện câu tiếng Việt mà không có cảnh báo nào.
- Lúc build, Paraglide tải module plugin từ `cdn.jsdelivr.net`.

### Liên kết đổi ngôn ngữ và trang 404

- Liên kết đổi ngôn ngữ là thẻ `<a>` thường. Thẻ có `hreflang` và `lang` của bản đích (ví dụ `<a href="/en" hreflang="en" lang="en">English</a>`). Trình đọc màn hình nhờ vậy đọc đúng giọng.
- Trang 404 hiện cả hai ngôn ngữ. Trang tĩnh không biết người đọc muốn bản nào. Mỗi khối có `lang` riêng và liên kết về trang chủ của ngôn ngữ đó. Route gốc dùng cùng thành phần `NotFound` làm `notFoundComponent`.
- `404.html` không có script. Vercel phục vụ file này ở mọi đường dẫn lạ, nơi router không khớp route nào. Khi trang hydrate ở `/abc/xyz`, React dựng lại cả trang và ghi lỗi #418 vào console (đo trên trang thật, Chrome 158). Trang 404 không có gì tương tác, nên bước kiểm đầu ra bỏ mọi script khỏi file này.

## 3. Vercel với đầu ra tĩnh

Phần cấu hình đọc từ tài liệu Vercel. Khi kiểm trên tên miền ngày 28/11/2026, `/` và `/en` trả 200, `/en/` chuyển 308 về `/en`, đủ bốn header bảo mật và `check-site-appcast.sh` đạt. Content-Type của `.xml` và lệnh chuyển `/en.html` sang `/en` chưa kiểm trên tên miền.

### Cấu hình

`site/vercel.json` là cấu hình của project, với Root Directory là `site`. Giá trị từng khoá nằm trong file. Các ý dưới đây ghi vì sao chọn chúng. `installCommand`, `buildCommand` và `ignoreCommand` nằm ở mục 5.

- **Header.** Mọi đường dẫn nhận `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, `X-Frame-Options: DENY` và phần CSP không phụ thuộc bản dựng (mục "Chính sách bảo mật nội dung (CSP)"). `/assets/` nhận `Cache-Control` một năm kèm `immutable`, vì Vite băm tên file theo nội dung (mục 4).
- **`framework: null`** chọn preset "Other" (tài liệu `vercel.json`). Vercel chạy `buildCommand` rồi phục vụ thư mục đầu ra như file tĩnh.
- **Không dùng Nitro.** Trang "TanStack Start on Vercel" tả cách triển khai bằng Nitro. Preset `vercel` của Nitro dựng Vercel Functions để render khi có request, nhưng trang của Dấu không render lúc chạy.
  - Nitro 3 còn có preset `vercel-static`. Đo với `nitro@3.0.261103-rc`, bản dựng ra thẳng Build Output API của Vercel và `appcast.xml` giống từng byte.
  - Prerender của TanStack Start không chạy cùng preset này. Start dò trang qua server xem trước, mà preset tĩnh không có server đó, nên build dừng với lỗi `Failed to fetch` (đo). Prerender của Nitro phải làm thay. Khi đó trang mất sitemap của Start.
  - Trên npm, nhãn `latest` của Nitro là bản RC. Nitro 3 chưa có bản ổn định.
  - Preset `vercel` của Nitro còn hỏng khi prerender (issue #6562, mở).
- **`cleanUrls: true`** phục vụ `en.html` ở `/en` và chuyển `/en.html` sang `/en`. **`trailingSlash: false`** chuyển `/en/` sang `/en` bằng mã 308. Đường dẫn có phần mở rộng như `/appcast.xml` không bị đổi (tài liệu `vercel.json`).
- **Trang 404.** Vercel tự dùng file `404.html` trong đầu ra (tài liệu "Custom 404 pages"). TanStack Start không prerender được một đường dẫn trả về 404. Trang lỗi vì vậy là một route thường `/not-found` (file `src/routes/not-found.tsx`), khai trong `pages` với `prerender: { enabled: true, outputPath: '/404.html' }` và `sitemap: { exclude: true }`. Theo số đo, đầu ra chỉ có `404.html`, không có `not-found.html`. Sitemap không có `/not-found`. Route này có `robots: noindex`.
- **Header của `appcast.xml`.** Một phản hồi 404 của Vercel ở tên miền có `cache-control: public, max-age=0, must-revalidate`. Tài liệu CDN của Vercel ghi rằng mỗi bản triển khai mới có cache mới. Header vẫn khai rõ trong `vercel.json`, vì Sparkle cần luôn đọc bản mới. Ghi trong repo thì một thay đổi mặc định của Vercel không đổi được hành vi đó. Bước so byte sau triển khai cũng kiểm header này.
- **Appcast giống từng byte.** Appcast giữ ở `site/appcast.xml`, nơi ba script phát hành đọc. Script `build` chép nó vào `dist/client/` (đo bằng `cmp`).
- **Đo lượt xem (D45).** Trang gọi `inject()` của `@vercel/analytics` 2.0.1 để đếm lượt xem và gửi sự kiện qua `createClientTracker` của `@codefast/tracking` 0.11.0 với một đích duy nhất `createVercelAnalyticsDestination({ consentRequirement: "exempt" })` và `getConsent: () => createConsentDecision([])`.
  - Theo mã `create-client-tracker.js`, khi `getConsent` trả quyết định từ chối mọi mục, tracker chỉ gửi tới đích `exempt` và không gọi `anonymousId`, nên tracker không tạo định danh nào. Bỏ `getConsent` thì tracker coi mọi đích là được phép và có gọi `anonymousId`. Cách dùng này không cần phần server của thư viện (hỏi vùng, cookie định danh), nên trang vẫn tĩnh.
  - Trên bản dựng thử có danh mục hai sự kiện viết bằng `valibot` 1.5.0, JS của chunk route tăng 2,9 KB gzip (đo). Lúc chạy, `inject()` tải thêm script của Vercel từ `/_vercel/insights/script.js` trên cùng tên miền. Ý này đọc từ mã đã build, còn kích thước script chưa đo.
  - Theo tài liệu Vercel, Web Analytics không dùng cookie và nhận diện lượt xem bằng một mã băm từ request. Mã này đổi mỗi ngày, còn dữ liệu lượt xem bị bỏ sau 24 giờ. Sự kiện tuỳ chỉnh chỉ có ở gói Pro và Enterprise. Gói Hobby có 50.000 sự kiện mỗi tháng và xem được một tháng số liệu. Phải bật Web Analytics cho từng project trong bảng điều khiển.
  - Về CSP, script và điểm nhận nằm trên cùng tên miền, nên `script-src` và `connect-src` cần có `'self'`. Ý này suy từ đường dẫn trong mã đã build, chưa đo trên Vercel.

### Chính sách bảo mật nội dung (CSP)

HTML do TanStack Start dựng có ba thẻ `<script>` nội tuyến: khôi phục vị trí cuộn, dữ liệu hydrate `$_TSR` và lời gọi khởi động (đo). Trang thêm thẻ thứ tư, script nhận ra máy không phải Mac (mục 6). Nội dung của chúng đổi theo từng bản dựng vì có tên file đã băm. `vercel.json` là file tĩnh, nên không chứa được mã băm của từng bản dựng.

Chính sách chia làm hai phần:

- **Header trong `vercel.json`** chứa những gì không phụ thuộc bản dựng: `frame-ancestors 'none'; object-src 'none'; base-uri 'none'; form-action 'none'`. Header không chứa `default-src` hay `script-src`. Nếu có, header sẽ chặn các script nội tuyến mà thẻ `<meta>` cho phép.
- **Thẻ `<meta http-equiv="Content-Security-Policy">`** do bước kiểm đầu ra chèn vào đầu `<head>` của mỗi file HTML, kèm mã băm `sha256` của từng script nội tuyến trong file đó. Thẻ có nội dung `default-src 'self'; script-src 'self' 'sha256-…'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; font-src 'self'; connect-src 'self'; manifest-src 'self'`. `style-src` cần `'unsafe-inline'`, vì React viết thuộc tính `style` thành style nội tuyến.

Đo trên trang thử đầy đủ, phục vụ với header ở trên:

- Khi có mã băm, không có vi phạm CSP nào, trang hydrate xong, nút tải nhận đúng máy và chữ còn đủ (3/3 lượt). Lighthouse đạt 100 ở cả bốn hạng mục.
- Ở lượt đối chứng bỏ mã băm, trình duyệt chặn cả ba script (`script-src-elem`) và trang không hydrate.

### Khi build hỏng

- Theo tài liệu Vercel, chỉ build thành công mới thành bản triển khai và lên tên miền chính. Build hỏng thì tên miền giữ bản cũ, kể cả appcast cũ.
- Appcast đi chung đường build với trang. Khi build của trang hỏng, commit chép appcast mới lên `main` không xuất bản được. Thao tác gỡ một mục appcast khi bản cập nhật hỏng ([`docs/internal/Releasing.md`](../Releasing.md), dòng "Bản cập nhật không cài được") cũng bị chặn.
- Một route ném lỗi trong `loader` làm `pnpm build` thoát mã 1, nhưng `dist/client` vẫn giữ các trang đã dựng trước lỗi (đo). Issue #8120 (mở) báo một đường mà trang lỗi bị bỏ qua và build vẫn thoát mã 0. Vì vậy trang không chỉ dựa vào mã thoát.

### Cách bảo vệ

Ruleset của `main` không đòi CI xanh. Bước "Công bố" đẩy thẳng lên `main`. Workflow `site.yml` chạy sau khi commit đã ở `main`, nên nó báo lỗi chứ không chặn được lỗi. Bốn lớp dưới đây là những gì thật sự chặn hay phát hiện lỗi:

1. **Vercel giữ bản cũ khi build hỏng.** Đây là lớp chặn có sẵn. Script `build` kết thúc bằng bước kiểm đầu ra (`tools/verify-output.ts`). Bước này làm build hỏng khi đầu ra sai, nên Vercel không đưa bản sai lên. Bước này kiểm các điều sau:
   - `dist/client/appcast.xml` giống từng byte `site/appcast.xml`.
   - Đầu ra có đủ trang HTML của mọi đường dẫn trong `src/data/site-map.ts` ở hai ngôn ngữ, `404.html`, `sitemap.xml` và `robots.txt`; mỗi trang có đủ mục của nó và liên kết sang mục của trang khác trỏ tới một `id` có thật.
   - Mọi `href` và `src` nội bộ trong HTML trỏ tới file có thật.
   - Mọi ảnh PNG và ICO trong đầu ra còn đúng chữ ký định dạng. Prerender dò theo cả liên kết tới file đã build (đo với một liên kết tải ảnh) và ghi đè file đó bằng phản hồi nó nhận. Vì vậy `vite.config.ts` lọc bỏ đường dẫn `/assets/` khỏi prerender, còn bước kiểm đầu ra xoá các đường dẫn đó khỏi sitemap.
   - Mọi ký tự hiện ra trong HTML nằm trong tập ký tự của phông đã cắt (mục 4).
   - Mỗi HTML có thẻ CSP với mã băm khớp mọi script nội tuyến của nó.
2. **Deployment Checks của Vercel**, nếu gói tài khoản có. Vercel giữ bản triển khai mới khỏi tên miền chính cho tới khi job của `site.yml` đạt (tài liệu "Deployment Checks"). Lớp này chặn được cả lỗi mà build không thấy, như Lighthouse dưới ngưỡng. Đây là việc trong bảng điều khiển Vercel (mục "Hiện trạng").
3. **Hook `pre-push` trên máy.** File `.githooks/pre-push` (zsh) chạy `pnpm --dir site build` khi các commit sắp đẩy có chạm `site/`. Bước build đã gồm bước kiểm đầu ra. Hook bật một lần cho mỗi bản clone bằng `git config core.hooksPath .githooks`. `scripts/dev/doctor.sh` kiểm hook đã bật chưa. Bước "Công bố" đẩy từ máy, nên hook chạy cả ở bước đó.
4. **So byte appcast sau mỗi lần triển khai**, không chỉ sau khi công bố. Script `scripts/release/check-site-appcast.sh` tải `https://dau.codefastlabs.com/appcast.xml`, so byte với `site/appcast.xml` của đúng commit đã triển khai và kiểm header `Cache-Control`. Trong `site.yml`, job này chạy theo sự kiện `deployment_status` của GitHub, chỉ khi `github.event.deployment.environment == 'Production'` và `github.event.deployment_status.state == 'success'`. Job so với file tại `github.event.deployment.sha`. Như vậy bản xem trước của nhánh khác và khoảng thời gian commit mới chưa triển khai xong không làm job báo lỗi oan. Ở bước "Công bố", script chạy sau khi Vercel báo triển khai xong và so với `origin/main`. Script có tác dụng phụ mạng.

## 4. Tailwind v4, màu và phông

### Token màu

Token màu khai báo trong `@theme` của `src/styles.css`. Khối này mở đầu bằng `--color-*: initial;` để chỉ còn token của trang. Mọi màu artboard dùng đều có token. Màu nào không thuộc bảng màu của [`docs/internal/Brand.md`](../Brand.md) thì vẫn có tên, để một màu lạ trong mã là lỗi build chứ không là một mã hex rời.

| Token | Giá trị | Dùng ở artboard |
|---|---|---|
| `paper`, `ink`, `charcoal`, `vermilion` | Giá trị của Giấy, Mực, Than, Son trong `docs/internal/Brand.md` | Nền, màu nhấn, chữ chính, dấu sắc của logo |
| `ink-soft` | `#1B3A78` | Nhãn nhỏ của mục |
| `ink-pale` | `#AFC2E8` | Chữ phụ trên nền Mực, phím mũ, trăng, móc của bàn phím vẽ |
| `title-tail` | `#6E6E73` | Vế sau của tiêu đề mục (Tro) |
| `ink-edge`, `keyboard` | `#7F99D0`, `#EBE8E1` | Viền phím sáng và thân bàn phím vẽ ở mục Cách gõ dấu |
| `card`, `field`, `keycap`, `window`, `dialog`, `snow` | `#FFFFFF` | Thẻ, ô gõ, phím, cửa sổ và hộp thoại vẽ, chữ trắng trên nút xanh và nền mã QR |
| `window-bar`, `titlebar`, `settings` | `#F3F1EC`, `#ECECEC`, `#F5F5F7` | Thanh tiêu đề và nền ô cài đặt của cửa sổ vẽ |
| `cream`, `navy`, `than`, `ink-mist` | `#F6F1E7`, `#10285A`, `#1D1D1F`, `#DDE3F2` | Chữ và nền nằm trên nền tối: Giấy trên Mực hay Than, Mực làm nền thẻ nhấn mạnh và mục Quyền riêng tư, Mực làm chữ trên nút Mực nhạt |
| `action`, `on-action` | `#10285A`, `#F6F1E7` | Nút đặc, phím lên màu, số bước và công tắc bật |
| `emphasis` | `#FFFFFF` | Nền thẻ nhấn mạnh "Dấu: thay chữ tại chỗ" |
| `hairline`, `shade` | `#000000`, `#10285A` | Viền mảnh, nền mờ trong hình vẽ macOS và màu bóng đổ của cửa sổ |
| `black` | `#000000` | Bóng (dùng với độ mờ, ví dụ `shadow-black/18`) |
| `mist` | `#F3F1EC` | Nền xen kẽ của mục |
| `linen` | `#F8F6F1` | Nền ô trong thẻ |
| `slate` | `#4A4A52` | Chữ phụ |
| `graphite`, `iron`, `smoke` | `#5A5A60`, `#3A3A40`, `#3A3A3C` | Chữ trong mô hình minh hoạ |
| `muted` | `#5C5C63` | Chữ phụ nhỏ (đạt 4,5:1 trên `mist`, điều `#6E6E73` không đạt) |
| `switch-off` | `#C7C7CC` | Công tắc tắt trong mô hình |
| `window-close`, `window-minimize`, `window-zoom` | `#FF5F57`, `#FEBC2E`, `#28C840` | Ba chấm cửa sổ macOS trong mô hình |
| `error`, `accent-purple`, `accent-green`, `accent-blue` | `#B42318`, `#5B3FA8`, `#3C8A4A`, `#2F6FDE` | Chi tiết trong mô hình minh hoạ |

Token đặt theo vai trò chứ không theo màu: `card` là nền thẻ, `cream` là chữ trên nền tối, `action` là nút đặc. Trang chỉ có giao diện sáng (D45), nên mỗi token có một giá trị.

Màu `rgba` của artboard là các màu trên cộng độ mờ, viết bằng hậu tố của Tailwind (ví dụ `bg-ink/8`, `text-cream/85`). Biến `--color-*` sinh các tiện ích `bg-paper`, `text-ink`…, còn biến `--font-*` sinh `font-*` (tài liệu Tailwind "Theme variables").

### Chiều cao dòng và hộp

Artboard để chiều cao dòng mặc định là `normal` và hộp theo `content-box`, còn Tailwind mặc định khác ở ba chỗ. `src/styles.css` đưa trang về cách của artboard, để mỗi mục cao đúng như artboard.

- Lớp nền của Tailwind đặt `line-height: 1.5` cho `html`. Trang đặt lại `normal`.
- Mỗi cỡ chữ có tên (`text-xs` tới `text-3xl`) mang chiều cao dòng riêng. Trang đặt các biến `--text-*--line-height` về `normal`, nên cỡ chữ không đổi chiều cao dòng. Chữ nào cần dòng khác thì ghi `leading-*` như artboard. `leading-relaxed` là 1,6, đúng chiều cao dòng đoạn văn của artboard.
- Lớp nền của Tailwind đặt `box-sizing: border-box` cho mọi phần tử. Phần tử nào artboard cho cao cố định cộng viền hay đệm (phím vẽ, nhãn tròn, thanh tiêu đề cửa sổ vẽ) thì ghi `box-content`.

### `.gitignore` và CSS

CSS nhập bằng `?url` như hướng dẫn Tailwind của TanStack Start. `.gitignore` ở gốc repo có `site/dist/`.

- Khi tự dò nguồn, Tailwind quét mọi file trong project, trừ những gì `.gitignore` bỏ qua (tài liệu Tailwind).
- TanStack Start build client (ghi `dist/client/`) trước rồi mới build server.
- Nếu `dist/` không bị bỏ qua, lần build server quét cả JS đã minify trong `dist/client/` và sinh ra CSS có băm khác. HTML khi đó trỏ tới một file CSS không có trong đầu ra (đo).
- Ở lượt đối chứng, khi `.gitignore` ở gốc repo có `site/dist/` hoặc CSS có `@source not '../dist'` thì HTML trỏ đúng. `source('../')`, cách nêu trong issue #7658, không đủ (đo).

### Phông

Gói `@fontsource/be-vietnam-pro` có giấy phép OFL-1.1, khớp [`docs/internal/Brand.md`](../Brand.md). Be Vietnam Pro không có bản phông biến thiên (metadata Fontsource ghi `"variable": false`). Mỗi độ đậm chia thành các tập con theo `unicode-range`. Tập `vietnamese` chỉ chứa chữ có dấu dựng sẵn, nên chữ tiếng Việt cần cả tập `latin` lẫn tập `vietnamese`. Artboard dùng đủ năm độ đậm (400 đến 800), nên trang giữ đủ năm.

| Phông | Tải về | LCP | CLS | Hiệu năng |
|---|---|---|---|---|
| Năm độ đậm, tập con đầy đủ của Fontsource | 168,5 KB | 0,86 s | 0 | 100 |
| Năm độ đậm, cắt theo ký tự của trang | 105,4 KB | 0,87 s | 0 | 100 |
| Năm độ đậm, cắt, preload hai file độ đậm 800 của `<h1>` | 105,4 KB | 0,87 s | 0 | 100 |
| Ba độ đậm (400, 700, 800), tập con đầy đủ | 101,0 KB | 0,86 s | 0 | 100 |

Số đo trong bảng dùng cấu hình điện thoại. CLS bằng 0 là số đo, không phải hệ quả tất yếu của `font-display: swap`. Trên máy tính, phông thay vào vẫn gây CLS 0,032 (mục 1).

**Cắt phông.**

- Script `tools/subset-fonts.ts` chạy trước `vite build` trong script `build` (`"build": "node tools/subset-fonts.ts && vite build && node tools/verify-output.ts"`).
- Script dùng gói `subset-font` (giấy phép BSD-3-Clause, dùng HarfBuzz) cắt từng file woff2 của Fontsource, giữ `unicode-range`. File ra ghi vào `site/src/fonts/`, kèm `site/src/fonts/Fonts.css` và danh sách ký tự đã giữ (`site/src/fonts/Charset.txt`).
- Vite băm tên file theo nội dung, nên khi tập ký tự đổi thì tên file đổi và cache cũ không dùng nhầm.
- `site/src/fonts/` nằm trong `.gitignore`. File trong đó sinh lại ở mỗi lần build từ gói Fontsource đã ghim, nên không có bản commit nào để lệch với nội dung.
- Đầu vào gồm mọi nguồn chữ của trang: `src/i18n/vi.ts`, `src/i18n/en.ts`, các file dữ liệu ở mục 8, chữ trong `src/models/` và toàn bộ ASCII in được.
- Bước kiểm đầu ra so mọi ký tự trong phần chữ của HTML đầu ra với `Charset.txt`. Một ký tự nằm ngoài tập là lỗi build, nên chữ thêm từ một nguồn mới không thể hiện bằng phông dự phòng mà không ai biết.

**Phông dự phòng chỉnh theo kích thước.** Trên máy chạy Ubuntu của GitHub, Lighthouse CI đo CLS 0,159 ở `/en` (3/3 lượt, 24/11/2026), còn trên máy Mac là 0. Báo cáo của CI ghi nguyên nhân là "Web font loaded". Lần vẽ đầu xảy ra ở 314 ms, còn mười lăm file phông tải xong khoảng 1000 ms, nên chữ hiện trước bằng phông dự phòng của Linux rồi mới đổi sang Be Vietnam Pro. Khối chữ ở hero đổi chiều cao và đẩy khối hoạt ảnh bên dưới (hero xếp một cột trên điện thoại). Trên Mac, phông tải xong trước khi hết thời gian chờ nên không có lần đổi này. Vì vậy `styles.css` khai "Be Vietnam Pro Fallback" là Arial, trên Linux là Liberation Sans cùng kích thước, chỉnh bằng `size-adjust` và `ascent-override`/`descent-override` cho khớp Be Vietnam Pro. Các hệ số đo bằng Chrome trên một đoạn chữ Anh và Việt ở cỡ 1000 px. Bản thường (400 so với Arial) có `size-adjust` 107,54%, ascent 92,99% và descent 24,64%. Bản đậm (800 so với Arial Bold) có 105,96%, 94,37% và 25,01%. Lượt đo trên máy Mac với phông tải chậm thật (`throttlingMethod=devtools`, 2 lượt mỗi bản) cho kết quả như sau. Khi không có phông dự phòng này, `/en` dịch 0,111 và 0,122 ở đúng phần tử CI báo. Khi có phông này, cả hai lượt còn 0,029.

Preload không đổi LCP (đo), nên không thêm. Vite đặt file phông vào `dist/client/assets/` cùng tên miền, nên trang không gọi bên thứ ba.

## 5. Công cụ và CI

- **Workflow `site.yml`** chạy trên `ubuntu-latest` cho mọi pull request và mọi lần đẩy có chạm đầu vào của trang hay chính file workflow. Đầu vào của trang là `site/**` cùng ba file dữ liệu nằm ngoài `site/` mà trang đọc lúc build: `Apps/Dau/Resources/CompatibilityList.json`, `Apps/Dau/Resources/Supporters.json` và `Resources/Brand/AppIcon.svg`. Action ghim bằng SHA và quyền chỉ là `contents: read`, như `test.yml`.
  1. `pnpm/action-setup` không đặt `version`, để dùng bản ghi ở `packageManager`. `actions/setup-node` dùng `node-version-file: site/package.json`, đọc `engines.node`.
  2. `pnpm install --frozen-lockfile`.
  3. `pnpm typecheck` (`tsc --noEmit`).
  4. `pnpm lint` (`oxlint --deny-warnings`) và `pnpm format:check` (`oxfmt --check`).
  5. `pnpm build`, gồm cắt phông và bước kiểm đầu ra.
  6. `pnpm check-download` (`tools/check-download.ts`) bấm các nút tải trong Chrome headless, ở `/` và `/en`, trên Mac và trên điện thoại giả lập: nút tải đúng một lần, nạp lại trang không tải lần nữa, điện thoại mở bảng chia sẻ với đúng địa chỉ, địa chỉ cũ dẫn tới đúng mục và ô tìm ứng dụng trả lời đúng. Script tự trả lời yêu cầu tải tệp, không tải DMG thật. Bước kiểm đầu ra và Lighthouse không bấm nút nào, nên thiếu bước này thì đường tải về hỏng mà CI vẫn xanh.
  7. `pnpm check-motion` (`tools/check-motion.ts`) cuộn trang trong Chrome headless ở `/`, `/en` và các trang riêng: tiêu đề Hero không mất chữ nào khi dấu rơi, cảnh cuộn ở mục Cách hoạt động bấm đúng phím và ra đúng chữ ở sáu nấc cuộn, hai cửa sổ của mục So sánh hiện cùng một câu và dừng được, bật giảm chuyển động thì không hoạt ảnh nào chạy và không chỗ nào bị ẩn.
  8. Lighthouse CI (`@lhci/cli`) đo `/`, `/en` và bốn trang riêng tiếng Việt bằng `pnpm lighthouse` (`lhci autorun`, sau khi xoá báo cáo của lần chạy trước trong `site/lighthouse-reports/`), qua `tools/serve-dist.ts`, `numberOfRuns: 3`. Script này phục vụ `dist/client` như Vercel: đường dẫn sạch, `404.html`, header của `vercel.json` và nén brotli. Server tĩnh có sẵn của LHCI (`collect.staticDistDir`) chỉ phục vụ trang tiếng Anh ở `/en.html`. Router không biết đường dẫn đó nên dựng trang 404 thay vào. LCP khi đó lên 2,7 s (đo).
     - Phần `assert` đặt bốn hạng mục ở mức `["error", {"minScore": 0.95}]` với `aggregationMethod: "median"`.
     - Phần `assert` thêm ngưỡng số liệu: `largest-contentful-paint` tối đa 2500 ms, `total-blocking-time` tối đa 200 ms, `cumulative-layout-shift` tối đa 0,1. Điểm số trên máy chạy chung có thể dao động, còn ngưỡng số liệu cho biết chỉ số nào hỏng.
     - `upload.target` là `filesystem`. Workflow tải kết quả lên làm artifact. Đích `temporary-public-storage` đẩy báo cáo lên kho công khai, nên không dùng.
  9. Job so byte appcast sau triển khai (mục 3), chạy theo `deployment_status`.
- **Vercel chỉ dựng khi đầu vào của trang đổi.** `ignoreCommand` trong `site/vercel.json` so commit đang dựng với commit của lần triển khai thành công trước (`VERCEL_GIT_PREVIOUS_SHA`), xét cùng danh sách đầu vào như `site.yml` và thêm `docs/Overview.md`, file mà job so byte appcast kiểm. Không có gì đổi thì lệnh thoát 0 và Vercel huỷ bản dựng, nên commit chỉ đổi mã Swift hay tài liệu không tạo bản triển khai và không chạy job so byte appcast. Lệnh so với lần triển khai trước chứ không với `HEAD^`, nên một lần đẩy nhiều commit vẫn dựng khi commit đổi trang không nằm cuối. Bản clone của Vercel chỉ sâu 10 commit, nên lệnh tải riêng commit của lần triển khai trước rồi mới so. Khi không so được (biến trống ở lần triển khai đầu của một nhánh, commit cũ không còn trên GitHub), lệnh thoát 1 và Vercel vẫn dựng.
- **Nhánh của Dependabot không có bản xem trước.** `git.deploymentEnabled` trong `site/vercel.json` tắt triển khai cho `dependabot/**`, vì `site.yml` đã dựng và kiểm trang ở mỗi pull request đó. GitHub không cho lọc `deployment_status` theo môi trường, nên mỗi bản xem trước đều để lại một lượt `site.yml` bị bỏ qua.
- **`test.yml` không thêm `paths-ignore`.** `check-release-gate.sh` đòi workflow Test đạt trên đúng commit mang tag. Nếu Test bỏ qua commit chỉ đổi `site/`, một tag đặt lên commit đó không có kết quả Test nào và bản phát hành bị từ chối.
- **Ghim Node và pnpm.** `package.json` có `"engines": { "node": "26.x" }` và `"packageManager": "pnpm@12.30.1"`.
  - Dependabot nâng các gói trong `site/` nhưng không nâng `packageManager`. `scripts/dev/doctor.sh` cảnh báo khi bản ghim cũ hơn pnpm đã cài trên máy. Lệnh `pnpm self-update` chạy trong `site/` nâng `packageManager` và `pnpm-lock.yaml` lên pnpm mới nhất.
  - Về Node trên Vercel, tài liệu Vercel nói `engines.node` ghi đè phiên bản Node của project. 26.x là phiên bản mặc định đang có (cùng 24.x và 22.x). Project đặt Node 26.x (`vercel api /v9/projects/dau`). `npm run build` cũng chạy xong trên Node 26.1.0 ở máy phát triển. Vì vậy Node không gây lỗi build trên Vercel.
  - Về pnpm trên Vercel, Vercel chọn bản pnpm theo `lockfileVersion`. Giá trị `9.0` ứng với pnpm 9 hoặc 10. Hai bản này không đọc được lockfile hai tài liệu của pnpm 12 (lỗi `ERR_PNPM_BROKEN_LOCKFILE`). Corepack không dùng được ở đây vì hai lý do. Theo tài liệu Vercel, `packageManager` phải nằm trong `package.json` ở gốc repo, còn `package.json` của Dấu nằm ở `site/` (log build của Vercel ghi `package.json is missing "packageManager"`). Ngoài ra, Corepack là tính năng thử nghiệm của Node. Vì vậy `installCommand` gọi `npx pnpm@<phiên bản>` với phiên bản đọc từ `packageManager`, để phiên bản pnpm chỉ ghi ở một chỗ. `buildCommand` là `npm run build` để không phụ thuộc pnpm mà Vercel chọn.
  - Trên GitHub Actions, `actions/setup-node` đọc `engines.node` qua `node-version-file`, còn `pnpm/action-setup` đọc `packageManager` khi không có `version`.
- **Lint: oxlint.** Cấu hình `.oxlintrc.json` bật plugin `react`, `typescript` và `jsx-a11y`. File này có `ignorePatterns: ["src/routeTree.gen.ts"]`. `--deny-warnings` biến cảnh báo thành lỗi (đo: một `<img>` thiếu `alt` làm lệnh thoát mã 1).
- **Format: oxfmt.** Cấu hình `.oxfmtrc.json` có `ignorePatterns: ["src/routeTree.gen.ts", "src/data/*.json"]` và `sortTailwindcss: { "stylesheet": "./src/styles.css" }`. Các file dữ liệu nằm trong danh sách bỏ qua vì do script phát hành và người viết test ghi, không theo định dạng của oxfmt.
  - Theo số đo, `stylesheet` cho oxfmt đọc token trong `@theme`, nên `text-ink zzz-unknown p-4 bg-paper flex mt-2` thành `zzz-unknown mt-2 flex bg-paper p-4 text-ink`. Khi không có `stylesheet`, oxfmt coi `bg-paper` và `text-ink` là class lạ và để chúng ở đầu.
  - oxfmt còn dưới 1.0, nên phiên bản ghim chính xác và cập nhật qua Dependabot như các gói khác.
- **Cập nhật phụ thuộc: Dependabot.** Theo tài liệu GitHub, Dependabot hỗ trợ pnpm từ bản 7 tới bản 12. File `.github/dependabot.yml` có hai mục:
  - Mục `npm` cho `/site` chạy hằng tuần. Mục này gộp `@tanstack/*` thành một nhóm và Vite, Vitest với Tailwind thành một nhóm, vì các gói TanStack phụ thuộc lẫn nhau theo phiên bản chính xác.
  - Mục `github-actions` cho `/`.
- **Phiên bản chính xác.** `package.json` ghim phiên bản chính xác, vì TanStack Start ra bản thường xuyên (mục 7) và các gói `@tanstack/start-*` đi theo cặp.
- **Ảnh chụp để đối chiếu với artboard (D9).** `pnpm screenshots` (`tools/screenshots.ts`) chụp bản build trong `site/dist` bằng `puppeteer-core` và Chrome headless, qua `tools/serve-dist.ts` mà script tự mở rồi tắt. Đường dẫn Chrome lấy từ `CHROME_PATH`, mặc định là bản cài chuẩn của macOS. Mặc định script chụp thanh điều hướng (`nav`) và mọi mục của mọi trang ở hai ngôn ngữ, rộng 1280 px và 390 px, cộng ảnh trọn từng trang. Danh sách mục nằm ở `src/data/site-map.ts`. Test đối chiếu danh sách đó với `src/sections/`. Script tắt chuyển động (`prefers-reduced-motion: reduce`), nên mục Cách hoạt động ra dạng ba thẻ. `--section <mã mục>` (lặp được) chỉ chụp các mục đó, không chụp cả trang. `--out <thư mục>` đổi nơi ra. Nơi ra mặc định là `build/site-screenshots/` ở gốc repo. Script xoá thư mục ra trước khi chụp. Ảnh không commit. Tên file là `<ngôn ngữ>-<mục>-<rộng>.png`. Ảnh trọn trang có mục là `page-home`, `page-guide`… Cần chạy `pnpm build` trước.
- **`.gitignore`** có `site/node_modules/`, `site/dist/`, `site/src/fonts/`, `site/.tanstack/`, `site/.lighthouseci/`, `site/lighthouse-reports/` và `site/.vercel/`. `src/routeTree.gen.ts` có trong repo, theo FAQ của TanStack Router.
- **Tên file.** Tên file theo quy ước chung của repo ([`CodeConventions.md`](../CodeConventions.md), mục "Tên file"). Mỗi file thành phần React chứa một thành phần cùng tên (`DownloadButton.tsx`). Riêng `Icons.tsx` gom các biểu tượng. Test mang tên module nó kiểm (`viet-qr.test.ts`). Tên do công cụ hay URL quy định giữ nguyên: tệp cấu hình, `router.tsx` và tệp route của TanStack Router (`__root.tsx`, `{-$locale}/index.tsx`, `not-found.tsx`, vì tên tệp route là đường dẫn), `subset-font.d.ts` (tên gói npm), `vi.ts` và `en.ts` (mã ngôn ngữ), `appcast.xml` và mọi file trong `public/` (tên là địa chỉ URL).
- **Import.** Mã trong `site/` import qua alias trong mục `imports` của `package.json`, không dùng đường dẫn tương đối và không ghi đuôi `.ts`. `#…` trỏ tới `src/` (ví dụ `#i18n/locale`), `#tools/…` trỏ tới `tools/`, còn `#site/…` trỏ tới gốc `site/`, ví dụ `#site/appcast.xml` cho feed. Feed dùng mẫu có `*` chứ không dùng khoá cố định, vì server dev so cả chuỗi `#appcast.xml?raw` với khoá nên không khớp (đo bằng `pnpm dev`). Đích của `#*` là mảng `["./src/*", "./src/*.ts", "./src/*.tsx"]`. Vite và Vitest khớp đích đầu rồi tự dò đuôi. TypeScript không dò đuôi cho đích của `imports` (đo bằng `tsc --traceResolution`), nên nó bỏ qua đích đầu và lấy đích có đuôi. Vì vậy `tsconfig.json` không cần `paths`. `#tools/*` ghi sẵn đuôi `.ts` trong đích, vì các bước trong `tools/` chạy thẳng bằng Node và Node không dò đuôi. Test chạy bằng Vitest, vì test nạp mã của `src/`. File dữ liệu của app nằm ngoài gói `site/` nên vẫn import bằng đường dẫn tương đối, vì đích của `imports` không ra ngoài gói được.

## 6. Tương tác nhỏ

Ba tương tác viết thành thành phần React.

- **Nhận ra máy không phải Mac.**
  - Theo dữ liệu tương thích của MDN, `navigator.userAgentData` có từ Chrome 90 (`platform` từ Chrome 93) và các trình duyệt nhân Chromium. Firefox và Safari không có API này.
  - Safari trên iPad mặc định ở chế độ máy tính. Khi đó chuỗi User-Agent giống Safari trên macOS (blog WebKit, Safari 13). Mã WebKit (`WebPageProxyIOS.mm`) đặt `navigator.platform` là `"MacIntel"`.
  - Mã WebKit (`Navigator::maxTouchPoints`) trả về 5 trên thiết bị cảm ứng iOS và 0 trên Mac, nên `maxTouchPoints > 1` tách được iPad ra.
  - Mã kiểm theo thứ tự sau. Nếu có `userAgentData` thì dùng `platform === 'macOS'`. Nếu không có, máy là Mac khi chuỗi User-Agent có `Macintosh` và `maxTouchPoints < 2`.
  - HTML dựng sẵn luôn ở trạng thái "máy Mac", vì đó là trạng thái của người tải thật. HTML chứa cả ba trạng thái. Một script nhỏ trong `<head>` (`src/components/platform.ts`) đặt `data-platform` lên `<html>` trước lần vẽ đầu: `phone` khi máy không phải Mac có `navigator.share` và con trỏ thô (`pointer: coarse`), `other` ở các máy còn lại. CSS theo thuộc tính đó chọn trạng thái để hiện. Trên điện thoại, câu nói cách gửi trang sang Mac nằm ngay dưới nút ở hero, trong màn hình đầu. Nếu câu đó chèn vào sau khi hydrate, hoạt ảnh bên dưới bị đẩy xuống (suy luận). Khi quyết định trước lần vẽ đầu, CLS là 0 ở cả hai trang với cấu hình điện thoại của Lighthouse (đo).
  - Trang chỉ đọc các giá trị này trên máy người đọc, không gửi đi và không lưu lại.
- **Nút sao chép.** Nút dùng `navigator.clipboard.writeText`. MDN ghi API này là "Baseline: Widely available" từ tháng 3/2020 và chỉ chạy trong secure context. Nút bắt lỗi `NotAllowedError` để không hỏng. Một vùng `aria-live="polite"` báo "Đã sao chép liên kết" cho trình đọc màn hình.
- **Nút "Gửi sang máy Mac".** Nút gọi `navigator.share` với tiêu đề và địa chỉ của trang. Người đọc đóng bảng chia sẻ thì trình duyệt báo `AbortError` và nút không làm gì; lỗi khác thì nút sao chép liên kết như nút sao chép.
- **Đổi ngôn ngữ.** Trang dùng liên kết thường (mục 2). Liên kết này cũng là cách `crawlLinks` tìm ra trang tiếng Anh lúc prerender.
- **`<details>`** là HTML thuần, không cần JS. Câu trả lời mở dần bằng CSS (`::details-content` cùng `interpolate-size`); trình duyệt chưa có thì mở ngay.
- **Hoạt ảnh theo cuộn.** Cảnh ở mục Cách hoạt động là CSS thuần, không có JS: `animation-timeline` gắn từng hoạt ảnh vào thanh cuộn, `animation-range` đặt trên từng phần tử nói đoạn cuộn của nó. Chrome có từ bản 115, Safari từ bản 26, Firefox từ bản 159 (dữ liệu tương thích của MDN, đọc ngày 26/12/2026); trình duyệt cũ hơn nhận ba thẻ. Trang giữ cả hai bản trong HTML và CSS chọn một, vì khoảng 25% người dùng Safari trên iPhone và 38% trên Mac còn dùng bản chưa hỗ trợ (caniuse, số liệu ngày 17/12/2026).
- **Dấu rơi vào chữ** cũng là CSS thuần. Mỗi chữ có dấu nằm trong một `<span>`; hai phần tử giả vẽ chữ trần và phần dấu, cắt ra từ chính chữ đó bằng `clip-path`. Khoảng cách tính theo hộp dòng của Be Vietnam Pro (cao 1,265 em), và phông thay thế có cùng số đo nên cắt vẫn đúng khi phông chưa tải xong.
- Đo ngày 27/12/2026 trên máy M3 Max, Chrome 159 headless: Lighthouse giữ 100 ở mọi hạng mục, LCP 0,91 s, thời gian chặn tối đa 2 ms, CLS tối đa 0,002. Cuộn hết trang chủ trong 5 giây ở cỡ máy tính và cỡ điện thoại, không khung hình nào quá 17 ms, kể cả khi CPU chậm bốn lần. Trang chạy đúng ở Firefox 162.0.1 (không khung hình nào quá 19 ms), ở Safari 26.5 và 18.4 của iPhone giả lập và trong WebKit của macOS 27.3; chưa thử trên iPhone thật.

## 7. Rủi ro lâu dài

- **Nhịp phát hành.** `@tanstack/react-start` ra 20 bản trong 13 tuần tính tới 24/11/2026, khoảng 1,5 bản mỗi tuần. Nhịp này chậm hơn đầu năm 2026: tháng 1 có 69 bản, tháng 10 có 6 bản. Phiên bản chính vẫn là 1.x.
- **Thay đổi không tương thích gần đây.** Bản phát hành gộp ngày 12/10/2026 bỏ API `inputValidator` đã lỗi thời. Trang tĩnh không dùng server function nên không bị ảnh hưởng.
- **Mức chín.** Trang tài liệu Static Prerendering không có cảnh báo thử nghiệm. Deferred Hydration (`Hydrate`), `inlineCss` và Server Components ghi là thử nghiệm.
- **Issue còn mở ngày 24/11/2026 chạm tới trang của Dấu:**
  - #8120 báo một đường mà trang lỗi vẫn để build thoát mã 0.
  - #8516 báo liên kết dạng `/#section` bị dò như trang riêng và lọt vào sitemap. Trang của Dấu dùng `#section` (mục 2).
- **Chuỗi cung ứng.** Một gói npm chạy lúc build có thể sửa `dist/client/appcast.xml` (bảng ở mục 8).
- **Cách giảm rủi ro.**
  - Trang ghim phiên bản chính xác.
  - Dependabot gộp bản cập nhật hằng tuần. Mỗi pull request chạy `site.yml` gồm Lighthouse CI và kiểm đầu ra.
  - Trang chỉ dùng tính năng không ghi là thử nghiệm.
  - Một job so appcast trên tên miền với `origin/main` sau mỗi lần triển khai.

## 8. Repo, cấu trúc thư mục và dữ liệu

Trang nằm trong repo của Dấu, ở thư mục `site/`, không tách repo riêng. Thư mục `site/` là gốc project Vercel của appcast ([`docs/internal/Roadmap.md`](../Roadmap.md) mục M8).

**Ràng buộc cố định.** App đọc feed ở `https://dau.codefastlabs.com/appcast.xml`. Địa chỉ này ghi trong `project.yml` (`DAU_SPARKLE_FEED_URL`) và đi vào `Info.plist` của mọi bản đã phát hành, nên không đổi được. Project Vercel nào giữ tên miền thì phải phục vụ appcast.

| Tiêu chí | Chung repo, `site/` | Repo riêng cho trang |
|---|---|---|
| Appcast | Bước công bố commit `site/appcast.xml` lên `main`. `check-appcast.sh` và `promote-release.sh` đọc `origin/main:site/appcast.xml`. Không đổi gì. | Appcast phải nằm ở repo của trang. Mỗi bản phát hành commit vào hai repo. Ba script phát hành phải đọc repo kia. Cách khác là cho Vercel chuyển `/appcast.xml` sang file trên GitHub, nên feed phụ thuộc thêm một máy chủ. |
| Dữ liệu dùng chung | Trang đọc lúc build đúng file mà app và test dùng (mục "Dữ liệu lúc build"). Một commit sửa cả nguồn lẫn trang. Theo tài liệu Vercel, bản dựng mặc định đọc được file ngoài Root Directory. | Phải chép dữ liệu sang, dùng submodule hay tải từ repo kia lúc build. Hai bản có thể lệch mà không CI nào báo. |
| Canvas | Artboard (`docs/canvas/`), nội dung (`docs/internal/Website.md`) và mã nằm trong cùng một diff, đúng luật "canvas trước, mã sau". | Artboard và mã ở hai repo. |
| Bản dựng thừa | `ignoreCommand` của Vercel và bộ lọc đường dẫn của `site.yml` chỉ dựng khi đầu vào của trang đổi (mục 5). | Không có. |
| Khoá ký và bí mật | Phụ thuộc npm chỉ chạy trong `site.yml` (quyền `contents: read`, không dùng bí mật) và trên máy build của Vercel. `release.yml` dùng khoá ký nhưng không cài gì từ npm. Workflow do pull request của Dependabot kích hoạt không nhận Actions secrets (tài liệu GitHub). | Tách hẳn phụ thuộc npm khỏi repo giữ khoá ký. |
| Chuỗi cung ứng của appcast | Một gói npm chạy lúc build trên Vercel có thể sửa `dist/client/appcast.xml` và cả bước kiểm byte chạy cùng bản dựng đó. Feed không ký. `SURequireSignedFeed` không có trong `project.yml` hay `Info.plist`. `docs/internal/Releasing.md` cũng ghi Dấu không đặt khoá này. Sparkle vẫn kiểm chữ ký EdDSA của từng DMG, nên feed bị sửa không cài được một DMG lạ. Feed bị sửa vẫn có thể bớt mục hay đổi thông tin của mục (suy luận từ tài liệu Sparkle về `SURequireSignedFeed`). Biện pháp là bước so byte sau triển khai (mục 3), chạy ngoài máy build của Vercel và so với `origin/main`. | Rủi ro như bên trái, vì appcast vẫn đi qua bản dựng có npm. |
| Nhịp thay đổi | Pull request cập nhật npm của Dependabot nằm chung danh sách với mã Swift. | Tách riêng. |
| CI macOS và số build | Mỗi lần đẩy lên `main` chạy workflow Test trên runner macOS, 3–6 phút (sáu lần chạy gần nhất ngày 24/11/2026), kể cả commit chỉ đổi `site/` hay tài liệu. `test.yml` không lọc được đường dẫn vì `check-release-gate.sh` đòi Test đạt trên commit mang tag. Số build bằng mười lần số commit ([`docs/internal/Releasing.md`](../Releasing.md), đoạn "Số build"), nên commit của trang làm số build tăng. Số build chỉ cần tăng dần nên điều này không hỏng gì. | Commit của trang không chạy Test macOS và không đổi số build. |

**Kết luận.** Repo riêng chỉ được hai điều. Thứ nhất, phụ thuộc npm không nằm cạnh khoá ký. Thứ hai, pull request cập nhật npm không lẫn với mã Swift. Điều thứ nhất đã có biện pháp: không job nào vừa cài npm vừa đọc bí mật. Đổi lại, repo riêng làm vỡ quy trình appcast đang chạy và tách dữ liệu mà D39 bắt dùng chung. Vì vậy trang nằm trong repo của Dấu. `release.yml` không cài phụ thuộc của `site/`. Mọi workflow chạm `site/` không dùng bí mật.

### Dữ liệu lúc build

Mọi ô số liệu và lời hứa trên trang ([`docs/internal/Website.md`](../Website.md)) đọc lúc build từ một file trong repo. Ô nào chưa có dữ liệu thì giữ dạng `[…]`, theo N5 (Chỉ hứa điều đã kiểm chứng). Bước kiểm đầu ra liệt kê mọi ô còn `[…]` trong log build, để thấy trang đang chờ dữ liệu gì.

| Ô trên trang | Nguồn | Ai ghi, khi nào |
|---|---|---|
| Phiên bản, ngày phát hành, dung lượng, địa chỉ tải DMG | Mục đã chọn trong `site/appcast.xml`: `sparkle:shortVersionString` và tiêu đề, `pubDate`, `length` và `url` của `enclosure` | Bước "Công bố" (đã có) |
| SHA-256 của DMG | `site/src/data/checksums.json`, khoá là `sparkle:version` của mục | `build-release.sh` ghi file này thành tài sản của bản nháp. Bước "Công bố" commit nó cùng `appcast.xml`. Appcast không có SHA-256, chỉ có chữ ký EdDSA. |
| Lệnh Homebrew và nút "Sao chép" của nó | `site/src/data/distribution.json`, trường `homebrewCask` (mặc định `false`) | Commit đổi sang `true` khi cask có thật trong `codefastlabs/homebrew-tap` (D6 (Phát hành)) |
| Nút "Ủng hộ qua GitHub Sponsors" và dòng chú thích của nó | `site/src/data/distribution.json`, trường `githubSponsors` (mặc định `false`) | Commit đổi sang `true` khi tài khoản Sponsors của `codefastlabs` nhận ủng hộ (D39 (Ủng hộ dự án)) |
| Mã VietQR, người nhận, ngân hàng | `site/src/data/distribution.json`, trường `vietQR` (người nhận, ngân hàng, mã ngân hàng, số tài khoản, mã dịch vụ). Trang dựng mã từ các trường này (`site/src/data/viet-qr.ts`) và vẽ ngay khi tạo trước, nên không có ảnh mã nào nằm trong repo | Người bảo trì, khi đổi tài khoản nhận (D39 (Ủng hộ dự án)) |
| Trạng thái mục tiêu tài khoản Apple | `site/src/data/distribution.json`, trường `appleDeveloperAccount` (`fundraising` hoặc `funded` kèm `registeredOn`) | Người bảo trì, khi đã đủ tiền và đã đăng ký tài khoản (D39) |
| Số ca test engine | `site/src/data/measurements.json`, trường `engineTests` (số ca, commit, ngày) | Bước chạy bài tải nặng của quy trình phát hành |
| Thời gian Dấu xử lý một phím, bộ nhớ RSS | `site/src/data/measurements.json`, trường `heavyLoad` (`tag` là tag của bản phát hành đã đo; `keys` là số phím của mọi ô Dấu, lúc rảnh lẫn dưới tải, `p99Ms` và `slowestMs` là p99 và phím chậm nhất trong số đó; RSS MB, máy, phiên bản macOS, ngày, commit, `apps` là tên ngắn của các ứng dụng đã gõ thử như "Chrome" hay "VS Code"), theo D42 (Ngưỡng hiệu năng) | `scripts/selftest/load/heavy.sh --record --tag <tag>` ghi trường này từ đầu ra của lượt chạy (`docs/internal/Releasing.md`, "Đường beta", bước 3) |
| Tình huống dễ hỏng chữ và số nơi gõ đúng | `site/src/data/measurements.json`, trường `typing` (`tag`; `cases` ghi mỗi ca gõ đúng và sai ở ứng dụng nào, theo tên ứng dụng của `run.sh`; máy, phiên bản macOS, ngày, commit). Ca nào thuộc tình huống nào và câu mẫu nằm ở `site/src/data/typing-moments.json` | `scripts/selftest/typing/regression.sh --all --changed --record --tag <tag>` ghi trường này (`docs/internal/Releasing.md`, "Đường beta", bước 3) |
| Khoảng nghỉ ngắn giữa hai phím của người gõ | `site/src/data/typing-pace.json` (p10, số lần nghỉ, máy, ngày) | Phiên đo nhịp gõ ở [`Compatibility.md`](../Compatibility.md) mục 4.2 |
| Số ứng dụng đã đo, danh sách ứng dụng kèm kết quả, ứng dụng mang nhãn "Đề xuất" | `Apps/Dau/Resources/CompatibilityList.json`, file app đọc qua `CompatibilityList.bundled()` | Phiên đo tương thích. Trang đọc các trường `measured`, `inPlaceCorrect`, `underlineCorrect` và `measuredMacOS` của từng mục, cùng danh sách `webApps` cho trang web đã đo (không có bundle ID). `init(from:)` của `CompatibilityList` chỉ đọc theo các khoá nó khai báo, nên thêm trường không đổi hành vi của app (đọc mã). |
| Ứng dụng quen thuộc chưa đo | `site/src/data/untested-apps.json`, theo tên ở `Compatibility.md` mục 3; test đòi dòng đó ghi "chưa đo" | Phiên đo tương thích, xoá tên khi đo xong |
| Nhóm của từng ứng dụng đã đo (trình duyệt, thư và tin nhắn, ghi chú và văn bản, soạn thảo mã, dòng lệnh, thiết kế và dựng phim, trợ lý AI) | `site/src/data/app-categories.json`, khoá là tên tiếng Anh trong `CompatibilityList.json`. Ứng dụng đã đo mà thiếu nhóm làm bản dựng lỗi (`groupByCategory` trong `site/src/data/compatibility.ts`, test `site/tests/compatibility.test.ts`) | Phiên đo tương thích, khi đo một ứng dụng mới |
| Tên người ủng hộ | `Apps/Dau/Resources/Supporters.json`, một file cho app, trang và ghi chú phát hành theo D39 | Người duy trì, khi người ủng hộ đồng ý |
| Khoản đã chi | `site/src/data/expenses.json` (ngày, khoản chi, số tiền), chỉ ghi khoản đã chi (D39). Danh sách trống thì trang ẩn phần này. | Người duy trì, khi đã chi |
| Ví dụ chữ trong mô hình minh hoạ | `site/src/data/typing-examples.json` (chuỗi phím, kiểu gõ, chữ mong đợi) | Người viết trang. Test engine `WebsiteExamplesTests` đọc cùng file này và kiểm engine gõ ra đúng chữ đó, như `ExternalCasesTests` đọc file trong `docs/internal/research/`. Ví dụ trên trang và engine không thể lệch nhau. |

**Luật chọn mục appcast** (D6, D7 (Cập nhật và loại bản dựng)):

- Mục có `<sparkle:channel>beta</sparkle:channel>` là bản beta. Mục không có thẻ kênh là bản chính thức.
- Nếu appcast có ít nhất một bản chính thức, trang dùng bản chính thức có `sparkle:version` lớn nhất. Nếu chưa có, trang dùng bản beta có `sparkle:version` lớn nhất.
- Nếu appcast chưa có mục nào, mọi ô của mục tải về giữ `[…]`. Nút tải trỏ tới trang Releases của GitHub.

Cấu trúc thư mục:

```
site/
├─ appcast.xml              # feed Sparkle, bước công bố ghi; build chép nguyên byte vào dist/client/
├─ package.json             # engines.node, packageManager, phiên bản ghim chính xác; pnpm-lock.yaml đi kèm
├─ vite.config.ts           # tanstackStart (prerender, pages, sitemap), tailwindcss, viteReact
├─ vercel.json              # mục 3
├─ tsconfig.json
├─ .oxlintrc.json  .oxfmtrc.json
├─ lighthouserc.json        # mục 5
├─ public/                  # chép nguyên vào đầu ra: favicon, ảnh Open Graph, robots.txt, app/ (ảnh cửa sổ app của mục Bắt đầu, mục Cài đặt và trang /downloading)
├─ tools/                   # bước build viết bằng TypeScript, chạy bằng Node
│  ├─ subset-fonts.ts        # cắt phông theo mọi nguồn chữ, chạy trước vite build (mục 4)
│  ├─ verify-output.ts       # kiểm đầu ra, chèn CSP, xoá lastmod và pages.json (mục 3)
│  ├─ serve-dist.ts          # phục vụ dist/client như Vercel cho Lighthouse CI, ảnh chụp và check-download (mục 5)
│  ├─ check-download.ts      # pnpm check-download: bấm thử đường tải về (mục 5)
│  ├─ check-motion.ts        # pnpm check-motion: cuộn thử chuyển động (mục 5); dùng chung built-site.ts với check-download
│  ├─ export-images.ts       # ảnh Open Graph từ artboard (mục 2)
│  ├─ export-app-images.ts   # pnpm export-app-images: ảnh cửa sổ app 1x và 2x từ artboard của app, tiếng Việt vào public/app/, tiếng Anh (chữ lấy từ String Catalog) vào public/app/en/
│  └─ screenshots.ts         # pnpm screenshots; screenshot-plan.ts tính danh sách ảnh (mục 5)
└─ src/
   ├─ router.tsx            # createRouter, trailingSlash: 'never'
   ├─ routeTree.gen.ts      # plugin sinh, có commit
   ├─ styles.css            # @import 'tailwindcss', @theme, nạp fonts/Fonts.css
   ├─ fonts/                # phông đã cắt, sinh lúc build, nằm trong .gitignore
   ├─ data/                 # checksums.json, distribution.json, measurements.json, typing-moments.json, typing-pace.json, untested-apps.json, expenses.json, app-categories.json, typing-examples.json
   ├─ i18n/
   │  ├─ vi.ts              # bản gốc, định nghĩa kiểu Messages
   │  ├─ en.ts              # satisfies Messages
   │  ├─ locale.ts          # 'vi' | 'en' từ tham số đường dẫn
   │  └─ head.ts            # localizedHead: canonical, alternate, Open Graph theo đường dẫn
   ├─ routes/
   │  ├─ __root.tsx         # <html lang>, head chung, nạp CSS, notFoundComponent
   │  ├─ {-$locale}/index.tsx   # trang chủ: / và /en
   │  ├─ {-$locale}/{how-it-works,privacy,guide,support}.tsx   # các trang riêng
   │  ├─ {-$locale}/downloading.tsx   # trang hiện sau khi bấm Tải về
   │  └─ not-found.tsx      # dựng thành 404.html, hai ngôn ngữ
   ├─ sections/             # các mục của mọi trang, mỗi mục một file; Page.tsx là khung chung (thanh điều hướng, chân trang); theo thứ tự ở docs/internal/Website.md; Downloading.tsx là thân trang /downloading
   ├─ models/               # mô hình minh hoạ, hoạt ảnh CSS (docs/internal/Website.md)
   └─ components/           # thành phần dùng chung: DownloadButton.tsx, CopyButton.tsx, LanguageLink.tsx, NotFound.tsx…
```

- Bước build bằng TypeScript nằm ở `site/tools/`, không ở `scripts/`. `scripts/` của repo là script zsh (`scripts/README.md`), còn các bước này chạy trong chuỗi `pnpm build`. Thư mục không đặt tên `build/`, vì `.gitignore` của repo bỏ qua mọi thư mục tên `build/`.
- Trang so sánh của M10 thêm một route `src/routes/{-$locale}/compare.tsx`, dùng lại `localizedHead`, `models/` và `i18n/`.

## Nguồn

- TanStack Start, Static Prerendering: https://tanstack.com/start/latest/docs/framework/react/guide/static-prerendering
- TanStack Start, Deferred Hydration: https://tanstack.com/start/latest/docs/framework/react/guide/deferred-hydration
- TanStack Start, Server Components: https://tanstack.com/start/latest/docs/framework/react/guide/server-components
- TanStack Start, Tailwind integration: https://tanstack.com/start/latest/docs/framework/react/guide/tailwind-integration
- TanStack Router, Internationalization (i18n): https://tanstack.com/router/latest/docs/guide/internationalization-i18n
- TanStack Router, FAQ: https://tanstack.com/router/latest/docs/framework/react/faq
- Ví dụ `start-i18n-paraglide`: https://github.com/TanStack/router/tree/main/examples/react/start-i18n-paraglide
- TanStack/router issue #6562: https://github.com/TanStack/router/issues/6562
- TanStack/router issue #7658: https://github.com/TanStack/router/issues/7658
- TanStack/router issue #8120: https://github.com/TanStack/router/issues/8120
- TanStack/router issue #8516: https://github.com/TanStack/router/issues/8516
- TanStack/router issue #8668: https://github.com/TanStack/router/issues/8668
- TanStack/router issue #8778: https://github.com/TanStack/router/issues/8778
- TanStack/router, bản phát hành 12/10/2026: https://github.com/TanStack/router/releases/tag/release-2026-10-12-2321
- Tailwind CSS, Detecting classes in source files: https://tailwindcss.com/docs/detecting-classes-in-source-files
- Tailwind CSS, Theme variables: https://tailwindcss.com/docs/theme
- Fontsource, metadata của Be Vietnam Pro: https://api.fontsource.org/v1/fonts/be-vietnam-pro
- `subset-font`: https://www.npmjs.com/package/subset-font
- Vercel, cấu hình `vercel.json`: https://vercel.com/docs/project-configuration/vercel-json
- Vercel, Configuring a Build (Root Directory, Corepack, gốc repo của packageManager): https://vercel.com/docs/builds/configure-a-build
- Vercel, Package Managers: https://vercel.com/docs/package-managers
- Vercel, Supported Node.js versions: https://vercel.com/docs/functions/runtimes/node-js/node-js-versions
- Vercel, TanStack Start on Vercel: https://vercel.com/docs/frameworks/full-stack/tanstack-start
- Vercel, Deploying to Vercel: https://vercel.com/docs/deployments
- Vercel, Deployment Checks: https://vercel.com/docs/deployment-checks
- Vercel, CDN Cache: https://vercel.com/docs/caching/cdn-cache
- Vercel, Custom 404 pages: https://vercel.com/docs/routing/custom-404-pages
- Vercel, Project settings (Ignored Build Step): https://vercel.com/docs/project-configuration/project-settings
- Vercel, Monorepos: https://vercel.com/docs/monorepos
- Google Search Central, Localized versions of your pages: https://developers.google.com/search/docs/specialty/international/localized-versions
- Google Search Central, Build and submit a sitemap: https://developers.google.com/search/docs/crawling-indexing/sitemaps/build-sitemap
- Sparkle, Customizing Sparkle (`SURequireSignedFeed`): https://sparkle-project.org/documentation/customization/
- Lighthouse, Throttling: https://github.com/GoogleChrome/lighthouse/blob/main/docs/throttling.md
- Lighthouse CI, Configuration: https://github.com/GoogleChrome/lighthouse-ci/blob/main/docs/configuration.md
- GitHub, Dependabot supported ecosystems: https://docs.github.com/en/code-security/dependabot/ecosystems-supported-by-dependabot/supported-ecosystems-and-repositories
- GitHub, Troubleshooting Dependabot on GitHub Actions: https://docs.github.com/en/code-security/dependabot/troubleshooting-dependabot/troubleshooting-dependabot-on-github-actions
- `actions/setup-node`, Advanced usage: https://github.com/actions/setup-node/blob/main/docs/advanced-usage.md
- `pnpm/action-setup`: https://github.com/pnpm/action-setup
- MDN browser-compat-data, `NavigatorUAData`: https://github.com/mdn/browser-compat-data/blob/main/api/NavigatorUAData.json
- MDN, `Clipboard.writeText()`: https://developer.mozilla.org/en-US/docs/Web/API/Clipboard/writeText
- WebKit, New WebKit Features in Safari 13: https://webkit.org/blog/9674/new-webkit-features-in-safari-13/
- WebKit, `WebPageProxyIOS.mm`: https://github.com/WebKit/WebKit/blob/main/Source/WebKit/UIProcess/ios/WebPageProxyIOS.mm
- WebKit, `Navigator.cpp`: https://github.com/WebKit/WebKit/blob/main/Source/WebCore/page/Navigator.cpp
