#import "IOSToolsInternal.h"
#import <GameKit/GameKit.h>

@interface IOSToolsGameCenterDelegate : NSObject <GKGameCenterControllerDelegate>
@end

@implementation IOSToolsGameCenterDelegate

- (void)gameCenterViewControllerDidFinish:(GKGameCenterViewController *)controller
{
	[controller dismissViewControllerAnimated:YES completion:nil];
	iostools_emit(@"game_center_closed", @{});
}

@end

static IOSToolsGameCenterDelegate *iostools_game_center_delegate = nil;
static bool iostools_game_center_started = false;

static NSString *iostools_error_text(NSError *error)
{
	return error == nil ? @"" : (error.localizedDescription ?: @"");
}

void iostools_game_center_authenticate(int requestId)
{
	iostools_main(^{
		GKLocalPlayer *player = [GKLocalPlayer localPlayer];

		if (player.isAuthenticated)
		{
			iostools_emit(@"game_center_auth", @{@"id": @(requestId), @"success": @YES, @"error": @""});
			return;
		}

		if (iostools_game_center_started)
		{
			iostools_emit(@"game_center_auth", @{@"id": @(requestId), @"success": @NO, @"error": @"Authentication already started"});
			return;
		}

		iostools_game_center_started = true;
		__block bool answered = false;

		player.authenticateHandler = ^(UIViewController *viewController, NSError *error) {
			if (viewController != nil)
			{
				iostools_present(viewController);
				return;
			}

			bool success = [GKLocalPlayer localPlayer].isAuthenticated;

			if (!answered)
			{
				answered = true;
				iostools_emit(@"game_center_auth", @{@"id": @(requestId), @"success": @(success), @"error": iostools_error_text(error)});
			}
			else
				iostools_emit(@"game_center_auth_changed", @{@"success": @(success), @"error": iostools_error_text(error)});
		};
	});
}

bool iostools_game_center_is_authenticated(void)
{
	return [GKLocalPlayer localPlayer].isAuthenticated;
}

bool iostools_game_center_is_underage(void)
{
	return [GKLocalPlayer localPlayer].isUnderage;
}

char *iostools_game_center_player_name(void)
{
	GKLocalPlayer *player = [GKLocalPlayer localPlayer];
	return iostools_copy(player.isAuthenticated ? (player.displayName ?: @"") : @"");
}

char *iostools_game_center_player_alias(void)
{
	GKLocalPlayer *player = [GKLocalPlayer localPlayer];
	return iostools_copy(player.isAuthenticated ? (player.alias ?: @"") : @"");
}

char *iostools_game_center_player_id(void)
{
	GKLocalPlayer *player = [GKLocalPlayer localPlayer];

	if (!player.isAuthenticated)
		return iostools_copy(@"");

	if (@available(iOS 12.4, *))
		return iostools_copy(player.gamePlayerID ?: @"");

	return iostools_copy(@"");
}

char *iostools_game_center_team_player_id(void)
{
	GKLocalPlayer *player = [GKLocalPlayer localPlayer];

	if (!player.isAuthenticated)
		return iostools_copy(@"");

	if (@available(iOS 12.4, *))
		return iostools_copy(player.teamPlayerID ?: @"");

	return iostools_copy(@"");
}

void iostools_game_center_submit_score(int requestId, const char *leaderboard, double score, double context)
{
	NSString *identifier = iostools_ns(leaderboard);

	if (@available(iOS 14.0, *))
	{
		[GKLeaderboard submitScore:(NSInteger)score context:(NSUInteger)fmax(0, context) player:[GKLocalPlayer localPlayer] leaderboardIDs:@[identifier] completionHandler:^(NSError *error) {
			iostools_emit(@"game_center_score", @{@"id": @(requestId), @"success": @(error == nil), @"error": iostools_error_text(error)});
		}];
		return;
	}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
	GKScore *entry = [[GKScore alloc] initWithLeaderboardIdentifier:identifier];
	entry.value = (int64_t)score;
	entry.context = (uint64_t)fmax(0, context);
	[GKScore reportScores:@[entry] withCompletionHandler:^(NSError *error) {
		iostools_emit(@"game_center_score", @{@"id": @(requestId), @"success": @(error == nil), @"error": iostools_error_text(error)});
	}];
#pragma clang diagnostic pop
}

void iostools_game_center_report_achievement(int requestId, const char *identifier, double percent, bool banner)
{
	GKAchievement *achievement = [[GKAchievement alloc] initWithIdentifier:iostools_ns(identifier)];
	achievement.percentComplete = fmin(fmax(percent, 0), 100);
	achievement.showsCompletionBanner = banner;

	[GKAchievement reportAchievements:@[achievement] withCompletionHandler:^(NSError *error) {
		iostools_emit(@"game_center_achievement", @{@"id": @(requestId), @"success": @(error == nil), @"error": iostools_error_text(error)});
	}];
}

void iostools_game_center_reset_achievements(int requestId)
{
	[GKAchievement resetAchievementsWithCompletionHandler:^(NSError *error) {
		iostools_emit(@"game_center_reset", @{@"id": @(requestId), @"success": @(error == nil), @"error": iostools_error_text(error)});
	}];
}

void iostools_game_center_show(int view, const char *leaderboard)
{
	NSString *identifier = iostools_ns(leaderboard);

	iostools_main(^{
		if (iostools_game_center_delegate == nil)
			iostools_game_center_delegate = [[IOSToolsGameCenterDelegate alloc] init];

		GKGameCenterViewController *controller = nil;

		if (@available(iOS 14.0, *))
		{
			if (view == 1 && identifier.length > 0)
				controller = [[GKGameCenterViewController alloc] initWithLeaderboardID:identifier playerScope:GKLeaderboardPlayerScopeGlobal timeScope:GKLeaderboardTimeScopeAllTime];
			else
			{
				GKGameCenterViewControllerState state = GKGameCenterViewControllerStateDefault;

				if (view == 1)
					state = GKGameCenterViewControllerStateLeaderboards;
				else if (view == 2)
					state = GKGameCenterViewControllerStateAchievements;
				else if (view == 3)
					state = GKGameCenterViewControllerStateLocalPlayerProfile;

				controller = [[GKGameCenterViewController alloc] initWithState:state];
			}
		}
		else
		{
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
			controller = [[GKGameCenterViewController alloc] init];

			if (view == 1)
			{
				controller.viewState = GKGameCenterViewControllerStateLeaderboards;

				if (identifier.length > 0)
					controller.leaderboardIdentifier = identifier;
			}
			else if (view == 2)
				controller.viewState = GKGameCenterViewControllerStateAchievements;
#pragma clang diagnostic pop
		}

		controller.gameCenterDelegate = iostools_game_center_delegate;
		iostools_present(controller);
	});
}

void iostools_game_center_set_access_point(bool visible, int location)
{
	iostools_main(^{
		if (@available(iOS 14.0, *))
		{
			GKAccessPoint *point = [GKAccessPoint shared];

			switch (location)
			{
				case 1:
					point.location = GKAccessPointLocationTopTrailing;
					break;
				case 2:
					point.location = GKAccessPointLocationBottomLeading;
					break;
				case 3:
					point.location = GKAccessPointLocationBottomTrailing;
					break;
				default:
					point.location = GKAccessPointLocationTopLeading;
					break;
			}

			point.active = visible;
		}
	});
}
