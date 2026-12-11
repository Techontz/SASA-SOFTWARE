import { permanentRedirect } from "next/navigation";

/* The public site is one page since December 2026. The demo form is a tab under Get started on the home page. */
export default function Page() {
  permanentRedirect("/#demo");
}
