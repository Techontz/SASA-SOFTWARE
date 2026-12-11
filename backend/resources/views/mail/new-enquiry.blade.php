{{-- Plain text, so nothing is HTML-escaped: an "&" in a company name stays an "&". --}}
@php
    $labels = [
        'requester_type' => ['company' => 'Company', 'individual' => 'Individual professional', 'group' => 'Group of up to 5'],
        'role' => ['eshs_professional' => 'ESHS professional', 'contractor' => 'Contractor', 'engineering_firm' => 'Engineering firm', 'project_client' => 'Project client', 'other' => 'Other'],
    ];
    $choice = fn (string $key, ?string $value) => $value === null ? 'Not given' : ($labels[$key][$value] ?? $value);
    $details = is_array($enquiry->details) ? $enquiry->details : [];
@endphp
{!! match ($enquiry->type) {
    'pilot' => 'Someone has applied for the Early Adopter Program (30-day pilot).',
    'demo' => 'Someone has asked for a demo of SASA.',
    'updates' => 'Someone has signed up for updates on upcoming modules.',
    'quote' => 'Someone has asked for a quote for SASA.',
    default => 'Someone has registered interest in SASA.',
} !!}

Reference: {!! $enquiry->reference !!}
@if ($enquiry->full_name)
Name: {!! $enquiry->full_name !!}
@endif
E-mail: {!! $enquiry->email !!}
@if ($enquiry->type === 'pilot')
Applying as: {!! $choice('requester_type', $details['requester_type'] ?? null) !!}
@endif
@if ($enquiry->type !== 'updates')
Company: {!! $enquiry->organization ?? 'Not given' !!}
@endif
@if ($enquiry->type === 'pilot')
Project: {!! $details['project'] ?? 'Not given' !!}
Location: {!! $details['location'] ?? 'Not given' !!}
@endif
@if (in_array($enquiry->type, ['pilot', 'demo'], true))
Interested as: {!! $choice('role', $details['role'] ?? null) !!}
@endif
@if ($enquiry->type === 'demo')
Phone: {!! $enquiry->phone ?? 'Not given' !!}
@endif
{!! $enquiry->type === 'updates' ? 'Modules' : 'Workflows' !!}: {!! $enquiry->modules ? implode(', ', array_map(fn ($m) => str_replace('_', ' ', $m), $enquiry->modules)) : 'Not given' !!}
@if ($enquiry->type !== 'updates')

Message:
{!! $enquiry->message ?? 'None' !!}
@endif

Reply to this e-mail to answer {!! $enquiry->full_name ?? $enquiry->email !!} directly.
