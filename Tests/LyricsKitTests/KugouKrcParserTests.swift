import XCTest
@testable import LyricsService

final class KugouKrcParserTests: XCTestCase {
    private func parse(translations: [[String]]) throws -> Lyrics {
        let header = KugouKrcHeaderFieldLanguage(
            content: [.init(language: 0, type: 1, lyricContent: translations)],
            version: 1
        )
        let encoded = try JSONEncoder().encode(header).base64EncodedString()
        let content = """
        [language:\(encoded)]
        [1000,500]<0,500,0>A
        [2000,500]<0,250,0>B<250,250,0>C
        """
        return try XCTUnwrap(Lyrics(kugouKrcContent: content))
    }

    func testTranslationStaysOnItsLineAlongsideWordTiming() throws {
        let lyrics = try parse(translations: [[], ["second", "line"]])
        XCTAssertNil(lyrics[0].attachments.translation())
        XCTAssertEqual(lyrics[1].attachments.translation(), "second line")
        XCTAssertEqual(lyrics[1].content, "BC")
        XCTAssertEqual(lyrics[1].attachments.timetag?.tags.map(\.timeMSec), [0, 250, 500])
        XCTAssertTrue(lyrics.metadata.hasTranslation)

        let reloaded = try XCTUnwrap(Lyrics(lyrics.description))
        XCTAssertEqual(reloaded[1].attachments.translation(), "second line")
    }

    func testEmptyAndExcessTranslationsDoNotMarkLyricsAsTranslated() throws {
        let lyrics = try parse(translations: [[], [""], ["extra"]])
        XCTAssertEqual(lyrics.count, 2)
        XCTAssertNil(lyrics[0].attachments.translation())
        XCTAssertNil(lyrics[1].attachments.translation())
        XCTAssertFalse(lyrics.metadata.hasTranslation)
    }
}
