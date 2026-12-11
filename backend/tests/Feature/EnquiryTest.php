<?php

namespace Tests\Feature;

use App\Domain\Tenancy\TenantContext;
use App\Mail\NewEnquiryMail;
use App\Models\AuditLog;
use App\Models\Enquiry;
use App\Models\Role;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

class EnquiryTest extends TestCase
{
    use RefreshDatabase;

    private const URL = '/api/v1/public/enquiries';

    protected function setUp(): void
    {
        parent::setUp();
        $this->seedPlatform();
        config(['sasa.enquiries.notify' => '']);
    }

    /** @return array<string,mixed> */
    private function payload(array $overrides = []): array
    {
        return array_merge([
            'type' => 'pilot',
            'full_name' => 'Neema Kweka',
            'email' => 'Neema@Example.co.tz',
            'requester_type' => 'company',
            'organization' => 'Kilimanjaro Lines Ltd',
            'project' => '220 kV Arusha to Namanga line',
            'location' => 'Arusha',
            'role' => 'project_client',
            'workflows' => ['grievance_management', 'ai_voice_intake'],
            'message' => 'We are starting construction in March.',
        ], $overrides);
    }

    private function enquiry(array $overrides = []): Enquiry
    {
        $reference = $this->postJson(self::URL, $this->payload($overrides))->assertCreated()->json('data.reference');

        return Enquiry::where('reference', $reference)->firstOrFail();
    }

    // --------------------------------------------------------------- public

    public function test_a_pilot_application_is_stored_with_a_reference(): void
    {
        $response = $this->postJson(self::URL, $this->payload())->assertCreated();
        $this->assertSame(['reference', 'type'], array_keys($response->json('data')));
        $response->assertJsonPath('data.type', 'pilot');
        $this->assertMatchesRegularExpression('/^ENQ-\d{4}-0001$/', $response->json('data.reference'));

        $stored = Enquiry::where('reference', $response->json('data.reference'))->firstOrFail();
        $this->assertSame('new', $stored->status);
        $this->assertSame('neema@example.co.tz', $stored->email);
        $this->assertSame('Kilimanjaro Lines Ltd', $stored->organization);
        $this->assertNull($stored->sector);
        // The form's order, not the order ticked.
        $this->assertSame(['ai_voice_intake', 'grievance_management'], $stored->modules);
        // MySQL keeps JSON keys in its own order; the resource restores the form's.
        $this->assertEquals([
            'requester_type' => 'company', 'project' => '220 kV Arusha to Namanga line', 'location' => 'Arusha', 'role' => 'project_client',
        ], $stored->details);
        $this->assertSame(26, strlen($stored->public_id));
        // Never the raw IP: a keyed hash of it.
        $this->assertSame(hash_hmac('sha256', '127.0.0.1', (string) config('app.key')), $stored->ip_hash);
        $this->assertStringNotContainsString('127.0.0.1', json_encode($stored->getAttributes()));

        $this->assertTrue(AuditLog::where('action', 'enquiry.created')->where('entity_reference', $stored->reference)->exists());
    }

    public function test_a_company_is_required_only_when_a_company_applies_for_the_pilot(): void
    {
        $this->postJson(self::URL, $this->payload(['organization' => null]))
            ->assertStatus(422)->assertJsonPath('errors.organization.0', 'Enter the name of your company.');

        // An individual professional, or a group, names no company: one sent is not kept.
        $individual = $this->enquiry(['requester_type' => 'individual', 'organization' => 'Ignored Ltd']);
        $this->assertNull($individual->organization);
        $this->assertSame('individual', $individual->details['requester_type']);

        $group = $this->enquiry(['requester_type' => 'group', 'organization' => null]);
        $this->assertSame('group', $group->details['requester_type']);
    }

