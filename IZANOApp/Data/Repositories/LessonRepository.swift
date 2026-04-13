import Foundation
import SwiftData

struct LessonRepository {
    let context: ModelContext

    func allLessons(for profileID: String) throws -> [Lesson] {
        var descriptor = FetchDescriptor<Lesson>(
            predicate: #Predicate { $0.profile?.id == profileID },
            sortBy: [SortDescriptor(\.number)]
        )
        descriptor.fetchLimit = 200
        return try context.fetch(descriptor)
    }

    func lesson(id: String, profileID: String) throws -> Lesson? {
        let descriptor = FetchDescriptor<Lesson>(
            predicate: #Predicate { $0.id == id && $0.profile?.id == profileID }
        )
        return try context.fetch(descriptor).first
    }

    @MainActor
    func toggleCompleted(_ lesson: Lesson) throws {
        guard let profileID = lesson.profile?.id else {
            throw RepositoryError.missingProfile
        }
        
        lesson.isCompleted.toggle()
        lesson.completedAt = lesson.isCompleted ? .now : nil

        let progress = try ProgressRepository(context: context).currentProgress(for: profileID)

        if lesson.isCompleted {
            if !progress.lessonsCompleted.contains(lesson.id) {
                progress.lessonsCompleted.append(lesson.id)
            }
            progress.recordStudySession()
        } else {
            progress.lessonsCompleted.removeAll { $0 == lesson.id }
        }

        try context.save()
    }
}
