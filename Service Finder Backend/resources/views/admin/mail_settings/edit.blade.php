<x-app-layout>
    <x-slot name="header">
        <h2 class="font-semibold text-xl text-gray-800 leading-tight">
            Edit Mail Settings
        </h2>
    </x-slot>

    <div class="py-6 px-4 sm:px-6 lg:px-8">
        <form action="{{ route('admin.mail_settings.update', $setting->id) }}" method="POST" class="space-y-4 max-w-2xl">
            @csrf
            @method('PUT')

            @foreach([
                'mail_mailer' => 'Mailer',
                'mail_host' => 'Host',
                'mail_port' => 'Port',
                'mail_username' => 'Username',
                'mail_password' => 'Password',
                'mail_encryption' => 'Encryption',
                'mail_from_address' => 'From Email',
                'mail_from_name' => 'From Name',
            ] as $field => $label)
                <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">{{ $label }}</label>
                    <input type="{{ $field === 'mail_password' ? 'password' : 'text' }}"
                           name="{{ $field }}"
                           value="{{ old($field, $setting->$field) }}"
                           class="block w-full border-gray-300 rounded-md shadow-sm focus:ring focus:ring-blue-200 focus:border-blue-400">
                </div>
            @endforeach

            <button type="submit"
                    class="px-4 py-2 bg-blue-600 text-white rounded hover:bg-blue-700 transition">
                Update
            </button>
        </form>
    </div>
</x-app-layout>
