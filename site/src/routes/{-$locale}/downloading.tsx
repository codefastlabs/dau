import { createFileRoute } from "@tanstack/react-router";
import { downloadingPath } from "#data/site-data";
import { localizedHead } from "#i18n/head";
import { localeFromParam, messagesFor, requireLocale } from "#i18n/locale";
import { Downloading } from "#sections/Downloading";
import { Page } from "#sections/Page";

/** The page a download button opens: it starts the download and shows what to do next. */
export const Route = createFileRoute("/{-$locale}/downloading")({
  beforeLoad: ({ params }) => requireLocale(params.locale),
  head: ({ params }) => {
    const locale = localeFromParam(params.locale);
    const messages = messagesFor(locale);
    return localizedHead(downloadingPath, locale, messages, {
      title: messages.downloading.title.replace(/\.$/, ""),
      indexed: false,
    });
  },
  component: DownloadingPage,
});

function DownloadingPage() {
  const { locale } = Route.useParams();
  return (
    <Page localeParam={locale} path={downloadingPath}>
      {(props) => <Downloading {...props} />}
    </Page>
  );
}
