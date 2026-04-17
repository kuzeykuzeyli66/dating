-- Fix for Infinite Charge Bug in Bot Stories
-- Date: 2026-01-24
-- Descripton: Fixes the bot_media_views table schema to allow inserting story views and tracking credits.

-- 1. Modify view_type to include 'story'
ALTER TABLE `bot_media_views` 
MODIFY COLUMN `view_type` enum('photo','video','audio','video_message','audio_message','story') NOT NULL;

-- 2. Add credits_spent column for consistency (optional but recommended for tracking)
ALTER TABLE `bot_media_views`
ADD COLUMN `credits_spent` int(10) UNSIGNED DEFAULT 0 AFTER `viewed_at`;

-- 3. (Optional) Make viewer_id and customer_id nullable if they are redundant, but better to just fill them in code.
-- No changes needed if we update the Controller.
