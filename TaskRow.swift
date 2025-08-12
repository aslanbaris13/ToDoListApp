import SwiftUI
import UIKit

struct TaskRow: View {
    let task: TaskItem
    var toggleCompletion: (TaskItem) -> Void
    var delete: (TaskItem) -> Void

    var body: some View {
        HStack {
            Button(action: {
                toggleCompletion(task)
                let impactMed = UIImpactFeedbackGenerator(style: .medium)
                impactMed.impactOccurred()
            }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(task.isCompleted ? .green : Color.accentColor)
                    .animation(.easeInOut, value: task.isCompleted)
            }
            .buttonStyle(PlainButtonStyle())

            Text(task.title)
                .font(.body)
                .strikethrough(task.isCompleted, color: .gray)
                .foregroundColor(task.isCompleted ? .gray : .primary)
                .animation(.easeInOut, value: task.isCompleted)

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                if let dueDate = task.dueDate, !task.isCompleted {
                    Text(dueDate, formatter: Self.dateTimeFormatter) // Burası değişti: dateTimeFormatter kullanıldı
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                Text(task.category)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(categoryColor(task.category))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(categoryColor(task.category).opacity(0.1))
                    .cornerRadius(5)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 5)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(task.isCompleted ? Color.green.opacity(0.7) : Color.clear, lineWidth: 2)
        )
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                delete(task)
                let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
                impactHeavy.impactOccurred()
            } label: {
                Label("Sil", systemImage: "trash.fill")
            }
            .tint(.red)
        }
        .swipeActions(edge: .leading, allowsFullSwipe: false) {
            Button {
                toggleCompletion(task)
                let impactMed = UIImpactFeedbackGenerator(style: .medium)
                impactMed.impactOccurred()
            } label: {
                Label(task.isCompleted ? "Geri Al" : "Tamamla", systemImage: task.isCompleted ? "arrow.uturn.backward" : "checkmark")
            }
            .tint(task.isCompleted ? .orange : .green)
        }
    }

    // Yeni: Hem tarih hem de saat gösteren formatlayıcı
    static let dateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short // Tarihi kısa formatta
        formatter.timeStyle = .short // Saati kısa formatta
        return formatter
    }()

    // Mevcut tarih formatlayıcıyı da tutabiliriz eğer sadece tarih göstermek istediğimiz yerler olursa
    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter
    }()

    func categoryColor(_ category: String) -> Color {
        switch category {
        case "İş": return .orange
        case "Kişisel": return .blue
        case "Alışveriş": return .purple
        case "Eğitim": return .teal
        default: return .gray
        }
    }
}
