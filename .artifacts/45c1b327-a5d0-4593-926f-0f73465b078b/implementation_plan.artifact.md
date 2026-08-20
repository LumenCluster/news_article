# Add New Categories to Web Version

This plan adds three new categories to the `HomeWebScreen` and creates dedicated web screens for them, following the existing architectural pattern for web screens in the project.

## New Categories
1. **Mind Power and Spirituality**
2. **Inspiration**
3. **Success stories**

## Proposed Changes

### [Web Features Component]

#### [NEW] [MindPowerWebScreen.dart](file:///D:/Users/Hp/news_article_new/lib/feature/mind_power/MindPowerWebScreen.dart)
- Create a new file for the Mind Power web screen.
- Use `BaseRepository().getArticles` with the URL: `https://news-backend-88pj.onrender.com/Mind%20Powers%20&%20Spirituality/articles`.
- Implement a layout consistent with other web screens (e.g., `EconomyWebScreen`).

#### [NEW] [InspirationWebScreen.dart](file:///D:/Users/Hp/news_article_new/lib/feature/inspiration/InspirationWebScreen.dart)
- Create a new file for the Inspiration web screen.
- Use `BaseRepository().getArticles` with the URL: `https://news-backend-88pj.onrender.com/Inspiration/articles`.
- Implement a layout consistent with other web screens.

#### [NEW] [SuccessStoriesWebScreen.dart](file:///D:/Users/Hp/news_article_new/lib/feature/success_stories/SuccessStoriesWebScreen.dart)
- Create a new file for the Success Stories web screen.
- Use `BaseRepository().getArticles` with the URL: `https://news-backend-88pj.onrender.com/Success%20Stories/articles`.
- Implement a layout consistent with other web screens.

#### [MODIFY] [HomeWebScreen.dart](file:///D:/Users/Hp/news_article_new/lib/feature/home/HomeWebScreen.dart)
- Add the three new categories to the `tabs` list.
- Update `_getTabContent` to return the new web screens when their respective tabs are active.
- Import the new web screens.

## Verification Plan

### Manual Verification
- Run the app in a web browser.
- Open the categories dropdown.
- Verify that the three new categories appear in the list.
- Select each new category and verify that the corresponding screen loads and displays articles correctly.
- Verify that clicking an article in any of the new screens navigates to the article detail page.
