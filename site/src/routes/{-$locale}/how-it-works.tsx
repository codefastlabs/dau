import { createFileRoute } from "@tanstack/react-router";
import { howItWorksPath } from "#data/site-data";
import { localizedHead } from "#i18n/head";
import { localeFromParam, messagesFor, requireLocale } from "#i18n/locale";
import { Measured } from "#sections/Measured";
import { Page } from "#sections/Page";
import { Tests } from "#sections/Tests";
import { Why } from "#sections/Why";

/** How Dấu gets text into apps, where it was tested and how the tests went. */
export const Route = createFileRoute("/{-$locale}/how-it-works")({
  beforeLoad: ({ params }) => requireLocale(params.locale),
  head: ({ params }) => {
    const locale = localeFromParam(params.locale);
    const messages = messagesFor(locale);
    return localizedHead(howItWorksPath, locale, messages, messages.pages.howItWorks);
  },
  component: HowItWorksPage,
});

function HowItWorksPage() {
  const { locale } = Route.useParams();
  return (
    <Page localeParam={locale} path={howItWorksPath} className="bg-mist">
      {(props) => (
        <>
          <Why {...props} />
          <Measured {...props} />
          <Tests {...props} />
        </>
      )}
    </Page>
  );
}
