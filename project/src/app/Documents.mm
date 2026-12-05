#import "IOSToolsInternal.h"
#import <MobileCoreServices/MobileCoreServices.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

@interface IOSToolsDocumentDelegate : NSObject <UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate>
@property(nonatomic) int requestId;
@property(nonatomic) BOOL exporting;
@property(nonatomic, copy) NSString *destination;
@end

static NSMutableSet<IOSToolsDocumentDelegate *> *iostools_document_delegates = nil;

static NSString *iostools_unique_path(NSString *folder, NSString *name)
{
	NSFileManager *manager = [NSFileManager defaultManager];
	NSString *path = [folder stringByAppendingPathComponent:name];

	if (![manager fileExistsAtPath:path])
		return path;

	NSString *base = [name stringByDeletingPathExtension];
	NSString *extension = [name pathExtension];

	for (int i = 1; i < 10000; i++)
	{
		NSString *candidate = extension.length > 0 ? [NSString stringWithFormat:@"%@ (%d).%@", base, i, extension] : [NSString stringWithFormat:@"%@ (%d)", base, i];
		path = [folder stringByAppendingPathComponent:candidate];

		if (![manager fileExistsAtPath:path])
			return path;
	}

	return [folder stringByAppendingPathComponent:[[NSUUID UUID] UUIDString]];
}

static NSString *iostools_documents_folder(NSString *destination)
{
	NSString *folder = destination.length > 0 ? destination : [NSTemporaryDirectory() stringByAppendingPathComponent:@"iostools-picked"];
	[[NSFileManager defaultManager] createDirectoryAtPath:folder withIntermediateDirectories:YES attributes:nil error:nil];
	return folder;
}

static NSArray<NSString *> *iostools_document_types(NSArray<NSString *> *types)
{
	NSMutableArray<NSString *> *result = [NSMutableArray array];

	for (NSString *raw in types)
	{
		NSString *type = [raw stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];

		if (type.length == 0)
			continue;

		if ([type hasPrefix:@"."])
			type = [type substringFromIndex:1];

		if ([type rangeOfString:@"."].location != NSNotFound || [type rangeOfString:@"/"].location != NSNotFound)
		{
			if ([type rangeOfString:@"/"].location != NSNotFound)
			{
				CFStringRef uti = UTTypeCreatePreferredIdentifierForTag(kUTTagClassMIMEType, (__bridge CFStringRef)type, NULL);

				if (uti != NULL)
					[result addObject:(__bridge_transfer NSString *)uti];
			}
			else
				[result addObject:type];

			continue;
		}

		CFStringRef uti = UTTypeCreatePreferredIdentifierForTag(kUTTagClassFilenameExtension, (__bridge CFStringRef)type, NULL);

		if (uti != NULL)
		{
			NSString *identifier = (__bridge_transfer NSString *)uti;

			if (![identifier hasPrefix:@"dyn."])
				[result addObject:identifier];
			else if (![result containsObject:@"public.data"])
				[result addObject:@"public.data"];
		}
	}

	if (result.count == 0)
		[result addObject:@"public.item"];

	return result;
}

@implementation IOSToolsDocumentDelegate

