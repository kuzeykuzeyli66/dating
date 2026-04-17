<?php
/**
 * DatingTP - HTTP Request Handler
 */

namespace App\Core;

class Request
{
    private string $method;
    private string $path;
    private array $query;
    private array $body;
    private array $headers;
    private array $params = [];
    private ?array $user = null;

    public function __construct()
    {
        $this->method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
        $this->path = $this->parsePath();
        $this->query = $_GET ?? [];
        $this->body = $this->parseBody();
        $this->headers = $this->parseHeaders();
    }

    /**
     * Parse request path
     */
    private function parsePath(): string
    {
        $path = $_SERVER['REQUEST_URI'] ?? '/';
        $path = parse_url($path, PHP_URL_PATH);

        // Remove any prefix ending with /api/v1 (e.g., /api/v1, /datingtp/api/v1, etc.)
        $path = preg_replace('#^.*/api/v1#', '', $path);

        return $path ?: '/';
    }

    /**
     * Parse request body
     */
    private function parseBody(): array
    {
        $contentType = $_SERVER['CONTENT_TYPE'] ?? '';

        if (strpos($contentType, 'application/json') !== false) {
            $rawBody = file_get_contents('php://input');
            return json_decode($rawBody, true) ?? [];
        }

        if (strpos($contentType, 'multipart/form-data') !== false) {
            return $_POST ?? [];
        }

        if (strpos($contentType, 'application/x-www-form-urlencoded') !== false) {
            return $_POST ?? [];
        }

        return [];
    }

    /**
     * Parse request headers
     */
    private function parseHeaders(): array
    {
        $headers = [];

        foreach ($_SERVER as $key => $value) {
            if (strpos($key, 'HTTP_') === 0) {
                $headerName = str_replace('_', '-', substr($key, 5));
                $headerName = ucwords(strtolower($headerName), '-');
                $headers[$headerName] = $value;
            }
        }

        // REDIRECT_ prefixed headers (from mod_rewrite [E=] flag)
        foreach ($_SERVER as $key => $value) {
            if (strpos($key, 'REDIRECT_HTTP_') === 0) {
                $headerName = str_replace('_', '-', substr($key, 14));
                $headerName = ucwords(strtolower($headerName), '-');
                if (!isset($headers[$headerName])) {
                    $headers[$headerName] = $value;
                }
            }
        }

        // Special headers
        if (isset($_SERVER['CONTENT_TYPE'])) {
            $headers['Content-Type'] = $_SERVER['CONTENT_TYPE'];
        }
        if (isset($_SERVER['CONTENT_LENGTH'])) {
            $headers['Content-Length'] = $_SERVER['CONTENT_LENGTH'];
        }

        return $headers;
    }

    // Getters

    public function getMethod(): string
    {
        return $this->method;
    }

    public function getPath(): string
    {
        return $this->path;
    }

    public function getQuery(string $key = null, $default = null)
    {
        if ($key === null) {
            return $this->query;
        }
        return $this->query[$key] ?? $default;
    }

    public function getBody(string $key = null, $default = null)
    {
        if ($key === null) {
            return $this->body;
        }
        return $this->body[$key] ?? $default;
    }

    public function input(string $key, $default = null)
    {
        return $this->body[$key] ?? $this->query[$key] ?? $default;
    }

    public function all(): array
    {
        return array_merge($this->query, $this->body);
    }

    public function only(array $keys): array
    {
        $result = [];
        foreach ($keys as $key) {
            if (isset($this->body[$key]) || isset($this->query[$key])) {
                $result[$key] = $this->input($key);
            }
        }
        return $result;
    }

    public function getHeader(string $name, $default = null): ?string
    {
        $name = ucwords(strtolower($name), '-');
        return $this->headers[$name] ?? $default;
    }

    public function getHeaders(): array
    {
        return $this->headers;
    }

    public function getBearerToken(): ?string
    {
        $auth = $this->getHeader('Authorization');

        // Apache CGI/FastCGI fallbacks
        if (!$auth && isset($_SERVER['HTTP_AUTHORIZATION'])) {
            $auth = $_SERVER['HTTP_AUTHORIZATION'];
        }
        if (!$auth && isset($_SERVER['REDIRECT_HTTP_AUTHORIZATION'])) {
            $auth = $_SERVER['REDIRECT_HTTP_AUTHORIZATION'];
        }
        if (!$auth && function_exists('apache_request_headers')) {
            $apacheHeaders = apache_request_headers();
            $auth = $apacheHeaders['Authorization'] ?? $apacheHeaders['authorization'] ?? null;
        }
        if (!$auth && function_exists('getallheaders')) {
            $allHeaders = getallheaders();
            $auth = $allHeaders['Authorization'] ?? $allHeaders['authorization'] ?? null;
        }

        if ($auth && preg_match('/Bearer\s+(.+)$/i', $auth, $matches)) {
            return $matches[1];
        }
        return null;
    }

    public function getParams(): array
    {
        return $this->params;
    }

    public function getParam(string $key, $default = null)
    {
        return $this->params[$key] ?? $default;
    }

    public function setParams(array $params): void
    {
        $this->params = $params;
    }

    public function getUser(): ?array
    {
        return $this->user;
    }

    public function setUser(array $user): void
    {
        $this->user = $user;
    }

    public function getUserId(): ?int
    {
        return $this->user['id'] ?? null;
    }

    public function isAuthenticated(): bool
    {
        return $this->user !== null;
    }

    public function getClientIp(): string
    {
        return $_SERVER['HTTP_X_FORWARDED_FOR']
            ?? $_SERVER['HTTP_X_REAL_IP']
            ?? $_SERVER['REMOTE_ADDR']
            ?? '0.0.0.0';
    }

    public function getUserAgent(): string
    {
        return $_SERVER['HTTP_USER_AGENT'] ?? '';
    }

    public function getFile(string $key): ?array
    {
        return $_FILES[$key] ?? null;
    }

    public function hasFile(string $key): bool
    {
        return isset($_FILES[$key]) && $_FILES[$key]['error'] === UPLOAD_ERR_OK;
    }

    public function getFiles(): array
    {
        return $_FILES ?? [];
    }
}
