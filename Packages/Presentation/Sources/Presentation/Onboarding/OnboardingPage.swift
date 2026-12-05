/// The screens of the first-launch flow, in order.
public enum OnboardingPage: Int, CaseIterable, Identifiable, Sendable {
    /// What the app does, pictured with an example group: the value, before anything is asked.
    case welcome
    /// Why the app needs photo access and what sharing all or only some photos means. Its button opens the system
    /// prompt.
    case photoAccess

    /// The raw value; also the `TabView` selection tag.
    public var id: Int { rawValue }
}
