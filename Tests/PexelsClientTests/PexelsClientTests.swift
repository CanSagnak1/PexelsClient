import XCTest
@testable import PexelsClient

final class PexelsClientTests: XCTestCase {

    func testAttributionHtmlHelper() throws {
        let photo = Photo(
            id: 1,
            width: 100,
            height: 100,
            url: URL(string: "https://www.pexels.com/photo/1")!,
            photographer: "Test User",
            photographerUrl: URL(string: "https://www.pexels.com/@testuser")!,
            photographerId: 101,
            avgColor: "#FFFFFF",
            src: PhotoSrc(
                original: URL(string: "https://.../original.jpg")!,
                large2x: URL(string: "https://.../large2x.jpg")!,
                large: URL(string: "https://.../large.jpg")!,
                medium: URL(string: "https://.../medium.jpg")!,
                small: URL(string: "https://.../small.jpg")!,
                portrait: URL(string: "https://.../portrait.jpg")!,
                landscape: URL(string: "https://.../landscape.jpg")!,
                tiny: URL(string: "https://.../tiny.jpg")!
            ),
            alt: "A test photo."
        )
        
        let expectedHtml = "This <a href=\"https://www.pexels.com/photo/1\">Photo</a> was taken by <a href=\"https://www.pexels.com/@testuser\">Test User</a> on Pexels."
        
        let actualHtml = photo.getAttributionHtml()
        
        XCTAssertEqual(actualHtml, expectedHtml, "Oluşturulan atıf HTML'i beklenenden farklı.")
    }

    func testExampleClientInitialization() {
        let apiKey = "YOUR_API_KEY"
        let client = PexelsClient(apiKey: apiKey)
        
        XCTAssertNotNil(client)
        XCTAssertNotNil(client.photos)
    }
}
