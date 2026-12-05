import SwiftUI

/// First-launch flow: the welcome screen (what the app does, pictured with an example group) and, if photo access was
/// never asked for, the photo access screen.
///
/// One **Continue** button sits under the pages. On the photo access screen it shows the system prompt, then calls
/// `onComplete`; following Apple's guidance for a screen shown before a permission alert, that screen has no other
/// action and its button doesn't say "Allow".
struct OnboardingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var model: OnboardingViewModel

    /// Creates the view. Read the authorization status first: it decides whether the photo access screen is shown.
    /// - Parameters:
    ///   - permission: Reads and requests photo library access.
    ///   - onComplete: Called once the user finishes onboarding.
    init(permission: PermissionViewModel, onComplete: @escaping @MainActor () -> Void) {
        _model = State(initialValue: OnboardingViewModel(permission: permission, onComplete: onComplete))
    }

    var body: some View {
        VStack(spacing: 0) {
            pager
            continueButton
        }
    }

    private var pager: some View {
        TabView(selection: $model.currentPage) {
            ForEach(model.pages) { page in
                pageView(page)
                    .tag(page)
            }
        }
        #if os(iOS)
        .tabViewStyle(.page(indexDisplayMode: model.pages.count > 1 ? .always : .never))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        #endif
        .transaction { transaction in
            if reduceMotion {
                transaction.disablesAnimations = true
            }
        }
    }

    @ViewBuilder private func pageView(_ page: OnboardingPage) -> some View {
        switch page {
        case .welcome:
            OnboardingWelcomePage()
        case .photoAccess:
            OnboardingAccessPage()
        }
    }

    private var continueButton: some View {
        Button {
            if model.primaryAction == .next {
                withAnimation(reduceMotion ? nil : .default) {
                    model.advance()
                }
            } else {
                Task { await model.performPrimaryAction() }
            }
        } label: {
            Text("onboarding.continue", bundle: .module)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(HomeInkButtonStyle())
        .disabled(model.isWorking)
        .accessibilityHint(hint)
        .padding()
    }

    private var hint: Text {
        switch model.primaryAction {
        case .next:
            Text("onboarding.next.hint", bundle: .module)
        case .requestAccess:
            Text("onboarding.requestAccess.hint", bundle: .module)
        case .finish:
            Text("onboarding.finish.hint", bundle: .module)
        }
    }
}

#if DEBUG
#Preview("Light") {
    OnboardingView(permission: .preview(status: .notDetermined)) {}
}

#Preview("Dark") {
    OnboardingView(permission: .preview(status: .notDetermined)) {}
        .preferredColorScheme(.dark)
}

#Preview("AX5") {
    OnboardingView(permission: .preview(status: .notDetermined)) {}
        .environment(\.dynamicTypeSize, .accessibility5)
}

#Preview("Photo access, dark, AX5") {
    OnboardingAccessPage()
        .preferredColorScheme(.dark)
        .environment(\.dynamicTypeSize, .accessibility5)
}
#endif
