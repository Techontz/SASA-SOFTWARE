import type { Metadata } from "next";
import Link from "next/link";
import { LegalPage } from "@/components/marketing/LegalPage";

export const metadata: Metadata = {
  title: "Data Protection Policy",
  description: "How SASA protects project and stakeholder data.",
};

export default function DataProtectionPage() {
  return (
    <LegalPage
      eyebrow="Data Protection Policy"
      title="How SASA Protects Project and Stakeholder Data"
      updated="9 December 2026"
      intro={
        <p>
          SASA is designed for infrastructure, extractive, and compliance-sensitive projects where protecting personal
          data, stakeholder trust, and sensitive case records is essential.
        </p>
      }
      sections={[
        {
          id: "isolation",
          title: "Tenant & Project Isolation",
          body: (
            <p>
              Data is organized by organization and project with strict access boundaries so unauthorized parties cannot
              view another organization&apos;s records.
            </p>
          ),
        },
        {
          id: "access",
          title: "Role-Based & Field-Level Controls",
          body: (
            <p>
              Access to records, exports, and sensitive fields is governed by assigned project roles. Confidential
              grievance identities are restricted to authorized handling groups, and anonymous submissions do not store
              complainant identity details.
            </p>
          ),
        },
        {
          id: "security",
          title: "Security & Auditability",
          body: (
            <p>
              Data is protected using encryption in transit and at rest, controlled file access, and audit logging of key
              record actions and exports, with record archival rather than unrecorded deletion.
            </p>
          ),
        },
        {
          id: "ai",
          title: "AI & Voice Processing",
          body: (
            <p>
              When AI or voice/messaging intake is used, caller consent is requested upfront (with human callback routing
              if withheld), and human officers remain responsible for investigation findings, resolution decisions, and
              case closures.
            </p>
          ),
        },
        {
          id: "retention",
          title: "Data Retention, Residency & Legal Compliance",
          body: (
            <p>
              Retention periods, data residency preferences, and handling rules can be configured per project to align
              with client policies, lender standards, and applicable national data-protection laws (such as
              Tanzania&apos;s Personal Data Protection Act and other relevant jurisdictions where projects operate).
            </p>
          ),
        },
        {
          id: "contact",
          title: "Contact & Requests",
          body: (
            <p>
              For data protection inquiries, access/correction requests, or security concerns, contact{" "}
              <a href="mailto:customersuccess@sasacompliance.com" className="font-medium text-brand-700 hover:underline">
                customersuccess@sasacompliance.com
              </a>{" "}
              or{" "}
              <a href="tel:+255708860306" className="font-medium text-brand-700 hover:underline">
                +255 708 860 306
              </a>
              . See also our{" "}
              <Link href="/privacy" className="font-medium text-brand-700 hover:underline">
                Privacy & Website Terms
              </Link>
              .
            </p>
          ),
        },
      ]}
    />
  );
}
