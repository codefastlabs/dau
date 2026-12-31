import { createFileRoute } from "@tanstack/react-router";
import { movedMarksScript } from "#data/moved-marks";
import { localizedHead } from "#i18n/head";
import { localeFromParam, messagesFor, requireLocale } from "#i18n/locale";
import { App } from "#sections/App";
import { AppSearch } from "#sections/AppSearch";
import { Compare } from "#sections/Compare";
import { Download } from "#sections/Download";
import { Faq } from "#sections/Faq";
import { Features } from "#sections/Features";
import { GetInvolved } from "#sections/GetInvolved";
import { Hero } from "#sections/Hero";
import { Page } from "#sections/Page";
import { PrivacyPromise } from "#sections/PrivacyPromise";

/** The home and download page: Vietnamese at /, English at /en (D45). */
export const Route = createFileRoute("/{-$locale}/")({
  beforeLoad: ({ params }) => requireLocale(params.locale),
  head: ({ params }) => {
    const locale = localeFromParam(params.locale);
    return {
      ...localizedHead("/", locale, messagesFor(locale)),
      scripts: [{ children: movedMarksScript }],
    };
  },
  component: HomePage,
});

function HomePage() {
  const { locale } = Route.useParams();
  return (
    <Page localeParam={locale} path="/">
      {(props) => (
        <>
          <Hero {...props} />
          <Compare {...props} />
          <Features {...props} />
          <AppSearch {...props} />
          <App {...props} />
          <PrivacyPromise {...props} />
          <Download {...props} />
          <Faq {...props} />
          <GetInvolved {...props} />
        </>
      )}
    </Page>
  );
}
