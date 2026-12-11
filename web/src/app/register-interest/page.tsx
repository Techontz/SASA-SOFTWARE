import { permanentRedirect } from "next/navigation";

/* The public site is one page since December 2026. Registering interest is now the Early Adopter Program form on the home page. */
export default function Page() {
  permanentRedirect("/#pilot");
}
