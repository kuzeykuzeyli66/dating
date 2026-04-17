-- DatingTP - English Translations Update
-- All missing translations

-- =============================================
-- MARKET SCREEN
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'market.earn_credits', 'Earn Credits'),
('en', 'market.diamond', 'Diamond'),
('en', 'market.diamonds_added', '+{{count}} Diamonds added!'),
('en', 'market.purchase_failed', 'Purchase failed')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- CALL HISTORY SCREEN
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'calls.title', 'Call History'),
('en', 'calls.all', 'All'),
('en', 'calls.video', 'Video'),
('en', 'calls.audio', 'Audio'),
('en', 'calls.total_calls', 'Total Calls'),
('en', 'calls.total_duration', 'Total Duration'),
('en', 'calls.credits_spent', 'Credits Spent'),
('en', 'calls.no_calls', 'No calls yet'),
('en', 'calls.start_calling', 'Start calling someone!'),
('en', 'calls.call_again', 'Call Again'),
('en', 'calls.call_failed', 'Call failed'),
('en', 'calls.video_call', 'Video Call'),
('en', 'calls.audio_call', 'Audio Call'),
('en', 'calls.duration_hours_min', '{{hour}}h {{min}}m'),
('en', 'calls.duration_min', '{{min}} minutes'),
('en', 'time.minutes_ago_tr', '{{count}} min ago'),
('en', 'time.hours_ago_tr', '{{count}} hours ago'),
('en', 'time.yesterday_with_time', 'Yesterday {{time}}'),
('en', 'time.days_ago', '{{count}} days ago')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- MATCH SCREEN
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'match.my_matches', 'My Matches'),
('en', 'match.likes_me', 'Likes Me'),
('en', 'match.remove_match', 'Unmatch'),
('en', 'match.remove_confirm', 'Are you sure you want to unmatch with {{nickname}}?'),
('en', 'match.removed', 'Unmatched'),
('en', 'match.no_matches', 'No matches yet'),
('en', 'match.start_discovering', 'Go to Discover and start liking!'),
('en', 'match.discover', 'Discover'),
('en', 'match.matched_at', 'Matched: {{date}}'),
('en', 'match.message', 'Message'),
('en', 'match.remove', 'Remove'),
('en', 'match.loads_failed', 'Failed to load matches'),
('en', 'common.retry', 'Retry'),
('en', 'common.error', 'An error occurred'),
('en', 'time.today', 'Today'),
('en', 'time.yesterday', 'Yesterday')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- STORY SCREEN
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'story.add', 'Add Story'),
('en', 'story.new_members', 'New Members'),
('en', 'story.nearby', 'Nearby'),
('en', 'story.search', 'Search'),
('en', 'story.earn_credits', 'Earn Credits'),
('en', 'story.online', 'Online'),
('en', 'story.favorite', 'Favorite'),
('en', 'story.notifications', 'Notifications'),
('en', 'story.no_notifications', 'No notifications yet'),
('en', 'story.story', 'Story'),
('en', 'story.match', 'Match'),
('en', 'story.messages', 'Messages'),
('en', 'story.calls', 'Calls'),
('en', 'story.market', 'Market'),
('en', 'story.loads_failed', 'Failed to load stories'),
('en', 'story.user', 'User')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- MY STORIES SCREEN
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'my_stories.title', 'My Stories'),
('en', 'my_stories.new_story', 'New Story'),
('en', 'my_stories.upload', 'Upload Story'),
('en', 'my_stories.delete', 'Delete Story'),
('en', 'my_stories.delete_confirm', 'Are you sure you want to delete this story?'),
('en', 'my_stories.deleted', 'Story deleted'),
('en', 'my_stories.delete_failed', 'Failed to delete story'),
('en', 'my_stories.no_stories', 'You haven\'t uploaded any stories yet'),
('en', 'my_stories.status_approved', 'Approved'),
('en', 'my_stories.status_rejected', 'Rejected'),
('en', 'my_stories.status_pending', 'Pending Approval'),
('en', 'my_stories.your_stories', 'Your Stories'),
('en', 'my_stories.approved_info', 'Approved stories are visible for 24 hours.'),
('en', 'my_stories.count', '{{count}} Stories'),
('en', 'my_stories.video', 'Video'),
('en', 'my_stories.photo', 'Photo'),
('en', 'my_stories.expired', 'Expired'),
('en', 'my_stories.expires_at', 'Expires: {{date}}')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- NAV & COMMON
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'nav.story', 'Story'),
('en', 'nav.match', 'Match'),
('en', 'nav.messages', 'Messages'),
('en', 'nav.calls', 'Calls'),
('en', 'nav.market', 'Market')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- PROFILE SCREEN
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'profile.no_photos', 'No photos yet'),
('en', 'profile.online', 'Online'),
('en', 'profile.send_message', 'Send Message'),
('en', 'profile.video_call', 'Video Call'),
('en', 'profile.audio_call', 'Audio Call'),
('en', 'profile.send_gift', 'Send Gift'),
('en', 'profile.about', 'About'),
('en', 'profile.interesting_story', 'Interesting Story'),
('en', 'profile.read_more', 'Read More'),
('en', 'profile.video', 'Video'),
('en', 'profile.audio', 'Audio'),
('en', 'profile.gift', 'Gift')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- EDIT PROFILE SCREEN
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'edit_profile.camera_permission_required', 'Camera permission required'),
('en', 'edit_profile.gallery_permission_required', 'Gallery permission required'),
('en', 'edit_profile.photo_uploaded', 'Photo uploaded!'),
('en', 'edit_profile.photo_uploaded_pending', 'Photo uploaded. Waiting for admin approval.'),
('en', 'edit_profile.photo_upload_failed', 'Photo upload failed: {{error}}')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- STORY UPLOAD SCREEN
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'story.upload_title', 'Upload Story'),
('en', 'story.upload_cost_warning', 'You will spend {{cost}} credits to upload a story.\n\nStory will be live for 24 hours after admin approval.'),
('en', 'story.upload_button', 'Upload ({{cost}})'),
('en', 'story.upload_success', 'Story uploaded! Will be published after admin approval.'),
('en', 'story.upload_error', 'Failed to upload story'),
('en', 'story.camera_not_supported_web', 'Camera not supported on web. Use gallery.'),
('en', 'story.video_not_supported_web', 'Video recording not supported on web. Use gallery.'),
('en', 'story.select_media_error', 'Please select a photo or video'),
('en', 'story.insufficient_credits_message', '{{cost}} credits required to upload a story.\n\nVisit store to buy credits.'),
('en', 'story.story_cost', 'Story cost: {{cost}} credits'),
('en', 'story.current_credits', 'Your credits: {{credits}}'),
('en', 'story.caption_label', 'Caption (optional)'),
('en', 'story.caption_hint', 'Write a caption for your story...'),
('en', 'story.approval_warning', 'Story stays live for 24 hours after admin approval.'),
('en', 'story.select_media_hint', 'Select photo or video'),
('en', 'story.video_selected', 'Video selected'),
('en', 'story.video', 'Video'),
('en', 'story.record', 'Record')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- MY PHOTOS SCREEN
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'photo.delete_title', 'Delete Photo'),
('en', 'photo.delete_confirm', 'Are you sure you want to delete this photo?'),
('en', 'photo.delete_success', 'Photo deleted'),
('en', 'photo.delete_error', 'Failed to delete photo'),
('en', 'photo.add_photo', 'Add Photo'),
('en', 'photo.first_photo_free', 'Your first photo is free!'),
('en', 'photo.photo_cost_info', 'First photo is free, credits required for others.'),
('en', 'photo.primary', 'Main'),
('en', 'photo.make_primary', 'Make Primary'),
('en', 'profile.photos', 'My Photos'),
('en', 'profile.profile_photos', 'Profile Photos'),
('en', 'photo.photo_count', 'Photos')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);
