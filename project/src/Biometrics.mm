#import "IOSToolsInternal.h"
#import <LocalAuthentication/LocalAuthentication.h>

enum
{
	IOSTOOLS_BIOMETRY_NONE = 0,
	IOSTOOLS_BIOMETRY_TOUCH_ID = 1,
	IOSTOOLS_BIOMETRY_FACE_ID = 2,
	IOSTOOLS_BIOMETRY_OPTIC_ID = 3
};

int iostools_biometrics_type(void)
{
	LAContext *context = [[LAContext alloc] init];

	if (![context canEvaluatePolicy:LAPolicyDeviceOwnerAuthenticationWithBiometrics error:nil])
		return IOSTOOLS_BIOMETRY_NONE;

	if (@available(iOS 11.0, *))
	{
		switch (context.biometryType)
		{
			case LABiometryTypeTouchID:
				return IOSTOOLS_BIOMETRY_TOUCH_ID;
			case LABiometryTypeFaceID:
				return IOSTOOLS_BIOMETRY_FACE_ID;
			default:
				if (context.biometryType == (LABiometryType)4)
					return IOSTOOLS_BIOMETRY_OPTIC_ID;
				return IOSTOOLS_BIOMETRY_NONE;
		}
	}

	return IOSTOOLS_BIOMETRY_TOUCH_ID;
}

bool iostools_biometrics_available(void)
{
	return [[[LAContext alloc] init] canEvaluatePolicy:LAPolicyDeviceOwnerAuthenticationWithBiometrics error:nil];
}

bool iostools_biometrics_device_secure(void)
{
	return [[[LAContext alloc] init] canEvaluatePolicy:LAPolicyDeviceOwnerAuthentication error:nil];
}

static NSString *iostools_biometrics_error(NSError *error)
{
	if (error == nil)
		return @"";

	switch (error.code)
	{
		case LAErrorUserCancel:
			return @"cancelled";
		case LAErrorAppCancel:
		case LAErrorSystemCancel:
			return @"system_cancelled";
		case LAErrorUserFallback:
			return @"fallback";
		case LAErrorAuthenticationFailed:
			return @"failed";
		case LAErrorPasscodeNotSet:
			return @"passcode_not_set";
		default:
			break;
	}

	if (@available(iOS 11.0, *))
	{
		if (error.code == LAErrorBiometryNotAvailable)
			return @"not_available";
		if (error.code == LAErrorBiometryNotEnrolled)
			return @"not_enrolled";
		if (error.code == LAErrorBiometryLockout)
			return @"lockout";
	}

	return @"error";
}

void iostools_biometrics_authenticate(int requestId, const char *reason, const char *fallbackTitle, bool allowPasscode)
{
	NSString *message = iostools_ns(reason);
	NSString *fallback = iostools_ns(fallbackTitle);

	if (message.length == 0)
		message = @"Authenticate to continue";

	LAContext *context = [[LAContext alloc] init];
	context.localizedFallbackTitle = allowPasscode ? (fallback.length > 0 ? fallback : nil) : @"";

	LAPolicy policy = allowPasscode ? LAPolicyDeviceOwnerAuthentication : LAPolicyDeviceOwnerAuthenticationWithBiometrics;
	NSError *checkError = nil;

	if (![context canEvaluatePolicy:policy error:&checkError])
	{
		iostools_emit(@"biometrics", @{
			@"id": @(requestId),
			@"success": @NO,
			@"error": iostools_biometrics_error(checkError),
			@"message": checkError.localizedDescription ?: @""
		});
		return;
	}

	[context evaluatePolicy:policy localizedReason:message reply:^(BOOL success, NSError *error) {
		iostools_emit(@"biometrics", @{
			@"id": @(requestId),
			@"success": @(success),
			@"error": success ? @"" : iostools_biometrics_error(error),
			@"message": error.localizedDescription ?: @""
		});
	}];
}
