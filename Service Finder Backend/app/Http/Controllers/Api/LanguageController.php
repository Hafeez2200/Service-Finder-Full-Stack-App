<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Language;

class LanguageController extends Controller
{
    public function index()
    {
        $languages = Language::select('code')->get();
        return response()->json([
            'supported_languages' => $languages->pluck('code'),
        ]);
    }
}
