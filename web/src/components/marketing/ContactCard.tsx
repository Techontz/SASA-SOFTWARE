"use client";

import { Mail, MapPin, MessageCircle, MessagesSquare, Phone } from "lucide-react";
import type { ReactNode } from "react";
import { usePublicContact } from "@/lib/api/enquiries";

/**
 * How to reach the Customer Success team. The details come from the server's
 * configuration, so they change without a release. "Chat now" opens a live
 * WhatsApp conversation with the team.
 */
export function ContactCard() {
  const { data, isLoading } = usePublicContact();
  const contact = data?.data;

  if (isLoading) {
    return (
      <div className="space-y-3" aria-hidden>
        {[0, 1, 2, 3].map((index) => (
          <div key={index} className="sasa-skeleton h-16 rounded-2xl" />
        ))}
      </div>
    );
  }
  if (!contact || (!contact.email && !contact.phone && !contact.whatsapp && !contact.address)) {
    return <p className="text-ink-600">Our contact details could not be loaded just now. Please refresh the page in a moment.</p>;
  }

  const whatsapp = contact.whatsapp?.replace(/[^\d]/g, "");
  const chat = whatsapp ? `https://wa.me/${whatsapp}?text=${encodeURIComponent("Hello SASA team, I have a question about SASA.")}` : null;

  return (
    <ul className="space-y-3">
      {whatsapp ? (
        <Row icon={<MessageCircle className="h-5 w-5" aria-hidden />} label="Customer Success Team (WhatsApp)">
          <a href={`https://wa.me/${whatsapp}`} target="_blank" rel="noopener noreferrer" className="hover:text-brand-700 hover:underline">
            {contact.whatsapp}
          </a>
        </Row>
      ) : null}
      {contact.phone && contact.phone.replace(/[^\d]/g, "") !== whatsapp ? (
        <Row icon={<Phone className="h-5 w-5" aria-hidden />} label="Phone">
          <a href={`tel:${contact.phone.replace(/\s/g, "")}`} className="hover:text-brand-700 hover:underline">
            {contact.phone}
          </a>
        </Row>
      ) : null}
      {contact.email ? (
        <Row icon={<Mail className="h-5 w-5" aria-hidden />} label="Customer Success Email">
          <a href={`mailto:${contact.email}`} className="break-all hover:text-brand-700 hover:underline">
            {contact.email}
          </a>
        </Row>
      ) : null}
      {chat ? (
        <Row icon={<MessagesSquare className="h-5 w-5" aria-hidden />} label="Live Support">
          <a
            href={chat}
            target="_blank"
            rel="noopener noreferrer"
            className="mt-1 inline-flex h-10 items-center gap-2 rounded-[0.625rem] bg-accent-solid px-4 text-sm font-semibold text-on-primary transition-colors hover:bg-accent-solid-hover"
          >
            Chat Now
          </a>
        </Row>
      ) : null}
      {contact.address ? (
        <Row icon={<MapPin className="h-5 w-5" aria-hidden />} label="Office Address">
          <address className="not-italic">{contact.address}</address>
        </Row>
      ) : null}
    </ul>
  );
}

function Row({ icon, label, children }: { icon: ReactNode; label: string; children: ReactNode }) {
  return (
    <li className="flex items-start gap-4 rounded-2xl bg-surface p-4 ring-1 ring-hairline">
      <span className="grid h-10 w-10 shrink-0 place-items-center rounded-full bg-brand-50 text-brand-600">{icon}</span>
      <span className="min-w-0">
        <span className="block text-sm text-ink-500">{label}</span>
        <span className="mt-0.5 block font-semibold text-ink-900">{children}</span>
      </span>
    </li>
  );
}
