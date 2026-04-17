<?php
/**
 * DatingTP - Settings Controller
 * Superadmin ayar yönetimi API'leri
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Services\SettingsService;

class SettingsController
{
    /**
     * Tüm ayarları kategorilere göre gruplu getir
     * GET /admin/settings
     */
    public function index(Request $request): Response
    {
        $grouped = SettingsService::getAllGrouped();

        return Response::success([
            'settings' => $grouped,
        ]);
    }

    /**
     * Tek kategori ayarlarını getir
     * GET /admin/settings/category/{category}
     */
    public function getByCategory(Request $request, string $category): Response
    {
        $settings = SettingsService::getByCategory($category);

        if (empty($settings)) {
            return Response::notFound('Kategori bulunamadı');
        }

        return Response::success([
            'category' => $category,
            'settings' => array_values($settings),
        ]);
    }

    /**
     * Tek ayar güncelle
     * PUT /admin/settings/{key}
     */
    public function update(Request $request, string $key): Response
    {
        $userId = $request->getUserId();
        $value = $request->input('value');

        if ($value === null) {
            return Response::validationError(['value' => 'Değer gerekli']);
        }

        $result = SettingsService::set($key, $value, $userId);

        if (!$result) {
            return Response::error('Ayar güncellenemedi. Ayar bulunamadı veya düzenlenebilir değil.', 400);
        }

        return Response::success([
            'key' => $key,
            'value' => SettingsService::get($key),
        ], 'Ayar güncellendi');
    }

    /**
     * Toplu ayar güncelle
     * PUT /admin/settings
     */
    public function updateMultiple(Request $request): Response
    {
        $userId = $request->getUserId();
        $settings = $request->input('settings', []);

        if (empty($settings) || !is_array($settings)) {
            return Response::validationError(['settings' => 'Ayarlar dizisi gerekli']);
        }

        $results = SettingsService::setMultiple($settings, $userId);

        return Response::success([
            'updated' => $results['success'],
            'failed' => $results['failed'],
        ], count($results['success']) . ' ayar güncellendi');
    }

    /**
     * Flutter için tüm maliyetleri getir (Public endpoint)
     * GET /settings/costs
     */
    public function getCosts(Request $request): Response
    {
        $costs = SettingsService::getCostsForAPI();

        return Response::success([
            'costs' => $costs,
        ]);
    }

    /**
     * Ayar değişiklik loglarını getir
     * GET /admin/settings/audit-log
     */
    public function getAuditLog(Request $request): Response
    {
        $db = Database::getInstance();

        $page = (int) $request->input('page', 1);
        $perPage = (int) $request->input('per_page', 50);
        $offset = ($page - 1) * $perPage;

        $logs = $db->query("
            SELECT 
                sal.*,
                u.email as changed_by_email,
                u.nickname as changed_by_nickname
            FROM settings_audit_log sal
            LEFT JOIN users u ON u.id = sal.changed_by
            ORDER BY sal.changed_at DESC
            LIMIT ? OFFSET ?
        ", [$perPage, $offset])->fetchAll();

        $total = $db->query("SELECT COUNT(*) as count FROM settings_audit_log")->fetch()['count'];

        return Response::success([
            'logs' => $logs,
            'pagination' => [
                'current_page' => $page,
                'per_page' => $perPage,
                'total' => (int) $total,
                'total_pages' => ceil($total / $perPage),
            ],
        ]);
    }

    /**
     * Kredi paketlerini listele (Admin)
     * GET /admin/credit-packages
     */
    public function getCreditPackages(Request $request): Response
    {
        $db = Database::getInstance();

        $packages = $db->query("
            SELECT cp.*,
                (SELECT COUNT(*) FROM purchases WHERE package_id = cp.id) as purchase_count,
                (SELECT SUM(credits_purchased) FROM purchases WHERE package_id = cp.id AND status = 'completed') as total_credits_sold
            FROM credit_packages cp
            ORDER BY cp.sort_order ASC
        ")->fetchAll();

        return Response::success([
            'packages' => $packages,
        ]);
    }

    /**
     * Kredi paketi ekle
     * POST /admin/credit-packages
     */
    public function createCreditPackage(Request $request): Response
    {
        $db = Database::getInstance();

        $data = $request->all();
        $required = ['name', 'credits', 'price', 'currency'];

        foreach ($required as $field) {
            if (empty($data[$field])) {
                return Response::validationError([$field => "$field gerekli"]);
            }
        }

        // Sort order: mevcut en yüksek + 1
        $maxOrder = $db->query("SELECT MAX(sort_order) as max_order FROM credit_packages")->fetch()['max_order'] ?? 0;

        $db->query("
            INSERT INTO credit_packages 
            (name, name_en, credits, price, currency, is_active, is_popular, discount_percent, sort_order, android_sku, ios_sku, badge_text, badge_color)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ", [
            $data['name'],
            $data['name_en'] ?? $data['name'],
            (int) $data['credits'],
            (float) $data['price'],
            $data['currency'],
            (int) ($data['is_active'] ?? 1),
            (int) ($data['is_popular'] ?? 0),
            (int) ($data['discount_percent'] ?? 0),
            $maxOrder + 1,
            $data['android_sku'] ?? null,
            $data['ios_sku'] ?? null,
            $data['badge_text'] ?? null,
            $data['badge_color'] ?? null,
        ]);

        $id = $db->lastInsertId();
        $package = $db->query("SELECT * FROM credit_packages WHERE id = ?", [$id])->fetch();

        return Response::success([
            'package' => $package,
        ], 'Kredi paketi oluşturuldu', 201);
    }

    /**
     * Kredi paketi güncelle
     * PUT /admin/credit-packages/{id}
     */
    public function updateCreditPackage(Request $request, int $id): Response
    {
        $db = Database::getInstance();

        $package = $db->query("SELECT * FROM credit_packages WHERE id = ?", [$id])->fetch();
        if (!$package) {
            return Response::notFound('Paket bulunamadı');
        }

        $data = $request->all();
        $updates = [];
        $params = [];

        $fields = [
            'name',
            'name_en',
            'credits',
            'price',
            'currency',
            'is_active',
            'is_popular',
            'discount_percent',
            'sort_order',
            'android_sku',
            'ios_sku',
            'badge_text',
            'badge_color'
        ];

        foreach ($fields as $field) {
            if (array_key_exists($field, $data)) {
                $updates[] = "$field = ?";
                $params[] = $data[$field];
            }
        }

        if (empty($updates)) {
            return Response::error('Güncellenecek alan belirtilmedi', 400);
        }

        $params[] = $id;
        $db->query("UPDATE credit_packages SET " . implode(', ', $updates) . " WHERE id = ?", $params);

        $updated = $db->query("SELECT * FROM credit_packages WHERE id = ?", [$id])->fetch();

        return Response::success([
            'package' => $updated,
        ], 'Paket güncellendi');
    }

    /**
     * Kredi paketi sil
     * DELETE /admin/credit-packages/{id}
     */
    public function deleteCreditPackage(Request $request, int $id): Response
    {
        $db = Database::getInstance();

        $package = $db->query("SELECT * FROM credit_packages WHERE id = ?", [$id])->fetch();
        if (!$package) {
            return Response::notFound('Paket bulunamadı');
        }

        // Satın alma var mı kontrol et
        $purchaseCount = $db->query(
            "SELECT COUNT(*) as count FROM purchases WHERE package_id = ?",
            [$id]
        )->fetch()['count'];

        if ($purchaseCount > 0) {
            // Soft delete - is_active = 0
            $db->query("UPDATE credit_packages SET is_active = 0 WHERE id = ?", [$id]);
            return Response::success([], 'Paket pasife alındı (satın alma geçmişi mevcut)');
        }

        // Hard delete
        $db->query("DELETE FROM credit_packages WHERE id = ?", [$id]);

        return Response::success([], 'Paket silindi');
    }

    /**
     * Paket sıralamasını güncelle
     * PUT /admin/credit-packages/reorder
     */
    public function reorderPackages(Request $request): Response
    {
        $db = Database::getInstance();
        $orders = $request->input('orders', []);

        if (empty($orders) || !is_array($orders)) {
            return Response::validationError(['orders' => 'Sıralama dizisi gerekli']);
        }

        foreach ($orders as $order) {
            if (isset($order['id']) && isset($order['sort_order'])) {
                $db->query(
                    "UPDATE credit_packages SET sort_order = ? WHERE id = ?",
                    [(int) $order['sort_order'], (int) $order['id']]
                );
            }
        }

        return Response::success([], 'Sıralama güncellendi');
    }
}
