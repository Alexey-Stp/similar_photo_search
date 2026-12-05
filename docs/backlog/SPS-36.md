# SPS-36 — Shorter onboarding that shows the value and starts the first scan

**Type:** Story · **Epic:** SPS-1 · **Depends on:** SPS-4, SPS-20, SPS-35

## Description

The SPS-4 onboarding has three pages of text before anything happens. Its first page repeats Home's idle card ("Find
similar photos"), and after granting access people land on that idle card and still have to tap **Start Scan**: five
steps before they see a group. The last page's button reads "Allow Access", which Apple's guidance on screens shown
before a permission alert asks apps not to use, because it suggests access is already granted.

Goal: a new user sees groups of near-duplicates from their own library within a minute of the first launch, trusting
that nothing leaves the phone and nothing is deleted without them.

New flow: a welcome screen that pictures what the app does, one short screen saying why the app needs photo access and
what the choices mean, the system prompt, then Home with the first scan already running. This replaces SPS-4's
"3 pages" and "Allow Access" criteria; its other criteria still hold.

## Acceptance criteria

- **Welcome:** an example group drawn in SwiftUI (no image files): four near-identical shots settle into one group, the
  keeper gets the green ring and **Best** badge, the other three are greyed out like photos selected for deletion, and
  an example saving appears. Under it, a title and three rows: groups bursts and retakes; suggests the best shot, and
  the user decides what is deleted; stays on this iPhone and works in Airplane Mode. One button: **Continue**.
- **Photo access:** a short explanation of why the app needs the library and what sharing all or only some photos
  means, plus "nothing is deleted on its own; deleted photos stay in Recently Deleted for 30 days". Its only button,
  **Continue**, opens the system prompt (Apple HIG: one button, not "Allow", and no way around the alert). The button is
  disabled while the prompt is up.
- **Already decided** (for example after a reinstall with access kept): the photo access screen is left out, and the
  welcome screen's **Continue** opens Home without a prompt.
- **After the prompt:** full or limited access opens Home with the first scan running in the full scanning state (no
  **Start Scan** tap); limited access also shows the SPS-3 banner. Denied opens the "Photo access is off" screen, whose
  text now says what to do in Settings; restricted is unchanged. If access is granted later in Settings during the same
  app session, the first scan starts when Home appears.
- Home never starts this scan when results of an earlier scan are stored: it keeps the silent launch rescan.
- Unchanged from SPS-4: the flow is shown once (`hasCompletedOnboarding`); killed partway, it restarts from the first
  screen; all strings are in `Localizable.xcstrings`; VoiceOver reads each row as one element and the picture is hidden
  from it; Dynamic Type up to AX5 without clipping; Dark Mode; Reduce Motion shows the picture's final state with no
  animation and no page-transition animation.

## Technical notes

- `OnboardingPage` becomes an enum of the two pages; the page list is fixed when the flow starts.
- `HomeViewModel.requestFirstScan()` marks the first scan; `launch()` starts it, not silently, when no results are
  stored. `RootView` calls it when onboarding finishes.

## Implementation notes

Planned without real-app references (the UXKIN connector was not authorized), from Apple's HIG and this codebase.

- **Pages.** `OnboardingPage` is now an enum (`welcome`, `photoAccess`); the old struct with symbol and string keys is
  gone. `OnboardingViewModel.pages` is fixed at init from `PermissionViewModel.status`, so the paged `TabView` never
  loses a page under the user when the prompt returns. `PrimaryAction` is `next`, `requestAccess` or `finish`; every
  button reads "Continue", only the VoiceOver hint changes. The page dots are hidden when there is one page.
- **Views.** `Onboarding/OnboardingPages.swift` (the two pages), `OnboardingPageParts.swift` (`OnboardingPageContainer`,
  which centres a page or scrolls it and flashes the scroll indicator; `OnboardingTitle`; `OnboardingFeatureRow`;
  `OnboardingFeatureList`) and `OnboardingGroupIllustration.swift` (the example group, reusing `BestBadge` and the
  greyed-out look of `ClusterPhotoTile`). Pages shorter than 640 pt (an iPhone SE) set
  `EnvironmentValues.onboardingIsCompactHeight`, which shrinks the picture and the spacing so the welcome page fits
  without scrolling at the default text size. Text inside the picture and the row symbols stop growing at xxxLarge
  (both are hidden from VoiceOver); at accessibility sizes the row symbol moves above its text.
- **First scan.** `HomeViewModel.requestFirstScan()` sets a flag that only `launch()` reads, once per app session.
  RootView sets it on every onboarding completion, denied included, so granting access later in Settings (same app
  session) still starts the scan when Home appears. After a relaunch Home shows the idle card as before.
- **Strings.** Removed `onboarding.page1…3.*`, `onboarding.allowAccess(.hint)`, `onboarding.next`,
  `onboarding.continue.hint`; added `onboarding.welcome.*`, `onboarding.access.*`, `onboarding.requestAccess.hint`,
  `onboarding.finish.hint`. `permissionDenied.message` now says what to do in Settings, without naming the option
  labels, which differ between iOS 17 and 18.
- **Tests.** `OnboardingViewModelTests` (pages, actions, already-decided, double tap) and `HomeFirstScanTests`.
- **Checked:** Presentation tests and the full app test run, `swiftlint --strict`, the guard scripts. The screens were
  rendered in a throwaway test (window layer render, deleted afterwards) at 375 × 667 and 440 × 956, Light and Dark,
  default size and AX5. That render has no safe areas and draws no blur, saturation or page-dot capsule, so the
  greyed-out tiles and the dots' background were not seen as they will look.

Open (device, SPS-29):

- The flow on an iPhone SE and a Pro Max with real safe areas, Light, Dark and AX5; the picture's animation once and
  with Reduce Motion on; VoiceOver order (title, rows, Continue) on both pages.
- Full and limited access both land on Home with the scan running; Denied → Settings → back starts the scan.
