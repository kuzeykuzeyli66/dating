<?php
/**
 * DatingTP - Language Controller
 * Dil yönetimi API
 */

namespace App\Controllers\Api\V1;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Core\Validator;

class LanguageController
{
    /**
     * Tüm dilleri listele
     * GET /admin/languages
     */
    public function index(Request $request): Response
    {
        $db = Database::getInstance();

        $languages = $db->query("
            SELECT * FROM languages 
            ORDER BY sort_order ASC, name ASC
        ")->fetchAll();

        return Response::success(['languages' => $languages]);
    }

    /**
     * Aktif dilleri listele (public)
     * GET /languages
     */
    public function active(Request $request): Response
    {
        $db = Database::getInstance();

        $languages = $db->query("
            SELECT id, code, name, native_name, direction, is_default
            FROM languages 
            WHERE is_active = 1
            ORDER BY sort_order ASC, name ASC
        ")->fetchAll();

        return Response::success(['languages' => $languages]);
    }

    /**
     * Yeni dil ekle
     * POST /admin/languages
     */
    public function store(Request $request): Response
    {
        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'code' => 'required|string|max:5',
            'name' => 'required|string|max:50',
            'native_name' => 'required|string|max:50',
            'direction' => 'nullable|in:ltr,rtl',
            'is_active' => 'nullable|boolean',
            'is_default' => 'nullable|boolean',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $db = Database::getInstance();

        // Kod benzersiz mi?
        $exists = $db->query(
            "SELECT id FROM languages WHERE code = ?",
            [$request->input('code')]
        )->fetch();

        if ($exists) {
            return Response::error('Bu dil kodu zaten mevcut', 400);
        }

        // Default yapılacaksa diğerlerini kaldır
        if ($request->input('is_default')) {
            $db->query("UPDATE languages SET is_default = 0");
        }

        // Sort order
        $maxSort = $db->query("SELECT MAX(sort_order) as max FROM languages")->fetch();
        $sortOrder = ($maxSort['max'] ?? 0) + 1;

        $db->query("
            INSERT INTO languages (code, name, native_name, direction, is_active, is_default, sort_order, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, NOW())
        ", [
            $request->input('code'),
            $request->input('name'),
            $request->input('native_name'),
            $request->input('direction', 'ltr'),
            $request->input('is_active', 1) ? 1 : 0,
            $request->input('is_default', 0) ? 1 : 0,
            $sortOrder,
        ]);

        $languageId = $db->lastInsertId();
        $language = $db->query("SELECT * FROM languages WHERE id = ?", [$languageId])->fetch();

        return Response::success(['language' => $language], 'Dil eklendi', 201);
    }

    /**
     * Dil güncelle
     * PUT /admin/languages/{id}
     */
    public function update(Request $request, int $id): Response
    {
        $db = Database::getInstance();

        $language = $db->query("SELECT * FROM languages WHERE id = ?", [$id])->fetch();
        if (!$language) {
            return Response::notFound('Dil bulunamadı');
        }

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'name' => 'nullable|string|max:50',
            'native_name' => 'nullable|string|max:50',
            'direction' => 'nullable|in:ltr,rtl',
            'is_active' => 'nullable|boolean',
            'is_default' => 'nullable|boolean',
            'sort_order' => 'nullable|integer',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        // Default yapılacaksa diğerlerini kaldır
        if ($request->input('is_default')) {
            $db->query("UPDATE languages SET is_default = 0");
        }

        $updates = [];
        $params = [];

        $name = $request->input('name');
        $nativeName = $request->input('native_name');
        $direction = $request->input('direction');
        $isActive = $request->input('is_active');
        $isDefault = $request->input('is_default');
        $sortOrder = $request->input('sort_order');

        if ($name !== null) {
            $updates[] = 'name = ?';
            $params[] = $name;
        }
        if ($nativeName !== null) {
            $updates[] = 'native_name = ?';
            $params[] = $nativeName;
        }
        if ($direction !== null) {
            $updates[] = 'direction = ?';
            $params[] = $direction;
        }
        if ($isActive !== null) {
            $updates[] = 'is_active = ?';
            $params[] = $isActive ? 1 : 0;
        }
        if ($isDefault !== null) {
            $updates[] = 'is_default = ?';
            $params[] = $isDefault ? 1 : 0;
        }
        if ($sortOrder !== null) {
            $updates[] = 'sort_order = ?';
            $params[] = (int) $sortOrder;
        }

        if (!empty($updates)) {
            $params[] = $id;
            $db->query(
                "UPDATE languages SET " . implode(', ', $updates) . " WHERE id = ?",
                $params
            );
        }

        $language = $db->query("SELECT * FROM languages WHERE id = ?", [$id])->fetch();

        return Response::success(['language' => $language], 'Dil güncellendi');
    }

    /**
     * Dil sil
     * DELETE /admin/languages/{id}
     */
    public function destroy(Request $request, int $id): Response
    {
        $db = Database::getInstance();

        $language = $db->query("SELECT * FROM languages WHERE id = ?", [$id])->fetch();
        if (!$language) {
            return Response::notFound('Dil bulunamadı');
        }

        // Default dil silinemez
        if ($language['is_default']) {
            return Response::error('Varsayılan dil silinemez', 400);
        }

        // Çevirileri de sil
        $db->query("DELETE FROM translations WHERE language_code = ?", [$language['code']]);
        $db->query("DELETE FROM languages WHERE id = ?", [$id]);

        return Response::success(null, 'Dil silindi');
    }

    /**
     * Bir dilin çevirilerini getir
     * GET /admin/languages/{id}/translations
     */
    public function getTranslations(Request $request, int $id): Response
    {
        $db = Database::getInstance();

        $language = $db->query("SELECT * FROM languages WHERE id = ?", [$id])->fetch();
        if (!$language) {
            return Response::notFound('Dil bulunamadı');
        }

        $translations = $db->query("
            SELECT id, translation_key, translation_value, created_at, updated_at
            FROM translations 
            WHERE language_code = ?
            ORDER BY translation_key ASC
        ", [$language['code']])->fetchAll();

        return Response::success([
            'language' => $language,
            'translations' => $translations,
        ]);
    }

    /**
     * Çeviri ekle/güncelle
     * POST /admin/languages/{id}/translations
     */
    public function saveTranslation(Request $request, int $id): Response
    {
        $db = Database::getInstance();

        $language = $db->query("SELECT * FROM languages WHERE id = ?", [$id])->fetch();
        if (!$language) {
            return Response::notFound('Dil bulunamadı');
        }

        $validator = new Validator($request->all());
        $valid = $validator->validate([
            'key' => 'required|string|max:255',
            'value' => 'required|string',
        ]);

        if (!$valid) {
            return Response::validationError($validator->getErrors());
        }

        $key = $request->input('key');
        $value = $request->input('value');

        // Varsa güncelle, yoksa ekle
        $existing = $db->query(
            "SELECT id FROM translations WHERE language_code = ? AND translation_key = ?",
            [$language['code'], $key]
        )->fetch();

        if ($existing) {
            $db->query(
                "UPDATE translations SET translation_value = ?, updated_at = NOW() WHERE id = ?",
                [$value, $existing['id']]
            );
            $message = 'Çeviri güncellendi';
        } else {
            $db->query(
                "INSERT INTO translations (language_code, translation_key, translation_value, created_at, updated_at) VALUES (?, ?, ?, NOW(), NOW())",
                [$language['code'], $key, $value]
            );
            $message = 'Çeviri eklendi';
        }

        return Response::success(null, $message);
    }

    /**
     * Çeviri sil
     * DELETE /admin/translations/{id}
     */
    public function deleteTranslation(Request $request, int $translationId): Response
    {
        $db = Database::getInstance();

        $translation = $db->query("SELECT * FROM translations WHERE id = ?", [$translationId])->fetch();
        if (!$translation) {
            return Response::notFound('Çeviri bulunamadı');
        }

        $db->query("DELETE FROM translations WHERE id = ?", [$translationId]);

        return Response::success(null, 'Çeviri silindi');
    }

    /**
     * Toplu çeviri import
     * POST /admin/languages/{id}/import
     */
    public function importTranslations(Request $request, int $id): Response
    {
        $db = Database::getInstance();

        $language = $db->query("SELECT * FROM languages WHERE id = ?", [$id])->fetch();
        if (!$language) {
            return Response::notFound('Dil bulunamadı');
        }

        $translations = $request->input('translations', []);
        if (empty($translations) || !is_array($translations)) {
            return Response::error('Çeviri verisi gerekli', 400);
        }

        $imported = 0;
        foreach ($translations as $key => $value) {
            if (empty($key) || !is_string($value))
                continue;

            $existing = $db->query(
                "SELECT id FROM translations WHERE language_code = ? AND translation_key = ?",
                [$language['code'], $key]
            )->fetch();

            if ($existing) {
                $db->query(
                    "UPDATE translations SET translation_value = ?, updated_at = NOW() WHERE id = ?",
                    [$value, $existing['id']]
                );
            } else {
                $db->query(
                    "INSERT INTO translations (language_code, translation_key, translation_value, created_at, updated_at) VALUES (?, ?, ?, NOW(), NOW())",
                    [$language['code'], $key, $value]
                );
            }
            $imported++;
        }

        return Response::success(['imported' => $imported], "$imported çeviri import edildi");
    }
}
