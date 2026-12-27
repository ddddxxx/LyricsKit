import XCTest
import LyricsService

final class DurationQualityTests: XCTestCase {
    private func score(duration: String) -> Double {
        let lyrics = Lyrics(lines: [], idTags: [.title: "Title", .artist: "Artist", .length: duration])
        lyrics.metadata.searchRequest = LyricsSearchRequest(
            searchTerm: .info(title: "Title", artist: "Artist"), duration: 180
        )
        return lyrics.quality
    }

    func testCloserDurationsRankHigherUpToTheCutoff() {
        let scores = ["180", "181", "185", "189.9", "190"].map { score(duration: $0) }
        for (closer, farther) in zip(scores, scores.dropFirst()) {
            XCTAssertGreaterThan(closer, farther)
        }
        XCTAssertEqual(score(duration: "190"), score(duration: "200"))
    }

    func testShorterAndLongerCandidatesAreTreatedEqually() {
        XCTAssertEqual(score(duration: "175"), score(duration: "185"))
        XCTAssertEqual(score(duration: "170"), score(duration: "190"))
    }
}
