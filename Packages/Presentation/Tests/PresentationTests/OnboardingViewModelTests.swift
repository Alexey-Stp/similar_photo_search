import Domain
import DomainTestSupport
import Presentation
import Testing

@MainActor
struct OnboardingViewModelTests {
    private func makeViewModel(
        _ service: MockPhotoPermissionService,
        library: MockPhotoLibraryRepository = MockPhotoLibraryRepository(),
        completions: CompletionCounter = CompletionCounter()
    ) async -> (OnboardingViewModel, PermissionViewModel) {
        let permission = PermissionViewModel(permissions: service, library: library, openSettings: {})
        await permission.refresh()
        let onboarding = OnboardingViewModel(permission: permission) { completions.count += 1 }
        return (onboarding, permission)
    }

    @Test func neverAskedShowsWelcomeThenPhotoAccess() async {
        let (viewModel, _) = await makeViewModel(MockPhotoPermissionService(status: .notDetermined))
        #expect(viewModel.pages == [.welcome, .photoAccess])
    }

    @Test func newViewModelStartsOnWelcome() async {
        // The page is kept only in memory, so a relaunch after a kill on the access page starts over.
        let (viewModel, _) = await makeViewModel(MockPhotoPermissionService())
        #expect(viewModel.currentPage == .welcome)
    }

    @Test func welcomeContinueShowsPhotoAccessWithoutPrompting() async {
        let service = MockPhotoPermissionService(status: .notDetermined)
        let completions = CompletionCounter()
        let (viewModel, _) = await makeViewModel(service, completions: completions)
        #expect(viewModel.primaryAction == .next)

        await viewModel.performPrimaryAction()

        #expect(viewModel.currentPage == .photoAccess)
        #expect(viewModel.primaryAction == .requestAccess)
        #expect(await service.requestAccessCallCount == 0)
        #expect(completions.count == 0)
    }

    @Test func advanceStopsAtPhotoAccess() async {
        let (viewModel, _) = await makeViewModel(MockPhotoPermissionService())
        viewModel.advance()
        viewModel.advance()
        #expect(viewModel.currentPage == .photoAccess)
    }

    @Test func photoAccessRequestsAccessThenCompletes() async {
        let service = MockPhotoPermissionService(status: .notDetermined, statusAfterRequest: .authorized)
        let completions = CompletionCounter()
        let (viewModel, permission) = await makeViewModel(service, completions: completions)
        viewModel.advance()

        await viewModel.performPrimaryAction()

        #expect(await service.requestAccessCallCount == 1)
        #expect(permission.status == .authorized)
        #expect(completions.count == 1)
        #expect(viewModel.isWorking == false)
    }

    @Test func deniedAfterPromptStillCompletes() async {
        let service = MockPhotoPermissionService(status: .notDetermined, statusAfterRequest: .denied)
        let completions = CompletionCounter()
        let (viewModel, permission) = await makeViewModel(service, completions: completions)
        viewModel.advance()

        await viewModel.performPrimaryAction()

        #expect(permission.route(hasCompletedOnboarding: true) == .permissionDenied)
        #expect(completions.count == 1)
    }

    @Test(arguments: [
        PhotoLibraryAuthorization.authorized, .limited, .denied, .restricted
    ])
    func alreadyDecidedLeavesOutPhotoAccessAndFinishesWithoutPrompt(status: PhotoLibraryAuthorization) async {
        let service = MockPhotoPermissionService(status: status)
        let completions = CompletionCounter()
        let (viewModel, _) = await makeViewModel(service, completions: completions)
        #expect(viewModel.pages == [.welcome])
        #expect(viewModel.primaryAction == .finish)

        viewModel.advance()
        #expect(viewModel.currentPage == .welcome, "There is no access page to move to")
        await viewModel.performPrimaryAction()

        #expect(await service.requestAccessCallCount == 0)
        #expect(completions.count == 1)
    }

    @Test func doubleTapRequestsAccessOnce() async {
        // Limited access makes the request wait on the photo count, which the mock can hold.
        let service = MockPhotoPermissionService(status: .notDetermined, statusAfterRequest: .limited)
        let completions = CompletionCounter()
        let library = MockPhotoLibraryRepository()
        let (viewModel, _) = await makeViewModel(service, library: library, completions: completions)
        viewModel.advance()
        await library.holdNextAssetCount()

        let firstTap = Task { await viewModel.performPrimaryAction() }
        while await !library.isHoldingAssetCount {
            await Task.yield()
        }
        #expect(viewModel.isWorking)

        await viewModel.performPrimaryAction()
        #expect(await service.requestAccessCallCount == 1)
        #expect(completions.count == 0)

        await library.releaseHeldAssetCount()
        await firstTap.value
        #expect(await service.requestAccessCallCount == 1)
        #expect(completions.count == 1)
        #expect(viewModel.isWorking == false)
    }
}

@MainActor
final class CompletionCounter {
    var count = 0
}
