<?php

namespace App\Http\Requests\Enquiry;

use App\Models\Enquiry;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * The three forms under "Get started" on the public website:
 *
 *  - pilot:   Join the Early Adopter Program (the 30-day pilot)
 *  - demo:    Request a demo
 *  - updates: Get updates on upcoming modules (an e-mail address and modules)
 *
 * Each form's rules are built for its own type, so a field another form asks
 * for is never validated or stored. No account is needed. `website` is a
 * honeypot: people never see it, bots fill it in.
 */
class StoreEnquiryRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true; // public by design; rate-limited at the route
    }

    public function rules(): array
    {
        $type = $this->input('type');

        $rules = [
            'type' => ['required', 'string', Rule::in(Enquiry::FORM_TYPES)],
            'email' => ['required', 'email', 'max:190'],
            'website' => ['nullable'],
        ];

        $workflows = [
            'workflows' => ['required', 'array', 'min:1', 'max:'.count(Enquiry::WORKFLOWS)],
            'workflows.*' => ['string', 'distinct', Rule::in(Enquiry::WORKFLOWS)],
        ];
        $person = [
            'full_name' => ['required', 'string', 'min:2', 'max:160'],
            'role' => ['required', 'string', Rule::in(Enquiry::ROLES)],
            'message' => ['nullable', 'string', 'max:2000'],
        ];

        return match ($type) {
            'pilot' => $rules + $person + $workflows + [
                'requester_type' => ['required', 'string', Rule::in(Enquiry::REQUESTER_TYPES)],
                // Required for a company; not asked of an individual or a group.
                'organization' => ['exclude_unless:requester_type,company', 'required', 'string', 'min:2', 'max:200'],
                'project' => ['required', 'string', 'min:2', 'max:200'],
                'location' => ['required', 'string', 'min:2', 'max:160'],
            ],
            'demo' => $rules + $person + $workflows + [
                'organization' => ['nullable', 'string', 'max:200'],
                'phone' => ['nullable', 'string', 'max:30', 'regex:/^\+?[0-9][0-9 ()\-]{6,24}$/'],
            ],
            'updates' => $rules + [
                'upcoming_modules' => ['required', 'array', 'min:1', 'max:'.count(Enquiry::UPCOMING_MODULES)],
                'upcoming_modules.*' => ['string', 'distinct', Rule::in(Enquiry::UPCOMING_MODULES)],
            ],
            default => $rules,
        };
    }

    public function messages(): array
    {
        return [
            'type.required' => 'Choose the pilot, a demo or module updates.',
            'type.in' => 'Choose the pilot, a demo or module updates.',
            'full_name.required' => 'Enter your full name.',
            'full_name.min' => 'Enter your full name.',
            'full_name.max' => 'Your name must be 160 characters or fewer.',
            'email.required' => 'Enter your email address.',
            'email.email' => 'Enter a valid email address, for example name@company.com.',
            'email.max' => 'Your email address must be 190 characters or fewer.',
            'requester_type.required' => 'Choose who is applying.',
            'requester_type.in' => 'Choose a company, an individual professional or a group of up to 5.',
            'organization.required' => 'Enter the name of your company.',
            'organization.min' => 'Enter the name of your company.',
            'organization.max' => 'The company name must be 200 characters or fewer.',
            'project.required' => 'Enter the project you would use SASA on.',
            'project.min' => 'Enter the project you would use SASA on.',
            'project.max' => 'The project name must be 200 characters or fewer.',
            'location.required' => 'Enter where the project is.',
            'location.min' => 'Enter where the project is.',
            'location.max' => 'The location must be 160 characters or fewer.',
            'role.required' => 'Choose what you are interested as.',
            'role.in' => 'Choose what you are interested as.',
            'workflows.required' => 'Choose at least one workflow.',
            'workflows.min' => 'Choose at least one workflow.',
            'workflows.array' => 'Choose at least one workflow.',
            'workflows.max' => 'Choose workflows from the list.',
            'workflows.*.in' => 'Choose workflows from the list.',
            'workflows.*.string' => 'Choose workflows from the list.',
            'workflows.*.distinct' => 'Choose each workflow only once.',
            'upcoming_modules.required' => 'Choose at least one module.',
            'upcoming_modules.min' => 'Choose at least one module.',
            'upcoming_modules.array' => 'Choose at least one module.',
            'upcoming_modules.max' => 'Choose modules from the list.',
            'upcoming_modules.*.in' => 'Choose modules from the list.',
            'upcoming_modules.*.string' => 'Choose modules from the list.',
            'upcoming_modules.*.distinct' => 'Choose each module only once.',
            'phone.regex' => 'Enter a phone number, for example 0712 345 678 or +255 712 345 678.',
            'phone.max' => 'Enter a phone number, for example 0712 345 678 or +255 712 345 678.',
            'message.max' => 'Your message must be 2,000 characters or fewer.',
        ];
    }

    protected function prepareForValidation(): void
    {
        foreach (['type', 'requester_type', 'role'] as $key) {
            if (is_string($this->input($key))) {
                $this->merge([$key => strtolower(trim($this->input($key)))]);
            }
        }
    }
}
