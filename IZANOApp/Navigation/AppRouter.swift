import Observation

@Observable
@MainActor
final class AppRouter {
    var selection: SidebarItem = .start
    var selectedLessonID: String?
    var selectedKanjiID: String?
}
