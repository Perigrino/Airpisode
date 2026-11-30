import XCTest
@testable import Airpisode

final class LibraryArchiveTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)  // fixed "today"
    private let day: TimeInterval = 86_400

    private func makeLibrary() -> Library {
        var library = Library()
        library.titles["tv-1"] = Title(
            tmdbID: 1, mediaType: .tv, name: "Soon", overview: "", posterPath: nil,
            firstAirDate: nil, tvStatus: "Returning Series", seasons: [], lastRefreshed: nil
        )
        library.titles["tv-2"] = Title(
            tmdbID: 2, mediaType: .tv, name: "Distant", overview: "", posterPath: nil,
            firstAirDate: nil, tvStatus: "Returning Series", seasons: [], lastRefreshed: nil
        )
        library.titles["tv-3"] = Title(
            tmdbID: 3, mediaType: .tv, name: "Ended", overview: "", posterPath: nil,
            firstAirDate: nil, tvStatus: "Ended", seasons: [], lastRefreshed: nil
        )
        library.titles["tv-4"] = Title(
            tmdbID: 4, mediaType: .tv, name: "Premiere", overview: "", posterPath: nil,
            firstAirDate: nil, tvStatus: "Returning Series", seasons: [], lastRefreshed: nil
        )
        library.titles["tv-5"] = Title(
            tmdbID: 5, mediaType: .tv, name: "FarPremiere", overview: "", posterPath: nil,
            firstAirDate: nil, tvStatus: "Returning Series", seasons: [], lastRefreshed: nil
        )

        // Soon: an unwatched episode in 10 days (inside four weeks).
        library.episodes["tv-1"] = [Episode(
            tmdbID: 1, seasonNumber: 1, episodeNumber: 2, name: "Next",
            overview: nil, airDate: now + 10 * day, stillPath: nil
        )]

        // Distant: an unwatched episode 6 weeks out (outside the window).
        library.episodes["tv-2"] = [Episode(
            tmdbID: 2, seasonNumber: 1, episodeNumber: 2, name: "Later",
            overview: nil, airDate: now + 42 * day, stillPath: nil
        )]

        // Ended: only a past episode, watched and gone.
        library.episodes["tv-3"] = [Episode(
            tmdbID: 3, seasonNumber: 1, episodeNumber: 1, name: "Finale",
            overview: nil, airDate: now - 60 * day, stillPath: nil
        )]

        // Premiere: no fetched episodes, but nextAiring is in 2 weeks.
        library.titles["tv-4"]?.nextAiring = Episode(
            tmdbID: 4, seasonNumber: 2, episodeNumber: 1, name: "Return",
            overview: nil, airDate: now + 14 * day, stillPath: nil
        )

        // FarPremiere: nextAiring is 6 weeks out (outside the window).
        library.titles["tv-5"]?.nextAiring = Episode(
            tmdbID: 5, seasonNumber: 2, episodeNumber: 1, name: "Later Return",
            overview: nil, airDate: now + 42 * day, stillPath: nil
        )

        library.entries = (1...5).map {
            WatchlistEntry(tmdbID: $0, mediaType: .tv, addedAt: now - 5 * day, isTrackingEnabled: true)
        }
        return library
    }

    func testEpisodeInsideFourWeeksIsActive() {
        let library = makeLibrary()
        XCTAssertTrue(library.hasUpcomingWithinFourWeeks(titleID: "tv-1", now: now))
    }

    func testEpisodeOutsideFourWeeksIsArchived() {
        let library = makeLibrary()
        XCTAssertFalse(library.hasUpcomingWithinFourWeeks(titleID: "tv-2", now: now))
    }

    func testShowWithNoUpcomingEpisodesIsArchived() {
        let library = makeLibrary()
        XCTAssertFalse(library.hasUpcomingWithinFourWeeks(titleID: "tv-3", now: now))
    }

    func testNextAiringInsideFourWeeksIsActive() {
        let library = makeLibrary()
        XCTAssertTrue(library.hasUpcomingWithinFourWeeks(titleID: "tv-4", now: now))
    }

    func testNextAiringOutsideFourWeeksIsArchived() {
        let library = makeLibrary()
        XCTAssertFalse(library.hasUpcomingWithinFourWeeks(titleID: "tv-5", now: now))
    }

    /// A show that was archived restores automatically once its episode moves inside
    /// the window: the predicate is derived, so a date change flips the result.
    func testShowRestoresWhenEpisodeMovesInsideWindow() {
        var library = makeLibrary()
        XCTAssertFalse(library.hasUpcomingWithinFourWeeks(titleID: "tv-2", now: now))
        library.episodes["tv-2"] = [Episode(
            tmdbID: 2, seasonNumber: 1, episodeNumber: 2, name: "Moved",
            overview: nil, airDate: now + 3 * day, stillPath: nil
        )]
        XCTAssertTrue(library.hasUpcomingWithinFourWeeks(titleID: "tv-2", now: now))
    }

    /// Watching the only upcoming episode removes it from the "next" set, archiving the show.
    func testWatchingNextEpisodeArchivesTheShow() {
        var library = makeLibrary()
        XCTAssertTrue(library.hasUpcomingWithinFourWeeks(titleID: "tv-1", now: now))
        library.watchedEpisodes.insert("1-s1e2")
        XCTAssertFalse(library.hasUpcomingWithinFourWeeks(titleID: "tv-1", now: now))
    }

    /// The boundary is inclusive: an episode exactly four weeks away still counts.
    func testExactlyFourWeeksAwayIsActive() {
        var library = makeLibrary()
        library.episodes["tv-2"] = [Episode(
            tmdbID: 2, seasonNumber: 1, episodeNumber: 2, name: "Edge",
            overview: nil, airDate: now + 28 * day, stillPath: nil
        )]
        XCTAssertTrue(library.hasUpcomingWithinFourWeeks(titleID: "tv-2", now: now))
    }
}