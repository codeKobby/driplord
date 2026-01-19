# Palette's UX Journal

This journal is for capturing critical, repository-specific UX and accessibility learnings.
It is not a log of my work, but a collection of insights that will help me make better decisions in the future.

## 2024-07-25 - Making GestureDetector Accessible

**Learning:** The application uses `GestureDetector` for custom tappable elements. While visually appearing interactive, these widgets are invisible to screen readers by default, creating a significant accessibility issue. The `style_preference_screen.dart` is a prime example of this anti-pattern.

**Action:** To ensure custom interactive widgets are accessible, I will wrap them in a `Semantics` widget and configure it with `button: true` and a descriptive `label`. I will also wrap the `Semantics` widget's child in `ExcludeSemantics` to prevent the screen reader from announcing the content twice, providing a clean and accessible user experience.
