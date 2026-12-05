# SPS-29 — Device QA and performance pass

**Type:** QA task · **Epic:** SPS-27 · **Depends on:** SPS-28, SPS-31

## Description

Most epic "Done when" targets can only be checked on a physical device, and each ticket from SPS-9 onwards left a
"device QA still open" list in its implementation notes. Run them all in one pass on a calibrated build (SPS-28) made
with Xcode 26 (SPS-31), the toolchain that ships, and record the results. Fix small problems here; open new tickets
for anything bigger.

## Acceptance criteria

- **Performance tests.** Run every device-only test with `RUN_DEVICE_PERFORMANCE_TESTS=1` on the stated hardware, and
  record the results in the implementation notes. Each one passes, or has its own follow-up ticket:
  - `PhotoLibraryPerformanceTests` (SPS-7)
  - `ImageLoadingPerformanceTests` (SPS-9)
  - `VisionFeaturePrintDeviceTests` (SPS-12)
  - `AnalysisCachePerformanceTests` (SPS-13)
  - `ClusteringPerformanceTests` (SPS-16)
  - `QualityScoringDeviceTests` (SPS-17)
- **Epic targets measured on a device:**
  - enumerating 50k photos takes < 2 s
  - image-loading peak memory is < 250 MB on an iPhone 12
  - analysis runs at ≥ 25 images/s on an iPhone 13
  - the first groups appear within 5 s on a 10k library
  - a second launch reaches clusters in < 3 s
  - no hitches in Instruments while scrolling 1,000 groups
- **Manual QA lists.** Work through every open device or manual QA list in the implementation notes of SPS-9, SPS-10,
  SPS-12, SPS-13, SPS-14, SPS-17, SPS-18, SPS-20, SPS-21, SPS-22, SPS-24, SPS-25 and SPS-36. Tick off each item in
  its ticket file, or link the follow-up ticket.
- **Zero network.** Run [docs/qa/zero-network.md](../qa/zero-network.md) in full over a complete scan and a deletion on a
  Release build: Airplane Mode, the Instruments network trace and the archive privacy report.
- **Accessibility and look.** VoiceOver, AX5 Dynamic Type and Dark Mode on every screen, on iOS 26 (the system design
  the iOS 26 SDK brings, SPS-31) and in an iOS 17 Simulator, the minimum.
- **Limited access.** Scanning, change tracking and deletion all work under Limited access.

## Technical notes

Use Instruments (Allocations, Time Profiler, Hitches, Network) on a Release build. Write down the device model and iOS
version with every number.

`scripts/dev/xcode.sh device-perf` (VS Code task "Test: Device Performance (SPS-29)") runs the six device-only suites
with `RUN_DEVICE_PERFORMANCE_TESTS=1` on the first paired iPhone and keeps the `.xcresult` in `.build/TestResults/`;
`build-release` and `archive` make the Release build for Instruments and the archive for the privacy report.

## Implementation notes