- (void)finishWithURLs:(NSArray<NSURL *> *)urls cancelled:(BOOL)cancelled
{
	if (![iostools_document_delegates containsObject:self])
		return;

	NSMutableArray *files = [NSMutableArray array];
	NSString *error = @"";

	if (!self.exporting)
	{
		NSFileManager *manager = [NSFileManager defaultManager];
		NSString *folder = iostools_documents_folder(self.destination);

		for (NSURL *url in urls)
		{
			BOOL scoped = [url startAccessingSecurityScopedResource];
			NSString *name = url.lastPathComponent.length > 0 ? url.lastPathComponent : @"file";
			NSString *target = iostools_unique_path(folder, name);
			NSError *copyError = nil;

			if ([manager copyItemAtURL:url toURL:[NSURL fileURLWithPath:target] error:&copyError])
			{
				NSDictionary *attributes = [manager attributesOfItemAtPath:target error:nil];
				[files addObject:@{
					@"path": target,
					@"name": name,
					@"extension": [[name pathExtension] lowercaseString] ?: @"",
					@"size": attributes ? @([attributes fileSize]) : @(-1)
				}];
			}
			else if (copyError != nil)
				error = copyError.localizedDescription ?: @"Copy failed";

			if (scoped)
				[url stopAccessingSecurityScopedResource];
		}
	}
	else
	{
		for (NSURL *url in urls)
			[files addObject:@{@"path": url.path ?: @"", @"name": url.lastPathComponent ?: @"", @"extension": [[url pathExtension] lowercaseString] ?: @"", @"size": @(-1)}];
	}

	iostools_emit(self.exporting ? @"documentsExported" : @"documentsPicked", @{
		@"id": @(self.requestId),
		@"cancelled": @(cancelled),
		@"files": files,
		@"error": error
	});

	[iostools_document_delegates removeObject:self];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls
{
	[self finishWithURLs:urls cancelled:NO];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentAtURL:(NSURL *)url
{
	[self finishWithURLs:@[url] cancelled:NO];
}

- (void)documentPickerWasCancelled:(UIDocumentPickerViewController *)controller
{
	[self finishWithURLs:@[] cancelled:YES];
}

- (void)presentationControllerDidDismiss:(UIPresentationController *)presentationController
{
	[self finishWithURLs:@[] cancelled:YES];
}

@end

static void iostools_present_picker(UIDocumentPickerViewController *picker, IOSToolsDocumentDelegate *delegate)
{
	if (iostools_document_delegates == nil)
		iostools_document_delegates = [NSMutableSet set];

	[iostools_document_delegates addObject:delegate];
	picker.delegate = delegate;
	picker.modalPresentationStyle = UIModalPresentationFormSheet;

	if (@available(iOS 13.0, *))
		picker.presentationController.delegate = delegate;

	iostools_present(picker);
}

void iostools_documents_pick(int requestId, const char *types, bool multiple, const char *destination)
{
	NSArray<NSString *> *documentTypes = iostools_document_types(iostools_parse_list(types));
	NSString *target = iostools_ns(destination);

	iostools_main(^{
		UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc] initWithDocumentTypes:documentTypes inMode:UIDocumentPickerModeImport];

		if (@available(iOS 11.0, *))
			picker.allowsMultipleSelection = multiple;

		IOSToolsDocumentDelegate *delegate = [IOSToolsDocumentDelegate new];
		delegate.requestId = requestId;
		delegate.exporting = NO;
		delegate.destination = target;
		iostools_present_picker(picker, delegate);
	});
}

void iostools_documents_export(int requestId, const char *files)
{
	NSArray<NSString *> *paths = iostools_parse_list(files);

	iostools_main(^{
		NSMutableArray<NSURL *> *urls = [NSMutableArray array];

		for (NSString *path in paths)
		{
			if ([[NSFileManager defaultManager] fileExistsAtPath:path])
				[urls addObject:[NSURL fileURLWithPath:path]];
		}

		if (urls.count == 0)
		{
			iostools_emit(@"documentsExported", @{@"id": @(requestId), @"cancelled": @NO, @"files": @[], @"error": @"Nothing to export"});
			return;
		}

		UIDocumentPickerViewController *picker = nil;

		if (@available(iOS 11.0, *))
			picker = [[UIDocumentPickerViewController alloc] initWithURLs:urls inMode:UIDocumentPickerModeExportToService];
		else
			picker = [[UIDocumentPickerViewController alloc] initWithURL:urls.firstObject inMode:UIDocumentPickerModeExportToService];

		IOSToolsDocumentDelegate *delegate = [IOSToolsDocumentDelegate new];
		delegate.requestId = requestId;
		delegate.exporting = YES;
		iostools_present_picker(picker, delegate);
	});
}

char *iostools_documents_inbox(void)
{
	NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
	NSString *inbox = [documents stringByAppendingPathComponent:@"Inbox"];
	NSArray<NSString *> *entries = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:inbox error:nil] ?: @[];
	NSMutableArray<NSString *> *paths = [NSMutableArray array];

	for (NSString *entry in entries)
	{
		if (![entry hasPrefix:@"."])
			[paths addObject:[inbox stringByAppendingPathComponent:entry]];
	}

	NSData *json = [NSJSONSerialization dataWithJSONObject:paths options:0 error:nil];
	return iostools_copy(json ? [[NSString alloc] initWithData:json encoding:NSUTF8StringEncoding] : @"[]");
}

#pragma clang diagnostic pop
