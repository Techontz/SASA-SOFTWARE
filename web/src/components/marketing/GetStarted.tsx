"use client";

import { CircleCheck } from "lucide-react";
import Link from "next/link";
import { useEffect, useRef, useState, type FormEvent, type KeyboardEvent, type ReactNode } from "react";
import { Button } from "@/components/ui/Button";
import { Checkbox, Field, FieldRow, Input, Select, Textarea } from "@/components/ui/Form";
import { ApiRequestError } from "@/lib/api/client";
import { submitEnquiry, type EnquiryFormType, type EnquiryInput } from "@/lib/api/enquiries";
import { REQUESTER_TYPES, ROLES, UPCOMING_MODULES, WORKFLOWS } from "@/lib/content/modules";
import { cn } from "@/lib/utils";

/*
 * "Get started": the 30-day pilot, a demo, or updates on upcoming modules, in
 * one card with three tabs. A link to #pilot, #demo or #updates opens that tab
 * and scrolls here, so every call to action on the page can lead straight to
 * the right form.
 */

const TABS: Array<{ key: EnquiryFormType; label: string; short: string }> = [
  { key: "pilot", label: "Join the Early Adopter Program", short: "30-day pilot" },
  { key: "demo", label: "Request a Demo", short: "Demo" },
  { key: "updates", label: "Get Updates on Upcoming Modules", short: "Module updates" },
];

const isTab = (value: string): value is EnquiryFormType => TABS.some((tab) => tab.key === value);

export function GetStarted() {
  const [active, setActive] = useState<EnquiryFormType>("pilot");
  const rootRef = useRef<HTMLDivElement | null>(null);
  const tabsRef = useRef<Array<HTMLButtonElement | null>>([]);

  useEffect(() => {
    const open = (tab: EnquiryFormType) => {
      setActive(tab);
      rootRef.current?.closest("section")?.scrollIntoView({ block: "start", behavior: "smooth" });
    };
    const follow = () => {
      const hash = window.location.hash.replace("#", "");
      if (isTab(hash)) open(hash);
    };
    /* A link to #demo on this page. Caught before the router sees it: a
       router hash change fires no hashchange event, and clicking the same
       link twice would change nothing. */
    const onClick = (event: MouseEvent) => {
      if (event.defaultPrevented || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey) return;
      const link = event.target instanceof Element ? event.target.closest("a") : null;
      const tab = link?.hash.replace("#", "") ?? "";
      if (!link || link.pathname !== window.location.pathname || !isTab(tab)) return;
      event.preventDefault();
      window.history.replaceState(window.history.state, "", `#${tab}`);
      open(tab);
    };
    follow();
    window.addEventListener("hashchange", follow);
    document.addEventListener("click", onClick, true);
    return () => {
      window.removeEventListener("hashchange", follow);
      document.removeEventListener("click", onClick, true);
    };
  }, []);

  const onKeyDown = (event: KeyboardEvent<HTMLDivElement>) => {
    const index = TABS.findIndex((tab) => tab.key === active);
    const last = TABS.length - 1;
    const next =
      event.key === "ArrowRight" ? (index === last ? 0 : index + 1) : event.key === "ArrowLeft" ? (index === 0 ? last : index - 1) : null;
    if (next === null) return;
    event.preventDefault();
    setActive(TABS[next]!.key);
    tabsRef.current[next]?.focus();
  };

  return (
    <div ref={rootRef} className="sasa-card overflow-hidden">
      <div
        role="tablist"
        aria-label="Get started"
        onKeyDown={onKeyDown}
        className="grid grid-cols-3 border-b border-hairline bg-surface-sunken"
      >
        {TABS.map((tab, index) => {
          const selected = tab.key === active;
          return (
            <button
              key={tab.key}
              ref={(element) => {
                tabsRef.current[index] = element;
              }}
              type="button"
              role="tab"
              id={`get-started-tab-${tab.key}`}
              aria-selected={selected}
              aria-controls={`get-started-panel-${tab.key}`}
              tabIndex={selected ? 0 : -1}
              onClick={() => setActive(tab.key)}
              className={cn(
                "relative px-3 py-4 text-center text-sm font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-brand-300 sm:px-5 sm:text-[0.9375rem]",
                selected ? "bg-surface text-ink-900" : "text-ink-600 hover:text-ink-900",
              )}
            >
              <span className="hidden md:inline">{tab.label}</span>
              <span className="md:hidden">{tab.short}</span>
              <span className={cn("absolute inset-x-0 top-0 h-0.5", selected ? "bg-accent-solid" : "bg-transparent")} aria-hidden />
            </button>
          );
        })}
      </div>

      <div
        id={`get-started-panel-${active}`}
        role="tabpanel"
        aria-labelledby={`get-started-tab-${active}`}
        className="p-6 sm:p-8 md:p-10"
      >
        {active === "pilot" ? <PilotForm key="pilot" /> : active === "demo" ? <DemoForm key="demo" /> : <UpdatesForm key="updates" />}
      </div>
    </div>
  );
}

