#import "IOSToolsInternal.h"

@interface IOSToolsAccessibilityObserver : NSObject
@end

@implementation IOSToolsAccessibilityObserver

- (instancetype)init
{
	self = [super init];

	if (self)
	{
		NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
		NSArray<NSNotificationName> *names = @[
			UIAccessibilityVoiceOverStatusDidChangeNotification,
			UIAccessibilityReduceMotionStatusDidChangeNotification,
			UIAccessibilityReduceTransparencyStatusDidChangeNotification,
			UIAccessibilityBoldTextStatusDidChangeNotification,
			UIAccessibilityDarkerSystemColorsStatusDidChangeNotification,
			UIAccessibilityInvertColorsStatusDidChangeNotification,
			UIAccessibilityGrayscaleStatusDidChangeNotification,
			UIAccessibilityMonoAudioStatusDidChangeNotification,
			UIAccessibilityClosedCaptioningStatusDidChangeNotification,
			UIContentSizeCategoryDidChangeNotification
		];

		for (NSNotificationName name in names)
			[center addObserver:self selector:@selector(changed:) name:name object:nil];
	}

	return self;
}

- (void)dealloc
{
	[[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)changed:(NSNotification *)notification
{
	iostools_emit(@"accessibility", @{@"name": notification.name ?: @""});
}

@end

static IOSToolsAccessibilityObserver *iostools_accessibility_observer = nil;

bool iostools_accessibility_voice_over(void)
{
	return UIAccessibilityIsVoiceOverRunning();
}

bool iostools_accessibility_switch_control(void)
{
	return UIAccessibilityIsSwitchControlRunning();
}

bool iostools_accessibility_reduce_motion(void)
{
	return UIAccessibilityIsReduceMotionEnabled();
}

bool iostools_accessibility_reduce_transparency(void)
{
	return UIAccessibilityIsReduceTransparencyEnabled();
}

bool iostools_accessibility_bold_text(void)
{
	return UIAccessibilityIsBoldTextEnabled();
}

bool iostools_accessibility_darker_colors(void)
{
	return UIAccessibilityDarkerSystemColorsEnabled();
}

bool iostools_accessibility_invert_colors(void)
{
	return UIAccessibilityIsInvertColorsEnabled();
}

bool iostools_accessibility_grayscale(void)
{
	return UIAccessibilityIsGrayscaleEnabled();
}

bool iostools_accessibility_mono_audio(void)
{
	return UIAccessibilityIsMonoAudioEnabled();
}

bool iostools_accessibility_closed_captions(void)
{
	return UIAccessibilityIsClosedCaptioningEnabled();
}

bool iostools_accessibility_differentiate_without_color(void)
{
	if (@available(iOS 13.0, *))
		return UIAccessibilityShouldDifferentiateWithoutColor();

	return false;
}

bool iostools_accessibility_prefer_cross_fade(void)
{
	if (@available(iOS 14.0, *))
		return UIAccessibilityPrefersCrossFadeTransitions();

	return false;
}

double iostools_accessibility_font_scale(void)
{
	return [[UIFontMetrics defaultMetrics] scaledValueForValue:1.0];
}

char *iostools_accessibility_content_size(void)
{
	return iostools_copy([UIApplication sharedApplication].preferredContentSizeCategory);
}

bool iostools_accessibility_dark_mode(void)
{
	if (@available(iOS 13.0, *))
		return [UITraitCollection currentTraitCollection].userInterfaceStyle == UIUserInterfaceStyleDark;

	return false;
}

void iostools_accessibility_announce(const char *text)
{
	NSString *message = iostools_ns(text);

	iostools_main(^{
		UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, message);
	});
}

void iostools_accessibility_start_monitoring(void)
{
	iostools_main(^{
		if (iostools_accessibility_observer == nil)
			iostools_accessibility_observer = [[IOSToolsAccessibilityObserver alloc] init];
	});
}

void iostools_accessibility_stop_monitoring(void)
{
	iostools_main(^{
		iostools_accessibility_observer = nil;
	});
}
