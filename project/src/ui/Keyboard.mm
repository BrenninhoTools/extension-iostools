#import "IOSToolsInternal.h"

static id iostools_keyboard_show_observer = nil;
static id iostools_keyboard_hide_observer = nil;
static bool iostools_keyboard_visible = false;
static double iostools_keyboard_height = 0;

static void iostools_keyboard_update(NSNotification *notification, bool visible)
{
	double height = 0;

	if (visible)
	{
		NSValue *frameValue = notification.userInfo[UIKeyboardFrameEndUserInfoKey];
		CGRect frame = frameValue ? [frameValue CGRectValue] : CGRectZero;
		height = frame.size.height * [UIScreen mainScreen].scale;
	}

	if (visible == iostools_keyboard_visible && height == iostools_keyboard_height)
		return;

	iostools_keyboard_visible = visible;
	iostools_keyboard_height = height;

	iostools_emit(@"keyboard", @{
		@"visible": @(visible),
		@"height": @(height)
	});
}

void iostools_keyboard_start_monitoring(void)
{
	iostools_main(^{
		if (iostools_keyboard_show_observer != nil)
			return;

		NSNotificationCenter *center = [NSNotificationCenter defaultCenter];

		iostools_keyboard_show_observer = [center addObserverForName:UIKeyboardWillChangeFrameNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *notification) {
			NSValue *frameValue = notification.userInfo[UIKeyboardFrameEndUserInfoKey];
			CGRect frame = frameValue ? [frameValue CGRectValue] : CGRectZero;
			CGRect screen = [UIScreen mainScreen].bounds;
			iostools_keyboard_update(notification, frame.origin.y < screen.size.height && frame.size.height > 0);
		}];

		iostools_keyboard_hide_observer = [center addObserverForName:UIKeyboardWillHideNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *notification) {
			iostools_keyboard_update(notification, false);
		}];
	});
}

void iostools_keyboard_stop_monitoring(void)
{
	iostools_main(^{
		NSNotificationCenter *center = [NSNotificationCenter defaultCenter];

		if (iostools_keyboard_show_observer != nil)
		{
			[center removeObserver:iostools_keyboard_show_observer];
			iostools_keyboard_show_observer = nil;
		}

		if (iostools_keyboard_hide_observer != nil)
		{
			[center removeObserver:iostools_keyboard_hide_observer];
			iostools_keyboard_hide_observer = nil;
		}
	});
}

bool iostools_keyboard_is_visible(void)
{
	return iostools_keyboard_visible;
}

double iostools_keyboard_height_value(void)
{
	return iostools_keyboard_height;
}

void iostools_keyboard_dismiss(void)
{
	iostools_main(^{
		[iostools_key_window() endEditing:YES];
	});
}
