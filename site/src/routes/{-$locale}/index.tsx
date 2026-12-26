import { createFileRoute } from "@tanstack/react-router";
import { localizedHead } from "#i18n/head";
import { localeFromParam, localizedPath, messagesFor, requireLocale } from "#i18n/locale";
import { siteOrigin } from "#links";
import { App } from "#sections/App";
import { Contribute } from "#sections/Contribute";
import { Day } from "#sections/Day";
import { Download } from "#sections/Download";
import { Faq } from "#sections/Faq";
import { Footer } from "#sections/Footer";
import { Hero } from "#sections/Hero";
import { Measured } from "#sections/Measured";
import { Nav } from "#sections/Nav";
import { Privacy } from "#sections/Privacy";
import { Start } from "#sections/Start";
import { Tests } from "#sections/Tests";
import { TypingTable } from "#sections/TypingTable";
import { Why } from "#sections/Why";

/** The download page: Vietnamese at /, English at /en (D45). */
export const Route = createFileRoute("/{-$locale}/")({
  beforeLoad: ({ params }) => requireLocale(params.locale),
  head: ({ params }) => {
    const locale = localeFromParam(params.locale);
    return localizedHead("/", locale, messagesFor(locale));
  },
  component: DownloadPage,
});

function DownloadPage() {
  const { locale: param } = Route.useParams();
  const locale = localeFromParam(param);
  const props = {
    locale,
    messages: messagesFor(locale),
    pageUrl: siteOrigin + localizedPath("/", locale),
  };
  return (
    <div className="bg-paper text-charcoal">
      <Nav {...props} />
      <main>
        <Hero {...props} />
        <Day {...props} />
        <Why {...props} />
        <Measured {...props} />
        <Tests {...props} />
        <Privacy {...props} />
        <Download {...props} />
        <Start {...props} />
        <TypingTable {...props} />
        <App {...props} />
        <Faq {...props} />
        <Contribute {...props} />
      </main>
      <Footer {...props} />
    </div>
  );
}
