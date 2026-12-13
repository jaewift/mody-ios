import CommonDomain
import ComposableArchitecture
import CoreAuthInterface
import CoreAnalyticsInterface
import CoreModyImage
import SwiftUI
import MyPage
import MyPageInterface

@main
struct MyPageDemoApp: App {
    @State private var navigator = MyPageDemoNavigator()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $navigator.path) {
                MyPageDemoRootScreen(navigator: navigator)
                    .toolbar(.hidden, for: .navigationBar)
                    .navigationDestination(for: MyPageDemoScreen.self) { screen in
                        switch screen {
                        case .notices:
                            MyPageDemoNoticeListScreen(navigator: navigator)
                                .toolbar(.hidden, for: .navigationBar)
                        case let .noticeDetail(noticeId):
                            MyPageDemoNoticeDetailScreen(noticeId: noticeId, navigator: navigator)
                                .toolbar(.hidden, for: .navigationBar)
                        }
                    }
            }
        }
    }
}

private enum MyPageDemoScreen: Hashable {
    case notices
    case noticeDetail(noticeId: Int)
}

/// 데모에서 공지 목록·상세 이동을 확인하기 위한 간단한 내비게이션입니다.
@MainActor
@Observable
private final class MyPageDemoNavigator {
    var path: [MyPageDemoScreen] = []

    let myPageUseCase = MyPageUseCase(myPageRepository: MyPageDemoRepository())

    func route(_ route: MyPageRoute) {
        guard route == .routeToNotices else { return }
        path.append(.notices)
    }

    func route(_ route: MyPageNoticeRoute) {
        switch route {
        case .back:
            _ = path.popLast()
        case let .routeToNoticeDetail(noticeId):
            path.append(.noticeDetail(noticeId: noticeId))
        }
    }
}

private struct MyPageDemoRootScreen: View {
    @State private var store: StoreOf<MyPageFeature>

    init(navigator: MyPageDemoNavigator) {
        _store = State(initialValue: Store(initialState: MyPageFeature.State()) {
            MyPageFeature(
                authUseCase: MyPageDemoAuthUseCase(),
                myPageUseCase: navigator.myPageUseCase,
                analyticsUseCase: MyPageDemoAnalyticsUseCase(),
                router: { [weak navigator] route in navigator?.route(route) },
                output: { _ in }
            )
        })
    }

    var body: some View {
        MyPageView(store: store, imageLoader: NukeRemoteImageLoader.shared)
    }
}

private struct MyPageDemoNoticeListScreen: View {
    @State private var store: StoreOf<NoticeListFeature>

    init(navigator: MyPageDemoNavigator) {
        _store = State(initialValue: Store(initialState: NoticeListFeature.State()) {
            NoticeListFeature(
                myPageUseCase: navigator.myPageUseCase,
                router: { [weak navigator] route in navigator?.route(route) }
            )
        })
    }

    var body: some View {
        NoticeListView(store: store)
    }
}

private struct MyPageDemoNoticeDetailScreen: View {
    @State private var store: StoreOf<NoticeDetailFeature>

    init(noticeId: Int, navigator: MyPageDemoNavigator) {
        _store = State(initialValue: Store(initialState: NoticeDetailFeature.State(noticeId: noticeId)) {
            NoticeDetailFeature(
                myPageUseCase: navigator.myPageUseCase,
                router: { [weak navigator] route in navigator?.route(route) }
            )
        })
    }

    var body: some View {
        NoticeDetailView(store: store)
    }
}

private struct MyPageDemoAnalyticsUseCase: AnalyticsUseCaseProtocol {
    func setUserID(_ userID: String) {}
    func setUserNickname(_ nickname: String) {}
    func reset() {}
    func log(_ event: AmplitudeLogEvent) {}
    func log(_ event: GoogleAnalyticsEvent) {}
    func viewDidLoad(screenName: String) {}
}

private struct MyPageDemoAuthUseCase: AuthUseCaseProtocol {
    func signIn(
        loginType: SocialLoginType,
        accessToken: String
    ) async throws -> AuthSession {
        throw CancellationError()
    }

    func getUserInfo(needUpdateKeyChain: Bool) async throws -> UserInfo {
        UserInfo(
            memberId: 0,
            nickname: "나는야화영",
            profileImageUrl: nil,
            daysTogether: 20,
            personalInfoCompleted: true,
            groupOnboardingCompleted: true,
            mainAccessible: true
        )
    }

    func logout() async throws {}

    func deleteAccount() async throws {}
    func getSocialLoginType() -> SocialLoginType? { nil }
}

private struct MyPageDemoRepository: MyPageRepositoryProtocol {
    func getMyPageProfile() async throws -> MyPageProfile {
        MyPageProfile(
            socialLoginType: .kakao,
            name: "김모디",
            birthDate: "2000-01-01"
        )
    }

    func updateMyPageProfile(
        _ request: MyPageProfileUpdateRequest
    ) async throws {}

    func getWeightRecord() async throws -> WeightRecord {
        WeightRecord(
            startWeightKg: 56,
            currentWeightKg: 53,
            targetWeightKg: 50
        )
    }

    func postRecordWeight(recordedOn: String, weightKg: Double) async throws {}

    func patchTargetWeight(_ targetWeightKg: Double) async throws -> Double {
        targetWeightKg
    }

    func postFeedback(type: FeedbackType, content: String) async throws {}

    func getNotices(cursor: Int?, size: Int) async throws -> NoticePage {
        NoticePage(
            notices: [
                NoticeSummary(noticeId: 1, title: "서비스 이용약관 개정 안내", publishedDate: "2026.11.20"),
                NoticeSummary(noticeId: 2, title: "v.2.3.0 업데이트 안내", publishedDate: "2026.11.20"),
                NoticeSummary(noticeId: 3, title: "주간 챌린지 개선 안내", publishedDate: "2026.11.20"),
                NoticeSummary(noticeId: 4, title: "알림 정책 변경 안내", publishedDate: "2026.11.20"),
                NoticeSummary(noticeId: 5, title: "서비스 점검 안내 (11/5)", publishedDate: "2026.11.20")
            ],
            nextCursor: nil,
            hasNext: false
        )
    }

    func getNoticeDetail(noticeId: Int) async throws -> NoticeDetail {
        NoticeDetail(
            noticeId: noticeId,
            title: "서비스 이용약관 개정 안내",
            content: Array(
                repeating: "안녕하세요, 모디 팀입니다.\n더 나은 서비스 제공을 위해 이용약관이 아래와 같이 개정될 예정입니다.",
                count: 3
            ).joined(separator: "\n\n") + "\n\n모디팀 드림",
            publishedDate: "2026.11.20"
        )
    }
}
