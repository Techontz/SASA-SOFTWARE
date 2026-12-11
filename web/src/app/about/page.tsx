import { permanentRedirect } from "next/navigation";

/* The public site is one page since December 2026. About SASA is on the home page. */
export default function Page() {
  permanentRedirect("/#about");
}
