# Palette's Journal

## 2025-05-14 - Haptic Feedback Patterns
**Learning:** For a tactile mobile experience in DripLord, primary navigation actions (like toggling search or opening modal sheets) should use `HapticFeedback.mediumImpact()`, while selection actions (like filter chips or item selection) should use `HapticFeedback.selectionClick()` or `HapticFeedback.lightImpact()`.
**Action:** Consistently apply these haptic levels across all features to maintain a high-quality physical feel.

## 2025-05-14 - Icon-only Button Accessibility
**Learning:** Every icon-only button must have a `tooltip` property. In Flutter, this automatically provides a semantic label for screen readers, making the app accessible without extra `Semantics` widgets for simple buttons.
**Action:** Audit all `IconButton` usages and ensure `tooltip` is present.
