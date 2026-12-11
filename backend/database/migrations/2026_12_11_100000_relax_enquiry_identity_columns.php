<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The December 2026 website forms. "Get updates on upcoming modules" asks for
 * an e-mail address only, an individual professional applying for the pilot
 * has no company, and no form asks for a sector any more. So name,
 * organisation and sector may now be empty. Earlier enquiries keep theirs.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('enquiries', function (Blueprint $table) {
            $table->string('full_name', 160)->nullable()->change();
            $table->string('organization', 200)->nullable()->change();
            $table->string('sector', 30)->nullable()->change();
        });
    }

    public function down(): void
    {
        // Irreversible without losing rows that have no name or organisation.
    }
};
