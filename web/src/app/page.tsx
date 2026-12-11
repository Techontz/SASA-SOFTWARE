import type { Metadata } from "next";
import Image from "next/image";
import type { CSSProperties, ReactNode } from "react";
import {
  ArrowDown,
  Building2,
  Check,
  Clock,
  FileText,
  HardHat,
  Landmark,
  PhoneCall,
  Ruler,
  UsersRound,
  type LucideIcon,
} from "lucide-react";
import { BackgroundVideo } from "@/components/marketing/BackgroundVideo";
import { ContactCard } from "@/components/marketing/ContactCard";
import { Faq } from "@/components/marketing/Faq";
import { GetStarted } from "@/components/marketing/GetStarted";
import { LandingNav } from "@/components/marketing/LandingNav";
import { ModuleTabs } from "@/components/marketing/ModuleTabs";
import { Eyebrow, Pill } from "@/components/marketing/Pill";
import { Reveal } from "@/components/marketing/Reveal";
import { SiteFooter } from "@/components/marketing/SiteFooter";
import { UPCOMING_MODULES } from "@/lib/content/modules";
import { cn } from "@/lib/utils";

export const metadata: Metadata = {
  title: { absolute: "SASA | Stakeholder Intelligence, 24/7 AI Voice Intake & ESHS Compliance software" },
  description:
    "Stakeholder Intelligence and a 24/7 AI Voice Agent for ESHS and labour compliance on infrastructure and extractive projects in Africa and emerging markets.",
};

/* ---------------------------------------------------------------- content */

const SECTORS = ["Infrastructure & Construction", "Building", "Mining", "Energy", "Oil & Gas"];

const AUDIENCES: Array<{ icon: LucideIcon; title: string; text: string }> = [
  {
    icon: UsersRound,
    title: "ESHS & Social Performance Practitioners",
    text: "Manage stakeholder registers, consultations, commitments, and multi-channel grievances on one connected record chain, with upcoming expansion into Health & Safety, HR/IR, and Environmental Management.",
  },
  {
    icon: HardHat,
    title: "Contractors",
    text: "Track site-level obligations, respond to assurance findings, assign corrective actions, and submit verifiable closure evidence.",
  },
  {
    icon: Ruler,
    title: "Engineering & Construction Management Firms",
    text: "Log field inspection findings, review contractor evidence, monitor SLA timelines, and verify corrective action closure where authorized.",
  },
  {
    icon: Landmark,
    title: "Project Owners & Clients",
    text: "Monitor real-time compliance performance across sites and contractors, oversee high-severity escalations, and prepare management and lender reports on demand.",
  },
];

type Plan = {
  name: string;
  audience: string;
  features: string[];
  price: string;
  priceNote?: string;
  cta: { label: string; href: string };
  featured?: boolean;
};

const PLANS: Plan[] = [
  {
    name: "Pilot",
    audience: "Early Adopter Program. Testing SASA on a real infrastructure, mining, energy, or construction project.",
    features: [
      "30-day access to selected SASA modules",
      "Dedicated remote onboarding support",
      "Product feedback session with the SASA team",
      "Requires Early Adopter registration",
    ],
    price: "Free",
    priceNote: "for 30 days",
    cta: { label: "Join the Early Adopter Program", href: "#pilot" },
    featured: true,
  },
  {
    name: "Professional",
    audience: "For independent ESHS professionals.",
    features: ["1 user, 1 project", "All core modules", "Standard support"],
    price: "USD 20",
    priceNote: "per month, or USD 200 per year",
    cta: { label: "Request a Demo", href: "#demo" },
  },
  {
    name: "Team",
    audience: "For growing ESHS teams.",
    features: ["Up to 5 users, 1 project", "Team dashboards & collaboration features", "Priority support"],
    price: "USD 90",
    priceNote: "per month, or USD 1,000 per year",
    cta: { label: "Request a Demo", href: "#demo" },
  },
  {
    name: "Enterprise",
    audience: "For organizations managing multiple projects and sites.",
    features: [
      "Unlimited users",
      "Multiple projects and sites",
      "Advanced administration & custom workflows",
      "AI Voice & multi-channel telephony configuration",
      "Dedicated support",
    ],
    price: "Custom",
    priceNote: "pricing",
    cta: { label: "Contact us", href: "#contact" },
  },
];

