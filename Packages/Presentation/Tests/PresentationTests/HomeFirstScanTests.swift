import Domain
import DomainTestSupport
import Foundation
import Presentation
import Testing

/// Idle timer and background tasks that do nothing.
@MainActor
private final class InertLifecycle: IdleTimerControlling, BackgroundTaskRunning {
    func setIdleTimerDisabled(_ disabled: Bool) {}

    func beginBackgroundTask(
        named name: String,
        expiration: @escaping @MainActor @Sendable () -> Void
    ) -> BackgroundTaskToken? {
        nil
    }

    func endBackgroundTask(_ token: BackgroundTaskToken) {}
}

/// The first scan that starts by itself right after onboarding (SPS-36).
@MainActor
struct HomeFirstScanTests {
    private struct Harness {
        let coordinator: MockScanCoordinator
        let home: HomeViewModel
    }

    private func makeHarness(stored: [StoredSessionResult] = []) -> Harness {
        let coordinator = MockScanCoordinator()
        let lifecycle = InertLifecycle()
        let scan = ScanViewModel(
            coordinator: coordinator,
            preferences: MockScopePreferencesStore(preferences: .default),
            selection: SelectionStore(sizes: MockAssetSizeEstimator()),
            idleTimer: lifecycle,
            backgroundTasks: lifecycle
        )
        let home = HomeViewModel(
            scan: scan,
            results: MockClusterRepository(results: stored),
            libraryChanges: MockLibraryChangeObserver()
        )
        return Harness(coordinator: coordinator, home: home)
    }

    private func storedGroup() -> StoredSessionResult {
        StoredSessionResult(
            fingerprint: SessionFingerprint(
                sessionID: PhotoSession.id(newestID: "N1", newestDate: Date(timeIntervalSince1970: 200)),
                content: SessionFingerprint.Content(memberCount: 2, digest: 1)
            ),
            clusters: [SimilarityCluster(assetIDs: ["N1", "N2"])],
            resultsKey: "key"
        )
    }

    @Test func afterOnboardingLaunchStartsTheFirstScanInFull() async {
        let harness = makeHarness()
        harness.home.requestFirstScan()

        await harness.home.launch()

        #expect(await harness.coordinator.startCalls.count == 1)
        #expect(!harness.home.isRefreshing, "The first scan shows the full scanning state")
        guard case .scanning = harness.home.viewState else {
            Issue.record("Expected the scanning state, got \(harness.home.viewState)")
            return
        }
    }

    @Test func withoutTheRequestLaunchStaysIdle() async {
        let harness = makeHarness()
        await harness.home.launch()
        #expect(await harness.coordinator.startCalls.count == 0)
        #expect(harness.home.viewState == .idle)
    }

    @Test func storedResultsKeepTheSilentLaunchRescan() async {
        let harness = makeHarness(stored: [storedGroup()])
        harness.home.requestFirstScan()

        await harness.home.launch()

        #expect(await harness.coordinator.startCalls.count == 1)
        #expect(harness.home.isRefreshing, "Stored groups stay on screen with the compact progress bar")
        #expect(harness.home.scan.selection.clusterIDs == ["N1"])
    }

    @Test func aSecondLaunchCallStartsNothingMore() async {
        let harness = makeHarness()
        harness.home.requestFirstScan()
        await harness.home.launch()
        await harness.home.launch()
        #expect(await harness.coordinator.startCalls.count == 1)
    }
}
