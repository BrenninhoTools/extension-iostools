#import "IOSToolsInternal.h"
#import <Security/Security.h>

static NSString *iostools_keychain_service(void)
{
	NSString *bundle = [NSBundle mainBundle].bundleIdentifier;
	return [(bundle ?: @"iostools") stringByAppendingString:@".iostools"];
}

static NSMutableDictionary *iostools_keychain_query(NSString *key)
{
	NSMutableDictionary *query = [NSMutableDictionary dictionary];
	query[(__bridge id)kSecClass] = (__bridge id)kSecClassGenericPassword;
	query[(__bridge id)kSecAttrService] = iostools_keychain_service();

	if (key != nil)
		query[(__bridge id)kSecAttrAccount] = key;

	return query;
}

bool iostools_keychain_set(const char *key, const char *value, bool syncable)
{
	NSString *account = iostools_ns(key);

	if (account.length == 0)
		return false;

	NSData *data = [iostools_ns(value) dataUsingEncoding:NSUTF8StringEncoding];
	NSMutableDictionary *query = iostools_keychain_query(account);
	SecItemDelete((__bridge CFDictionaryRef)query);

	query[(__bridge id)kSecValueData] = data ?: [NSData data];
	query[(__bridge id)kSecAttrAccessible] = (__bridge id)kSecAttrAccessibleAfterFirstUnlock;

	if (syncable)
		query[(__bridge id)kSecAttrSynchronizable] = (__bridge id)kCFBooleanTrue;

	return SecItemAdd((__bridge CFDictionaryRef)query, NULL) == errSecSuccess;
}

char *iostools_keychain_get(const char *key)
{
	NSString *account = iostools_ns(key);

	if (account.length == 0)
		return NULL;

	NSMutableDictionary *query = iostools_keychain_query(account);
	query[(__bridge id)kSecReturnData] = (__bridge id)kCFBooleanTrue;
	query[(__bridge id)kSecMatchLimit] = (__bridge id)kSecMatchLimitOne;
	query[(__bridge id)kSecAttrSynchronizable] = (__bridge id)kSecAttrSynchronizableAny;

	CFTypeRef result = NULL;

	if (SecItemCopyMatching((__bridge CFDictionaryRef)query, &result) != errSecSuccess || result == NULL)
		return NULL;

	NSData *data = (__bridge_transfer NSData *)result;
	NSString *text = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
	return iostools_copy(text ?: @"");
}

bool iostools_keychain_has(const char *key)
{
	NSString *account = iostools_ns(key);

	if (account.length == 0)
		return false;

	NSMutableDictionary *query = iostools_keychain_query(account);
	query[(__bridge id)kSecMatchLimit] = (__bridge id)kSecMatchLimitOne;
	query[(__bridge id)kSecAttrSynchronizable] = (__bridge id)kSecAttrSynchronizableAny;
	return SecItemCopyMatching((__bridge CFDictionaryRef)query, NULL) == errSecSuccess;
}

bool iostools_keychain_remove(const char *key)
{
	NSString *account = iostools_ns(key);

	if (account.length == 0)
		return false;

	NSMutableDictionary *query = iostools_keychain_query(account);
	query[(__bridge id)kSecAttrSynchronizable] = (__bridge id)kSecAttrSynchronizableAny;
	OSStatus status = SecItemDelete((__bridge CFDictionaryRef)query);
	return status == errSecSuccess || status == errSecItemNotFound;
}

char *iostools_keychain_keys(void)
{
	NSMutableDictionary *query = iostools_keychain_query(nil);
	query[(__bridge id)kSecReturnAttributes] = (__bridge id)kCFBooleanTrue;
	query[(__bridge id)kSecMatchLimit] = (__bridge id)kSecMatchLimitAll;
	query[(__bridge id)kSecAttrSynchronizable] = (__bridge id)kSecAttrSynchronizableAny;

	CFTypeRef result = NULL;
	NSMutableArray<NSString *> *keys = [NSMutableArray array];

	if (SecItemCopyMatching((__bridge CFDictionaryRef)query, &result) == errSecSuccess && result != NULL)
	{
		NSArray *items = (__bridge_transfer NSArray *)result;

		for (NSDictionary *item in items)
		{
			NSString *account = item[(__bridge id)kSecAttrAccount];

			if ([account isKindOfClass:[NSString class]])
				[keys addObject:account];
		}
	}

	NSData *json = [NSJSONSerialization dataWithJSONObject:keys options:0 error:nil];
	return iostools_copy(json == nil ? @"[]" : [[NSString alloc] initWithData:json encoding:NSUTF8StringEncoding]);
}

bool iostools_keychain_clear(void)
{
	NSMutableDictionary *query = iostools_keychain_query(nil);
	query[(__bridge id)kSecAttrSynchronizable] = (__bridge id)kSecAttrSynchronizableAny;
	OSStatus status = SecItemDelete((__bridge CFDictionaryRef)query);
	return status == errSecSuccess || status == errSecItemNotFound;
}
