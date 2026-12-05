import Domain
import Observation

/// Drives the first-launch flow: the welcome screen, then, if photo access was never asked for, the photo access
/// screen, whose button shows the system prompt.
///
/// The current page lives only in memory, so if the app is killed partway through, onboarding starts again from the
/// welcome screen.
@Observable
@MainActor
public final class OnboardingViewModel {
    /// What the visible page's **Continue** button does.
    public enum PrimaryAction: Sendable, Equatable {
        /// Shows the photo access page.
        case next
        /// Shows the system access prompt, then finishes onboarding.
        case requestAccess
        /// Access was already decided (for example after a reinstall): finishes without a prompt.
        case finish
    }

    /// The pages, fixed when the flow starts: the photo access page is left out when access was already decided.
    public let pages: [OnboardingPage]
    /// The visible page. Bound to the paged `TabView`, so swiping updates it too.
    public var currentPage: OnboardingPage = .welcome
    /// Whether the system prompt is up. The button is disabled meanwhile.
    public private(set) var isWorking = false

    /// What the visible page's button does, based on the current authorization status.
    public var primaryAction: PrimaryAction {
        guard Self.isUndecided(permission.status) else { return .finish }
        return currentPage == .welcome ? .next : .requestAccess
    }

    private let permission: PermissionViewModel
    private let onComplete: @MainActor () -> Void

    /// Creates the view model. Read the authorization status (`PermissionViewModel.refresh()`) first: it decides
    /// whether the photo access page is shown.
    /// - Parameters:
    ///   - permission: Reads and requests photo library access.
    ///   - onComplete: Called once the user finishes onboarding; stores the completion flag.
    public init(permission: PermissionViewModel, onComplete: @escaping @MainActor () -> Void) {
        self.permission = permission
        self.onComplete = onComplete
        pages = Self.isUndecided(permission.status) ? OnboardingPage.allCases : [.welcome]
    }

    /// Moves to the photo access page. Does nothing when it is already shown or left out.
    public func advance() {
        guard currentPage == .welcome, pages.contains(.photoAccess) else { return }
        currentPage = .photoAccess
    }

    /// Runs the visible page's action: moves on, or asks for access and finishes, or just finishes. Repeated taps
    /// while the system prompt is up are ignored.
    public func performPrimaryAction() async {
        guard !isWorking else { return }
        switch primaryAction {
        case .next:
            advance()
        case .requestAccess:
            isWorking = true
            defer { isWorking = false }
            await permission.requestAccess()
            onComplete()
        case .finish:
            onComplete()
        }
    }

    /// Whether access was never asked for (or the status is not read yet).
    private static func isUndecided(_ status: PhotoLibraryAuthorization?) -> Bool {
        switch status {
        case nil, .notDetermined:
            true
        case .authorized, .limited, .denied, .restricted:
            false
        }
    }
}
