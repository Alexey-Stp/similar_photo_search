import SwiftUI

/// Switches between the top-level screens based on the authorization status and onboarding progress.
///
/// Re-reads the authorization status on launch and every time the scene becomes active,
/// so a change made in Settings is picked up without restarting the app. When onboarding finishes, Home is asked to
/// start the first scan by itself (SPS-36).
public struct RootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.viewModelFactory) private var factory
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    private let viewModel: PermissionViewModel

    /// Creates the root view.
    public init(viewModel: PermissionViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        Group {
            switch viewModel.route(hasCompletedOnboarding: hasCompletedOnboarding) {
            case nil:
                ProgressView()
            case .onboarding:
                OnboardingView(permission: viewModel) {
                    factory?.homeViewModel.requestFirstScan()
                    hasCompletedOnboarding = true
                }
            case .permissionDenied:
                PermissionDeniedView(viewModel: viewModel)
            case .restricted:
                RestrictedAccessView()
            case .home:
                HomeView(viewModel: viewModel)
            }
        }
        .task {
            await viewModel.refresh()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await viewModel.refresh() }
            }
        }
    }
}