    public function test_the_pilot_form_is_validated_in_plain_english(): void
    {
        $response = $this->postJson(self::URL, ['type' => 'pilot'])->assertStatus(422)
            ->assertJsonValidationErrors(['full_name', 'email', 'requester_type', 'project', 'location', 'role', 'workflows']);

        $this->assertSame('Enter your full name.', $response->json('errors.full_name.0'));
        $this->assertSame('Enter your email address.', $response->json('errors.email.0'));
        $this->assertSame('Choose who is applying.', $response->json('errors.requester_type.0'));
        $this->assertSame('Enter the project you would use SASA on.', $response->json('errors.project.0'));
        $this->assertSame('Enter where the project is.', $response->json('errors.location.0'));
        $this->assertSame('Choose what you are interested as.', $response->json('errors.role.0'));
        $this->assertSame('Choose at least one workflow.', $response->json('errors.workflows.0'));

        $this->postJson(self::URL, $this->payload([
            'email' => 'not-an-email', 'requester_type' => 'agency', 'role' => 'farmer',
            'workflows' => [], 'message' => str_repeat('a', 2001),
        ]))->assertStatus(422)->assertJsonValidationErrors(['email', 'requester_type', 'role', 'workflows', 'message']);

        $this->postJson(self::URL, $this->payload(['workflows' => ['grievance_management', 'payroll']]))
            ->assertStatus(422)->assertJsonValidationErrors(['workflows.1']);
        $this->postJson(self::URL, $this->payload(['workflows' => 'grievance_management']))
            ->assertStatus(422)->assertJsonValidationErrors(['workflows']);

        $this->assertSame(0, Enquiry::count());
    }

    public function test_a_demo_request_needs_no_company_and_keeps_a_phone_number(): void
    {
        $demo = $this->enquiry([
            'type' => 'demo', 'organization' => null, 'phone' => '+255 712 345 678', 'role' => 'ESHS_Professional',
            'workflows' => ['platform_overview'], 'project' => 'Not asked', 'requester_type' => 'company',
        ]);

        $this->assertSame('demo', $demo->type);
        $this->assertNull($demo->organization);
        $this->assertSame('+255 712 345 678', $demo->phone);
        $this->assertSame(['role' => 'eshs_professional'], $demo->details);
        $this->assertSame(['platform_overview'], $demo->modules);

        $this->postJson(self::URL, $this->payload(['type' => 'demo', 'phone' => 'call me', 'role' => null]))
            ->assertStatus(422)->assertJsonValidationErrors(['phone', 'role']);
    }

    public function test_module_updates_need_only_an_email_address_and_a_module(): void
    {
        $this->postJson(self::URL, ['type' => 'updates', 'email' => 'nobody'])->assertStatus(422)
            ->assertJsonValidationErrors(['email', 'upcoming_modules'])
            ->assertJsonPath('errors.upcoming_modules.0', 'Choose at least one module.');

        $this->postJson(self::URL, ['type' => 'updates', 'email' => 'a@b.co', 'upcoming_modules' => ['payroll']])
            ->assertStatus(422)->assertJsonValidationErrors(['upcoming_modules.0']);

        $reference = $this->postJson(self::URL, [
            'type' => 'updates', 'email' => 'Safety@Example.com', 'upcoming_modules' => ['environmental', 'health_safety'],
            'full_name' => 'Not asked', 'message' => 'Not asked',
        ])->assertCreated()->json('data.reference');

        $updates = Enquiry::where('reference', $reference)->firstOrFail();
        $this->assertSame('safety@example.com', $updates->email);
        $this->assertSame(['health_safety', 'environmental'], $updates->modules);
        $this->assertNull($updates->full_name);
        $this->assertNull($updates->message);
        $this->assertNull($updates->details);
    }

    public function test_the_forms_that_are_no_longer_offered_are_refused(): void
    {
        foreach (['interest', 'quote', 'newsletter'] as $type) {
            $this->postJson(self::URL, $this->payload(['type' => $type]))
                ->assertStatus(422)->assertJsonPath('errors.type.0', 'Choose the pilot, a demo or module updates.');
        }

        $this->assertSame(0, Enquiry::count());
    }

    public function test_the_honeypot_answers_201_and_stores_nothing(): void
    {
        Mail::fake();
        config(['sasa.enquiries.notify' => 'team@sasa.test']);

        $response = $this->postJson(self::URL, $this->payload(['type' => 'demo', 'website' => 'https://spam.example']))
            ->assertCreated()
            ->assertJsonPath('data.type', 'demo');

        $this->assertSame(['reference', 'type'], array_keys($response->json('data')));
        $this->assertMatchesRegularExpression('/^ENQ-\d{4}-\d{4}$/', $response->json('data.reference'));
        $this->assertSame(0, Enquiry::count());
        $this->assertFalse(AuditLog::where('action', 'enquiry.created')->exists());
        Mail::assertNothingQueued();
        Mail::assertNothingSent();
    }

