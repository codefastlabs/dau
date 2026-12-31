import { createFileRoute } from "@tanstack/react-router";
import { guidePath } from "#data/site-data";
import { localizedHead } from "#i18n/head";
import { localeFromParam, messagesFor, requireLocale } from "#i18n/locale";
import { App } from "#sections/App";
import { Page } from "#sections/Page";
import { Start } from "#sections/Start";
import { TypingTable } from "#sections/TypingTable";

/** Installing Dấu, the keys of every mark, and the settings window. */
export const Route = createFileRoute("/{-$locale}/guide")({
  beforeLoad: ({ params }) => requireLocale(params.locale),
  head: ({ params }) => {
    const locale = localeFromParam(params.locale);
    const messages = messagesFor(locale);
    return localizedHead(guidePath, locale, messages, messages.pages.guide);
  },
  component: GuidePage,
});

function GuidePage() {
  const { locale } = Route.useParams();
  return (
    <Page localeParam={locale} path={guidePath}>
      {(props) => (
        <>
          <Start {...props} />
          <TypingTable {...props} />
          <App {...props} />
        </>
      )}
    </Page>
  );
}
