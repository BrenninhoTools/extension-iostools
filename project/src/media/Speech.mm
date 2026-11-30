#import "IOSToolsInternal.h"
#import <AVFoundation/AVFoundation.h>

@interface IOSToolsSpeechDelegate : NSObject <AVSpeechSynthesizerDelegate>
@end

@implementation IOSToolsSpeechDelegate

- (void)speechSynthesizer:(AVSpeechSynthesizer *)synthesizer didStartSpeechUtterance:(AVSpeechUtterance *)utterance
{
	iostools_emit(@"speech_start", @{@"text": utterance.speechString ?: @""});
}

- (void)speechSynthesizer:(AVSpeechSynthesizer *)synthesizer didFinishSpeechUtterance:(AVSpeechUtterance *)utterance
{
	iostools_emit(@"speech_finish", @{@"text": utterance.speechString ?: @"", @"cancelled": @NO});
}

- (void)speechSynthesizer:(AVSpeechSynthesizer *)synthesizer didCancelSpeechUtterance:(AVSpeechUtterance *)utterance
{
	iostools_emit(@"speech_finish", @{@"text": utterance.speechString ?: @"", @"cancelled": @YES});
}

@end

static AVSpeechSynthesizer *iostools_synthesizer = nil;
static IOSToolsSpeechDelegate *iostools_speech_delegate = nil;

static AVSpeechSynthesizer *iostools_speech(void)
{
	if (iostools_synthesizer == nil)
	{
		iostools_synthesizer = [[AVSpeechSynthesizer alloc] init];
		iostools_speech_delegate = [[IOSToolsSpeechDelegate alloc] init];
		iostools_synthesizer.delegate = iostools_speech_delegate;
	}

	return iostools_synthesizer;
}

void iostools_speech_speak(const char *text, const char *language, double rate, double pitch, double volume, bool interrupt)
{
	NSString *value = iostools_ns(text);
	NSString *voiceLanguage = iostools_ns(language);

	iostools_main(^{
		AVSpeechSynthesizer *synthesizer = iostools_speech();

		if (interrupt && synthesizer.isSpeaking)
			[synthesizer stopSpeakingAtBoundary:AVSpeechBoundaryImmediate];

		AVSpeechUtterance *utterance = [AVSpeechUtterance speechUtteranceWithString:value];
		AVSpeechSynthesisVoice *voice = voiceLanguage.length > 0 ? [AVSpeechSynthesisVoice voiceWithLanguage:voiceLanguage] : nil;

		if (voice != nil)
			utterance.voice = voice;

		float minimum = AVSpeechUtteranceMinimumSpeechRate;
		float maximum = AVSpeechUtteranceMaximumSpeechRate;
		float normal = AVSpeechUtteranceDefaultSpeechRate;
		float scaled = rate <= 1.0 ? minimum + (normal - minimum) * (float)fmax(rate, 0.0) : normal + (maximum - normal) * (float)fmin(rate - 1.0, 1.0);

		utterance.rate = scaled;
		utterance.pitchMultiplier = (float)fmin(fmax(pitch, 0.5), 2.0);
		utterance.volume = (float)fmin(fmax(volume, 0.0), 1.0);

		[synthesizer speakUtterance:utterance];
	});
}

void iostools_speech_stop(bool immediate)
{
	iostools_main(^{
		[iostools_speech() stopSpeakingAtBoundary:immediate ? AVSpeechBoundaryImmediate : AVSpeechBoundaryWord];
	});
}

void iostools_speech_pause(void)
{
	iostools_main(^{
		[iostools_speech() pauseSpeakingAtBoundary:AVSpeechBoundaryWord];
	});
}

void iostools_speech_resume(void)
{
	iostools_main(^{
		[iostools_speech() continueSpeaking];
	});
}

bool iostools_speech_is_speaking(void)
{
	return iostools_synthesizer != nil && iostools_synthesizer.isSpeaking;
}

bool iostools_speech_is_paused(void)
{
	return iostools_synthesizer != nil && iostools_synthesizer.isPaused;
}

char *iostools_speech_languages(void)
{
	NSMutableOrderedSet<NSString *> *languages = [NSMutableOrderedSet orderedSet];

	for (AVSpeechSynthesisVoice *voice in [AVSpeechSynthesisVoice speechVoices])
		[languages addObject:voice.language];

	NSData *json = [NSJSONSerialization dataWithJSONObject:languages.array options:0 error:nil];

	if (json == nil)
		return iostools_copy(@"[]");

	return iostools_copy([[NSString alloc] initWithData:json encoding:NSUTF8StringEncoding]);
}
