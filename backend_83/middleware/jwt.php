<?php
require_once __DIR__ . '/../config/config.php';

class JWT
{

    private static function base64UrlEncode($data)
    {
        return str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($data));
    }

    private static function base64UrlDecode($data)
    {
        $remainder = strlen($data) % 4;
        if ($remainder) {
            $data .= str_repeat('=', 4 - $remainder);
        }
        return base64_decode(str_replace(['-', '_'], ['+', '/'], $data));
    }

    private static function encodeWithSecret($payload, $secret, $ttlSeconds, $tokenType)
    {
        $header = json_encode(['typ' => 'JWT', 'alg' => 'HS256']);

        $payload['iat'] = time();
        if (!isset($payload['exp'])) {
            $payload['exp'] = time() + $ttlSeconds;
        }
        if (!isset($payload['token_type'])) {
            $payload['token_type'] = $tokenType;
        }
        $payload = json_encode($payload);

        $base64Header = self::base64UrlEncode($header);
        $base64Payload = self::base64UrlEncode($payload);

        $signature = hash_hmac('sha256', $base64Header . "." . $base64Payload, $secret, true);
        $base64Signature = self::base64UrlEncode($signature);

        $jwt = $base64Header . "." . $base64Payload . "." . $base64Signature;

        return $jwt;
    }

    public static function encodeAccess($payload, $ttlSeconds = null)
    {
        global $JWT_SECRET, $JWT_ACCESS_EXPIRATION;
        $ttl = $ttlSeconds ?? ($JWT_ACCESS_EXPIRATION ?? 3600);
        return self::encodeWithSecret($payload, $JWT_SECRET, $ttl, 'access');
    }

    public static function encodeRefresh($payload, $ttlSeconds = null)
    {
        global $JWT_REFRESH_SECRET, $JWT_REFRESH_EXPIRATION;
        $secret = $JWT_REFRESH_SECRET ?? null;
        if (!$secret) {
            return false;
        }
        $ttl = $ttlSeconds ?? ($JWT_REFRESH_EXPIRATION ?? (30 * 24 * 3600));
        return self::encodeWithSecret($payload, $secret, $ttl, 'refresh');
    }

    private static function decodeWithSecret($jwt, $secret)
    {
        $tokenParts = explode('.', $jwt);
        if (count($tokenParts) != 3) {
            return false;
        }

        $header = self::base64UrlDecode($tokenParts[0]);
        $payload = self::base64UrlDecode($tokenParts[1]);
        $signatureProvided = $tokenParts[2];

        $base64Header = self::base64UrlEncode($header);
        $base64Payload = self::base64UrlEncode($payload);

        $signature = hash_hmac('sha256', $base64Header . "." . $base64Payload, $secret, true);
        $base64Signature = self::base64UrlEncode($signature);

        if (!hash_equals($base64Signature, $signatureProvided)) {
            return false;
        }

        $payloadData = json_decode($payload, true);

        if (!isset($payloadData['exp']) || $payloadData['exp'] < time()) {
            return false;
        }

        return $payloadData;
    }

    public static function decodeAccess($jwt)
    {
        global $JWT_SECRET;
        return self::decodeWithSecret($jwt, $JWT_SECRET);
    }

    public static function decodeRefresh($jwt)
    {
        global $JWT_REFRESH_SECRET;
        $secret = $JWT_REFRESH_SECRET ?? null;
        if (!$secret) {
            return false;
        }
        return self::decodeWithSecret($jwt, $secret);
    }

    public static function decode($jwt)
    {
        return self::decodeAccess($jwt);
    }

    private static function getBearerTokenFromRequest()
    {
        $headers = null;
        if (function_exists('getallheaders')) {
            $headers = getallheaders();
        }

        $authHeader = null;

        if ($headers) {
            foreach ($headers as $key => $value) {
                if (strtolower($key) === 'authorization') {
                    $authHeader = $value;
                    break;
                }
            }
        }

        if (!$authHeader && isset($_SERVER['HTTP_AUTHORIZATION'])) {
            $authHeader = $_SERVER['HTTP_AUTHORIZATION'];
        }

        if (!$authHeader && isset($_SERVER['REDIRECT_HTTP_AUTHORIZATION'])) {
            $authHeader = $_SERVER['REDIRECT_HTTP_AUTHORIZATION'];
        }

        if (!$authHeader) {
            error_log("JWT Error: Authorization header not found. Dumping _SERVER keys: " . implode(", ", array_keys($_SERVER)));
            if (isset($_SERVER['REDIRECT_HTTP_AUTHORIZATION'])) {
                error_log("REDIRECT_HTTP_AUTHORIZATION value: " . substr($_SERVER['REDIRECT_HTTP_AUTHORIZATION'], 0, 20) . "...");
            }
            return null;
        }

        if (strpos($authHeader, 'Bearer ') !== 0) {
            error_log("JWT Error: Authorization header format invalid (expected 'Bearer ...')");
            return null;
        }

        return substr($authHeader, 7);
    }

    public static function validateAccess()
    {
        $token = self::getBearerTokenFromRequest();
        if (!$token) {
            return false;
        }

        $payload = self::decodeAccess($token);
        if (!$payload) {
            return false;
        }

        $type = $payload['token_type'] ?? 'access';
        if ($type !== 'access') {
            return false;
        }

        return $payload;
    }

    public static function validateRefreshToken($refreshToken)
    {
        $payload = self::decodeRefresh($refreshToken);
        if (!$payload) {
            return false;
        }

        $type = $payload['token_type'] ?? null;
        if ($type !== 'refresh') {
            return false;
        }

        return $payload;
    }

    public static function validate()
    {
        return self::validateAccess();
    }
}
?>
