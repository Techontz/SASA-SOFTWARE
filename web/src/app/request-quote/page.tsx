import { permanentRedirect } from "next/navigation";

/* The public site is one page since December 2026. Quotes are now Enterprise pricing: the visitor reaches the team under Contact. */
export default function Page() {
  permanentRedirect("/#contact");
}