const FAQ: Array<{ q: string; a: ReactNode }> = [
  {
    q: "Who is SASA Compliance built for, and can we use it outside Tanzania?",
    a: "Yes. While SASA is rooted in real-world infrastructure and extractive delivery in Tanzania and East Africa, it is designed for projects across Africa and globally including infrastructure and construction, building, mining, energy, and oil & gas. It serves ESHS and social performance practitioners, contractors, engineering / construction management firms, and project owners, with configurable locations, languages, severity scales, SLA standards, and roles per project.",
  },
  {
    q: "How does the 24/7 AI Voice Agent work, and do callers have to consent?",
    a: "SASA's AI voice and messaging intake allows workers and community members to raise concerns in their own language around the clock. Before any concern is submitted, the agent introduces itself and requests consent; if a caller withholds consent, the call is routed for a human callback rather than logged as a grievance. Calls are transcribed and translated (with audio and transcripts retained alongside the case record) and can trigger automated case acknowledgement messages.",
  },
  {
    q: "Does AI make investigation findings, decisions, or close grievances?",
    a: "No. SASA enforces strict human-in-the-loop governance: AI assists with intake, transcription, translation, summarization, routing, and suggested classification or severity scores (with confidence indicators), while human officers own all investigation findings, corrective actions, resolution decisions, and case closures. Sensitive categories (such as Human Rights/Workplace Conduct, SEA/SH, and Ethics & Compliance) can be restricted to authorized handling groups.",
  },
  {
    q: "How are anonymous and confidential grievances protected?",
    a: "SASA separates Anonymous and Confidential handling so sensitive cases are protected both in the interface and at the data/API layer. Anonymous submissions do not store complainant identity (any phone/sender number used for duplicate checks is one-way hashed and never displayed), and confidential complainant details are restricted to authorized handling groups with audit logging of sensitive views and exports.",
  },
  {
    q: "Where is project data stored, and can we control retention and privacy?",
    a: "SASA uses multi-tenant isolation, encryption in transit and at rest, role-based access control, and an append-only audit trail where records are archived rather than hard-deleted. Data retention periods and jurisdictional/residency requirements can be configured per project and record class to align with client policies, lender expectations, and applicable national data-protection laws.",
  },
  {
    q: "What do the PAP Master Register and Incident Notification modules cover?",
    a: "The PAP Master Register tracks project-affected person/household details, land/asset information, entitlements, compensation status, and relocation/livelihood restoration follow-up; it records compensation data and does not transfer financial payments. Incident Notification captures environmental, health and safety, security, social, and material-loss incidents for internal tracking and follow-up and does not replace emergency response or statutory legal reporting.",
  },
  {
    q: "How does the 30-day Early Adopter Pilot work, and how do we move to a paid plan?",
    a: "Organizations and practitioners can apply for the free 30-day Early Adopter Program using the Join the Early Adopter Program form to test selected modules on a real project with dedicated remote onboarding and a product feedback session. After the pilot, or at any time, teams can move to Professional ($20/month or $200/year), Team ($90/month or $1,000/year), or Enterprise (custom pricing for multi-project/multi-site operations and custom/AI Voice configurations).",
  },
  {
    q: "What is the difference between Standard, Priority, and Dedicated support?",
    a: (
      <>
        <span className="block">
          <strong className="font-semibold text-ink-800">Standard Support (Professional plan):</strong> Email and in-app
          assistance during business hours for account setup, general guidance, and bug reports.
        </span>
        <span className="mt-3 block">
          <strong className="font-semibold text-ink-800">Priority Support (Team plan):</strong> Faster handling ahead of
          standard requests during business hours, plus support for team setup, workflow configuration, and multi-user
          collaboration.
        </span>
        <span className="mt-3 block">
          <strong className="font-semibold text-ink-800">Dedicated Support (Enterprise plan):</strong> Tailored support
          for multi-project/multi-site organizations, including a dedicated point of contact, guidance on custom
          workflows and AI Voice/telephony setup, and agreed response targets.
        </span>
      </>
    ),
  },
];

