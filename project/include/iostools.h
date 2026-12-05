#ifndef IOSTOOLS_H
#define IOSTOOLS_H

#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef void (*iostools_event_callback)(const char *payload);

void iostools_set_event_callback(iostools_event_callback callback);
void iostools_free(char *ptr);

char *iostools_device_name(void);
char *iostools_device_model(void);
char *iostools_device_localized_model(void);
char *iostools_device_machine(void);
char *iostools_device_system_name(void);
char *iostools_device_system_version(void);
char *iostools_device_identifier_for_vendor(void);
char *iostools_device_language(void);
char *iostools_device_locale(void);
char *iostools_device_region(void);
char *iostools_device_timezone(void);
int iostools_device_idiom(void);
int iostools_device_orientation(void);
double iostools_device_battery_level(void);
int iostools_device_battery_state(void);
bool iostools_device_low_power_mode(void);
int iostools_device_thermal_state(void);
double iostools_device_physical_memory(void);
int iostools_device_processor_count(void);
int iostools_device_active_processor_count(void);
double iostools_device_system_uptime(void);
bool iostools_device_is_simulator(void);
bool iostools_device_is_ios_app_on_mac(void);
bool iostools_device_is_version_at_least(int major, int minor, int patch);
void iostools_device_start_monitoring(void);
void iostools_device_stop_monitoring(void);

char *iostools_app_bundle_id(void);
char *iostools_app_version(void);
char *iostools_app_build(void);
char *iostools_app_display_name(void);
int iostools_app_state(void);
bool iostools_app_open_url(const char *url);
bool iostools_app_can_open_url(const char *url);
bool iostools_app_open_settings(void);
void iostools_app_request_review(void);
void iostools_app_set_badge(int count);
int iostools_app_get_badge(void);
bool iostools_app_supports_alternate_icons(void);
char *iostools_app_alternate_icon(void);
void iostools_app_set_alternate_icon(int requestId, const char *name);
bool iostools_app_is_testflight(void);
bool iostools_app_open_app_store(const char *appId);
int iostools_app_begin_background_task(const char *name);
void iostools_app_end_background_task(int taskId);
double iostools_app_background_time_remaining(void);

char *iostools_paths_documents(void);
char *iostools_paths_library(void);
char *iostools_paths_caches(void);
char *iostools_paths_application_support(void);
char *iostools_paths_temporary(void);
char *iostools_paths_bundle(void);
double iostools_paths_free_space(void);
double iostools_paths_total_space(void);
bool iostools_paths_exclude_from_backup(const char *path, bool exclude);

double iostools_screen_get_brightness(void);
void iostools_screen_set_brightness(double value);
bool iostools_screen_get_keep_awake(void);
void iostools_screen_set_keep_awake(bool value);
double iostools_screen_scale(void);
double iostools_screen_native_scale(void);
double iostools_screen_width(void);
double iostools_screen_height(void);
double iostools_screen_native_width(void);
double iostools_screen_native_height(void);
double iostools_screen_safe_area_top(void);
double iostools_screen_safe_area_left(void);
double iostools_screen_safe_area_bottom(void);
double iostools_screen_safe_area_right(void);
int iostools_screen_max_fps(void);
bool iostools_screen_is_captured(void);
void iostools_screen_start_monitoring(void);
void iostools_screen_stop_monitoring(void);

bool iostools_haptic_supported(void);
void iostools_haptic_impact(int style, double intensity);
void iostools_haptic_notification(int type);
void iostools_haptic_selection(void);
void iostools_haptic_vibrate(void);
bool iostools_haptic_advanced_supported(void);
bool iostools_haptic_transient(double intensity, double sharpness);
bool iostools_haptic_continuous(double intensity, double sharpness, double duration);
bool iostools_haptic_pattern(const char *json);
void iostools_haptic_stop(void);

void iostools_alert_show(int requestId, const char *title, const char *message, const char *buttons, int style, int cancelIndex, int destructiveIndex);
void iostools_alert_prompt(int requestId, const char *title, const char *message, const char *placeholder, const char *text, const char *confirm, const char *cancel, bool secure);
void iostools_toast_show(const char *message, double duration);

void iostools_clipboard_set_text(const char *text);
char *iostools_clipboard_get_text(void);
bool iostools_clipboard_has_text(void);
void iostools_clipboard_clear(void);

void iostools_share(int requestId, const char *text, const char *url, const char *files);

void iostools_documents_pick(int requestId, const char *types, bool multiple, const char *destination);
void iostools_documents_export(int requestId, const char *files);
char *iostools_documents_inbox(void);

int iostools_permission_status(int type);
void iostools_permission_request(int requestId, int type);

