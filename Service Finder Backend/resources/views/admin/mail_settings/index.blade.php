<x-app-layout>
    <x-slot name="header">
        <h2 class="font-semibold text-xl text-gray-800 leading-tight">
            Mail Settings
        </h2>
    </x-slot>

    <div class="py-6 px-4 sm:px-6 lg:px-8">
        @if(session('success'))
            <div class="mb-4 px-4 py-2 bg-green-100 text-green-800 rounded">
                {{ session('success') }}
            </div>
        @endif

        <div class="bg-white shadow rounded-lg p-4 mb-4">
            <table class="table-auto w-full">
                <tr><th class="text-left p-2">Mailer</th><td class="p-2">{{ $setting->mail_mailer }}</td></tr>
                <tr><th class="text-left p-2">Host</th><td class="p-2">{{ $setting->mail_host }}</td></tr>
                <tr><th class="text-left p-2">Port</th><td class="p-2">{{ $setting->mail_port }}</td></tr>
                <tr><th class="text-left p-2">Username</th><td class="p-2">{{ $setting->mail_username }}</td></tr>
                <tr><th class="text-left p-2">From Address</th><td class="p-2">{{ $setting->mail_from_address }}</td></tr>
                <tr><th class="text-left p-2">From Name</th><td class="p-2">{{ $setting->mail_from_name }}</td></tr>
            </table>
        </div>

        <a href="{{ route('admin.mail_settings.edit', $setting->id) }}"
           class="inline-block px-4 py-2 bg-blue-600 text-white rounded hover:bg-blue-700">
            Edit Settings
        </a>
    </div>
</x-app-layout>
