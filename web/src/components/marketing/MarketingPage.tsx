import type { ReactNode } from "react";
import { LandingNav } from "./LandingNav";
import { SiteFooter } from "./SiteFooter";

export const WRAP = "mx-auto w-full max-w-[1240px] px-4 sm:px-6 md:px-10";

/** The frame every public page shares: the solid bar, the page, the footer. */
export function MarketingPage({ children }: { children: ReactNode }) {
  return (
    <div id="top" className="min-h-dvh bg-canvas">
      <a
        href="#main"
        className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-[70] focus:rounded-lg focus:bg-accent-solid focus:px-4 focus:py-2 focus:text-on-primary"
      >
        Skip to content
      </a>
      <LandingNav solid />
      <main id="main">{children}</main>
      <SiteFooter />
    </div>
  );
}
