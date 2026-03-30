import Foundation
import SwiftData

struct LessonRepository {
    let context: ModelContext

    func allLessons() throws -> [Lesson] {
        var descriptor = FetchDescriptor<Lesson>(sortBy: [SortDescriptor(\.number)])
        descriptor.fetchLimit = 200
        return try context.fetch(descriptor)
    }

    func lesson(id: String) throws -> Lesson? {
        let descriptor = FetchDescriptor<Lesson>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
    }

    @MainActor
    func toggleCompleted(_ lesson: Lesson) throws {
        lesson.isCompleted.toggle()
        lesson.completedAt = lesson.isCompleted ? .now : nil

        let progressRepo = ProgressRepository(context: context)
        let progress = try progressRepo.currentProgress()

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
