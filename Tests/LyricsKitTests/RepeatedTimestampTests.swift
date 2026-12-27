import XCTest
import LyricsCore

final class RepeatedTimestampTests: XCTestCase {
    func testAttachmentsApplyToEveryTimestamp() throws {
        let lyrics = try XCTUnwrap(Lyrics("""
        [00:01][00:05.500]AB
        [00:01][00:05.500][tr:en]translation
        [00:01][00:05.500][tt]<0,0><250,1><500,2>
        [00:08]C
        """))

        XCTAssertEqual(lyrics.map(\.position), [1, 5.5, 8])
        for line in lyrics.prefix(2) {
            XCTAssertEqual(line.attachments[.translation(languageCode: "en")], "translation")
            XCTAssertEqual(line.attachments.timetag?.tags.map(\.timeMSec), [0, 250, 500])
        }
        XCTAssertNil(lyrics.last?.attachments.translation())
        XCTAssertNil(lyrics.last?.attachments.timetag)
    }

    func testRepeatedTextDoesNotCreateAnAttachmentFromTheLastTimestamp() throws {
        let lyrics = try XCTUnwrap(Lyrics("[00:01][00:05]AB"))
        XCTAssertEqual(lyrics.map(\.content), ["AB", "AB"])
        XCTAssertTrue(lyrics.metadata.attachmentTags.isEmpty)
    }
}
