import { createFileRoute } from "@tanstack/react-router";
import { downloadingPath } from "#data/site-data";
import { localizedHead } from "#i18n/head";
import { localeFromParam, localizedPath, messagesFor, requireLocale } from "#i18n/locale";
import { siteOrigin } from "#links";
import { Downloading } from "#sections/Downloading";
import { Footer } from "#sections/Footer";
import { Nav } from "#sections/Nav";

/** The page a download button opens: it starts the download and shows what to do next. */
export const Route = createFileRoute("/{-$locale}/downloading")({
  beforeLoad: ({ params }) => requireLocale(params.locale),
  head: ({ params }) => {
    const locale = localeFromParam(params.locale);
    const messages = messagesFor(locale);
    return localizedHead(downloadingPath, locale, messages, {
      title: `${messages.downloading.title.replace(/\.$/, "")} – ${messages.head.title}`,
      indexed: false,
    });
  },
  component: DownloadingPage,
});

function DownloadingPage() {
  const { locale: param } = Route.useParams();
  const locale = localeFromParam(param);
  const props = {
    locale,
    messages: messagesFor(locale),
    pageUrl: siteOrigin + localizedPath("/", locale),
  };
  return (
    <div className="flex min-h-svh flex-col bg-paper text-charcoal">
      <Nav {...props} path={downloadingPath} />
      <main className="flex-1">
        <Downloading {...props} />
      </main>
      <Footer {...props} home={localizedPath("/", locale)} />
    </div>
  );
}
