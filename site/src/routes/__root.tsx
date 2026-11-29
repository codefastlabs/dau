import { HeadContent, Scripts, createRootRoute, useParams } from "@tanstack/react-router";
import { useEffect, type ReactNode } from "react";
import { startAnalytics } from "#analytics/tracking";
import { NotFound } from "#components/NotFound";
import { platformScript } from "#components/platform";
import { localeFromParam } from "#i18n/locale";
import appCss from "#styles.css?url";

export const Route = createRootRoute({
  head: () => ({
    meta: [
      { charSet: "utf-8" },
      { name: "viewport", content: "width=device-width, initial-scale=1" },
      { name: "color-scheme", content: "light dark" },
    ],
    links: [
      { rel: "stylesheet", href: appCss },
      { rel: "icon", href: "/favicon.ico", sizes: "32x32" },
      { rel: "icon", href: "/favicon.svg", type: "image/svg+xml" },
      { rel: "apple-touch-icon", href: "/apple-touch-icon.png" },
    ],
    scripts: [{ children: platformScript }],
  }),
  shellComponent: RootDocument,
  notFoundComponent: NotFound,
});

function RootDocument({ children }: { children: ReactNode }) {
  const params = useParams({ strict: false }) as { locale?: string };
  useEffect(startAnalytics, []);
  return (
    // The platform script in the head adds data-platform before React hydrates.
    <html lang={localeFromParam(params.locale)} suppressHydrationWarning>
      <head>
        <HeadContent />
        {/* HeadContent keeps one tag per name, so the two scheme-specific theme colours are written here. */}
        <meta name="theme-color" content="#f6f1e7" media="(prefers-color-scheme: light)" />
        <meta name="theme-color" content="#0b0f1a" media="(prefers-color-scheme: dark)" />
      </head>
      <body>
        {children}
        <Scripts />
      </body>
    </html>
  );
}
