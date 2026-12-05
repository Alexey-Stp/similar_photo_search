import SwiftUI

/// Pages shorter than this (an iPhone SE) are compact: their picture and spacing shrink so they fit without scrolling.
private let compactPageHeight: CGFloat = 640

private struct OnboardingCompactHeightKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Whether the onboarding page is short, so its picture and spacing shrink. Set by `OnboardingPageContainer`.
    var onboardingIsCompactHeight: Bool {
        get { self[OnboardingCompactHeightKey.self] }
        set { self[OnboardingCompactHeightKey.self] = newValue }
    }
}

/// The frame of an onboarding page: its content in a column, centred vertically when it fits and scrolling when it
/// doesn't (long text at accessibility sizes is never clipped; the scroll indicator flashes to show there is more).
struct OnboardingPageContainer<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { proxy in
            let isCompact = proxy.size.height < compactPageHeight
            ScrollView {
                VStack(spacing: isCompact ? 20 : 28) {
                    content
                }
                .padding()
                // Leaves room for the page dots.
                .padding(.bottom, 32)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
            .environment(\.onboardingIsCompactHeight, isCompact)
        }
    }
}

/// The title of an onboarding page, in the rounded heavy style of every full-screen message, read as a header.
struct OnboardingTitle: View {
    let key: LocalizedStringKey

    var body: some View {
        Text(key, bundle: .module)
            .font(.system(.title, design: .rounded, weight: .heavy))
            .multilineTextAlignment(.center)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A row on an onboarding page: a symbol, a short headline and a line or two under it, read by VoiceOver as one
/// element. At accessibility text sizes the symbol moves above the text, so the text keeps the full width, and stops
/// growing (it is decorative).
struct OnboardingFeatureRow: View {
    let systemImage: String
    let titleKey: LocalizedStringKey
    let messageKey: LocalizedStringKey

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title2) private var symbolWidth: CGFloat = 36

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        layout {
            Image(systemName: systemImage)
                .font(.title2)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.primary)
                .frame(width: dynamicTypeSize.isAccessibilitySize ? nil : symbolWidth)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(titleKey, bundle: .module)
                    .font(.headline)
                Text(messageKey, bundle: .module)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A column of `OnboardingFeatureRow`s, kept to a readable width on large phones.
struct OnboardingFeatureList<Content: View>: View {
    @ViewBuilder let content: Content

    @Environment(\.onboardingIsCompactHeight) private var isCompactHeight

    var body: some View {
        VStack(alignment: .leading, spacing: isCompactHeight ? 16 : 20) {
            content
        }
        .frame(maxWidth: 480)
    }
}
