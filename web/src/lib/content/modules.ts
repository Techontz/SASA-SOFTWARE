/*
 * The platform's modules, in the client's own words (website copy of
 * 9 December 2026). PLATFORM_MODULES are the modules a customer agreement can
 * include, so their keys are stored in agreements: never rename one. The
 * website also shows the 24/7 AI Voice Agent, which is part of intake rather
 * than a module of its own, and the modules that are coming soon.
 */

export type ModuleKey =
  | "stakeholder_register"
  | "stakeholder_engagement"
  | "grievance_management"
  | "pap_register"
  | "incident_notification"
  | "eshs_assurance"
  | "dashboards_reporting";

export interface PlatformModule {
  key: ModuleKey;
  name: string;
  /** A shorter name, for tabs. */
  label: string;
  summary: string;
  note?: string;
  /** A real screen from the application, and the address it lives at. */
  screen: string;
  path: string;
}

export interface SiteModule extends Omit<PlatformModule, "key"> {
  key: ModuleKey | "ai_voice_intake";
  /** Shown on a phone rather than in a browser window. */
  phone?: boolean;
}

export const PLATFORM_MODULES: PlatformModule[] = [
  {
    key: "stakeholder_register",
    name: "Stakeholder Register",
    label: "Stakeholders",
    summary:
      "Maintain a living register of individuals, households, community groups, authorities, and vulnerable stakeholders with duplicate detection, controlled merging, preferred languages, consent basis, engagement priority scoring, record owners, and scheduled review cadences.",
    screen: "/landing/screens/stakeholders.webp",
    path: "stakeholders",
  },
  {
    key: "stakeholder_engagement",
    name: "Stakeholder Engagement & Commitments Register",
    label: "Engagement",
    summary:
      "Plan consultations against register priorities, track planned-vs-actual delivery, record disaggregated attendance and concerns, auto-populate a Commitments Register with owners, due dates, risk levels, and overdue reminders, and escalate meeting concerns into formal grievances in one click.",
    screen: "/landing/screens/engagements.webp",
    path: "engagements",
  },
  {
    key: "grievance_management",
    name: "Grievance Management",
    label: "Grievances",
    summary:
      "Unify cases from AI Voice, WhatsApp, SMS, web forms, in-person visits, email, and community leaders into one workflow with field-level confidentiality for sensitive/anonymous cases, configurable SLAs, automated Level 4–5 management alerts, non-retaliation assurances, escalation rights, and verified closure evidence.",
    screen: "/landing/screens/grievances.webp",
    path: "grievances",
  },
  {
    key: "pap_register",
    name: "PAP Master Register",
    label: "PAP register",
    summary:
      "Bring Project-Affected Person (PAP) and household records together with land, asset, valuation, entitlement, compensation, relocation, and livelihood restoration tracking.",
    note: "This module records compensation information only; it does not transfer financial payments.",
    screen: "/landing/screens/paps.webp",
    path: "paps",
  },
  {
    key: "incident_notification",
    name: "Incident Notification",
    label: "Incidents",
    summary:
      "Capture environmental, health and safety, security, social, and material-loss incidents with actual and potential severity, locations, involved contractors, and supporting photos, videos, or documents.",
    note: "This module supports internal follow-up and does not replace emergency responses or statutory reporting required by law.",
    screen: "/landing/screens/incidents.webp",
    path: "incidents",
  },
  {
    key: "eshs_assurance",
    name: "ESHS Contractor Assurance",
    label: "Contractor assurance",
    summary:
      "Log inspection findings by contractor, location, category, and risk; allow contractors to submit progress updates and closure evidence; and restrict final verification and closure exclusively to authorized client or supervision personnel.",
    screen: "/landing/screens/eshs.webp",
    path: "eshs",
  },
  {
    key: "dashboards_reporting",
    name: "Dashboards, Analytics & Reporting",
    label: "Dashboards",
    summary:
      "Monitor live KPIs, demographic disaggregation and uptake equity (with privacy suppression thresholds), SLA compliance, and overdue actions, and export lender-ready weekly, monthly, quarterly, annual, and project-to-date packs in PDF, Word, and Excel.",
    screen: "/landing/screens/analytics.webp",
    path: "analytics",
  },
];

/** The website's module list: the AI Voice Agent first, then the modules. */
export const SITE_MODULES: SiteModule[] = [
  {
    key: "ai_voice_intake",
    name: "24/7 AI Voice Agent & Multi-Channel Intake",
    label: "AI Voice Agent",
    summary:
      "Capture worker and community concerns around the clock in the caller's own language via toll-free phone calls, WhatsApp, SMS, and web forms. SASA obtains explicit caller consent first (or routes to a human callback if withheld), transcribes and translates local languages while retaining original audio, and proposes category, subcategory, and severity scores with confidence ratings.",
    note: "AI handles intake, triage, and templated notifications, while human officers own all investigation findings, corrective actions, and case closures.",
    screen: "/landing/screens/phone-grievance.webp",
    path: "grievances/new",
    phone: true,
  },
  ...PLATFORM_MODULES,
];

/** Shown as "coming soon"; people can ask to hear when each is ready. */
export const UPCOMING_MODULES = [
  {
    key: "health_safety",
    name: "Health & Safety Management",
    summary:
      "Plan and track site safety activities, including toolbox talks, inspections, permits to work, training, emergency drills, and corrective actions.",
  },
  {
    key: "hr_ir",
    name: "Human Resources & Industrial Relations (HR/IR) Management",
    summary:
      "Manage project workforce and labour relations records, including local recruitment, workforce onboarding, worker grievances, and labour compliance follow-up.",
  },
  {
    key: "environmental",
    name: "Environmental Management",
    summary: "Track environmental commitments, inspections, compliance monitoring results, and corrective actions across project sites.",
  },
] as const;

export type UpcomingModuleKey = (typeof UPCOMING_MODULES)[number]["key"];

/** "Which workflow would you like to see?" on the pilot and demo forms. */
export const WORKFLOWS = [
  { key: "ai_voice_intake", label: "24/7 AI Voice Agent & multi-channel intake" },
  { key: "stakeholder_engagement", label: "Stakeholders register and engagement" },
  { key: "grievance_management", label: "Grievance management" },
  { key: "pap_register", label: "Project-affected person records" },
  { key: "incident_notification", label: "Incident notification" },
  { key: "eshs_assurance", label: "Contractor assurance" },
  { key: "dashboards_reporting", label: "Dashboards and reporting" },
  { key: "platform_overview", label: "General platform overview" },
] as const;

/** "I'm interested as…" */
export const ROLES = [
  { value: "eshs_professional", label: "ESHS professional" },
  { value: "contractor", label: "Contractor" },
  { value: "engineering_firm", label: "Engineering firm" },
  { value: "project_client", label: "Project client" },
  { value: "other", label: "Other" },
] as const;

/** Who is applying for the pilot. */
export const REQUESTER_TYPES = [
  { value: "company", label: "Company" },
  { value: "individual", label: "Individual professional" },
  { value: "group", label: "Group of up to 5" },
] as const;

/** Sectors on enquiries from before December 2026. */
export const SECTORS = [
  { value: "infrastructure", label: "Infrastructure" },
  { value: "mining", label: "Mining" },
  { value: "energy", label: "Energy" },
  { value: "other", label: "Other" },
] as const;
