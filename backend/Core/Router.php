<?php
/**
 * DatingTP - HTTP Router
 */

namespace App\Core;

class Router
{
    private array $routes = [];
    private array $middlewares = [];
    private string $prefix = '';
    private array $groupMiddlewares = [];

    /**
     * Add GET route
     */
    public function get(string $path, $handler, array $middlewares = []): self
    {
        return $this->addRoute('GET', $path, $handler, $middlewares);
    }

    /**
     * Add POST route
     */
    public function post(string $path, $handler, array $middlewares = []): self
    {
        return $this->addRoute('POST', $path, $handler, $middlewares);
    }

    /**
     * Add PUT route
     */
    public function put(string $path, $handler, array $middlewares = []): self
    {
        return $this->addRoute('PUT', $path, $handler, $middlewares);
    }

    /**
     * Add PATCH route
     */
    public function patch(string $path, $handler, array $middlewares = []): self
    {
        return $this->addRoute('PATCH', $path, $handler, $middlewares);
    }

    /**
     * Add DELETE route
     */
    public function delete(string $path, $handler, array $middlewares = []): self
    {
        return $this->addRoute('DELETE', $path, $handler, $middlewares);
    }

    /**
     * Group routes with prefix and middlewares
     */
    public function group(string $prefix, callable $callback, array $middlewares = []): self
    {
        $previousPrefix = $this->prefix;
        $previousMiddlewares = $this->groupMiddlewares;

        $this->prefix = $previousPrefix . $prefix;
        $this->groupMiddlewares = array_merge($previousMiddlewares, $middlewares);

        $callback($this);

        $this->prefix = $previousPrefix;
        $this->groupMiddlewares = $previousMiddlewares;

        return $this;
    }

    /**
     * Add route to collection
     */
    private function addRoute(string $method, string $path, $handler, array $middlewares = []): self
    {
        $fullPath = $this->prefix . $path;

        // Normalize: remove trailing slash (except for root path)
        if ($fullPath !== '/' && substr($fullPath, -1) === '/') {
            $fullPath = rtrim($fullPath, '/');
        }

        $allMiddlewares = array_merge($this->groupMiddlewares, $middlewares);

        // Convert path parameters to regex
        $pattern = preg_replace('/\{([a-zA-Z_]+)\}/', '(?P<$1>[^/]+)', $fullPath);
        // Allow optional trailing slash in pattern
        $pattern = '#^' . $pattern . '/?$#';

        $this->routes[] = [
            'method' => $method,
            'path' => $fullPath,
            'pattern' => $pattern,
            'handler' => $handler,
            'middlewares' => $allMiddlewares,
        ];

        return $this;
    }

    /**
     * Dispatch request to handler
     */
    public function dispatch(Request $request): Response
    {
        $method = $request->getMethod();
        $path = $request->getPath();

        // Handle CORS preflight
        if ($method === 'OPTIONS') {
            return $this->handleCors(new Response());
        }

        foreach ($this->routes as $route) {
            if ($route['method'] !== $method) {
                continue;
            }

            if (preg_match($route['pattern'], $path, $matches)) {
                // Extract named parameters
                $params = array_filter($matches, 'is_string', ARRAY_FILTER_USE_KEY);
                $request->setParams($params);

                // Run middlewares
                foreach ($route['middlewares'] as $middleware) {
                    $middlewareInstance = new $middleware();
                    $result = $middlewareInstance->handle($request);

                    if ($result instanceof Response) {
                        return $this->handleCors($result);
                    }
                }

                // Call handler
                $response = $this->callHandler($route['handler'], $request);
                return $this->handleCors($response);
            }
        }

        // 404 Not Found
        return $this->handleCors(
            Response::json(['error' => 'Not Found', 'path' => $path], 404)
        );
    }

    /**
     * Call route handler
     */
    private function callHandler($handler, Request $request): Response
    {
        // Extract parameter values from request (URL route params like {id})
        // Cast numeric values to int for controller type hints
        $params = array_map(function ($v) {
            return is_numeric($v) ? (int) $v : $v;
        }, array_values($request->getParams()));

        if (is_array($handler)) {
            [$class, $method] = $handler;
            $controller = new $class();
            // Pass request + all URL params
            return $controller->$method($request, ...$params);
        }

        if (is_callable($handler)) {
            return $handler($request, ...$params);
        }

        throw new \RuntimeException('Invalid route handler');
    }

    /**
     * Add CORS headers to response
     */
    private function handleCors(Response $response): Response
    {
        $config = require __DIR__ . '/../config/app.php';
        $cors = $config['cors'];

        $response->setHeader('Access-Control-Allow-Origin', implode(', ', $cors['allowed_origins']));
        $response->setHeader('Access-Control-Allow-Methods', implode(', ', $cors['allowed_methods']));
        $response->setHeader('Access-Control-Allow-Headers', implode(', ', $cors['allowed_headers']));
        $response->setHeader('Access-Control-Max-Age', (string) $cors['max_age']);

        return $response;
    }
}