/* ---------------------------------------------------------------- page */

const WRAP = "mx-auto w-full max-w-[1240px] px-4 sm:px-6 md:px-10";

export default function LandingPage() {
  return (
    <div id="top" className="overflow-x-clip bg-chrome-deep">
      <a
        href="#main"
        className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-[70] focus:rounded-lg focus:bg-accent-solid focus:px-4 focus:py-2 focus:text-on-primary"
      >
        Skip to content
      </a>
      <LandingNav />

      <main id="main">
        <Hero />
        <Challenge />
        <Platform />
        <Industries />
        <About />
        <Pricing />
        <GetStartedSection />
        <FaqSection />
        <Contact />
      </main>

      <SiteFooter />
    </div>
  );
}

function SectionHead({
  eyebrow,
  title,
  body,
  onDark = false,
  className,
}: {
  eyebrow: string;
  title: string;
  body?: string;
  onDark?: boolean;
  className?: string;
}) {
  return (
    <Reveal className={cn("grid gap-5", body && "md:grid-cols-[1.1fr_0.9fr] md:items-end md:gap-12", className)}>
      <div className={body ? undefined : "max-w-[52rem]"}>
        <Eyebrow onDark={onDark}>{eyebrow}</Eyebrow>
        <h2
          className={cn(
            "mt-4 text-[2.25rem] font-semibold leading-[1.04] tracking-[-0.042em] md:text-[3.25rem]",
            onDark ? "text-white" : "text-ink-900",
          )}
        >
          {title}
        </h2>
      </div>
      {body ? (
        <p className={cn("text-[1.0625rem] leading-[1.6] tracking-[-0.01em] md:text-[1.1875rem]", onDark ? "text-chrome-muted" : "text-ink-600")}>{body}</p>
      ) : null}
    </Reveal>
  );
}

/* ---------------------------------------------------------------- 01 hero */

