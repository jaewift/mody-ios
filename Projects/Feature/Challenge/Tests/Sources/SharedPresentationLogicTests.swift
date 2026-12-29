import CommonDomain
import Foundation
import Util
import XCTest

final class SharedPresentationLogicTests: XCTestCase {
    func testRemoteImageURLTrimsWhitespace() {
        XCTAssertEqual(
            URL(remoteImageString: " https://example.com/a.jpg\n")?.absoluteString,
            "https://example.com/a.jpg"
        )
    }

    func testRemoteImageURLEncodesNonASCIICharacters() {
        XCTAssertEqual(
            URL(remoteImageString: "https://example.com/사진 1.jpg")?.absoluteString,
            "https://example.com/%EC%82%AC%EC%A7%84%201.jpg"
        )
    }

    func testRemoteImageURLReturnsNilForMissingOrBlankString() {
        XCTAssertNil(URL(remoteImageString: nil))
        XCTAssertNil(URL(remoteImageString: ""))
        XCTAssertNil(URL(remoteImageString: "  \n"))
    }

    func testDefaultAvatarIsStableForMemberAndCoversEveryCase() {
        XCTAssertEqual(DefaultAvatar.assigned(toMemberID: 7), DefaultAvatar.assigned(toMemberID: 7))
        XCTAssertEqual(
            (0..<DefaultAvatar.allCases.count).map(DefaultAvatar.assigned(toMemberID:)),
            DefaultAvatar.allCases
        )
        XCTAssertEqual(DefaultAvatar.assigned(toMemberID: -1), DefaultAvatar.allCases[1])
    }

    func testDisplayErrorUsesFallbackOnlyForServerError() {
        let serverError = NetworkError.serverError(code: "E1", message: "raw", fallback: .notFound)

        XCTAssertEqual(serverError.displayError, .notFound)
        XCTAssertEqual(NetworkError.timeout.displayError, .timeout)
    }
}
