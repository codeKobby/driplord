## 2026-01-13 - Enhance tactile feedback and accessibility in Closet
**Learning:** In Flutter, the `tooltip` property on `IconButton` serves both as a visual aid on long-press/hover and as the semantic label for screen readers. Adding `HapticFeedback` to interactive elements like chips and buttons significantly enhances the premium feel and provides tactile confirmation of user actions.
**Action:** Always include `tooltip` for icon-only buttons and use `HapticFeedback.mediumImpact()` for primary actions and `HapticFeedback.selectionClick()` for selections.
