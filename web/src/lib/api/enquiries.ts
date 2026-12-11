"use client";

import { useQuery } from "@tanstack/react-query";
import { apiRequest } from "./client";
import { clean, useApiMutation, type Query } from "./hooks";
import type { Paginated } from "@/types/api";

/** The forms on the website today, then two from before December 2026. */
export type EnquiryFormType = "pilot" | "demo" | "updates";
export type EnquiryType = EnquiryFormType | "interest" | "quote";
export type EnquiryStatus = "new" | "contacted" | "closed";

export interface EnquiryInput {
  type: EnquiryFormType;
  email: string;
  full_name?: string;
  /** Pilot: company, individual or group. */
  requester_type?: string;
  organization?: string;
  project?: string;
  location?: string;
  role?: string;
  phone?: string;
  workflows?: string[];
  upcoming_modules?: string[];
  message?: string;
  /** Left empty by people; filled by bots. */
  website?: string;
}

/** A form's own answers. Which keys are present depends on the type. */
export interface EnquiryDetails {
  requester_type?: string | null;
  project?: string | null;
  location?: string | null;
  role?: string | null;
  /* Quote requests, before December 2026. */
  company_size?: string | null;
  projects_count?: number | null;
  users_count?: number | null;
  project_location?: string | null;
  project_stage?: string | null;
  start_timeframe?: string | null;
}

export interface ContactDetails {
  email: string | null;
  phone: string | null;
  whatsapp: string | null;
  address: string | null;
}

export function usePublicContact() {
  return useQuery({
    queryKey: ["public-contact"],
    queryFn: () => apiRequest<{ data: ContactDetails }>("/public/contact", { withoutProject: true, allowUnauthenticated: true }),
    staleTime: 10 * 60_000,
    retry: false,
  });
}

export interface Enquiry {
  id: number;
  public_id: string;
  reference: string;
  type: EnquiryType;
  full_name: string | null;
  email: string;
  organization: string | null;
  sector: string | null;
  phone: string | null;
  modules: string[] | null;
  message: string | null;
  status: EnquiryStatus;
  admin_notes: string | null;
  handled_by: { id: number; name: string } | null;
  handled_at: string | null;
  created_at: string;
  details?: EnquiryDetails | null;
  /** The latest demo workspace given for this enquiry. */
  demo?: { public_id: string; status: "active" | "expired" | "ended" | "converted"; ends_at: string } | null;
}

export function submitEnquiry(body: EnquiryInput) {
  return apiRequest<{ data: { reference: string; type: EnquiryType } }>("/public/enquiries", {
    method: "POST",
    body,
    withoutProject: true,
    allowUnauthenticated: true,
  });
}

export function useEnquiries(query: Query = {}) {
  return useQuery({
    queryKey: ["admin-enquiries", clean(query)],
    queryFn: () => apiRequest<Paginated<Enquiry>>("/admin/enquiries", { withoutProject: true, query: clean(query) }),
  });
}

export function useUpdateEnquiry() {
  return useApiMutation(
    ({ publicId, status, admin_notes }: { publicId: string; status: EnquiryStatus; admin_notes: string | null }) =>
      apiRequest<{ data: Enquiry }>(`/admin/enquiries/${publicId}`, {
        method: "PATCH",
        withoutProject: true,
        body: { status, admin_notes },
      }),
    ["admin-enquiries"],
  );
}
