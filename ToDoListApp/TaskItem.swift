//
//  TaskItem.swift
//  ToDoListApp
//
//  Created by Barış Aslan on 16.07.2025.
//

import Foundation

struct TaskItem: Identifiable, Codable {
    let id: UUID
    var title: String
    var isCompleted: Bool = false
    var creationDate: Date = Date() // Oluşturulma tarihi eklendi
    var dueDate: Date? // Son tarih (opsiyonel) eklendi
    var category: String = "Genel" // Kategori eklendi

    init(id: UUID = UUID(), title: String, isCompleted: Bool = false, creationDate: Date = Date(), dueDate: Date? = nil, category: String = "Genel") {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.creationDate = creationDate
        self.dueDate = dueDate
        self.category = category
    }
}
