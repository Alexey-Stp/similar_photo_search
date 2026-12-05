import SwiftUI

/// The welcome screen's picture: an example group. Four near-identical shots lie loosely, then settle into one group;
/// the keeper gets the green ring and the **Best** badge, the other three are greyed out like photos selected for
/// deletion (as on `ClusterPhotoTile`), and an example saving appears.
///
/// Drawn in SwiftUI, with no image files. It plays once; under Reduce Motion it shows its final state at once. It is
/// decorative and hidden from VoiceOver: the rows under it say the same.
struct OnboardingGroupIllustration: View {
    /// How far the picture has played.
    private enum Step: Int, Comparable {
        case loose, grouped, marked

        static func < (lhs: Step, rhs: Step) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    /// Rotation and offset of each shot while it lies loose.
    private static let looseLayout: [(degrees: Double, offset: CGSize)] = [
        (-7, CGSize(width: -16, height: 10)),
        (9, CGSize(width: 22, height: -12)),
        (-6, CGSize(width: 30, height: 4)),
        (11, CGSize(width: 16, height: 14))
    ]
    private static let spacing: CGFloat = 8
    /// How far the saving capsule hangs below the group card (about half its height; its text stops growing early).
    private static let savingOverhang: CGFloat = 18
    /// The example's "can be freed" figure.
    private static let exampleSaving = Int64(18_000_000).formatted(.byteCount(style: .file))

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.onboardingIsCompactHeight) private var isCompactHeight
    @State private var playedStep = Step.loose

    var body: some View {
        let step = reduceMotion ? Step.marked : playedStep
        // Smaller on short screens and at accessibility text sizes, so the text under it gets the room.
        let keeperSide: CGFloat = dynamicTypeSize.isAccessibilitySize ? 120 : (isCompactHeight ? 132 : 168)
        let otherSide = (keeperSide - 2 * Self.spacing) / 3
        HStack(spacing: Self.spacing) {
            shot(0, side: keeperSide, step: step)
            VStack(spacing: Self.spacing) {
                ForEach(1..<4) { index in
                    shot(index, side: otherSide, step: step)
                }
            }
        }
        .padding([.horizontal, .top], 12)
        .padding(.bottom, 20)
        .background(
            .background.secondary.opacity(step >= .grouped ? 1 : 0),
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
        // The saving capsule sits on the card's bottom edge.
        .overlay(alignment: .bottom) {
            saving
                .fixedSize()
                .alignmentGuide(.bottom) { $0[VerticalAlignment.center] }
                .opacity(step == .marked ? 1 : 0)
        }
        .padding(.bottom, Self.savingOverhang)
        // Text inside the picture stops growing early; the rows under it carry the content.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityHidden(true)
        .task { await play() }
    }

    /// One shot of the example group: index 0 is the keeper.
    private func shot(_ index: Int, side: CGFloat, step: Step) -> some View {
        let isKeeper = index == 0
        let isMarked = step == .marked
        let loose = Self.looseLayout[index]
        let corner: CGFloat = isKeeper ? 16 : 10
        return ExampleShot(variant: index)
            .frame(width: side, height: side)
            .saturation(isMarked && !isKeeper ? 0 : 1)
            .overlay(Color.black.opacity(isMarked && !isKeeper ? 0.5 : 0))
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .strokeBorder(.green, lineWidth: 3)
                    .opacity(isMarked && isKeeper ? 1 : 0)
            }
            .overlay(alignment: .topLeading) {
                if isKeeper {
                    BestBadge()
                        .opacity(isMarked ? 1 : 0)
                }
            }
            .shadow(color: .black.opacity(step == .loose ? 0.2 : 0), radius: 6, y: 3)
            .rotationEffect(.degrees(step == .loose ? loose.degrees : 0))
            .offset(step == .loose ? loose.offset : .zero)
            .zIndex(step == .loose ? Double(index) : 0)
    }

    /// "18 MB can be freed" in a quiet capsule.
    private var saving: some View {
        Label {
            Text("onboarding.welcome.example.saving \(Self.exampleSaving)", bundle: .module)
        } icon: {
            Image(systemName: "arrow.down.circle.fill")
                .foregroundStyle(.green)
        }
        .font(.system(.headline, design: .rounded, weight: .bold))
        .monospacedDigit()
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(.fill.tertiary, in: Capsule())
        .background(.background, in: Capsule())
    }

    /// Lets the shots settle, then marks them. Jumps to the end if the page goes away halfway.
    private func play() async {
        guard playedStep == .loose, !reduceMotion else { return }
        do {
            try await Task.sleep(for: .milliseconds(450))
            withAnimation(.spring(duration: 0.7, bounce: 0.3)) {
                playedStep = .grouped
            }
            try await Task.sleep(for: .milliseconds(650))
            withAnimation(.easeOut(duration: 0.35)) {
                playedStep = .marked
            }
        } catch {
            playedStep = .marked
        }
    }
}

/// A made-up photo for the example group: a sunset over hills, the sun a little further along in each shot, like a
/// burst. Fixed colours, as in a real photo, in both appearances.
private struct ExampleShot: View {
    let variant: Int

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.96, green: 0.55, blue: 0.42), Color(red: 0.99, green: 0.83, blue: 0.58)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                Circle()
                    .fill(Color(red: 1, green: 0.95, blue: 0.78))
                    .frame(width: width * 0.3, height: width * 0.3)
                    .position(x: width * (0.56 + 0.05 * Double(variant)), y: height * (0.42 + 0.03 * Double(variant)))
                Image(systemName: "mountain.2.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Color(red: 0.34, green: 0.25, blue: 0.42))
                    .frame(width: width * 1.15)
                    .position(x: width * 0.5, y: height * 0.82)
            }
            .scaleEffect(1 + 0.04 * Double(variant))
        }
        .clipped()
    }
}

#if DEBUG
#Preview("Light") {
    OnboardingGroupIllustration()
        .padding()
}

#Preview("Dark, AX5") {
    OnboardingGroupIllustration()
        .padding()
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility5)
}
#endif
