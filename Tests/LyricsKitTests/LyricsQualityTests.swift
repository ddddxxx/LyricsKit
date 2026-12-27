import XCTest
import LyricsService

final class LyricsQualityTests: XCTestCase {
    private func score(title: String, artist: String, term: LyricsSearchRequest.SearchTerm) -> Double {
        let lyrics = Lyrics(lines: [], idTags: [.title: title, .artist: artist])
        lyrics.metadata.searchRequest = LyricsSearchRequest(searchTerm: term, duration: 180)
        return lyrics.quality
    }

    func testSingleExactMatchIsFiniteAndImprovesRanking() {
        let term = LyricsSearchRequest.SearchTerm.info(title: "Example", artist: "Artist")
        let fuzzy = score(title: "Example (Live)", artist: "Artist feat. B", term: term)
        let both = score(title: "Example", artist: "Artist", term: term)
        let titleOnly = score(title: "Example", artist: "Artist feat. B", term: term)
        let artistOnly = score(title: "Example (Live)", artist: "Artist", term: term)

        for single in [titleOnly, artistOnly] {
            XCTAssertTrue(single.isFinite)
            XCTAssertGreaterThan(single, fuzzy)
            XCTAssertLessThan(single, both)
        }
    }

    func testKeywordMatchingOnlyOneFieldIsFinite() {
        let term = LyricsSearchRequest.SearchTerm.keyword("Example")
        XCTAssertTrue(score(title: "Example", artist: "Artist", term: term).isFinite)
        XCTAssertTrue(score(title: "Other", artist: "Example", term: term).isFinite)
    }
}