/* ------------------------------------------------------------ shared */

type Errors = Record<string, string>;

const EMAIL = /^\S+@\S+\.\S+$/;

/** Sends one form and remembers how it went. */
function useEnquiry() {
  const [errors, setErrors] = useState<Errors>({});
  const [formError, setFormError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [reference, setReference] = useState<string | null>(null);

  const send = async (body: EnquiryInput, local: Errors) => {
    setErrors(local);
    if (Object.keys(local).length) return;

    setBusy(true);
    setFormError(null);
    try {
      const { data } = await submitEnquiry(body);
      setReference(data.reference);
    } catch (error) {
      if (error instanceof ApiRequestError && error.validationErrors) {
        setErrors(
          Object.fromEntries(
            Object.entries(error.validationErrors).map(([key, value]) => [key.replace(/\.\d+$/, ""), value[0] ?? ""]),
          ),
        );
      }
      setFormError(
        error instanceof ApiRequestError && error.isOffline
          ? "You are offline. Connect to the internet and send the form again."
          : "We could not send the form just now. Please try again.",
      );
    } finally {
      setBusy(false);
    }
  };

  return { errors, formError, busy, reference, send, reset: () => setReference(null) };
}

function Done({ title, children, reference, onAgain }: { title: string; children: ReactNode; reference?: string; onAgain: () => void }) {
  return (
    <div className="flex flex-col items-center py-6 text-center" role="status">
      <span className="grid h-16 w-16 place-items-center rounded-full bg-success-50 text-success-700">
        <CircleCheck className="h-8 w-8" aria-hidden />
      </span>
      <h3 className="mt-6 text-2xl font-semibold tracking-[-0.03em] text-ink-900">{title}</h3>
      <div className="mt-3 max-w-[30rem] text-ink-600">{children}</div>
      {reference ? (
        <p className="mt-6 rounded-full bg-ink-100 px-4 py-2 text-sm font-medium text-ink-800">Reference {reference}</p>
      ) : null}
      <button type="button" onClick={onAgain} className="mt-8 text-sm font-semibold text-brand-700 hover:underline">
        Send another form
      </button>
    </div>
  );
}

function Choices({
  legend,
  options,
  chosen,
  onChange,
  error,
  columns = 2,
}: {
  legend: string;
  options: ReadonlyArray<{ key: string; label: string }>;
  chosen: string[];
  onChange: (next: string[]) => void;
  error?: string;
  columns?: 1 | 2;
}) {
  return (
    <fieldset>
      <legend className="mb-2 flex flex-wrap items-baseline gap-x-2 text-sm font-medium text-ink-800">
        {legend}
        <span className="text-danger-500" aria-hidden>
          *
        </span>
        <span className="text-xs font-normal text-ink-500">choose at least one</span>
      </legend>
      <div className={cn("grid gap-x-6 gap-y-1", columns === 2 && "sm:grid-cols-2")}>
        {options.map((option) => (
          <Checkbox
            key={option.key}
            label={option.label}
            checked={chosen.includes(option.key)}
            onChange={(on) =>
              onChange(on ? options.map((o) => o.key).filter((key) => key === option.key || chosen.includes(key)) : chosen.filter((key) => key !== option.key))
            }
          />
        ))}
      </div>
      {error ? (
        <p className="mt-1.5 text-sm text-danger-600" role="alert">
          {error}
        </p>
      ) : null}
    </fieldset>
  );
}

function Honeypot({ value, onChange }: { value: string; onChange: (value: string) => void }) {
  // A field people never see; bots fill it in.
  return (
    <div className="absolute -left-[9999px] h-0 w-0 overflow-hidden" aria-hidden>
      <label>
        Website
        <input tabIndex={-1} autoComplete="off" value={value} onChange={(event) => onChange(event.target.value)} />
      </label>
    </div>
  );
}

function Footer({ formError, busy, label }: { formError: string | null; busy: boolean; label: string }) {
  return (
    <>
      {formError ? (
        <p className="mt-6 rounded-xl bg-danger-50 p-3.5 text-sm text-danger-700" role="alert">
          {formError}
        </p>
      ) : null}
      <Button type="submit" variant="accent" size="lg" fullWidth loading={busy} className="mt-8">
        {label}
      </Button>
      <p className="mt-4 text-center text-xs text-ink-500">
        We use these details only to respond to you. See{" "}
        <Link href="/privacy" className="font-medium text-brand-700 hover:underline">
          Privacy and website terms
        </Link>
        .
      </p>
    </>
  );
}

const MESSAGE_HINT = "Briefly describe what you'd like to see. Leave out confidential projects or personal information.";

/* ------------------------------------------------------------ pilot */

function PilotForm() {
  const [v, setV] = useState({
    full_name: "",
    email: "",
    requester_type: "",
    organization: "",
    project: "",
    location: "",
    role: "",
    message: "",
    website: "",
  });
  const [workflows, setWorkflows] = useState<string[]>([]);
  const { errors, formError, busy, reference, send, reset } = useEnquiry();
  const set = (key: keyof typeof v) => (value: string) => setV((current) => ({ ...current, [key]: value }));
  const company = v.requester_type === "company";

  if (reference) {
    return (
      <Done title="Thanks for applying to the Early Adopter Program." reference={reference} onAgain={reset}>
        Our team will email you about the next steps. Submitting this form does not create a software account or confirm
        pilot access.
      </Done>
    );
  }

  const submit = (event: FormEvent) => {
    event.preventDefault();
    const local: Errors = {};
    if (v.full_name.trim().length < 2) local.full_name = "Enter your full name.";
    if (!EMAIL.test(v.email.trim())) local.email = "Enter a valid email address.";
    if (!v.requester_type) local.requester_type = "Choose who is applying.";
    if (company && v.organization.trim().length < 2) local.organization = "Enter the name of your company.";
    if (v.project.trim().length < 2) local.project = "Enter the project you would use SASA on.";
    if (v.location.trim().length < 2) local.location = "Enter where the project is.";
    if (!v.role) local.role = "Choose what you are interested as.";
    if (!workflows.length) local.workflows = "Choose at least one workflow.";
    void send(
      {
        type: "pilot",
        full_name: v.full_name.trim(),
        email: v.email.trim(),
        requester_type: v.requester_type,
        organization: company ? v.organization.trim() : undefined,
        project: v.project.trim(),
        location: v.location.trim(),
        role: v.role,
        workflows,
        message: v.message.trim() || undefined,
        website: v.website || undefined,
      },
      local,
    );
  };

  return (
    <form onSubmit={submit} noValidate>
      <h3 className="text-xl font-semibold tracking-[-0.02em] text-ink-900">Join the Early Adopter Program (30-Day Free Pilot)</h3>
      <p className="mt-2 max-w-[46rem] text-[0.9375rem] leading-relaxed text-ink-600">
        Apply SASA to an infrastructure or extractive project and help define the future of ESHS compliance management.
        Participating users receive 30-day access to selected SASA modules, dedicated remote onboarding support, and a
        feedback session to influence future platform development.
      </p>

      <div className="mt-8 space-y-5">
        <FieldRow>
          <Field label="Full name" required error={errors.full_name} htmlFor="pilot-full_name">
            <Input id="pilot-full_name" autoComplete="name" value={v.full_name} onChange={(e) => set("full_name")(e.target.value)} invalid={Boolean(errors.full_name)} />
          </Field>
          <Field
            label="Email address"
            required
            error={errors.email}
            hint="Use company email for company requesters; personal emails are accepted for individual professionals."
            htmlFor="pilot-email"
          >
            <Input
              id="pilot-email"
              type="email"
              autoComplete="email"
              autoCapitalize="none"
              value={v.email}
              onChange={(e) => set("email")(e.target.value)}
              invalid={Boolean(errors.email)}
            />
          </Field>
        </FieldRow>
        <FieldRow>
          <Field label="Requester type" required error={errors.requester_type} htmlFor="pilot-requester_type">
            <Select
              id="pilot-requester_type"
              value={v.requester_type}
              onChange={(e) => set("requester_type")(e.target.value)}
              invalid={Boolean(errors.requester_type)}
            >
              <option value="">Choose</option>
              {REQUESTER_TYPES.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </Select>
          </Field>
          {company ? (
            <Field label="Company" required error={errors.organization} htmlFor="pilot-organization">
              <Input
                id="pilot-organization"
                autoComplete="organization"
                value={v.organization}
                onChange={(e) => set("organization")(e.target.value)}
                invalid={Boolean(errors.organization)}
              />
            </Field>
          ) : null}
        </FieldRow>
        <FieldRow>
          <Field label="Project" required error={errors.project} htmlFor="pilot-project">
            <Input id="pilot-project" value={v.project} onChange={(e) => set("project")(e.target.value)} invalid={Boolean(errors.project)} />
          </Field>
          <Field
            label="Location"
            required
            error={errors.location}
            hint="Region (for Tanzania), or specific country/region for projects outside Tanzania (e.g., other African countries, Asia)."
            htmlFor="pilot-location"
          >
            <Input id="pilot-location" value={v.location} onChange={(e) => set("location")(e.target.value)} invalid={Boolean(errors.location)} />
          </Field>
        </FieldRow>
        <FieldRow>
          <Field label="I'm interested as…" required error={errors.role} htmlFor="pilot-role">
            <RoleSelect id="pilot-role" value={v.role} onChange={set("role")} invalid={Boolean(errors.role)} />
          </Field>
        </FieldRow>

        <Choices legend="Which workflow would you like to see?" options={WORKFLOWS} chosen={workflows} onChange={setWorkflows} error={errors.workflows} />

        <Field label="What would you like us to cover?" optional error={errors.message} hint={MESSAGE_HINT} htmlFor="pilot-message">
          <Textarea id="pilot-message" rows={4} maxLength={2000} value={v.message} onChange={(e) => set("message")(e.target.value)} />
        </Field>
        <Honeypot value={v.website} onChange={set("website")} />
      </div>

      <Footer formError={formError} busy={busy} label="Join the Early Adopter Program" />
    </form>
  );
}

function RoleSelect({ id, value, onChange, invalid }: { id: string; value: string; onChange: (value: string) => void; invalid: boolean }) {
  return (
    <Select id={id} value={value} onChange={(event) => onChange(event.target.value)} invalid={invalid}>
      <option value="">Choose</option>
      {ROLES.map((option) => (
        <option key={option.value} value={option.value}>
          {option.label}
        </option>
      ))}
    </Select>
  );
}

/* ------------------------------------------------------------ demo */

function DemoForm() {
  const [v, setV] = useState({ full_name: "", email: "", phone: "", organization: "", role: "", message: "", website: "" });
  const [workflows, setWorkflows] = useState<string[]>([]);
  const { errors, formError, busy, reference, send, reset } = useEnquiry();
  const set = (key: keyof typeof v) => (value: string) => setV((current) => ({ ...current, [key]: value }));

  if (reference) {
    return (
      <Done title="Thanks for requesting a SASA demo." reference={reference} onAgain={reset}>
        Our team will email you to arrange a suitable time. Submitting this form does not confirm a booking.
      </Done>
    );
  }

  const submit = (event: FormEvent) => {
    event.preventDefault();
    const local: Errors = {};
    if (v.full_name.trim().length < 2) local.full_name = "Enter your full name.";
    if (!EMAIL.test(v.email.trim())) local.email = "Enter a valid email address.";
    if (!v.role) local.role = "Choose what you are interested as.";
    if (!workflows.length) local.workflows = "Choose at least one workflow.";
    void send(
      {
        type: "demo",
        full_name: v.full_name.trim(),
        email: v.email.trim(),
        phone: v.phone.trim() || undefined,
        organization: v.organization.trim() || undefined,
        role: v.role,
        workflows,
        message: v.message.trim() || undefined,
        website: v.website || undefined,
      },
      local,
    );
  };

  return (
    <form onSubmit={submit} noValidate>
      <h3 className="text-xl font-semibold tracking-[-0.02em] text-ink-900">Request a Demo</h3>
      <p className="mt-2 max-w-[46rem] text-[0.9375rem] leading-relaxed text-ink-600">
        Tell us who you are and the workflows you want to see. Our team will email you to arrange a suitable time.
      </p>

      <div className="mt-8 space-y-5">
        <FieldRow>
          <Field label="Full name" required error={errors.full_name} htmlFor="demo-full_name">
            <Input id="demo-full_name" autoComplete="name" value={v.full_name} onChange={(e) => set("full_name")(e.target.value)} invalid={Boolean(errors.full_name)} />
          </Field>
          <Field label="Email address" required error={errors.email} hint="Use the address where we can reach you." htmlFor="demo-email">
            <Input
              id="demo-email"
              type="email"
              autoComplete="email"
              autoCapitalize="none"
              value={v.email}
              onChange={(e) => set("email")(e.target.value)}
              invalid={Boolean(errors.email)}
            />
          </Field>
        </FieldRow>
        <FieldRow>
          <Field label="Phone number" optional error={errors.phone} hint="WhatsApp number preferred." htmlFor="demo-phone">
            <Input id="demo-phone" type="tel" inputMode="tel" autoComplete="tel" value={v.phone} onChange={(e) => set("phone")(e.target.value)} invalid={Boolean(errors.phone)} />
          </Field>
          <Field
            label="Company"
            error={errors.organization}
            hint="Required if requested by a company; optional for individual professionals."
            htmlFor="demo-organization"
          >
            <Input id="demo-organization" autoComplete="organization" value={v.organization} onChange={(e) => set("organization")(e.target.value)} />
          </Field>
        </FieldRow>
        <FieldRow>
          <Field label="I'm interested as…" required error={errors.role} htmlFor="demo-role">
            <Select id="demo-role" value={v.role} onChange={(e) => set("role")(e.target.value)} invalid={Boolean(errors.role)}>
              <option value="">Choose</option>
              {ROLES.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.value === "other" ? "Other professional" : option.label}
                </option>
              ))}
            </Select>
          </Field>
        </FieldRow>

        <Choices legend="Which workflow would you like to see?" options={WORKFLOWS} chosen={workflows} onChange={setWorkflows} error={errors.workflows} />

        <Field label="What would you like us to cover?" optional error={errors.message} hint={MESSAGE_HINT} htmlFor="demo-message">
          <Textarea id="demo-message" rows={4} maxLength={2000} value={v.message} onChange={(e) => set("message")(e.target.value)} />
        </Field>
        <Honeypot value={v.website} onChange={set("website")} />
      </div>

      <Footer formError={formError} busy={busy} label="Request a Demo" />
    </form>
  );
}

