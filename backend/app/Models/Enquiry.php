<?php

namespace App\Models;

use App\Models\Concerns\Auditable;
use Illuminate\Database\Eloquent\Model;

/**
 * ENQ-2026-0001: a form from the public website. Since December 2026 the site
 * has three: "Join the Early Adopter Program" (pilot), "Request a demo" (demo)
 * and "Get updates on upcoming modules" (updates). Earlier enquiries keep
 * their types: "Register interest" (interest) and "Request a quote" (quote). Made by the public, so it is addressed in URLs by an unguessable
 * ULID, never by its numeric id.
 */
class Enquiry extends Model
{
    use Auditable;

    public const AUDIT_NAME = 'enquiry';

    /** Every type an enquiry can have, including those no longer offered. */
    public const TYPES = ['pilot', 'demo', 'updates', 'interest', 'quote'];

    /** The forms on the website today. */
    public const FORM_TYPES = ['pilot', 'demo', 'updates'];

    public const SECTORS = ['infrastructure', 'mining', 'energy', 'other'];

    /** Who is applying for the pilot. */
    public const REQUESTER_TYPES = ['company', 'individual', 'group'];

    /** "I'm interested as…" */
    public const ROLES = ['eshs_professional', 'contractor', 'engineering_firm', 'project_client', 'other'];

    /** "Which workflow would you like to see?" on the pilot and demo forms. */
    public const WORKFLOWS = [
        'ai_voice_intake', 'stakeholder_engagement', 'grievance_management',
        'pap_register', 'incident_notification', 'eshs_assurance',
        'dashboards_reporting', 'platform_overview',
    ];

    /** The modules the "Get updates" form lets people follow. */
    public const UPCOMING_MODULES = ['health_safety', 'hr_ir', 'environmental'];

    public const STATUSES = ['new', 'contacted', 'closed'];

    /** The module list of the earlier forms, kept to read old enquiries. */
    public const MODULES = [
        'stakeholder_register', 'stakeholder_engagement', 'grievance_management',
        'pap_register', 'incident_notification', 'eshs_assurance',
        'dashboards_reporting', 'not_sure',
    ];

    /** Qualifying answers on a quote request, stored in `details`. */
    public const COMPANY_SIZES = ['1-50', '51-200', '201-1000', '1000+'];

    public const PROJECT_STAGES = ['planning', 'construction', 'operation', 'mixed'];

    public const START_TIMEFRAMES = ['now', '1-3_months', '3-6_months', 'later'];

    /** The answers stored in `details`, for each type that has any. */
    public const DETAIL_KEYS = [
        'pilot' => ['requester_type', 'project', 'location', 'role'],
        'demo' => ['role'],
        'quote' => ['company_size', 'projects_count', 'users_count', 'project_location', 'project_stage', 'start_timeframe'],
    ];

    /** A name to show for the enquiry: the organisation, the person, or the address. */
    public function displayName(): string
    {
        return $this->organization ?: ($this->full_name ?: $this->email);
    }

    /** The abuse-review hash says nothing useful in an audit row. */
    protected array $auditExcluded = ['ip_hash'];

    protected $fillable = [
        'type', 'full_name', 'email', 'organization', 'sector', 'phone', 'modules', 'details', 'message',
    ];

    protected function casts(): array
    {
        return [
            'modules' => 'array',
            'details' => 'array',
            'handled_at' => 'datetime',
            'archived_at' => 'datetime',
        ];
    }

    public function handler()
    {
        return $this->belongsTo(User::class, 'handled_by');
    }

    /** The most recent demo workspace given in answer to this enquiry. */
    public function latestDemo()
    {
        return $this->hasOne(Demo::class)->latestOfMany();
    }
}
