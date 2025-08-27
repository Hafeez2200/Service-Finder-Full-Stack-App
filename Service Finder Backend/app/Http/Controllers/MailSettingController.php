<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\MailSetting;

class MailSettingController extends Controller
{
    public function index()
    {
        $setting = MailSetting::first();

        if (!$setting) {
            $setting = MailSetting::create([
                'mail_mailer' => null,
                'mail_host' => null,
                'mail_port' => null,
                'mail_username' => null,
                'mail_password' => null,
                'mail_encryption' => null,
                'mail_from_address' => null,
                'mail_from_name' => null,
            ]);
        }

        return view('admin.mail_settings.index', compact('setting'));
    }

    public function edit()
    {
        $setting = MailSetting::first();

        

        return view('admin.mail_settings.edit', compact('setting'));
    }

    public function update(Request $request)
    {
        $request->validate([
            'mail_mailer' => 'required|string',
            'mail_host' => 'required|string',
            'mail_port' => 'required|integer',
            'mail_username' => 'required|string',
            'mail_password' => 'required|string',
            'mail_encryption' => 'nullable|string',
            'mail_from_address' => 'required|email',
            'mail_from_name' => 'required|string',
        ]);

        $setting = MailSetting::first();
        if (!$setting) {
            $setting = new MailSetting();
        }

        $setting->fill($request->all())->save();

        return redirect()->route('admin.mail_settings.index')->with('success', 'Mail settings updated.');
    }
}
