-- DatingTP - English Translations
-- This SQL file contains all English translations
-- Language code: en (English)

-- First add English language (skip if exists)
INSERT IGNORE INTO languages (code, name, native_name, direction, is_active, is_default, sort_order)
VALUES ('en', 'English', 'English', 'ltr', 1, 0, 2);

-- =============================================
-- AUTH (Authentication)
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'auth.welcome', 'Welcome'),
('en', 'auth.login_subtitle', 'Login to your account'),
('en', 'auth.login', 'Login'),
('en', 'auth.logout', 'Logout'),
('en', 'auth.register', 'Register'),
('en', 'auth.email', 'Email'),
('en', 'auth.email_hint', 'example@mail.com'),
('en', 'auth.password', 'Password'),
('en', 'auth.password_confirm', 'Confirm Password'),
('en', 'auth.forgot_password', 'Forgot Password'),
('en', 'auth.forgot_password_title', 'Forgot Your Password?'),
('en', 'auth.forgot_password_subtitle', 'Enter your email address, we will send you a password reset link.'),
('en', 'auth.no_account', 'Don''t have an account? '),
('en', 'auth.have_account', 'Already have an account? '),
('en', 'auth.create_account', 'Create Account'),
('en', 'auth.register_subtitle', 'Create your new account'),
('en', 'auth.nickname', 'Nickname'),
('en', 'auth.nickname_helper', 'You can use letters, numbers and underscores'),
('en', 'auth.gender', 'Gender'),
('en', 'auth.country', 'Country'),
('en', 'auth.city', 'City'),
('en', 'auth.district_optional', 'District (Optional)'),
('en', 'auth.back_to_login', 'Back to Login'),
('en', 'auth.email_sent', 'Email Sent!'),
('en', 'auth.reset_link_sent', 'Password reset link has been sent to {{email}}.'),
('en', 'auth.check_email_click_link', 'Check your inbox and click the link.'),
('en', 'auth.resend', 'Resend'),
('en', 'auth.login_with', 'Login with {{provider}}'),
('en', 'auth.social_login_dev', 'Login with {{provider}} is currently in development.'),
('en', 'auth.quick_login', 'Quick one-click login'),
('en', 'auth.account_link_support', 'Account linking support'),
('en', 'auth.register_with_email', 'Register with Email'),
('en', 'auth.continue_with_google', 'Continue with Google'),
('en', 'auth.continue_with_apple', 'Continue with Apple'),
('en', 'auth.social_login_failed', 'Login failed. Please try again.'),
('en', 'auth.profile_required', 'Profile information is required for registration'),
('en', 'auth.welcome_new_user', 'Welcome!')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- VALIDATION
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'validation.email_required', 'Email is required'),
('en', 'validation.email_invalid', 'Enter a valid email address'),
('en', 'validation.password_required', 'Password is required'),
('en', 'validation.password_min_length', 'Password must be at least 6 characters'),
('en', 'validation.password_confirm_required', 'Password confirmation is required'),
('en', 'validation.passwords_not_match', 'Passwords do not match'),
('en', 'validation.nickname_required', 'Nickname is required'),
('en', 'validation.nickname_format', 'Only letters, numbers and underscores'),
('en', 'validation.min_chars', 'Must be at least {{count}} characters'),
('en', 'validation.location_required', 'Please select a location'),
('en', 'validation.gender_required', 'Please select gender'),
('en', 'validation.country_required', 'Select country'),
('en', 'validation.city_required', 'Select city')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- COMMON
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'common.ok', 'OK'),
('en', 'common.cancel', 'Cancel'),
('en', 'common.close', 'Close'),
('en', 'common.send', 'Send'),
('en', 'common.save', 'Save'),
('en', 'common.delete', 'Delete'),
('en', 'common.edit', 'Edit'),
('en', 'common.search', 'Search'),
('en', 'common.or', 'or'),
('en', 'common.info', 'Info'),
('en', 'common.all', 'All'),
('en', 'common.male', 'Male'),
('en', 'common.female', 'Female'),
('en', 'common.turkish', 'Turkish'),
('en', 'common.english', 'English'),
('en', 'common.credit', 'Credit'),
('en', 'common.credits', 'Credits'),
('en', 'common.popular', 'Popular'),
('en', 'common.best_value', 'Best Value'),
('en', 'common.mark_all_read', 'Mark All Read'),
('en', 'common.insufficient_credit', 'Insufficient Credit'),
('en', 'common.buy_credit', 'Buy Credit'),
('en', 'common.user', 'User'),
('en', 'common.total', 'Total'),
('en', 'common.free', 'Free')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- HOME
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'home.new_members', 'New Members'),
('en', 'home.nearby', 'Nearby'),
('en', 'home.online', 'Online'),
('en', 'home.favorites', 'Favorites'),
('en', 'home.earn_credits', 'Earn Credits'),
('en', 'home.notifications', 'Notifications'),
('en', 'home.all_notifications_read', 'All notifications read'),
('en', 'home.new_like', 'New Like'),
('en', 'home.someone_liked_profile', 'Someone liked your profile'),
('en', 'home.new_message', 'New Message'),
('en', 'home.you_have_message', 'You have a new message'),
('en', 'home.gift_received', 'Gift Received'),
('en', 'home.someone_sent_gift', 'Someone sent you a gift'),
('en', 'home.filters', 'Filters'),
('en', 'home.no_users_found', 'No users found'),
('en', 'home.no_results', 'No results'),
('en', 'home.search_by_nickname', 'Search by nickname...'),
('en', 'home.story_coming_soon', 'Story feature coming soon'),
('en', 'home.match_coming_soon', 'Match feature coming soon'),
('en', 'home.credit_store', 'Credit Store'),
('en', 'home.watch_ad', 'Watch Ad'),
('en', 'home.earn_per_ad', 'Earn 5 credits per ad!'),
('en', 'home.ad_system_preparing', 'Ad system is preparing...'),
('en', 'home.watch_ad_credits', 'Watch Ad (+5 Credits)'),
('en', 'home.credit_purchase_started', '{{credits}} credit purchase started'),
('en', 'home.my_profile', 'My Profile'),
('en', 'home.help', 'Help'),
('en', 'home.faq', 'FAQ'),
('en', 'home.contact_us', 'Contact Us'),
('en', 'home.report_bug', 'Report Bug'),
('en', 'home.story', 'Story'),
('en', 'home.match', 'Match'),
('en', 'home.messages', 'Messages'),
('en', 'home.calls', 'Calls'),
('en', 'home.market', 'Market'),
('en', 'home.highlighted', 'FEATURED'),
('en', 'home.story_hint', 'Upload an interesting story')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- SETTINGS
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'settings.title', 'Settings'),
('en', 'settings.language', 'Language'),
('en', 'settings.language_info', 'Language settings updated'),
('en', 'settings.notifications', 'Notifications'),
('en', 'settings.notifications_on', 'Notifications on'),
('en', 'settings.notifications_off', 'Notifications off'),
('en', 'settings.theme', 'Theme'),
('en', 'settings.dark', 'Dark'),
('en', 'settings.light', 'Light'),
('en', 'settings.privacy_policy', 'Privacy Policy'),
('en', 'settings.terms', 'Terms of Service'),
('en', 'settings.version', 'App Version')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- PROFILE
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'profile.not_found', 'Profile not found'),
('en', 'profile.added_to_favorites', 'Added to favorites'),
('en', 'profile.removed_from_favorites', 'Removed from favorites'),
('en', 'profile.report', 'Report'),
('en', 'profile.block', 'Block'),
('en', 'profile.block_user', 'Block User'),
('en', 'profile.select_reason', 'Select your report reason:'),
('en', 'profile.report_received', 'Your report has been received. Thank you.'),
('en', 'profile.no_video_call', 'This user does not have video call feature'),
('en', 'profile.no_audio_call', 'This user does not have audio call feature'),
('en', 'profile.about', 'About'),
('en', 'profile.interesting_story', 'Interesting Story'),
('en', 'profile.photos', 'Photos'),
('en', 'profile.message', 'Message'),
('en', 'profile.video_call', 'Video'),
('en', 'profile.audio_call', 'Audio'),
('en', 'profile.gift', 'Gift'),
('en', 'profile.send_gift', 'Send Gift'),
('en', 'profile.read_more', 'Read More'),
('en', 'profile.read_story', 'Read Story'),
('en', 'profile.read_more_credits', 'Read More (5 Credits)')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- CHAT
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'chat.conversations', 'Conversations'),
('en', 'chat.no_conversations', 'No conversations yet'),
('en', 'chat.start_conversation', 'Visit a user profile to start a conversation'),
('en', 'chat.type_message', 'Type your message...'),
('en', 'chat.send_message', 'Send Message'),
('en', 'chat.message_sent', 'Message sent'),
('en', 'chat.online', 'Online'),
('en', 'chat.offline', 'Offline'),
('en', 'chat.last_seen', 'Last seen'),
('en', 'chat.no_messages', 'No messages yet'),
('en', 'chat.start_conversation_hint', 'Visit a profile to\nstart messaging'),
('en', 'chat.search_profiles', 'Search Profiles'),
('en', 'chat.new_conversation', 'New conversation'),
('en', 'chat.receiver_not_found', 'Receiver not found'),
('en', 'chat.message_send_failed', 'Message could not be sent'),
('en', 'chat.message_costs', 'Message Costs'),
('en', 'chat.text_message', 'Text message'),
('en', 'chat.photo', 'Photo'),
('en', 'chat.voice_message', 'Voice message'),
('en', 'chat.send_media', 'Send Media'),
('en', 'chat.take_photo', 'Take Photo'),
('en', 'chat.from_gallery', 'From Gallery'),
('en', 'chat.recording', 'Recording...'),
('en', 'chat.recording_failed', 'Failed to start recording'),
('en', 'chat.microphone_permission_required', 'Microphone permission required'),
('en', 'chat.start_chatting', 'Start chatting!'),
('en', 'chat.send_first_message', 'Send your first message'),
('en', 'chat.type_message_cost', 'Type a message... (1 credit)'),
('en', 'chat.view_profile', 'View Profile'),
('en', 'chat.delete_conversation', 'Delete Conversation'),
('en', 'chat.delete_confirmation', 'This conversation and all messages will be permanently deleted. This action cannot be undone.'),
('en', 'chat.conversation_deleted', 'Conversation deleted'),
('en', 'chat.delete_failed', 'Could not delete conversation'),
('en', 'chat.video', 'Video')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- CALLS
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'calls.history', 'Call History'),
('en', 'calls.no_calls', 'No call history'),
('en', 'calls.video_call', 'Video Call'),
('en', 'calls.audio_call', 'Audio Call'),
('en', 'calls.incoming', 'Incoming'),
('en', 'calls.outgoing', 'Outgoing'),
('en', 'calls.missed', 'Missed'),
('en', 'calls.duration', 'Duration'),
('en', 'calls.calling', 'Calling...'),
('en', 'calls.call_cancelled', 'Call cancelled'),
('en', 'calls.call_ended', 'Call ended'),
('en', 'calls.insufficient_credit_call', '{{cost}} credits required for {{type}} call'),
('en', 'calls.call_failed', 'Call could not be started'),
('en', 'calls.connecting', 'Connecting...'),
('en', 'calls.end', 'End'),
('en', 'calls.speaker', 'Speaker'),
('en', 'calls.earphone', 'Earphone'),
('en', 'calls.mute', 'Mute'),
('en', 'calls.unmute', 'Unmute'),
('en', 'calls.audio', 'Audio')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- EDIT PROFILE
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'edit_profile.title', 'Edit Profile'),
('en', 'edit_profile.select_photo', 'Select Photo'),
('en', 'edit_profile.camera', 'Camera'),
('en', 'edit_profile.take_new_photo', 'Take a new photo'),
('en', 'edit_profile.gallery', 'Gallery'),
('en', 'edit_profile.select_from_gallery', 'Select from gallery'),
('en', 'edit_profile.photo_uploaded', 'Photo uploaded!'),
('en', 'edit_profile.photo_uploaded_pending', 'Photo uploaded. Waiting for admin approval.'),
('en', 'edit_profile.photo_admin_approval_note', 'New photos will be visible after admin approval.'),
('en', 'edit_profile.change_photo', 'Change Photo'),
('en', 'edit_profile.current_credits', 'Your Credits'),
('en', 'edit_profile.nickname_readonly', 'Nickname cannot be changed'),
('en', 'edit_profile.update_biography', 'Update Biography'),
('en', 'edit_profile.biography_not_changed', 'Biography not changed'),
('en', 'edit_profile.biography_updated', 'Biography updated'),
('en', 'edit_profile.bio_hint', 'Tell us about yourself...'),
('en', 'edit_profile.bio_cost', '10 Credits'),
('en', 'edit_profile.save_bio', 'Save Biography'),
('en', 'edit_profile.update_story', 'Update Story'),
('en', 'edit_profile.story_not_changed', 'Story not changed'),
('en', 'edit_profile.story_updated', 'Story updated'),
('en', 'edit_profile.story_hint', 'Share an interesting story...'),
('en', 'edit_profile.story_cost', '15 Credits'),
('en', 'edit_profile.save_story', 'Save Story')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- MARKET
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'market.title', 'Market'),
('en', 'market.buy_credits', 'Buy Credits'),
('en', 'market.earn_credits', 'Earn Credits'),
('en', 'market.no_packages', 'No packages available'),
('en', 'market.popular', 'Popular'),
('en', 'market.bonus', 'Bonus'),
('en', 'market.discount', 'Discount'),
('en', 'market.buy', 'Buy'),
('en', 'market.watch_ad_earn', 'Watch Ad, Earn Credits'),
('en', 'market.remaining_today', 'Remaining Today'),
('en', 'market.watch_now', 'Watch Now'),
('en', 'market.limit_reached', 'Daily Limit Reached'),
('en', 'market.how_it_works', 'How It Works?'),
('en', 'market.ad_description', 'You can earn credits by watching short ads.'),
('en', 'market.daily_reset', 'Daily Reset'),
('en', 'market.reset_description', 'Your ad quota resets at midnight.')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- GIFT
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'gift.send_gift', 'Send Gift'),
('en', 'gift.all', 'All'),
('en', 'gift.no_gifts', 'No gifts found'),
('en', 'gift.send', 'Send'),
('en', 'gift.gift', 'Gift'),
('en', 'gift.sent_success', 'Gift sent successfully!')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- STORY
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'story.upload', 'Upload Story'),
('en', 'story.pending_approval', 'Story sent for admin approval'),
('en', 'story.approved', 'Approved'),
('en', 'story.rejected', 'Rejected'),
('en', 'story.max_pending', 'Maximum 3 stories can be pending approval'),
('en', 'story.upload_cost', 'Uploading story costs {{cost}} credits'),
('en', 'story.expires_in', 'Expires in {{hours}} hours'),
('en', 'story.no_stories', 'No stories yet'),
('en', 'story.my_stories', 'My Stories'),
('en', 'story.deleted', 'Story deleted')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- MATCH
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'match.its_a_match', 'It''s a Match! 🎉'),
('en', 'match.swipe_recorded', 'Swipe recorded'),
('en', 'match.already_swiped', 'You already swiped this user'),
('en', 'match.cant_swipe_self', 'You can''t swipe yourself'),
('en', 'match.insufficient_credits', 'Insufficient credits. This action requires {{cost}} credits.'),
('en', 'match.free_swipes_remaining', 'Free swipes remaining: {{count}}'),
('en', 'match.no_more_free_swipes', 'No more free swipes'),
('en', 'match.discover_empty', 'No more users to show'),
('en', 'match.unmatched', 'Unmatched'),
('en', 'match.likes_you', 'Likes you'),
('en', 'match.super_liked_you', 'Super liked you'),
('en', 'match.you_matched', 'You matched!')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- TIME
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'time.minutes_ago', '{{count}} min ago'),
('en', 'time.hour_ago', '{{count}} hour ago'),
('en', 'time.hours_ago', '{{count}} hours ago'),
('en', 'time.today', 'Today'),
('en', 'time.yesterday', 'Yesterday'),
('en', 'time.just_now', 'Just now')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- ERROR
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'error.insufficient_credit', 'Insufficient credit'),
('en', 'error.language_not_found', 'Language not found'),
('en', 'error.story_not_found', 'Story not found'),
('en', 'error.page_not_found', 'Page not found'),
('en', 'error.ad_failed', 'Could not load ad'),
('en', 'error.purchase_failed', 'Purchase failed'),
('en', 'error.update_failed', 'Update failed'),
('en', 'error.connection_error', 'Connection error')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- APP
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'app.tagline', 'Find Love')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- CREDIT
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'credit.insufficient', 'Insufficient Credit'),
('en', 'credit.required_for', 'required for'),
('en', 'credit.required', 'Required'),
('en', 'credit.current', 'Current'),
('en', 'credit.deficit', 'Deficit'),
('en', 'credit.watch_ad', 'Watch Ad'),
('en', 'credit.buy_credits', 'Buy Credits'),
('en', 'credit.still_need', 'You still need:'),
('en', 'credit.ads_needed', 'ads needed'),
('en', 'credit.daily_limit_reached', 'Daily ad limit reached'),
('en', 'credit.cost_info', '{{cost}} Credits'),
('en', 'credit.balance', '{{balance}} Credits'),
('en', 'credit.spent', '{{cost}} credits spent')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- DIALOG
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'dialog.call_title', '{{type}} Call'),
('en', 'dialog.call_message', '{{cost}} credits required for {{type}} call.\nYour balance: {{balance}}'),
('en', 'dialog.call_button', 'Call ({{cost}} Credits)'),
('en', 'dialog.credits_spent', '{{cost}} credits will be spent'),
('en', 'dialog.bio_update_confirm', 'Updating your biography will cost {{cost}} credits.\n\nDo you want to continue?'),
('en', 'dialog.story_update_confirm', 'Updating your story will cost {{cost}} credits.\n\nDo you want to continue?'),
('en', 'dialog.photo_upload_confirm', 'Uploading a photo will cost {{cost}} credits.\n\nDo you want to continue?'),
('en', 'dialog.story_read_confirm', 'Reading the full story will cost {{cost}} credits.'),
('en', 'dialog.gift_confirm', 'Are you sure you want to send {{gift}} to {{nickname}}?'),
('en', 'dialog.block_confirm', 'Blocked users cannot send you messages or see your profile.'),
('en', 'dialog.update_button', 'Update ({{cost}} Credits)'),
('en', 'dialog.read_button', 'Read ({{cost}} Credits)')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- SNACKBAR
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'snackbar.video_call_credit_required', '{{cost}} credits required for video call'),
('en', 'snackbar.audio_call_credit_required', '{{cost}} credits required for audio call'),
('en', 'snackbar.call_connected', '{{cost}} credits spent. Call connected!'),
('en', 'snackbar.story_credit_required', '{{cost}} credits required to read story'),
('en', 'snackbar.photo_credit_required', '{{cost}} credits required to view photo'),
('en', 'snackbar.bio_credit_required', '{{cost}} credits required to update biography'),
('en', 'snackbar.story_update_credit_required', '{{cost}} credits required to update story'),
('en', 'snackbar.photo_upload_credit_required', '{{cost}} credits required to upload photo'),
('en', 'snackbar.gift_sent', '{{gift}} sent! ({{cost}} credits)'),
('en', 'snackbar.credit_purchase_started', '{{credits}} credit purchase started')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- TRANSACTION
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'transaction.message_sent', 'Message sent'),
('en', 'transaction.video_call', 'Video call'),
('en', 'transaction.audio_call', 'Audio call'),
('en', 'transaction.credits_purchased', 'Credits purchased'),
('en', 'transaction.ad_watched', 'Ad watched'),
('en', 'transaction.photo_viewed', 'Photo viewed'),
('en', 'transaction.story_read', 'Story read')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- AD REWARDS
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'ad.watch_to_earn', 'Watch ads, earn credits!'),
('en', 'ad.reward_earned', 'Congratulations! You earned {{credits}} credits!'),
('en', 'ad.daily_limit_reached', 'Daily ad limit reached. Try again tomorrow.'),
('en', 'ad.please_wait', 'Please wait {{seconds}} seconds.'),
('en', 'ad.remaining_today', 'Ads you can watch today: {{count}}'),
('en', 'ad.total_earned', 'Total earned: {{credits}} credits')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- FILTER
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'filter.title', 'Filters'),
('en', 'filter.gender', 'Gender'),
('en', 'filter.age_range', 'Age Range'),
('en', 'filter.country', 'Country'),
('en', 'filter.apply', 'Apply Filters'),
('en', 'filter.clear', 'Clear'),
('en', 'filter.all', 'All')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- EMPTY STATES
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'empty.no_notifications', 'No notifications yet'),
('en', 'empty.no_stories', 'You haven''t uploaded any stories yet'),
('en', 'empty.no_biography', 'No biography added yet.'),
('en', 'empty.no_photos', 'No photos yet'),
('en', 'empty.no_matches', 'No matches yet'),
('en', 'empty.no_likes', 'No one has liked you yet'),
('en', 'empty.no_calls', 'No calls yet'),
('en', 'empty.no_gifts', 'No gifts yet')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- COUNTRIES
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'country.turkey', '🇹🇷 Turkey'),
('en', 'country.germany', '🇩🇪 Germany'),
('en', 'country.netherlands', '🇳🇱 Netherlands'),
('en', 'country.france', '🇫🇷 France'),
('en', 'country.uk', '🇬🇧 United Kingdom')

-- =============================================
-- PASSWORD RESET
-- =============================================
('en', 'auth.reset_password_title', 'Reset Password'),
('en', 'auth.reset_password_subtitle', 'Please set your new password.'),
('en', 'auth.reset_password_btn', 'Update Password'),
('en', 'auth.reset_password_success', 'Password changed successfully!'),
('en', 'validation.password_required', 'Password required'),
('en', 'validation.password_min_length', 'At least 6 characters'),
('en', 'validation.passwords_match', 'Passwords do not match'),

ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);
