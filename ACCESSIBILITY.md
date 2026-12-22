# Accessibility Audit — Tutor Finder

**Device:** Windows development environment  
**Screens reviewed:**
1. Find Tutors
2. Tutor Profile

**Review criteria:** Labels, focus order, contrast, touch targets, text scaling, and colour as the only signal.

## Findings

| # | Screen | Check | Finding | Who is affected | Severity | Recommended fix |
|---|---|---|---|---|---|---|
| 1 | Find Tutors | Labels | Review all search and filter controls to ensure they have meaningful accessibility labels. | Screen-reader users | To be confirmed | Add semantic labels where needed. |
| 2 | Find Tutors | Focus order | Ensure search, filters, tutor cards, and action buttons follow a logical reading order. | Screen-reader and keyboard users | To be confirmed | Adjust widget structure and focus order if necessary. |
| 3 | Tutor Profile | Labels | Ensure profile information and action buttons are announced clearly. | Screen-reader users | To be confirmed | Add semantic labels where needed. |
| 4 | Tutor Profile | Colour and contrast | Ensure important information is not communicated through colour alone. | Users with colour-vision differences | To be confirmed | Add text labels or icons alongside colour indicators. |
| 5 | Both screens | Touch targets | Review interactive controls to ensure they are large enough to use comfortably. | Users with motor difficulties | To be confirmed | Increase interactive target sizes where needed. |
| 6 | Both screens | Text scaling | Review layouts at larger text sizes to prevent clipped or hidden content. | Users who need larger text | To be confirmed | Allow flexible layouts and text wrapping. |

## Automated Accessibility Tests

Automated accessibility tests should check labels, contrast, and minimum interactive target sizes. Findings should be added after running the tests.

## Additional Accessibility Considerations

- Provide meaningful labels for interactive widgets.
- Maintain a logical screen-reader focus order.
- Use text or icons in addition to colour.
- Support larger text without clipping.
- Maintain sufficient contrast between text and backgrounds.
- Ensure interactive controls have comfortable touch targets.

## Recommended Improvements

- Review semantic labels on both screens.
- Check focus traversal through all interactive elements.
- Improve any controls with insufficient touch targets.
- Verify that larger text does not overflow.
- Recheck accessibility after changes.