    // ---------------------------------------------------------------- admin

    public function test_admin_enquiry_routes_require_enquiry_manage(): void
    {
        $enquiry = $this->enquiry();

        $this->getJson('/api/v1/admin/enquiries')->assertUnauthorized();

        foreach (['project_admin', 'field_officer'] as $role) {
            $user = $this->makeUser($role);
            $this->asUser($user)->getJson('/api/v1/admin/enquiries')->assertForbidden();
            $this->asUser($user)->patchJson('/api/v1/admin/enquiries/'.$enquiry->public_id, ['status' => 'closed'])->assertForbidden();
        }

        $this->assertSame('new', $enquiry->fresh()->status);

        app(TenantContext::class)->setUser(null);
        $admin = $this->makeUser('system_administrator');
        $this->actingAs($admin, 'sanctum')->getJson('/api/v1/admin/enquiries')->assertOk();
    }

    public function test_an_administrator_lists_and_filters_enquiries_newest_first(): void
    {
        $pilot = $this->enquiry();
        $this->travel(1)->minutes();
        $demo = $this->enquiry(['type' => 'demo', 'role' => 'contractor']);
        $this->travel(1)->minutes();
        $archived = $this->enquiry(['type' => 'demo']);
        $archived->forceFill(['archived_at' => now()])->save();

        $admin = $this->makeUser('system_administrator');
        $this->actingAs($admin, 'sanctum');

        $list = $this->getJson('/api/v1/admin/enquiries')->assertOk();
        $this->assertSame([$demo->public_id, $pilot->public_id], array_column($list->json('data'), 'public_id'));
        $list->assertJsonPath('meta.total', 2)
            ->assertJsonPath('data.1.reference', $pilot->reference)
            ->assertJsonPath('data.1.organization', 'Kilimanjaro Lines Ltd')
            ->assertJsonPath('data.1.modules', ['ai_voice_intake', 'grievance_management'])
            ->assertJsonPath('data.1.details', [
                'requester_type' => 'company', 'project' => '220 kV Arusha to Namanga line', 'location' => 'Arusha', 'role' => 'project_client',
            ])
            ->assertJsonPath('data.1.status', 'new')
            ->assertJsonPath('data.1.handled_by', null)
            ->assertJsonPath('data.0.details', ['role' => 'contractor']);

        $this->assertSame(
            ['id', 'public_id', 'reference', 'type', 'full_name', 'email', 'organization', 'sector', 'phone',
                'modules', 'details', 'message', 'status', 'admin_notes', 'handled_by', 'handled_at', 'created_at', 'demo'],
            array_keys($list->json('data.0')),
        );
        $this->assertArrayNotHasKey('ip_hash', $list->json('data.0'));

        $this->getJson('/api/v1/admin/enquiries?type=demo')->assertOk()->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.public_id', $demo->public_id);
        $this->getJson('/api/v1/admin/enquiries?type=interest')->assertOk()->assertJsonPath('meta.total', 0);
        $this->getJson('/api/v1/admin/enquiries?status=closed')->assertOk()->assertJsonPath('meta.total', 0);
        $this->getJson('/api/v1/admin/enquiries?type=newsletter')->assertStatus(422);
        $this->getJson('/api/v1/admin/enquiries?status=nonsense')->assertStatus(422);
    }

