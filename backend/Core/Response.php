<?php
/**
 * DatingTP - HTTP Response Handler
 */

namespace App\Core;

class Response
{
    private int $statusCode = 200;
    private array $headers = [];
    private $body;
    private bool $isBinary = false;

    public function __construct($body = null, int $statusCode = 200)
    {
        $this->body = $body;
        $this->statusCode = $statusCode;
        $this->setHeader('Content-Type', 'application/json; charset=utf-8');
    }

    /**
     * Create JSON response
     */
    public static function json($data, int $statusCode = 200): self
    {
        $response = new self($data, $statusCode);
        return $response;
    }

    /**
     * Create success response
     */
    public static function success($data = null, string $message = 'Success', int $statusCode = 200): self
    {
        return self::json([
            'success' => true,
            'message' => $message,
            'data' => $data,
        ], $statusCode);
    }

    /**
     * Create error response
     */
    public static function error(string $message, int $statusCode = 400, array $errors = []): self
    {
        $body = [
            'success' => false,
            'message' => $message,
        ];

        if (!empty($errors)) {
            $body['errors'] = $errors;
        }

        return self::json($body, $statusCode);
    }

    /**
     * Create validation error response
     */
    public static function validationError(array $errors): self
    {
        return self::json([
            'success' => false,
            'message' => 'Validation failed',
            'errors' => $errors,
        ], 422);
    }

    /**
     * Create not found response
     */
    public static function notFound(string $message = 'Resource not found'): self
    {
        return self::error($message, 404);
    }

    /**
     * Create unauthorized response
     */
    public static function unauthorized(string $message = 'Unauthorized'): self
    {
        return self::error($message, 401);
    }

    /**
     * Create forbidden response
     */
    public static function forbidden(string $message = 'Forbidden'): self
    {
        return self::error($message, 403);
    }

    /**
     * Create paginated response
     */
    public static function paginated(array $items, int $total, int $page, int $perPage): self
    {
        return self::json([
            'success' => true,
            'data' => $items,
            'pagination' => [
                'total' => $total,
                'per_page' => $perPage,
                'current_page' => $page,
                'last_page' => (int) ceil($total / $perPage),
                'from' => ($page - 1) * $perPage + 1,
                'to' => min($page * $perPage, $total),
            ],
        ]);
    }

    /**
     * Set response header
     */
    public function setHeader(string $name, string $value): self
    {
        $this->headers[$name] = $value;
        return $this;
    }

    /**
     * Set status code
     */
    public function setStatusCode(int $code): self
    {
        $this->statusCode = $code;
        return $this;
    }

    /**
     * Get status code
     */
    public function getStatusCode(): int
    {
        return $this->statusCode;
    }

    /**
     * Set body content (for binary data)
     */
    public function setBody($content, bool $isBinary = false): self
    {
        $this->body = $content;
        $this->isBinary = $isBinary;
        return $this;
    }

    /**
     * Send response to client
     */
    public function send(): void
    {
        // Set status code
        http_response_code($this->statusCode);

        // Set headers
        foreach ($this->headers as $name => $value) {
            header("$name: $value");
        }

        // Output body
        if ($this->body !== null) {
            if ($this->isBinary) {
                echo $this->body;
            } else {
                echo json_encode($this->body, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
            }
        }

        exit;
    }
}
