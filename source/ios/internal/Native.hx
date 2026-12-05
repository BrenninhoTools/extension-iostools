package ios.internal;

#if ios
import cpp.Callable;
import cpp.Char;
import cpp.ConstCharStar;
import cpp.RawPointer;

@:buildXml('<include name="${haxelib:extension-iostools}/project/Build.xml" />')
@:include("IOSTools.hpp")
@:unreflective
extern class Native
{
	@:native("iostools::take") static function take(ptr:RawPointer<Char>):String;
	@:native("iostools::setEventCallback") static function setEventCallback(callback:Callable<ConstCharStar->Void>):Void;

	@:native("iostools_device_name") static function deviceName():RawPointer<Char>;
	@:native("iostools_device_model") static function deviceModel():RawPointer<Char>;
	@:native("iostools_device_localized_model") static function deviceLocalizedModel():RawPointer<Char>;
	@:native("iostools_device_machine") static function deviceMachine():RawPointer<Char>;
	@:native("iostools_device_system_name") static function deviceSystemName():RawPointer<Char>;
	@:native("iostools_device_system_version") static function deviceSystemVersion():RawPointer<Char>;
	@:native("iostools_device_identifier_for_vendor") static function deviceIdentifierForVendor():RawPointer<Char>;
	@:native("iostools_device_language") static function deviceLanguage():RawPointer<Char>;
	@:native("iostools_device_locale") static function deviceLocale():RawPointer<Char>;
	@:native("iostools_device_region") static function deviceRegion():RawPointer<Char>;
	@:native("iostools_device_timezone") static function deviceTimezone():RawPointer<Char>;
	@:native("iostools_device_idiom") static function deviceIdiom():Int;
	@:native("iostools_device_orientation") static function deviceOrientation():Int;
	@:native("iostools_device_battery_level") static function deviceBatteryLevel():Float;
	@:native("iostools_device_battery_state") static function deviceBatteryState():Int;
	@:native("iostools_device_low_power_mode") static function deviceLowPowerMode():Bool;
	@:native("iostools_device_thermal_state") static function deviceThermalState():Int;
	@:native("iostools_device_physical_memory") static function devicePhysicalMemory():Float;
	@:native("iostools_device_processor_count") static function deviceProcessorCount():Int;
	@:native("iostools_device_active_processor_count") static function deviceActiveProcessorCount():Int;
	@:native("iostools_device_system_uptime") static function deviceSystemUptime():Float;
	@:native("iostools_device_is_simulator") static function deviceIsSimulator():Bool;
	@:native("iostools_device_is_ios_app_on_mac") static function deviceIsIOSAppOnMac():Bool;
	@:native("iostools_device_is_version_at_least") static function deviceIsVersionAtLeast(major:Int, minor:Int, patch:Int):Bool;
	@:native("iostools_device_start_monitoring") static function deviceStartMonitoring():Void;
	@:native("iostools_device_stop_monitoring") static function deviceStopMonitoring():Void;

	@:native("iostools_app_bundle_id") static function appBundleId():RawPointer<Char>;
	@:native("iostools_app_version") static function appVersion():RawPointer<Char>;
	@:native("iostools_app_build") static function appBuild():RawPointer<Char>;
	@:native("iostools_app_display_name") static function appDisplayName():RawPointer<Char>;
	@:native("iostools_app_state") static function appState():Int;
	@:native("iostools_app_open_url") static function appOpenURL(url:ConstCharStar):Bool;
	@:native("iostools_app_can_open_url") static function appCanOpenURL(url:ConstCharStar):Bool;
	@:native("iostools_app_open_settings") static function appOpenSettings():Bool;
	@:native("iostools_app_request_review") static function appRequestReview():Void;
	@:native("iostools_app_set_badge") static function appSetBadge(count:Int):Void;
	@:native("iostools_app_get_badge") static function appGetBadge():Int;
	@:native("iostools_app_supports_alternate_icons") static function appSupportsAlternateIcons():Bool;
	@:native("iostools_app_alternate_icon") static function appAlternateIcon():RawPointer<Char>;
	@:native("iostools_app_set_alternate_icon") static function appSetAlternateIcon(requestId:Int, name:ConstCharStar):Void;
	@:native("iostools_app_is_testflight") static function appIsTestFlight():Bool;
	@:native("iostools_app_open_app_store") static function appOpenAppStore(appId:ConstCharStar):Bool;
	@:native("iostools_app_begin_background_task") static function appBeginBackgroundTask(name:ConstCharStar):Int;
	@:native("iostools_app_end_background_task") static function appEndBackgroundTask(taskId:Int):Void;
	@:native("iostools_app_background_time_remaining") static function appBackgroundTimeRemaining():Float;

	@:native("iostools_keyboard_start_monitoring") static function keyboardStartMonitoring():Void;
	@:native("iostools_keyboard_stop_monitoring") static function keyboardStopMonitoring():Void;
	@:native("iostools_keyboard_is_visible") static function keyboardIsVisible():Bool;
	@:native("iostools_keyboard_height_value") static function keyboardHeight():Float;
	@:native("iostools_keyboard_dismiss") static function keyboardDismiss():Void;

	@:native("iostools_paths_documents") static function pathsDocuments():RawPointer<Char>;
	@:native("iostools_paths_library") static function pathsLibrary():RawPointer<Char>;
	@:native("iostools_paths_caches") static function pathsCaches():RawPointer<Char>;
	@:native("iostools_paths_application_support") static function pathsApplicationSupport():RawPointer<Char>;
	@:native("iostools_paths_temporary") static function pathsTemporary():RawPointer<Char>;
	@:native("iostools_paths_bundle") static function pathsBundle():RawPointer<Char>;
	@:native("iostools_paths_free_space") static function pathsFreeSpace():Float;
	@:native("iostools_paths_total_space") static function pathsTotalSpace():Float;
	@:native("iostools_paths_exclude_from_backup") static function pathsExcludeFromBackup(path:ConstCharStar, exclude:Bool):Bool;

	@:native("iostools_screen_get_brightness") static function screenGetBrightness():Float;
	@:native("iostools_screen_set_brightness") static function screenSetBrightness(value:Float):Void;
	@:native("iostools_screen_get_keep_awake") static function screenGetKeepAwake():Bool;
	@:native("iostools_screen_set_keep_awake") static function screenSetKeepAwake(value:Bool):Void;
	@:native("iostools_screen_scale") static function screenScale():Float;
	@:native("iostools_screen_native_scale") static function screenNativeScale():Float;
	@:native("iostools_screen_width") static function screenWidth():Float;
	@:native("iostools_screen_height") static function screenHeight():Float;
	@:native("iostools_screen_native_width") static function screenNativeWidth():Float;
	@:native("iostools_screen_native_height") static function screenNativeHeight():Float;
	@:native("iostools_screen_safe_area_top") static function screenSafeAreaTop():Float;
	@:native("iostools_screen_safe_area_left") static function screenSafeAreaLeft():Float;
	@:native("iostools_screen_safe_area_bottom") static function screenSafeAreaBottom():Float;
	@:native("iostools_screen_safe_area_right") static function screenSafeAreaRight():Float;
	@:native("iostools_screen_max_fps") static function screenMaxFPS():Int;
	@:native("iostools_screen_is_captured") static function screenIsCaptured():Bool;
	@:native("iostools_screen_start_monitoring") static function screenStartMonitoring():Void;
	@:native("iostools_screen_stop_monitoring") static function screenStopMonitoring():Void;

	@:native("iostools_haptic_supported") static function hapticSupported():Bool;
	@:native("iostools_haptic_impact") static function hapticImpact(style:Int, intensity:Float):Void;
	@:native("iostools_haptic_notification") static function hapticNotification(type:Int):Void;
	@:native("iostools_haptic_selection") static function hapticSelection():Void;
	@:native("iostools_haptic_vibrate") static function hapticVibrate():Void;
	@:native("iostools_haptic_advanced_supported") static function hapticAdvancedSupported():Bool;
	@:native("iostools_haptic_transient") static function hapticTransient(intensity:Float, sharpness:Float):Bool;
	@:native("iostools_haptic_continuous") static function hapticContinuous(intensity:Float, sharpness:Float, duration:Float):Bool;
	@:native("iostools_haptic_pattern") static function hapticPattern(json:ConstCharStar):Bool;
	@:native("iostools_haptic_stop") static function hapticStop():Void;

	@:native("iostools_alert_show") static function alertShow(requestId:Int, title:ConstCharStar, message:ConstCharStar, buttons:ConstCharStar, style:Int, cancelIndex:Int, destructiveIndex:Int):Void;
	@:native("iostools_alert_prompt") static function alertPrompt(requestId:Int, title:ConstCharStar, message:ConstCharStar, placeholder:ConstCharStar, text:ConstCharStar, confirm:ConstCharStar, cancel:ConstCharStar, secure:Bool):Void;
	@:native("iostools_toast_show") static function toastShow(message:ConstCharStar, duration:Float):Void;

	@:native("iostools_clipboard_set_text") static function clipboardSetText(text:ConstCharStar):Void;
	@:native("iostools_clipboard_get_text") static function clipboardGetText():RawPointer<Char>;
	@:native("iostools_clipboard_has_text") static function clipboardHasText():Bool;
	@:native("iostools_clipboard_clear") static function clipboardClear():Void;

	@:native("iostools_share") static function share(requestId:Int, text:ConstCharStar, url:ConstCharStar, files:ConstCharStar):Void;

	@:native("iostools_documents_pick") static function documentsPick(requestId:Int, types:ConstCharStar, multiple:Bool, destination:ConstCharStar):Void;
	@:native("iostools_documents_export") static function documentsExport(requestId:Int, files:ConstCharStar):Void;
	@:native("iostools_documents_inbox") static function documentsInbox():RawPointer<Char>;

	@:native("iostools_permission_status") static function permissionStatus(type:Int):Int;
	@:native("iostools_permission_request") static function permissionRequest(requestId:Int, type:Int):Void;

	@:native("iostools_notifications_schedule") static function notificationsSchedule(identifier:ConstCharStar, title:ConstCharStar, body:ConstCharStar, seconds:Float, repeats:Bool, badge:Int, sound:Bool):Void;
	@:native("iostools_notifications_cancel") static function notificationsCancel(identifier:ConstCharStar):Void;
	@:native("iostools_notifications_cancel_all") static function notificationsCancelAll():Void;
	@:native("iostools_notifications_clear_delivered") static function notificationsClearDelivered():Void;
	@:native("iostools_notifications_set_foreground_presentation") static function notificationsSetForegroundPresentation(enabled:Bool):Void;

	@:native("iostools_network_start") static function networkStart():Void;
	@:native("iostools_network_stop") static function networkStop():Void;
	@:native("iostools_network_is_connected") static function networkIsConnected():Bool;
	@:native("iostools_network_type") static function networkType():Int;
	@:native("iostools_network_is_expensive") static function networkIsExpensive():Bool;
	@:native("iostools_network_is_constrained") static function networkIsConstrained():Bool;

	@:native("iostools_audio_set_category") static function audioSetCategory(category:Int, mixWithOthers:Bool):Bool;
	@:native("iostools_audio_set_active") static function audioSetActive(active:Bool):Bool;
	@:native("iostools_audio_other_audio_playing") static function audioOtherAudioPlaying():Bool;
	@:native("iostools_audio_output_volume") static function audioOutputVolume():Float;
	@:native("iostools_audio_headphones_connected") static function audioHeadphonesConnected():Bool;
	@:native("iostools_audio_start_monitoring") static function audioStartMonitoring():Void;
	@:native("iostools_motion_available") static function motionAvailable(sensor:Int):Bool;
	@:native("iostools_motion_active") static function motionActive(sensor:Int):Bool;
	@:native("iostools_motion_start") static function motionStart(sensor:Int, interval:Float):Void;
	@:native("iostools_motion_stop") static function motionStop(sensor:Int):Void;
	@:native("iostools_motion_value") static function motionValue(sensor:Int, index:Int):Float;
	@:native("iostools_motion_set_shake_detection") static function motionSetShakeDetection(enabled:Bool, threshold:Float):Void;
	@:native("iostools_motion_stop_all") static function motionStopAll():Void;

	@:native("iostools_flashlight_available") static function flashlightAvailable():Bool;
	@:native("iostools_flashlight_is_on") static function flashlightIsOn():Bool;
	@:native("iostools_flashlight_level") static function flashlightLevel():Float;
	@:native("iostools_flashlight_set") static function flashlightSet(enabled:Bool, level:Float):Bool;

	@:native("iostools_speech_speak") static function speechSpeak(text:ConstCharStar, language:ConstCharStar, rate:Float, pitch:Float, volume:Float, interrupt:Bool):Void;
	@:native("iostools_speech_stop") static function speechStop(immediate:Bool):Void;
	@:native("iostools_speech_pause") static function speechPause():Void;
	@:native("iostools_speech_resume") static function speechResume():Void;
	@:native("iostools_speech_is_speaking") static function speechIsSpeaking():Bool;
	@:native("iostools_speech_is_paused") static function speechIsPaused():Bool;
	@:native("iostools_speech_languages") static function speechLanguages():RawPointer<Char>;

	@:native("iostools_biometrics_type") static function biometricsType():Int;
	@:native("iostools_biometrics_available") static function biometricsAvailable():Bool;
	@:native("iostools_biometrics_device_secure") static function biometricsDeviceSecure():Bool;
	@:native("iostools_biometrics_authenticate") static function biometricsAuthenticate(requestId:Int, reason:ConstCharStar, fallbackTitle:ConstCharStar, allowPasscode:Bool):Void;

	@:native("iostools_keychain_set") static function keychainSet(key:ConstCharStar, value:ConstCharStar, syncable:Bool):Bool;
	@:native("iostools_keychain_get") static function keychainGet(key:ConstCharStar):RawPointer<Char>;
	@:native("iostools_keychain_has") static function keychainHas(key:ConstCharStar):Bool;
	@:native("iostools_keychain_remove") static function keychainRemove(key:ConstCharStar):Bool;
	@:native("iostools_keychain_keys") static function keychainKeys():RawPointer<Char>;
	@:native("iostools_keychain_clear") static function keychainClear():Bool;

	@:native("iostools_gamepad_count") static function gamepadCount():Int;
	@:native("iostools_gamepad_list") static function gamepadList():RawPointer<Char>;
	@:native("iostools_gamepad_get") static function gamepadGet(index:Int):RawPointer<Char>;
	@:native("iostools_gamepad_start_monitoring") static function gamepadStartMonitoring():Void;
	@:native("iostools_gamepad_stop_monitoring") static function gamepadStopMonitoring():Void;
	@:native("iostools_gamepad_set_player_index") static function gamepadSetPlayerIndex(index:Int, player:Int):Bool;
	@:native("iostools_gamepad_set_light") static function gamepadSetLight(index:Int, red:Float, green:Float, blue:Float):Bool;
	@:native("iostools_gamepad_vibrate") static function gamepadVibrate(index:Int, intensity:Float, sharpness:Float, duration:Float):Bool;
	@:native("iostools_gamepad_stop_vibration") static function gamepadStopVibration(index:Int):Void;

	@:native("iostools_accessibility_voice_over") static function accessibilityVoiceOver():Bool;
	@:native("iostools_accessibility_switch_control") static function accessibilitySwitchControl():Bool;
	@:native("iostools_accessibility_reduce_motion") static function accessibilityReduceMotion():Bool;
	@:native("iostools_accessibility_reduce_transparency") static function accessibilityReduceTransparency():Bool;
	@:native("iostools_accessibility_bold_text") static function accessibilityBoldText():Bool;
	@:native("iostools_accessibility_darker_colors") static function accessibilityDarkerColors():Bool;
	@:native("iostools_accessibility_invert_colors") static function accessibilityInvertColors():Bool;
	@:native("iostools_accessibility_grayscale") static function accessibilityGrayscale():Bool;
	@:native("iostools_accessibility_mono_audio") static function accessibilityMonoAudio():Bool;
	@:native("iostools_accessibility_closed_captions") static function accessibilityClosedCaptions():Bool;
	@:native("iostools_accessibility_differentiate_without_color") static function accessibilityDifferentiateWithoutColor():Bool;
	@:native("iostools_accessibility_prefer_cross_fade") static function accessibilityPreferCrossFade():Bool;
	@:native("iostools_accessibility_font_scale") static function accessibilityFontScale():Float;
	@:native("iostools_accessibility_content_size") static function accessibilityContentSize():RawPointer<Char>;
	@:native("iostools_accessibility_dark_mode") static function accessibilityDarkMode():Bool;
	@:native("iostools_accessibility_announce") static function accessibilityAnnounce(text:ConstCharStar):Void;
	@:native("iostools_accessibility_start_monitoring") static function accessibilityStartMonitoring():Void;
	@:native("iostools_accessibility_stop_monitoring") static function accessibilityStopMonitoring():Void;

	@:native("iostools_game_center_authenticate") static function gameCenterAuthenticate(requestId:Int):Void;
	@:native("iostools_game_center_is_authenticated") static function gameCenterIsAuthenticated():Bool;
	@:native("iostools_game_center_is_underage") static function gameCenterIsUnderage():Bool;
	@:native("iostools_game_center_player_name") static function gameCenterPlayerName():RawPointer<Char>;
	@:native("iostools_game_center_player_alias") static function gameCenterPlayerAlias():RawPointer<Char>;
	@:native("iostools_game_center_player_id") static function gameCenterPlayerId():RawPointer<Char>;
	@:native("iostools_game_center_team_player_id") static function gameCenterTeamPlayerId():RawPointer<Char>;
	@:native("iostools_game_center_submit_score") static function gameCenterSubmitScore(requestId:Int, leaderboard:ConstCharStar, score:Float, context:Float):Void;
	@:native("iostools_game_center_report_achievement") static function gameCenterReportAchievement(requestId:Int, identifier:ConstCharStar, percent:Float, banner:Bool):Void;
	@:native("iostools_game_center_reset_achievements") static function gameCenterResetAchievements(requestId:Int):Void;
	@:native("iostools_game_center_show") static function gameCenterShow(view:Int, leaderboard:ConstCharStar):Void;
	@:native("iostools_game_center_set_access_point") static function gameCenterSetAccessPoint(visible:Bool, location:Int):Void;
}
#end
