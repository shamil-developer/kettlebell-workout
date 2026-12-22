# Design guide

**Status:** The project owner approved the Home visual direction on 22 December 2026. This document and the [original Home concept](home-design.svg) are the visual baseline. The concept is not a screenshot of an implemented application.

![Approved Home layout study](home-design.svg)

## Intent

Kettlebell Workout is a native macOS training tool. Its visual language combines the clear, editorial typography of classic Nike Training Club with the practical spacing and familiar controls of modern macOS. It must have its own identity. Do not imitate Nike logos, artwork, proprietary fonts or trademarks.

The product should feel like durable sports equipment: purposeful, calm, direct and uncluttered. The exercise or task must take priority over decoration.

## Layout

The approved concept uses a 960 × 600 reference canvas, not a fixed window size. The window should resize naturally.

- Use native macOS window chrome and a native sidebar pattern. The traffic-light controls in the drawing represent actual system controls, not custom buttons.
- Use a narrow, lightly differentiated sidebar. The reference sidebar is about 212 points wide. Start with one selected Home destination. Do not invent future navigation.
- Keep the main canvas spacious and flat. Left-align the editorial welcome heading, accent rule and short supporting line. Preserve their hierarchy and generous breathing room as the window changes size.
- The original concept uses “KETTLEBELL WORKOUT.” on two lines and the short subheading “Make every session count.” Keep the approved composition; later localization can adapt line breaks without changing the character.
- Do not use a decorative brand footer. Retain only functional navigation and action bars. The concept label “Concept / Home” is a mockup annotation, not production copy.
- Prefer alignment and thin separators to boxed cards. Do not fill spare space with speculative features.

## Color

Use these color roles consistently rather than hard-coding unrelated colors per screen. The light values come from the approved concept. The dark values are a proposed direct adaptation to verify visually when implemented.

| Role | Light | Dark |
| --- | --- | --- |
| Main canvas | `#F4F3EF` | `#191919` |
| Sidebar / secondary surface | `#E9E8E3` | `#222222` |
| Primary text | `#191919` | `#F4F3EF` |
| Secondary text | `#454545` | `#BDBCB6` |
| Divider | `#CDCCC6` | `#424242` |
| Selection surface | `#DAD9D2` | `#353535` |
| Brand accent | `#E95C25` | `#E95C25` |

Orange is reserved for one purposeful cue or action at a time. Use it for the small editorial rule and, when real functionality exists, primary actions. Do not use orange as ordinary body text on the light canvas. Choose accessible text colors for accent-filled controls. Follow the system light/dark appearance unless the owner asks for a persistent override.

## Typography and spacing

- Use macOS system typography (San Francisco), including native control text. Do not introduce font dependencies to copy Nike.
- Home heading: large, bold/heavy system face; uppercase display composition as approved. The reference uses approximately 50 pt and a tight two-line layout. Use this as a visual target rather than an exact requirement for every window.
- Supporting text: approximately 17 pt regular; sidebar around 14 pt. Adjust with system accessibility requirements.
- Use a small consistent spacing scale: 4, 8, 12, 16, 24, 32 and 48 points. Prefer larger margins and space between sections to adding borders or containers.
- Use a small corner radius only where it is appropriate for native controls or selection. Avoid rounding every element into a pill.
- Use recognizable native symbols when needed. Do not create a custom icon library for the first screen.

## Interaction and accessibility

