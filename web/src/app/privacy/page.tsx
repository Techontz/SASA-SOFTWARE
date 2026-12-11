import type { Metadata } from "next";
import Link from "next/link";
import type { ReactNode } from "react";
import { LegalPage } from "@/components/marketing/LegalPage";

export const metadata: Metadata = {
  title: "Privacy & Website Terms",
  description: "The SASA website privacy notice and terms of use.",
};

function Term({ title, children }: { title: string; children: ReactNode }) {
  return (
    <p>
      <strong className="font-semibold text-ink-900">{title}:</strong> {children}
    </p>
  );
}

export default function PrivacyPage() {
  return (
    <LegalPage
      eyebrow="Privacy & Website Terms"
      title="Privacy and website terms"
      updated="9 December 2026"
      intro={
        <p>
          This page covers the SASA website: what we do with the details you send us, and the terms for using the site.
          How the platform protects project and stakeholder records is described in our{" "}
          <Link href="/data-protection" className="font-medium text-brand-700 hover:underline">
            Data Protection Policy
          </Link>
          .
        </p>
      }
      sections={[
        {
          id: "privacy",
          title: "1. Website Privacy Notice",
          body: (
            <>
              <Term title="Information You Submit">
                When you apply for the Early Adopter Program, Request a Demo, subscribe to Upcoming Module Updates, or
                contact us via email, WhatsApp, or chat, we collect the contact and project details you provide (such as
                your name, email, phone/WhatsApp number, organization, role, project location, and selected workflows).
              </Term>
              <Term title="How We Use Website Data">
                We use this information to respond to demo or pilot requests, configure pilot workspaces, send requested
                module updates, provide customer support, and improve our website and product. We do not sell your
                personal information.
              </Term>
              <Term title="What Not to Submit on Public Forms">
                Visitors are asked not to enter confidential project files, sensitive incident records, or third-party
                personal data into public website forms.
              </Term>
              <Term title="Cookies & Basic Analytics">
                Our website may use essential technical cookies or basic analytics to keep forms and pages working
                reliably and understand site traffic.
              </Term>
            </>
          ),
        },
        {
          id: "terms",
          title: "2. Website Terms of Use",
          body: (
            <>
              <Term title="Informational & Pre-Release Scope">
                Content on this website describes SASA&apos;s capabilities, planned roadmap, and pilot/commercial
                offerings. Features marked as upcoming or phased may evolve as development progresses.
              </Term>
              <Term title="No Emergency or Statutory Replacement">
                SASA modules including Incident Notification, Grievance Management, and PAP records support workflow
                tracking and internal compliance management; they do not replace emergency response services or
                mandatory statutory reporting.
              </Term>
              <Term title="Acceptable Use & Intellectual Property">
                You agree not to misuse the website, submit unlawful or harmful material, or attempt unauthorized access
                to our systems. All SASA branding, text, designs, and software materials belong to SASA or its licensors.
              </Term>
              <Term title="Pilot & Subscription Terms">
                Participation in the 30-day Early Adopter Program or paid plans (Professional, Team, Enterprise) is
                subject to applicable pilot or subscription terms agreed with SASA.
              </Term>
              <Term title="Liability & Governing Context">
                The website is provided on an &ldquo;as available&rdquo; basis without warranties beyond what is
                expressly agreed in writing. For questions or notices, reach our team at{" "}
                <a href="mailto:customersuccess@sasacompliance.com" className="font-medium text-brand-700 hover:underline">
                  customersuccess@sasacompliance.com
                </a>{" "}
                (Arusha, Tanzania).
              </Term>
            </>
          ),
        },
      ]}
    />
  );
}