/* ------------------------------------------------------------ updates */

function UpdatesForm() {
  const [email, setEmail] = useState("");
  const [website, setWebsite] = useState("");
  const [modules, setModules] = useState<string[]>([]);
  const { errors, formError, busy, reference, send, reset } = useEnquiry();

  if (reference) {
    return (
      <Done title="Thanks for signing up." onAgain={reset}>
        We&apos;ll email you about the modules you selected.
      </Done>
    );
  }

  const submit = (event: FormEvent) => {
    event.preventDefault();
    const local: Errors = {};
    if (!EMAIL.test(email.trim())) local.email = "Enter a valid email address.";
    if (!modules.length) local.upcoming_modules = "Choose at least one module.";
    void send({ type: "updates", email: email.trim(), upcoming_modules: modules, website: website || undefined }, local);
  };

  return (
    <form onSubmit={submit} noValidate>
      <h3 className="text-xl font-semibold tracking-[-0.02em] text-ink-900">Get Updates on Upcoming Modules</h3>
      <p className="mt-2 max-w-[46rem] text-[0.9375rem] leading-relaxed text-ink-600">
        Health & Safety, HR/IR and Environmental Management are coming soon. Tell us which you would like to hear about.
      </p>

      <div className="mt-8 space-y-5">
        <FieldRow>
          <Field label="Email address" required error={errors.email} htmlFor="updates-email">
            <Input
              id="updates-email"
              type="email"
              autoComplete="email"
              autoCapitalize="none"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              invalid={Boolean(errors.email)}
            />
          </Field>
        </FieldRow>
        <Choices
          legend="Modules you're interested in"
          options={UPCOMING_MODULES.map((module) => ({ key: module.key, label: module.name }))}
          chosen={modules}
          onChange={setModules}
          error={errors.upcoming_modules}
          columns={1}
        />
        <Honeypot value={website} onChange={setWebsite} />
      </div>

      <Footer formError={formError} busy={busy} label="Get Module Updates" />
    </form>
  );
}