The approved implementation now includes the welcome page, sidebar, and an exercise catalog with 32 exercises and a shared detail layout. The catalog is a single vertical scroll with seven understated, localized movement group headings; no tabs or segmented navigation. A static preview shows one pose; hovering a catalog card subtly highlights it and plays only its movement frames until the pointer leaves. Reduced Motion keeps the preview static. The detail page loops original generated contour frames with per-exercise durations. Returning from an exercise or another section preserves the exact catalog scroll position within the window. The workouts section is an empty list with a single top-right action that opens the first step of a new-workout form: name and optional description. The agreed three-step flow is basic information, a sequence of timed exercise/rest blocks, and a final review. Rest is an independent block, not an automatic interval after every exercise. The second step is a vertical sequence with small circular insertion buttons before, between, and after blocks. One compact picker separates rest (muted blue accent) from exercises (brand orange accent). Selected blocks insert at the chosen position, and existing cards have a separate vertical two-part up/down control outside the trailing edge, aligned to the card height to move one place at a time. The colored type stripe and position number form a framed marker aligned to the card height on the left; the card itself contains the title. Within an exercise block, identical circular plus buttons before, between, and after cards open an exercise-only picker and insert at that position; additional exercises appear in separately framed, equal-height cards; existing cards narrow as the chain grows, and each card has an individual remove control. There is no enclosing combination frame. A combination shares one duration, moves as one block and plays complete movement cycles in forward/reverse order, without adding rest or extra intervals. Long combinations scroll horizontally, with a thin indicator showing the visible fraction only when the cards overflow. No sample blocks are prefilled. Each block has its own editable duration in seconds, displayed in a compact numeric panel between the card and the reorder controls on the right, with the value centered on the row and the localized unit subtly marked in the bottom-right corner. Scrolling over the numeric field adjusts seconds with native trackpad momentum without scrolling the surrounding list. A compact red trash control at the trailing edge removes only that draft block and updates positions. The third step separates the workout name, optional description and total duration in a summary panel from the read-only sequence. All three creation steps share a fixed bottom navigation bar: exit/back on the left, step progress centered, next/save on the right; no redundant brand footer in the wizard. Save persists the workout, ordered blocks and ordered exercises in the native SwiftData store in Application Support and returns to the workouts list. Only user-created workouts appear, with title, optional description and total duration. A compact Edit action opens the same three-step wizard with the stored values; saving updates the existing workout by identity, while exiting leaves it unchanged. A compact red Delete action confirms the selected saved workout by name before permanently removing it; other workouts retain their order and contents. Saved workouts have a separate start action and open the live playback screen. Active exercise/rest blocks show the countdown and upcoming sequence, advance automatically and use the original movement frames. The fixed action bar provides pause/resume, a sound toggle and confirmed early completion. Sidebar navigation during playback uses the same early-completion confirmation, avoiding accidental abandonment. Soft original transition tones mark exercise/rest and completion, and a short muted tick marks the final three seconds of every block; audio is optional and never changes the saved timing. Use compact titles and clear navigation. Do not add sample workouts or implement later steps before approval. Do not implement workout editing, timing, persistence, analytics, accounts or services before approval.

Use native keyboard navigation, focus indicators and light/dark behavior. Preserve legibility at different window sizes. Support reduced motion and avoid motion unless it communicates a real state. Exercise demonstrations must be accurate and purposeful. Use locally bundled, properly licensed artwork; keep attribution and any adaptations documented. Use a single fixed viewing angle and no camera effects. Do not use color alone to show a status.

## Avoid

- Decorative gradients, glow, glass cards, excessive shadows and neon effects.
- Repeated floating panels or generic dashboard templates.
- Fake numbers, workout data, badges or motivational clutter.
- Unnecessary navigation, buttons or domain logic before the user has approved them.
- Copying third-party artwork or treating reference images as application assets.

## References

Use the following sources to understand the visual principles; they are not app assets.

- [Nike Training Club, 2011 archive](https://www.webdesignmuseum.org/iphone/nike-training-club-for-iphone-in-2011): direct hierarchy and historical context.
- [Nike NTC design system](https://www.oscar-w.com/projects/design-system) and [NTC development](https://www.oscar-w.com/projects/ntc-development): editorial composition and restrained color.
- [Christian Kirkham — NTC redesign](https://ckirkham.github.io/projects/nike-training-club.html): navigation, training imagery and emphasis on the current action.
- [Mariana Bukvic — Nike Training App](https://marianabukvic.co/Nike-Training-App): later refinement of the system.
- [Nike Training Club on the App Store](https://apps.apple.com/us/app/nike-training-club-wellness/id301521403): current product presentation.
- [Apple Human Interface Guidelines — Sidebars](https://developer.apple.com/design/human-interface-guidelines/sidebars) and [Apple Design Resources](https://developer.apple.com/design/resources/): native desktop layout and controls.

A local reference collection is available at `references/index.html` on the owner's Mac. It includes screenshots from various years and official recent App Store images. It is deliberately excluded from Git. Developers without this collection can use the links and our own concept above. Never add those screenshots to the repository or distributable bundle.

## Review checklist

Before handing over a UI change:

1. Compare the screen with the approved concept and this guide.
2. Verify both appearances, resizing, alignment, text contrast and keyboard focus.
3. Check that the change introduces only the requested functionality.
4. Run the app and inspect the actual window. A mockup alone is not proof of a working interface.
5. Ask the owner before changing the approved visual direction. Record approved changes in this document and replace the concept if its composition changes.
