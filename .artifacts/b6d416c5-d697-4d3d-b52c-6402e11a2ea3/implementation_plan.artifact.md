# Implementation Plan - Optimize Loading Times

The user reported long loading times in `HomeCategorySelector` and `SearchPage`. I identified several bottlenecks: sequential network requests, redundant fetches, and blocking UI for notification checks.

## Proposed Changes

### [Data Layer]

#### [MODIFY] [NotifyService.dart](file:///D:/Users/Hp/news_article_new/lib/data/serices/notification/NotifyService.dart)
- Cache `SharedPreferences` instance as a static variable to avoid repeated `getInstance()` calls.
- Update helper methods to use the cached instance.

#### [MODIFY] [base_repository.dart](file:///D:/Users/Hp/news_article_new/lib/data/repository/base_repository.dart)
- Remove `await` from `NotifyService.checkAndShowNotification` call. This allows articles to be returned to the UI immediately after fetching, while the notification logic runs in the background.

### [Search Feature]

#### [MODIFY] [search.dart](file:///D:/Users/Hp/news_article_new/lib/feature/search/search.dart)
- **Parallelize Fetches**: Update `_loadArticles` in `_SearchPageState` to use `Future.wait` for fetching Politics, Sports, and Technology articles simultaneously.
- **Reduce Redundancy**: Update `SearchCategorySelector` to avoid re-fetching data that has already been loaded by the parent `SearchPage`.

## Verification Plan

### Manual Verification
- Open the Search page and verify that the initial loading indicator disappears much faster.
- Switch between categories in `HomeCategorySelector` and observe the reduced delay.
- Ensure search functionality still works correctly with parallel-loaded data.
- Verify that notifications still trigger correctly (background task should not be affected by removing `await`).
