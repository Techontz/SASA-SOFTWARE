<?php

namespace App\Domain\Enquiry;

use App\Mail\NewEnquiryMail;
use App\Models\Enquiry;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;

/**
 * Website enquiries: the pilot, demo and module-update forms. The Auditable
 * trait records enquiry.created and enquiry.status_changed / .updated.
 */
final class EnquiryService
{
    /**
     * Store a real enquiry and tell the team. Returns null when the honeypot
     * was filled: the caller answers exactly as if it had been stored.
     *
     * @param  array<string,mixed>  $data
     */
    public function submit(array $data, ?string $ip): ?Enquiry
    {
        if (trim((string) ($data['website'] ?? '')) !== '') {
            return null;
        }

        $type = (string) $data['type'];

        $enquiry = DB::transaction(function () use ($data, $ip, $type) {
            $enquiry = new Enquiry;
            $enquiry->fill([
                'type' => $type,
                'full_name' => $this->nullableText($data['full_name'] ?? null),
                'email' => strtolower(trim((string) $data['email'])),
                'organization' => $this->nullableText($data['organization'] ?? null),
                'phone' => $this->nullableText($data['phone'] ?? null),
                'modules' => $type === 'updates'
                    ? self::ordered(Enquiry::UPCOMING_MODULES, $data['upcoming_modules'] ?? null)
                    : self::ordered(Enquiry::WORKFLOWS, $data['workflows'] ?? null),
                'details' => $this->details($type, $data),
                'message' => $this->nullableText($data['message'] ?? null),
            ]);
            $enquiry->public_id = (string) Str::ulid();
            $enquiry->reference = $this->nextReference();
            $enquiry->status = 'new';
            $enquiry->ip_hash = $ip ? hash_hmac('sha256', $ip, (string) config('app.key')) : null;
            $enquiry->save();

            return $enquiry;
        });

        $this->notifyTeam($enquiry);

        return $enquiry;
    }

    /**
     * An administrator marks an enquiry contacted or closed, with notes.
     *
     * @param  array<string,mixed>  $data
     */
    public function handle(Enquiry $enquiry, User $handler, array $data): Enquiry
    {
        return DB::transaction(function () use ($enquiry, $handler, $data) {
            $changes = ['status' => $data['status'], 'handled_by' => $handler->id, 'handled_at' => now()];

            if (array_key_exists('admin_notes', $data)) {
                $changes['admin_notes'] = $this->nullableText($data['admin_notes']);
            }

            $enquiry->forceFill($changes)->save();

            return $enquiry->fresh(['handler:id,name']);
        });
    }

    /**
     * Known keys only, once each, in the order the form lists them.
     *
     * @param  array<int,string>  $catalogue
     * @return array<int,string>|null
     */
    public static function ordered(array $catalogue, mixed $chosen): ?array
    {
        if (! is_array($chosen) || $chosen === []) {
            return null;
        }

        $kept = array_values(array_intersect($catalogue, $chosen));

        return $kept === [] ? null : $kept;
    }

    /**
     * The form's own answers, every key of its type present, in the order the
     * questions are asked. Null for a type with none.
     *
     * @param  array<string,mixed>  $data
     * @return array<string,string|null>|null
     */
    private function details(string $type, array $data): ?array
    {
        $keys = Enquiry::DETAIL_KEYS[$type] ?? null;

        if ($keys === null) {
            return null;
        }

        $details = [];
        foreach ($keys as $key) {
            $details[$key] = $this->nullableText($data[$key] ?? null);
        }

        return $details;
    }

    /** A failed mail never fails the enquiry: it is already stored. */
    private function notifyTeam(Enquiry $enquiry): void
    {
        $recipients = self::recipients();

        if ($recipients === []) {
            return;
        }

        try {
            Mail::to($recipients)->queue(new NewEnquiryMail($enquiry));
        } catch (\Throwable $e) {
            Log::warning('Could not queue the new-enquiry e-mail.', [
                'reference' => $enquiry->reference,
                'error' => $e->getMessage(),
            ]);
        }
    }

    /** @return array<int,string> */
    public static function recipients(): array
    {
        $raw = config('sasa.enquiries.notify');
        $list = is_array($raw) ? $raw : explode(',', (string) $raw);

        return array_values(array_unique(array_filter(
            array_map(fn ($address) => strtolower(trim((string) $address)), $list),
            fn (string $address) => filter_var($address, FILTER_VALIDATE_EMAIL) !== false,
        )));
    }

    /** ENQ-2026-0001, numbered per calendar year, under a row lock. */
    private function nextReference(): string
    {
        $config = (array) config('sasa.enquiries.reference', []);
        $prefix = ($config['prefix'] ?? 'ENQ').'-'.now()->format('Y').'-';
        $pad = (int) ($config['pad'] ?? 4);

        $last = Enquiry::query()
            ->where('reference', 'like', $prefix.'%')
            ->orderByDesc('id')
            ->lockForUpdate()
            ->value('reference');

        $next = $last ? ((int) substr((string) $last, strlen($prefix))) + 1 : 1;

        return $prefix.str_pad((string) $next, $pad, '0', STR_PAD_LEFT);
    }

    private function nullableText(mixed $value): ?string
    {
        $text = trim((string) $value);

        return $text === '' ? null : $text;
    }
}