void iostools_notifications_schedule(const char *identifier, const char *title, const char *body, double seconds, bool repeats, int badge, bool sound);
void iostools_notifications_cancel(const char *identifier);
void iostools_notifications_cancel_all(void);
void iostools_notifications_clear_delivered(void);
void iostools_notifications_set_foreground_presentation(bool enabled);

void iostools_keyboard_start_monitoring(void);
void iostools_keyboard_stop_monitoring(void);
bool iostools_keyboard_is_visible(void);
double iostools_keyboard_height_value(void);
void iostools_keyboard_dismiss(void);

void iostools_network_start(void);
void iostools_network_stop(void);
bool iostools_network_is_connected(void);
int iostools_network_type(void);
bool iostools_network_is_expensive(void);
bool iostools_network_is_constrained(void);

bool iostools_audio_set_category(int category, bool mixWithOthers);
bool iostools_audio_set_active(bool active);
bool iostools_audio_other_audio_playing(void);
double iostools_audio_output_volume(void);
bool iostools_audio_headphones_connected(void);
void iostools_audio_start_monitoring(void);

bool iostools_motion_available(int sensor);
bool iostools_motion_active(int sensor);
void iostools_motion_start(int sensor, double interval);
void iostools_motion_stop(int sensor);
double iostools_motion_value(int sensor, int index);
void iostools_motion_set_shake_detection(bool enabled, double threshold);
void iostools_motion_stop_all(void);

bool iostools_flashlight_available(void);
bool iostools_flashlight_is_on(void);
double iostools_flashlight_level(void);
bool iostools_flashlight_set(bool enabled, double level);

void iostools_speech_speak(const char *text, const char *language, double rate, double pitch, double volume, bool interrupt);
void iostools_speech_stop(bool immediate);
void iostools_speech_pause(void);
void iostools_speech_resume(void);
bool iostools_speech_is_speaking(void);
bool iostools_speech_is_paused(void);
char *iostools_speech_languages(void);

int iostools_biometrics_type(void);
bool iostools_biometrics_available(void);
bool iostools_biometrics_device_secure(void);
void iostools_biometrics_authenticate(int requestId, const char *reason, const char *fallbackTitle, bool allowPasscode);

bool iostools_keychain_set(const char *key, const char *value, bool syncable);
char *iostools_keychain_get(const char *key);
bool iostools_keychain_has(const char *key);
bool iostools_keychain_remove(const char *key);
char *iostools_keychain_keys(void);
bool iostools_keychain_clear(void);

int iostools_gamepad_count(void);
char *iostools_gamepad_list(void);
char *iostools_gamepad_get(int index);
void iostools_gamepad_start_monitoring(void);
void iostools_gamepad_stop_monitoring(void);
bool iostools_gamepad_set_player_index(int index, int player);
bool iostools_gamepad_set_light(int index, double red, double green, double blue);
bool iostools_gamepad_vibrate(int index, double intensity, double sharpness, double duration);
void iostools_gamepad_stop_vibration(int index);

bool iostools_accessibility_voice_over(void);
bool iostools_accessibility_switch_control(void);
bool iostools_accessibility_reduce_motion(void);
bool iostools_accessibility_reduce_transparency(void);
bool iostools_accessibility_bold_text(void);
bool iostools_accessibility_darker_colors(void);
bool iostools_accessibility_invert_colors(void);
bool iostools_accessibility_grayscale(void);
bool iostools_accessibility_mono_audio(void);
bool iostools_accessibility_closed_captions(void);
bool iostools_accessibility_differentiate_without_color(void);
bool iostools_accessibility_prefer_cross_fade(void);
double iostools_accessibility_font_scale(void);
char *iostools_accessibility_content_size(void);
bool iostools_accessibility_dark_mode(void);
void iostools_accessibility_announce(const char *text);
void iostools_accessibility_start_monitoring(void);
void iostools_accessibility_stop_monitoring(void);

void iostools_game_center_authenticate(int requestId);
bool iostools_game_center_is_authenticated(void);
bool iostools_game_center_is_underage(void);
char *iostools_game_center_player_name(void);
char *iostools_game_center_player_alias(void);
char *iostools_game_center_player_id(void);
char *iostools_game_center_team_player_id(void);
void iostools_game_center_submit_score(int requestId, const char *leaderboard, double score, double context);
void iostools_game_center_report_achievement(int requestId, const char *identifier, double percent, bool banner);
void iostools_game_center_reset_achievements(int requestId);
void iostools_game_center_show(int view, const char *leaderboard);
void iostools_game_center_set_access_point(bool visible, int location);

#ifdef __cplusplus
}
#endif

#endif
