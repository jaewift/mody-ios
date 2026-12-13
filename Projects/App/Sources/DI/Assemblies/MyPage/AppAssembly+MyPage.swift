//
//  AppAssembly+MyPage.swift
//  Mody
//
//  Created by 김동준 on 6/30/26
//

import Swinject
import CoreAnalyticsInterface
import CoreAuthInterface
import CoreCameraInterface
import CoreModyImageInterface
import CoreNetworkInterface
import MyPageInterface
import MyPage

extension AppAssembly {
    func assembleMyPageFeature(in container: Container) {
        container.register(MyPageRepositoryProtocol.self) { resolver in
            let network: CoreNetworkProtocol = resolver.resolve()

            return MyPageRepository(network: network)
        }

        container.register(MyPageUseCase.self) { resolver in
            let myPageRepository: MyPageRepositoryProtocol = resolver.resolve()

            return MyPageUseCase(myPageRepository: myPageRepository)
        }

        container.register(MyPageFeature.self) { (
            resolver: Resolver,
            arguments: (MyPageRouter, MyPageOutputHandler)
        ) in
            let (router, outputHandler) = arguments
            let authUseCase: AuthUseCaseProtocol = resolver.resolve()
            let myPageUseCase: MyPageUseCase = resolver.resolve()
            let analyticsUseCase: AnalyticsUseCaseProtocol = resolver.resolve()

            return MyPageFeature(
                authUseCase: authUseCase,
                myPageUseCase: myPageUseCase,
                analyticsUseCase: analyticsUseCase,
                router: { [weak router] route in
                    router?.route(from: route)
                },
                output: { [weak outputHandler] output in
                    outputHandler?.handle(output: output)
                }
            )
        }

        container.register(NoticeListFeature.self) { (resolver: Resolver, router: MyPageNoticeRouter) in
            NoticeListFeature(
                myPageUseCase: resolver.resolve(),
                router: { [weak router] route in
                    router?.route(from: route)
                }
            )
        }

        container.register(NoticeDetailFeature.self) { (resolver: Resolver, router: MyPageNoticeRouter) in
            NoticeDetailFeature(
                myPageUseCase: resolver.resolve(),
                router: { [weak router] route in
                    router?.route(from: route)
                }
            )
        }

        container.register(MyPageBuildable.self) { resolver in
            let imageLoader: RemoteImageLoading = resolver.resolve()
            let cameraCaptureBuilder: CameraCaptureBuildable = resolver.resolve()

            return MyPageBuilder(
                makeMyPageFeature: { router, outputHandler in
                    resolver.resolve(argument: (router, outputHandler))
                },
                makeProfileFeature: { router, outputHandler in
                    resolver.resolve(argument: (router, outputHandler))
                },
                makeNotificationSettingsFeature: { router in
                    resolver.resolve(argument: router)
                },
                makeGroupSettingsFeature: { router, outputHandler in
                    resolver.resolve(argument: (router, outputHandler))
                },
                makeHealthDataSettingsFeature: { router in
                    resolver.resolve(argument: router)
                },
                makeNoticeListFeature: { router in
                    resolver.resolve(argument: router)
                },
                makeNoticeDetailFeature: { router in
                    resolver.resolve(argument: router)
                },
                imageLoader: imageLoader,
                cameraCaptureBuilder: cameraCaptureBuilder
            )
        }
    }
}
