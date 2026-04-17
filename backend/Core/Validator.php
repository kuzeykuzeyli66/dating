<?php
/**
 * DatingTP - Input Validator
 */

namespace App\Core;

class Validator
{
    private array $errors = [];
    private array $data = [];

    public function __construct(array $data)
    {
        $this->data = $data;
    }

    /**
     * Validate data against rules
     */
    public function validate(array $rules): bool
    {
        $this->errors = [];

        foreach ($rules as $field => $ruleString) {
            $rulesArray = explode('|', $ruleString);
            $value = $this->data[$field] ?? null;

            foreach ($rulesArray as $rule) {
                $this->applyRule($field, $value, $rule);
            }
        }

        return empty($this->errors);
    }

    /**
     * Apply single rule
     */
    private function applyRule(string $field, $value, string $rule): void
    {
        $params = [];

        if (strpos($rule, ':') !== false) {
            [$rule, $paramString] = explode(':', $rule, 2);
            $params = explode(',', $paramString);
        }

        $methodName = 'rule' . ucfirst($rule);

        if (method_exists($this, $methodName)) {
            $this->$methodName($field, $value, $params);
        }
    }

    // Validation Rules

    private function ruleRequired(string $field, $value, array $params): void
    {
        if ($value === null || $value === '' || (is_array($value) && empty($value))) {
            $this->addError($field, "$field is required");
        }
    }

    private function ruleEmail(string $field, $value, array $params): void
    {
        if ($value !== null && $value !== '' && !filter_var($value, FILTER_VALIDATE_EMAIL)) {
            $this->addError($field, "$field must be a valid email address");
        }
    }

    private function ruleMin(string $field, $value, array $params): void
    {
        $min = (int) ($params[0] ?? 0);

        if (is_string($value) && mb_strlen($value, 'UTF-8') < $min) {
            $this->addError($field, "$field must be at least $min characters");
        }

        if (is_numeric($value) && $value < $min) {
            $this->addError($field, "$field must be at least $min");
        }
    }

    private function ruleMax(string $field, $value, array $params): void
    {
        $max = (int) ($params[0] ?? PHP_INT_MAX);

        if (is_string($value) && mb_strlen($value, 'UTF-8') > $max) {
            $this->addError($field, "$field must not exceed $max characters");
        }

        if (is_numeric($value) && $value > $max) {
            $this->addError($field, "$field must not exceed $max");
        }
    }

    private function ruleString(string $field, $value, array $params): void
    {
        if ($value !== null && !is_string($value)) {
            $this->addError($field, "$field must be a string");
        }
    }

    private function ruleInteger(string $field, $value, array $params): void
    {
        if ($value !== null && $value !== '' && !filter_var($value, FILTER_VALIDATE_INT)) {
            $this->addError($field, "$field must be an integer");
        }
    }

    private function ruleNumeric(string $field, $value, array $params): void
    {
        if ($value !== null && $value !== '' && !is_numeric($value)) {
            $this->addError($field, "$field must be numeric");
        }
    }

    private function ruleIn(string $field, $value, array $params): void
    {
        if ($value !== null && $value !== '' && !in_array($value, $params)) {
            $this->addError($field, "$field must be one of: " . implode(', ', $params));
        }
    }

    private function ruleAlpha(string $field, $value, array $params): void
    {
        if ($value !== null && $value !== '' && !ctype_alpha($value)) {
            $this->addError($field, "$field must contain only letters");
        }
    }

    private function ruleAlphanumeric(string $field, $value, array $params): void
    {
        if ($value !== null && $value !== '' && !ctype_alnum($value)) {
            $this->addError($field, "$field must contain only letters and numbers");
        }
    }

    private function ruleNickname(string $field, $value, array $params): void
    {
        if ($value !== null && $value !== '') {
            if (!preg_match('/^[a-zA-Z0-9_]+$/', $value)) {
                $this->addError($field, "$field must contain only letters, numbers, and underscores");
            }
        }
    }

    private function ruleConfirmed(string $field, $value, array $params): void
    {
        $confirmField = $field . '_confirmation';
        $confirmValue = $this->data[$confirmField] ?? null;

        if ($value !== $confirmValue) {
            $this->addError($field, "$field confirmation does not match");
        }
    }

    private function ruleUrl(string $field, $value, array $params): void
    {
        if ($value !== null && $value !== '' && !filter_var($value, FILTER_VALIDATE_URL)) {
            $this->addError($field, "$field must be a valid URL");
        }
    }

    private function ruleDate(string $field, $value, array $params): void
    {
        if ($value !== null && $value !== '') {
            $format = $params[0] ?? 'Y-m-d';
            $d = \DateTime::createFromFormat($format, $value);

            if (!$d || $d->format($format) !== $value) {
                $this->addError($field, "$field must be a valid date");
            }
        }
    }

    private function ruleNullable(string $field, $value, array $params): void
    {
        // Bu kural hiçbir şey yapmaz, sadece null değerlere izin verir
    }

    /**
     * Add error
     */
    private function addError(string $field, string $message): void
    {
        if (!isset($this->errors[$field])) {
            $this->errors[$field] = [];
        }
        $this->errors[$field][] = $message;
    }

    /**
     * Get all errors
     */
    public function getErrors(): array
    {
        return $this->errors;
    }

    /**
     * Get first error message
     */
    public function getFirstError(): ?string
    {
        foreach ($this->errors as $field => $messages) {
            return $messages[0] ?? null;
        }
        return null;
    }

    /**
     * Check if validation passed
     */
    public function passes(): bool
    {
        return empty($this->errors);
    }

    /**
     * Check if validation failed
     */
    public function fails(): bool
    {
        return !empty($this->errors);
    }
}
