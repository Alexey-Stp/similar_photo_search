import SwiftUI

/// The welcome screen: an example group, then what the app does in three rows. It shows the value before anything is
/// asked.
struct OnboardingWelcomePage: View {
    var body: some View {
        OnboardingPageContainer {
            OnboardingGroupIllustration()
            OnboardingTitle(key: "onboarding.welcome.title")
            OnboardingFeatureList {
                OnboardingFeatureRow(
                    systemImage: "square.on.square",
                    titleKey: "onboarding.welcome.groups.title",
                    messageKey: "onboarding.welcome.groups.message"
                )
                OnboardingFeatureRow(
                    systemImage: "star",
                    titleKey: "onboarding.welcome.best.title",
                    messageKey: "onboarding.welcome.best.message"
                )
                OnboardingFeatureRow(
                    systemImage: "lock.shield",
                    titleKey: "onboarding.welcome.private.title",
                    messageKey: "onboarding.welcome.private.message"
                )
            }
        }
    }
}

/// The photo access screen, shown right before the system prompt: why the app needs the library, what sharing all or
/// only some photos means, and that nothing is deleted without the user. Its only action is the **Continue** button
/// under the pages, which opens the prompt.
struct OnboardingAccessPage: View {
    var body: some View {
        OnboardingPageContainer {
            HeroSymbol(systemName: "photo.on.rectangle.angled", badge: "lock.fill")
            VStack(spacing: 12) {
                OnboardingTitle(key: "onboarding.access.title")
                Text("onboarding.access.message", bundle: .module)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            OnboardingFeatureList {
                OnboardingFeatureRow(
                    systemImage: "photo.stack",
                    titleKey: "onboarding.access.all.title",
                    messageKey: "onboarding.access.all.message"
                )
                OnboardingFeatureRow(
                    systemImage: "checkmark.circle",
                    titleKey: "onboarding.access.some.title",
                    messageKey: "onboarding.access.some.message"
                )
                OnboardingFeatureRow(
                    systemImage: "trash.slash",
                    titleKey: "onboarding.access.noDeletion.title",
                    messageKey: "onboarding.access.noDeletion.message"
                )
            }
        }
    }
}