    public function test_an_administrator_updates_the_status_and_it_is_audited(): void
    {
        $enquiry = $this->enquiry(['type' => 'demo']);

        $admin = $this->makeUser('system_administrator');
        $this->actingAs($admin, 'sanctum');
        $url = '/api/v1/admin/enquiries/'.$enquiry->public_id;

        $this->patchJson($url, ['status' => 'archived'])->assertStatus(422)->assertJsonValidationErrors(['status']);
        $this->patchJson($url, [])->assertStatus(422)->assertJsonValidationErrors(['status']);

        $this->patchJson($url, ['status' => 'contacted', 'admin_notes' => 'Demo booked for Tuesday.'])
            ->assertOk()
            ->assertJsonPath('data.status', 'contacted')
            ->assertJsonPath('data.admin_notes', 'Demo booked for Tuesday.')
            ->assertJsonPath('data.handled_by.id', $admin->id)
            ->assertJsonPath('data.handled_by.name', $admin->name);

        $fresh = $enquiry->fresh();
        $this->assertSame($admin->id, $fresh->handled_by);
        $this->assertNotNull($fresh->handled_at);

        $this->assertTrue(AuditLog::where('action', 'enquiry.status_changed')
            ->where('entity_reference', $enquiry->reference)->where('user_id', $admin->id)->exists());

        // Notes are kept when not sent.
        $this->patchJson($url, ['status' => 'closed'])->assertOk()->assertJsonPath('data.admin_notes', 'Demo booked for Tuesday.');

        $this->patchJson('/api/v1/admin/enquiries/01J0000000000000000000000Z', ['status' => 'closed'])->assertNotFound();
    }

    public function test_enquiry_manage_is_for_the_system_administrator_only(): void
    {
        $this->assertDatabaseHas('permissions', ['key' => 'enquiry.manage']);

        $roles = Role::whereNull('organisation_id')->get()
            ->filter(fn ($role) => in_array('enquiry.manage', $role->permissionKeys(), true))
            ->pluck('key')->all();

        $this->assertSame(['system_administrator'], array_values($roles));
    }

    // ------------------------------------------------------------------ mail

    public function test_no_mail_is_queued_when_no_one_is_configured(): void
    {
        Mail::fake();

        $this->enquiry();

        Mail::assertNothingQueued();
        Mail::assertNothingSent();
    }

    public function test_the_team_is_mailed_about_each_real_enquiry_when_configured(): void
    {
        Mail::fake();
        config(['sasa.enquiries.notify' => 'sales@sasa.test, Founder@SASA.test ,not-an-address']);

        $demo = $this->enquiry(['type' => 'demo', 'organization' => 'Geita Gold & Co']);

        Mail::assertQueued(NewEnquiryMail::class, function (NewEnquiryMail $mail) use ($demo) {
            return $mail->enquiry->is($demo)
                && $mail->hasTo('sales@sasa.test')
                && $mail->hasTo('founder@sasa.test')
                && ! $mail->hasTo('not-an-address')
                && $mail->hasReplyTo('neema@example.co.tz')
                && $mail->envelope()->subject === 'New demo request from Geita Gold & Co';
        });

        $pilot = $this->enquiry();
        Mail::assertQueued(NewEnquiryMail::class, fn (NewEnquiryMail $mail) => $mail->enquiry->is($pilot)
            && $mail->envelope()->subject === 'New Early Adopter Program application from Kilimanjaro Lines Ltd');

        // No name and no company: the address names it.
        $updates = $this->enquiry(['type' => 'updates', 'email' => 'safety@example.com', 'upcoming_modules' => ['hr_ir']]);
        Mail::assertQueued(NewEnquiryMail::class, fn (NewEnquiryMail $mail) => $mail->enquiry->is($updates)
            && $mail->envelope()->subject === 'New module updates sign-up from safety@example.com');
        Mail::assertQueuedCount(3);

        $text = (new NewEnquiryMail($pilot))->render();
        $this->assertStringContainsString($pilot->reference, $text);
        $this->assertStringContainsString('Applying as: Company', $text);
        $this->assertStringContainsString('Project: 220 kV Arusha to Namanga line', $text);
        $this->assertStringContainsString('Interested as: Project client', $text);
        $this->assertStringContainsString('Workflows: ai voice intake, grievance management', $text);

        $this->assertStringContainsString('Geita Gold & Co', (new NewEnquiryMail($demo))->render());

        $updatesText = (new NewEnquiryMail($updates))->render();
        $this->assertStringContainsString('Modules: hr ir', $updatesText);
        $this->assertStringNotContainsString('Message:', $updatesText);
    }

    public function test_a_mail_failure_does_not_fail_the_enquiry(): void
    {
        config(['sasa.enquiries.notify' => 'sales@sasa.test']);
        Mail::shouldReceive('to')->andThrow(new \RuntimeException('SMTP is down'));

        $this->postJson(self::URL, $this->payload())->assertCreated();
        $this->assertSame(1, Enquiry::count());
    }
}
