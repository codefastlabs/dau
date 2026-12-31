import { createFileRoute } from "@tanstack/react-router";
import { privacyPath } from "#data/site-data";
import { localizedHead } from "#i18n/head";
import { localeFromParam, messagesFor, requireLocale } from "#i18n/locale";
import { Page } from "#sections/Page";
import { Privacy } from "#sections/Privacy";

/** What each part of Dấu does with the network, and what the site counts. */
export const Route = createFileRoute("/{-$locale}/privacy")({
  beforeLoad: ({ params }) => requireLocale(params.locale),
  head: ({ params }) => {
    const locale = localeFromParam(params.locale);
    const messages = messagesFor(locale);
    return localizedHead(privacyPath, locale, messages, messages.pages.privacy);
  },
  component: PrivacyPage,
});

function PrivacyPage() {
  const { locale } = Route.useParams();
  return (
    <Page localeParam={locale} path={privacyPath}>
      {(props) => <Privacy {...props} />}
    </Page>
  );
}
