#import "IOSToolsInternal.h"
#import <StoreKit/StoreKit.h>
#import <UserNotifications/UserNotifications.h>

static NSString *iostools_info(NSString *key)
{
	id value = [[NSBundle mainBundle] objectForInfoDictionaryKey:key];
	return [value isKindOfClass:[NSString class]] ? value : @"";
}

char *iostools_app_bundle_id(void)
{
	return iostools_copy([NSBundle mainBundle].bundleIdentifier ?: @"");
}

char *iostools_app_version(void)
{
	return iostools_copy(iostools_info(@"CFBundleShortVersionString"));
}

char *iostools_app_build(void)
{
	return iostools_copy(iostools_info(@"CFBundleVersion"));
}

char *iostools_app_display_name(void)
{
	NSString *name = iostools_info(@"CFBundleDisplayName");

	if (name.length == 0)
		name = iostools_info(@"CFBundleName");

	return iostools_copy(name);
}

int iostools_app_state(void)
{
	return (int)[UIApplication sharedApplication].applicationState;
}

bool iostools_app_open_url(const char *url)
{
	NSURL *target = [NSURL URLWithString:iostools_ns(url)];

	if (target == nil)
		return false;

	UIApplication *application = [UIApplication sharedApplication];

	if (![application canOpenURL:target])
		return false;

	[application openURL:target options:@{} completionHandler:nil];
	return true;
}

bool iostools_app_can_open_url(const char *url)
{
	NSURL *target = [NSURL URLWithString:iostools_ns(url)];
	return target != nil && [[UIApplication sharedApplication] canOpenURL:target];
}

bool iostools_app_open_settings(void)
{
	NSURL *target = [NSURL URLWithString:UIApplicationOpenSettingsURLString];

	if (target == nil)
		return false;

	[[UIApplication sharedApplication] openURL:target options:@{} completionHandler:nil];
	return true;
}

void iostools_app_request_review(void)
{
	iostools_main(^{
		if (@available(iOS 14.0, *))
		{
			UIWindowScene *scene = iostools_key_window().windowScene;

			if (scene != nil)
			{
				[SKStoreReviewController requestReviewInScene:scene];
				return;
			}
		}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
		[SKStoreReviewController requestReview];
#pragma clang diagnostic pop
	});
}

void iostools_app_set_badge(int count)
{
	NSInteger value = count < 0 ? 0 : count;

	iostools_main(^{
		if (@available(iOS 16.0, *))
		{
			[[UNUserNotificationCenter currentNotificationCenter] setBadgeCount:value withCompletionHandler:nil];
			return;
		}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
		[UIApplication sharedApplication].applicationIconBadgeNumber = value;
#pragma clang diagnostic pop
	});
}

int iostools_app_get_badge(void)
{
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
	return (int)[UIApplication sharedApplication].applicationIconBadgeNumber;
#pragma clang diagnostic pop
}

bool iostools_app_supports_alternate_icons(void)
{
	return [UIApplication sharedApplication].supportsAlternateIcons;
}

char *iostools_app_alternate_icon(void)
{
	return iostools_copy([UIApplication sharedApplication].alternateIconName ?: @"");
}

void iostools_app_set_alternate_icon(int requestId, const char *name)
{
	NSString *icon = iostools_ns(name);

	iostools_main(^{
		UIApplication *application = [UIApplication sharedApplication];

		if (!application.supportsAlternateIcons)
		{
			iostools_emit(@"alternate_icon", @{@"id": @(requestId), @"success": @NO, @"error": @"Alternate icons are not supported"});
			return;
		}

		[application setAlternateIconName:(icon.length == 0 ? nil : icon) completionHandler:^(NSError *error) {
			iostools_emit(@"alternate_icon", @{@"id": @(requestId), @"success": @(error == nil), @"error": error == nil ? @"" : (error.localizedDescription ?: @"")});
		}];
	});
}

bool iostools_app_is_testflight(void)
{
	NSURL *receipt = [NSBundle mainBundle].appStoreReceiptURL;
	return receipt != nil && [receipt.lastPathComponent isEqualToString:@"sandboxReceipt"];
}

bool iostools_app_open_app_store(const char *appId)
{
	NSString *identifier = iostools_ns(appId);

	if (identifier.length == 0)
		return false;

	return iostools_app_open_url([[NSString stringWithFormat:@"itms-apps://apps.apple.com/app/id%@", identifier] UTF8String]);
}

static NSMutableDictionary<NSNumber *, NSNumber *> *iostools_background_tasks = nil;
static int iostools_next_background_task = 1;

int iostools_app_begin_background_task(const char *name)
{
	__block int result = 0;

	void (^work)(void) = ^{
		if (iostools_background_tasks == nil)
			iostools_background_tasks = [NSMutableDictionary dictionary];

		int taskId = iostools_next_background_task++;
		NSNumber *key = @(taskId);
		NSString *taskName = name ? iostools_ns(name) : @"iostools";

		UIBackgroundTaskIdentifier identifier = [[UIApplication sharedApplication] beginBackgroundTaskWithName:taskName expirationHandler:^{
			NSNumber *stored = iostools_background_tasks[key];

			if (stored != nil)
			{
				[[UIApplication sharedApplication] endBackgroundTask:(UIBackgroundTaskIdentifier)[stored unsignedIntegerValue]];
				[iostools_background_tasks removeObjectForKey:key];
				iostools_emit(@"background_task_expired", @{ @"task": key });
			}
		}];

		if (identifier == UIBackgroundTaskInvalid)
			return;

		iostools_background_tasks[key] = @((NSUInteger)identifier);
		result = taskId;
	};

	if ([NSThread isMainThread])
		work();
	else
		dispatch_sync(dispatch_get_main_queue(), work);

	return result;
}

void iostools_app_end_background_task(int taskId)
{
	iostools_main(^{
		NSNumber *key = @(taskId);
		NSNumber *stored = iostools_background_tasks[key];

		if (stored == nil)
			return;

		[[UIApplication sharedApplication] endBackgroundTask:(UIBackgroundTaskIdentifier)[stored unsignedIntegerValue]];
		[iostools_background_tasks removeObjectForKey:key];
	});
}

double iostools_app_background_time_remaining(void)
{
	NSTimeInterval remaining = [UIApplication sharedApplication].backgroundTimeRemaining;
	return remaining > 1e8 ? -1 : remaining;
}
