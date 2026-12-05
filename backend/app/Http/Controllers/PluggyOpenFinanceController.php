<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class PluggyOpenFinanceController extends Controller
{
    public function getConnectToken(Request $request)
    {
        $clientId = config('services.pluggy.client_id');
        $clientSecret = config('services.pluggy.client_secret');

        $authResponse = Http::post('https://api.pluggy.ai/auth', [
            'clientId' => $clientId,
            'clientSecret' => $clientSecret,
        ])
            ->throw()
            ->json();

        $apiKey = $authResponse['apiKey'];

        $connectTokenResponse = Http::withHeaders([
            'X-API-KEY' => $apiKey,
        ])
            ->post('https://api.pluggy.ai/connect_token', [
                'options' => [
                    'clientUserId' => (string) auth()->id(),
                ],
            ])
            ->throw()
            ->json();

        return response()->json([
            'accessToken' => $connectTokenResponse['accessToken'],
        ]);
    }
}
