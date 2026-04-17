<?php
/**
 * DatingTP - Base Model
 */

namespace App\Models;

use App\Core\Database;
use PDO;

abstract class BaseModel
{
    protected static string $table;
    protected static string $primaryKey = 'id';
    protected static array $fillable = [];
    protected static array $hidden = ['password_hash'];

    protected array $attributes = [];
    protected bool $exists = false;

    public function __construct(array $attributes = [])
    {
        $this->fill($attributes);
    }

    /**
     * Get database connection
     */
    protected static function db(): Database
    {
        return Database::getInstance();
    }

    /**
     * Fill model with attributes
     */
    public function fill(array $attributes): self
    {
        foreach ($attributes as $key => $value) {
            $this->attributes[$key] = $value;
        }
        return $this;
    }

    /**
     * Get attribute value
     */
    public function __get(string $name)
    {
        return $this->attributes[$name] ?? null;
    }

    /**
     * Set attribute value
     */
    public function __set(string $name, $value): void
    {
        $this->attributes[$name] = $value;
    }

    /**
     * Check if attribute exists
     */
    public function __isset(string $name): bool
    {
        return isset($this->attributes[$name]);
    }

    /**
     * Get all attributes
     */
    public function getAttributes(): array
    {
        return $this->attributes;
    }

    /**
     * Convert to array (hide sensitive fields)
     */
    public function toArray(): array
    {
        $array = $this->attributes;

        foreach (static::$hidden as $field) {
            unset($array[$field]);
        }

        return $array;
    }

    /**
     * Find by primary key
     */
    public static function find(int $id): ?static
    {
        $table = static::$table;
        $pk = static::$primaryKey;

        $stmt = self::db()->query(
            "SELECT * FROM {$table} WHERE {$pk} = ? LIMIT 1",
            [$id]
        );

        $row = $stmt->fetch();

        if (!$row) {
            return null;
        }

        $model = new static($row);
        $model->exists = true;
        return $model;
    }

    /**
     * Find by field
     */
    public static function findBy(string $field, $value): ?static
    {
        $table = static::$table;

        $stmt = self::db()->query(
            "SELECT * FROM {$table} WHERE {$field} = ? LIMIT 1",
            [$value]
        );

        $row = $stmt->fetch();

        if (!$row) {
            return null;
        }

        $model = new static($row);
        $model->exists = true;
        return $model;
    }

    /**
     * Get all records
     */
    public static function all(array $columns = ['*']): array
    {
        $table = static::$table;
        $cols = implode(', ', $columns);

        $stmt = self::db()->query("SELECT {$cols} FROM {$table}");

        $results = [];
        while ($row = $stmt->fetch()) {
            $model = new static($row);
            $model->exists = true;
            $results[] = $model;
        }

        return $results;
    }

    /**
     * Create new record
     */
    public static function create(array $attributes): static
    {
        $table = static::$table;
        $fillable = static::$fillable;

        // Filter only fillable attributes
        $data = array_intersect_key($attributes, array_flip($fillable));

        $columns = implode(', ', array_keys($data));
        $placeholders = implode(', ', array_fill(0, count($data), '?'));

        self::db()->query(
            "INSERT INTO {$table} ({$columns}) VALUES ({$placeholders})",
            array_values($data)
        );

        $id = self::db()->lastInsertId();

        return static::find((int) $id);
    }

    /**
     * Update record
     */
    public function update(array $attributes): bool
    {
        if (!$this->exists) {
            return false;
        }

        $table = static::$table;
        $pk = static::$primaryKey;
        $fillable = static::$fillable;

        // Filter only fillable attributes
        $data = array_intersect_key($attributes, array_flip($fillable));

        if (empty($data)) {
            return false;
        }

        $sets = [];
        foreach (array_keys($data) as $column) {
            $sets[] = "{$column} = ?";
        }
        $setClause = implode(', ', $sets);

        $values = array_values($data);
        $values[] = $this->attributes[$pk];

        self::db()->query(
            "UPDATE {$table} SET {$setClause} WHERE {$pk} = ?",
            $values
        );

        // Update local attributes
        $this->fill($data);

        return true;
    }

    /**
     * Delete record
     */
    public function delete(): bool
    {
        if (!$this->exists) {
            return false;
        }

        $table = static::$table;
        $pk = static::$primaryKey;

        self::db()->query(
            "DELETE FROM {$table} WHERE {$pk} = ?",
            [$this->attributes[$pk]]
        );

        $this->exists = false;

        return true;
    }

    /**
     * Soft delete (set deleted_at)
     */
    public function softDelete(): bool
    {
        if (!$this->exists) {
            return false;
        }

        $table = static::$table;
        $pk = static::$primaryKey;

        self::db()->query(
            "UPDATE {$table} SET deleted_at = NOW() WHERE {$pk} = ?",
            [$this->attributes[$pk]]
        );

        $this->attributes['deleted_at'] = date('Y-m-d H:i:s');

        return true;
    }

    /**
     * Count records
     */
    public static function count(string $where = '', array $params = []): int
    {
        $table = static::$table;
        $sql = "SELECT COUNT(*) as count FROM {$table}";

        if ($where) {
            $sql .= " WHERE {$where}";
        }

        $stmt = self::db()->query($sql, $params);
        $row = $stmt->fetch();

        return (int) ($row['count'] ?? 0);
    }

    /**
     * Check if record exists
     */
    public static function exists(string $field, $value): bool
    {
        $table = static::$table;

        $stmt = self::db()->query(
            "SELECT 1 FROM {$table} WHERE {$field} = ? LIMIT 1",
            [$value]
        );

        return $stmt->fetch() !== false;
    }

    /**
     * Raw query
     */
    public static function raw(string $sql, array $params = []): \PDOStatement
    {
        return self::db()->query($sql, $params);
    }
}