function Hero() {
  return (
    <section id="home" className="relative isolate flex min-h-[100svh] flex-col justify-end overflow-hidden bg-chrome-deep text-white">
      <BackgroundVideo
        src="/landing/hero-film.mp4"
        srcSmall="/landing/hero-film-sm.mp4"
        poster="/landing/hero-film.webp"
        eager
        controlClassName="bottom-6 right-4 sm:right-6 md:right-10"
      />
      {/* Darkened enough that the headline holds its contrast on every frame. */}
      <div className="absolute inset-0 -z-10 bg-chrome-deep/55" aria-hidden />
      <div className="absolute inset-0 -z-10 bg-gradient-to-t from-chrome-deep via-chrome-deep/50 to-chrome-deep/60" aria-hidden />

      <div className={cn(WRAP, "pb-20 pt-36 md:pb-24")}>
        <p className="lp-rise text-[0.9375rem] font-medium text-chrome-fg" style={{ "--d": "0ms" } as CSSProperties}>
          Stakeholder Intelligence, 24/7 AI Voice Intake & ESHS Compliance software
        </p>
        <h1
          className="lp-rise mt-5 max-w-[22ch] text-[2.5rem] font-semibold leading-[1.02] tracking-[-0.045em] text-white sm:text-[3.5rem] lg:text-[4.5rem]"
          style={{ "--d": "120ms" } as CSSProperties}
        >
          Stakeholder Intelligence and <span className="text-accent-300">24/7 AI Voice</span> for ESHS and Labour
          Compliance
        </h1>
        <p
          className="lp-rise mt-7 max-w-[48rem] text-[1.0625rem] leading-[1.6] tracking-[-0.01em] text-chrome-fg md:text-[1.1875rem]"
          style={{ "--d": "240ms" } as CSSProperties}
        >
          We are building SASA for infrastructure and extractive projects in Africa and emerging markets. Our platform
          unites a connected Stakeholder Intelligence system with a 24/7 AI Voice Agent; bringing stakeholder registers,
          engagement planning, multi-channel grievance intake, project-affected person records, and contractor assurance
          into one auditable chain. Health & Safety Management, Human Resources & Industrial Relations (HR/IR)
          Management, and Environmental Management modules are coming soon.
        </p>
        <div className="lp-rise mt-10 flex flex-col gap-3 sm:flex-row" style={{ "--d": "360ms" } as CSSProperties}>
          <Pill href="#pilot">Join the Early Adopter Program</Pill>
          <Pill href="#demo" tone="glass" arrow={false}>
            Request a Demo
          </Pill>
        </div>

        <p
          className="lp-rise mt-14 max-w-[52rem] border-t border-chrome-fg/20 pt-6 text-[0.9375rem] leading-relaxed text-chrome-muted md:mt-16"
          style={{ "--d": "480ms" } as CSSProperties}
        >
          We are building for ESHS practitioners, community relations teams, contractors, engineering supervision firms,
          and project owners delivering complex infrastructure and extractive projects.
        </p>
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- 02 the challenge */

const SCATTERED = ["Consultation minutes.docx", "After-hours phone log.xlsx", "Compensation schedule.pdf", "ESHS inspection.xlsx"];
const QUESTIONS = [
  "Who was engaged?",
  "What was raised, in the caller's own language?",
  "What was promised?",
  "Who is responsible?",
  "What still requires verified closure?",
];

function Challenge() {
  return (
    <section id="challenge" className="scroll-mt-20 bg-canvas py-20 md:py-28">
      <div className={cn(WRAP, "grid items-center gap-14 lg:grid-cols-2 lg:gap-20")}>
        <Reveal>
          <Eyebrow>The challenge we are addressing</Eyebrow>
          <h2 className="mt-4 text-[2.25rem] font-semibold leading-[1.04] tracking-[-0.042em] text-ink-900 md:text-[3.25rem]">
            Keep important concerns and commitments from getting lost between records
          </h2>
          <p className="mt-6 text-[1.0625rem] leading-[1.6] text-ink-600 md:text-[1.1875rem]">
            Consultations, community concerns raised after hours, grievances, compensation records, and inspection
            findings often sit across separate spreadsheets, phone logs, and documents. SASA connects the entire
            register-to-resolution chain, so teams know who was engaged, what was raised in the caller&apos;s own
            language, what was promised, who is responsible, and what still requires verified closure.
          </p>
        </Reveal>

        <Reveal delay={120} className="relative">
          <div className="sasa-card p-6 md:p-8">
            <p className="text-sm font-medium text-ink-500">Today, spread across files</p>
            <ul className="mt-4 grid gap-2.5 sm:grid-cols-2">
              {SCATTERED.map((file) => (
                <li
                  key={file}
                  className="flex items-center gap-2.5 truncate rounded-xl bg-surface-sunken px-3.5 py-3 text-sm text-ink-600 ring-1 ring-hairline"
                >
                  <FileText className="h-4 w-4 shrink-0 text-ink-400" aria-hidden />
                  <span className="truncate">{file}</span>
                </li>
              ))}
            </ul>
            <div className="my-6 flex items-center gap-3 text-sm font-medium text-brand-700">
              <span className="h-px flex-1 bg-hairline" aria-hidden />
              <ArrowDown className="h-4 w-4" aria-hidden />
              Connected in SASA
              <span className="h-px flex-1 bg-hairline" aria-hidden />
            </div>
            <ul className="divide-y divide-hairline overflow-hidden rounded-2xl ring-1 ring-hairline">
              {QUESTIONS.map((question) => (
                <li key={question} className="flex items-center gap-3 bg-surface px-4 py-3.5 text-[0.9375rem] font-medium text-ink-900">
                  <span className="grid h-6 w-6 shrink-0 place-items-center rounded-full bg-brand-50 text-brand-600">
                    <Check className="h-3.5 w-3.5" aria-hidden />
                  </span>
                  {question}
                </li>
              ))}
            </ul>
          </div>
        </Reveal>
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- 03 platform */

function Platform() {
  return (
    <section id="platform" className="scroll-mt-20 bg-surface py-20 md:py-28">
      <div className={WRAP}>
        <SectionHead
          eyebrow="Platform capabilities"
          title="One connected platform for Stakeholder Intelligence, AI Voice Intake, and Compliance"
        />

        <Reveal className="mt-14">
          <ModuleTabs />
          <p className="mt-4 text-center text-xs text-ink-500">Real screens from SASA, shown with demonstration data.</p>
        </Reveal>

        <Reveal className="mt-16">
          <div className="rounded-[1.25rem] bg-chrome-deep p-6 text-white md:p-8">
            <div className="flex flex-wrap items-center justify-between gap-4">
              <p className="flex items-center gap-2.5 text-[0.9375rem] font-semibold">
                <Clock className="h-4 w-4 text-chrome-accent" aria-hidden />
                Coming soon
              </p>
              <a href="#updates" className="text-sm font-semibold text-chrome-accent hover:underline">
                Get updates on upcoming modules
              </a>
            </div>
            <ul className="mt-6 grid gap-6 md:grid-cols-3 md:gap-8">
              {UPCOMING_MODULES.map((module) => (
                <li key={module.key} className="border-t border-chrome-line pt-5">
                  <h3 className="text-[1.0625rem] font-semibold text-white">{module.name}</h3>
                  <p className="mt-2 text-[0.9375rem] leading-relaxed text-chrome-muted">{module.summary}</p>
                </li>
              ))}
            </ul>
          </div>
        </Reveal>
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- 04 industries */

function Industries() {
  return (
    <section id="industries" className="scroll-mt-20 bg-canvas py-20 md:py-28">
      <div className={WRAP}>
        <SectionHead
          eyebrow="Industries & users"
          title="Built around the realities of project delivery"
          body="SASA is designed for infrastructure and extractive projects in Africa and emerging markets and covers Infrastructure & Construction, Building, Mining, Energy, and Oil & Gas sectors; where practitioners, contractors, engineering firms, and project clients share responsibility for ESHS compliance, community trust, and lender-grade accountability."
        />

        <Reveal className="mt-10">
          <ul className="flex flex-wrap gap-2.5" aria-label="Sectors">
            {SECTORS.map((sector) => (
              <li key={sector} className="inline-flex items-center gap-2 rounded-full bg-surface px-4 py-2 text-sm font-semibold text-ink-800 ring-1 ring-hairline">
                <Building2 className="h-4 w-4 text-brand-600" aria-hidden />
                {sector}
              </li>
            ))}
          </ul>
        </Reveal>

        <Reveal className="relative mt-12 overflow-hidden rounded-[1.75rem] bg-chrome-deep">
          <Image
            src="/landing/site-talk.webp"
            alt="Two engineers in hard hats talking on a construction site."
            width={1600}
            height={900}
            sizes="(min-width: 1240px) 1160px, 100vw"
            className="block aspect-[16/9] h-auto w-full object-cover md:aspect-[21/9]"
          />
        </Reveal>

        <h3 className="mt-16 text-[1.5rem] font-semibold tracking-[-0.025em] text-ink-900">Who SASA Is For</h3>
        <ul className="mt-6 grid gap-5 sm:grid-cols-2">
          {AUDIENCES.map(({ icon: Icon, title, text }, index) => (
            <Reveal as="li" key={title} delay={(index % 2) * 70} className="sasa-card p-6 md:p-7">
              <span className="grid h-11 w-11 place-items-center rounded-xl bg-brand-50 text-brand-600">
                <Icon className="h-5 w-5" aria-hidden />
              </span>
              <h4 className="mt-5 text-[1.125rem] font-semibold tracking-[-0.02em] text-ink-900">{title}</h4>
              <p className="mt-2 text-[0.9375rem] leading-relaxed text-ink-600">{text}</p>
            </Reveal>
          ))}
        </ul>
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- 05 about */

function About() {
  return (
    <section id="about" className="scroll-mt-20 bg-chrome-deep py-20 text-white md:py-28">
      <div className={WRAP}>
        <SectionHead
          eyebrow="About SASA"
          title="Born from the realities of field delivery"
          body="SASA is founded on a simple observation: field teams and project owners need practical, connected software to manage ESHS obligations without losing critical voices between meetings and spreadsheets."
          onDark
        />

        <div className="mt-14 grid items-start gap-12 lg:grid-cols-[0.8fr_1.2fr] lg:gap-16">
          <Reveal className="overflow-hidden rounded-[1.25rem]">
            <Image
              src="/landing/field-tablet.webp"
              alt="An engineer in a high-visibility vest recording on a tablet at a construction site."
              width={1100}
              height={1100}
              sizes="(min-width: 1024px) 440px, 90vw"
              className="block aspect-[4/5] h-auto w-full object-cover"
            />
          </Reveal>

          <div className="space-y-12">
            <Reveal>
              <p className="text-[1.1875rem] leading-[1.55] tracking-[-0.01em] text-chrome-fg md:text-[1.3125rem]">
                Drawing on more than ten years of field experience across major infrastructure and extractive projects
                including the East African Crude Oil Pipeline (EACOP), our Co-Founder and CEO, Kisare &ldquo;Josh&rdquo;
                Lutambi, saw firsthand the gap between lender standards, regulatory requirements, and the disconnected
                tools available to site teams in projects. Josh leads SASA&apos;s mission to combine structured
                stakeholder intelligence with accessible, local-language AI voice intake so every concern is heard and
                every commitment is traced to closure.
              </p>
            </Reveal>
            <Reveal delay={100}>
              <h3 className="flex items-center gap-2.5 text-[1.25rem] font-semibold text-white">
                <PhoneCall className="h-5 w-5 text-chrome-accent" aria-hidden />
                Our Story
              </h3>
              <p className="mt-4 text-[1.0625rem] leading-relaxed text-chrome-muted">
                While supporting large-scale projects in Tanzania, our founding team repeatedly encountered the same
                bottleneck: stakeholder records, consultation minutes, community phone calls, commitments, affected-person
                records, and contractor actions were scattered across spreadsheets, emails, and disconnected systems.
                Teams worked hard to address issues, but concerns raised outside office hours went unlogged, commitments
                lost their owners, and quarterly lender reporting required weeks of manual reconstruction.
              </p>
              <p className="mt-4 text-[1.0625rem] leading-relaxed text-chrome-muted">
                We are building SASA to close that loop. By uniting a living stakeholder database, a 24/7 multilingual AI
                voice and messaging intake engine, PAP records, incident notification, contractor assurance, and live
                reporting on one data spine, SASA gives project teams an auditable line of sight from initial concern to
                verified resolution.
              </p>
            </Reveal>
          </div>
        </div>
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- 06 pricing */

function Pricing() {
  return (
    <section id="pricing" className="scroll-mt-20 bg-canvas py-20 md:py-28">
      <div className={WRAP}>
        <SectionHead eyebrow="Pricing plans" title="Simple, transparent plans from pilot to enterprise" />

        <ul className="mt-14 grid gap-5 md:grid-cols-2 xl:grid-cols-4">
          {PLANS.map((plan, index) => (
            <Reveal
              as="li"
              key={plan.name}
              delay={(index % 4) * 70}
              className={cn(
                "flex h-full flex-col rounded-[1.5rem] p-7",
                plan.featured ? "bg-chrome-deep text-white ring-1 ring-chrome-line" : "bg-surface ring-1 ring-hairline",
              )}
            >
              <div className="flex items-center justify-between gap-3">
                <h3 className={cn("text-xl font-semibold tracking-[-0.02em]", plan.featured ? "text-white" : "text-ink-900")}>{plan.name}</h3>
                {plan.featured ? (
                  <span className="rounded-full bg-accent-solid px-3 py-1 text-xs font-semibold text-on-primary">Early Adopter</span>
                ) : null}
              </div>
              <p className={cn("mt-2 min-h-[3rem] text-[0.9375rem]", plan.featured ? "text-chrome-muted" : "text-ink-600")}>{plan.audience}</p>

              <div className="mt-6">
                <p className={cn("tabular text-[2.25rem] font-bold tracking-[-0.035em]", plan.featured ? "text-white" : "text-ink-900")}>{plan.price}</p>
                {plan.priceNote ? (
                  <p className={cn("mt-1 text-sm", plan.featured ? "text-chrome-muted" : "text-ink-500")}>{plan.priceNote}</p>
                ) : null}
              </div>

              <a
                href={plan.cta.href}
                className={cn(
                  "mt-7 inline-flex min-h-12 items-center justify-center rounded-full px-4 text-center text-[0.9375rem] font-semibold transition-colors",
                  plan.featured ? "bg-accent-solid text-on-primary hover:bg-accent-solid-hover" : "bg-ink-100 text-ink-900 hover:bg-ink-200",
                )}
              >
                {plan.cta.label}
              </a>

              <ul className={cn("mt-7 space-y-3 border-t pt-6 text-[0.9375rem]", plan.featured ? "border-chrome-line" : "border-hairline")}>
                {plan.features.map((feature) => (
                  <li key={feature} className="flex items-start gap-3">
                    <Check className={cn("mt-0.5 h-4 w-4 shrink-0", plan.featured ? "text-chrome-accent" : "text-brand-600")} aria-hidden />
                    <span className={plan.featured ? "text-chrome-fg" : "text-ink-700"}>{feature}</span>
                  </li>
                ))}
              </ul>
            </Reveal>
          ))}
        </ul>
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- 07 get started */

function GetStartedSection() {
  return (
    <section id="get-started" className="scroll-mt-20 bg-surface py-20 md:py-28">
      <div className={WRAP}>
        <SectionHead
          eyebrow="Get started"
          title="Pilot, demo and module updates"
          body="Apply for the 30-day pilot, book a demo, or hear when the next modules are ready."
        />
        <Reveal className="mt-12">
          <GetStarted />
        </Reveal>
      </div>
    </section>
  );
}

/* ---------------------------------------------------------------- 08 FAQ and contact */

function FaqSection() {
  return (
    <section id="faq" className="scroll-mt-20 bg-canvas py-20 md:py-28">
      <div className={cn(WRAP, "grid gap-12 lg:grid-cols-[0.8fr_1.2fr] lg:gap-16")}>
        <Reveal>
          <Eyebrow>FAQ</Eyebrow>
          <h2 className="mt-4 text-[2.25rem] font-semibold leading-[1.04] tracking-[-0.042em] text-ink-900 md:text-[3.25rem]">
            Frequently asked questions
          </h2>
        </Reveal>
        <Reveal delay={100}>
          <Faq items={FAQ} />
        </Reveal>
      </div>
    </section>
  );
}

function Contact() {
  return (
    <section id="contact" className="scroll-mt-20 bg-surface py-20 md:py-28">
      <div className={cn(WRAP, "grid gap-12 lg:grid-cols-[0.8fr_1.2fr] lg:gap-16")}>
        <Reveal>
          <Eyebrow>Contact us</Eyebrow>
          <h2 className="mt-4 text-[2.25rem] font-semibold leading-[1.04] tracking-[-0.042em] text-ink-900 md:text-[3.25rem]">
            Prefer to speak with our team directly?
          </h2>
          <p className="mt-6 text-[1.0625rem] leading-relaxed text-ink-600">We&apos;re here to help and will get back to you promptly.</p>
        </Reveal>
        <Reveal delay={100}>
          <ContactCard />
        </Reveal>
      </div>
    </section>
  );
}
