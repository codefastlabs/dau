import type { ReactNode } from "react";
import { localeFromParam, localizedPath, messagesFor } from "#i18n/locale";
import { siteOrigin } from "#links";
import type { SectionProps } from "#sections/context";
import { Footer } from "#sections/Footer";
import { Nav } from "#sections/Nav";

/**
 * A page of the site in the language of `localeParam`: the bar, the sections, the footer. The address
 * a reader sends or copies is always the home page's, where the download is.
 */
export function Page({
  localeParam,
  path,
  className = "bg-paper",
  children,
}: {
  localeParam: string | undefined;
  path: string;
  /** The background behind the bar and the sections. */
  className?: string;
  children: (props: SectionProps) => ReactNode;
}) {
  const locale = localeFromParam(localeParam);
  const props: SectionProps = {
    locale,
    messages: messagesFor(locale),
    pageUrl: siteOrigin + localizedPath("/", locale),
  };
  return (
    <div className={`flex min-h-svh flex-col text-charcoal ${className}`}>
      <Nav {...props} path={path} />
      <main className="flex-1">{children(props)}</main>
      <Footer {...props} />
    </div>
  );
}
