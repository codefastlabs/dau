import { createFileRoute } from "@tanstack/react-router";
import { supportPath } from "#data/site-data";
import { localizedHead } from "#i18n/head";
import { localeFromParam, messagesFor, requireLocale } from "#i18n/locale";
import { Page } from "#sections/Page";
import { Support } from "#sections/Support";

/** Every way to help, the donation card and the thanks (D39). */
export const Route = createFileRoute("/{-$locale}/support")({
  beforeLoad: ({ params }) => requireLocale(params.locale),
  head: ({ params }) => {
    const locale = localeFromParam(params.locale);
    const messages = messagesFor(locale);
    return localizedHead(supportPath, locale, messages, messages.pages.support);
  },
  component: SupportPage,
});

function SupportPage() {
  const { locale } = Route.useParams();
  return (
    <Page localeParam={locale} path={supportPath}>
      {(props) => <Support {...props} />}
    </Page>
  );
}
