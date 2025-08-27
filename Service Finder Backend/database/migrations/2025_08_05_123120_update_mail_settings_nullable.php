<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::table('mail_settings', function (Blueprint $table) {
            $table->string('mail_mailer')->nullable()->change();
            $table->string('mail_host')->nullable()->change();
            $table->integer('mail_port')->nullable()->change();
            $table->string('mail_username')->nullable()->change();
            $table->string('mail_password')->nullable()->change();
            $table->string('mail_encryption')->nullable()->change();
            $table->string('mail_from_address')->nullable()->change();
            $table->string('mail_from_name')->nullable()->change();
        });
    }

    public function down(): void
    {
        Schema::table('mail_settings', function (Blueprint $table) {
            $table->string('mail_mailer')->nullable(false)->change();
            $table->string('mail_host')->nullable(false)->change();
            $table->integer('mail_port')->nullable(false)->change();
            $table->string('mail_username')->nullable(false)->change();
            $table->string('mail_password')->nullable(false)->change();
            $table->string('mail_encryption')->nullable(false)->change();
            $table->string('mail_from_address')->nullable(false)->change();
            $table->string('mail_from_name')->nullable(false)->change();
        });
    }
};
