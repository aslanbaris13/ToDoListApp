import SwiftUI
import UIKit // Haptic feedback ve klavye gizleme için

// MARK: - Boş Liste Durumu İçin Yeni View
struct EmptyListView: View {
    @State private var animate = false

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "pencil.and.notepad")
                .resizable()
                .scaledToFit()
                .frame(width: 150, height: 150)
                .foregroundColor(.gray.opacity(0.6))
                .scaleEffect(animate ? 1.1 : 1.0)
                .offset(y: animate ? -7 : 0)
                .animation(
                    Animation.easeInOut(duration: 1.5)
                        .repeatForever(autoreverses: true),
                    value: animate
                )

            Text("Bugün yapacak bir şey yok gibi görünüyor! 🎉") // Emoji eklendi
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Text("Yeni bir görev eklemek için aşağıdaki '+' düğmesine dokunabilirsin.")
                .font(.headline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .onAppear {
            animate = true
        }
        .padding(.top, 100)
    }
}

// MARK: - Main ContentView
struct ContentView: View {
    // MARK: - Veriler
    @State private var tasks: [TaskItem] = []
    @State private var newTaskTitle = "" // Bu artık kullanılmayacak, AddTaskView yönetiyor
    @State private var showAddTaskSheet = false
    @State private var isEditingTask: TaskItem? = nil // Düzenlenecek görevi tutar

    var body: some View {
        NavigationView {
            ZStack {
                // Arka Plan Gradient (Daha Dinamik ve Canlı)
                LinearGradient(gradient: Gradient(colors: [
                    Color.accentColor.opacity(0.1),
                    Color.purple.opacity(0.15),
                    Color.pink.opacity(0.1)
                ]),
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Başlık alanı
                    Text("  ⏳YAPILACAKLAR⏳")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                        .padding(.horizontal)
                        .padding(.bottom, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // Görev Listesi veya Boş Mesaj
                    if tasks.isEmpty {
                        EmptyListView()
                    } else {
                        List {
                            ForEach(tasks) { task in
                                TaskRow(
                                    task: task,
                                    toggleCompletion: toggleCompletion,
                                    delete: deleteTask // Artık TaskItem alıyor
                                )
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .onTapGesture {
                                    isEditingTask = task // Göreve dokununca düzenleme modunu aç
                                    showAddTaskSheet = true
                                }
                            }
                            .onMove(perform: moveTask)
                            .onDelete(perform: deleteFromList)
                        }
                        .listStyle(.plain)
                        .padding(.horizontal, -10)
                        .padding(.bottom, 80)
                    }

                    Spacer()
                }
                .padding(.top, 20)

                // Floating Ekleme Butonu
                VStack {
                    Spacer()
                    Button(action: {
                        isEditingTask = nil // Yeni görev eklerken düzenleme modunu sıfırla
                        showAddTaskSheet = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(Color.accentColor)
                            .background(Circle().fill(Color.white).shadow(radius: 8))
                    }
                    .padding(.bottom, 20)
                    .padding(.trailing, 20)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
            // Sayfa açıldığında veya kapatıldığında gösterilecek Sheet
            .sheet(isPresented: $showAddTaskSheet) {
                            // Burada isEditingTask?.dueDate'in saat bileşeni varsa, includeTime'ı true başlatırız.
                            // Aksi takdirde false.
                            let initialIncludeTime = isEditingTask?.dueDate != nil && Calendar.current.component(.hour, from: isEditingTask!.dueDate!) != 0
                                                     && Calendar.current.component(.minute, from: isEditingTask!.dueDate!) != 0

                            AddTaskView(
                                newTaskTitle: isEditingTask?.title ?? "",
                                selectedCategory: isEditingTask?.category ?? "Genel",
                                dueDate: isEditingTask?.dueDate,
                                includeTime: initialIncludeTime, // Yeni parametre
                                isEditing: isEditingTask != nil,
                                onSave: { title, category, dueDate in
                                    if let editingTask = isEditingTask {
                                        updateTask(oldTask: editingTask, newTitle: title, newCategory: category, newDueDate: dueDate)
                                    } else {
                                        addTask(title: title, category: category, dueDate: dueDate)
                                    }
                                    showAddTaskSheet = false
                                },
                                onCancel: {
                                    showAddTaskSheet = false
                                }
                            )
                        }
            .navigationBarHidden(true)
            .onAppear(perform: loadTasks)
        }
    }

    // MARK: - Fonksiyonlar
    // addTask fonksiyonu artık parametre alıyor
    private func addTask(title: String, category: String, dueDate: Date?) {
        let newTask = TaskItem(title: title, dueDate: dueDate, category: category)
        withAnimation {
            tasks.append(newTask)
        }
        saveTasks()
        let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
        impactHeavy.impactOccurred()
    }

    private func updateTask(oldTask: TaskItem, newTitle: String, newCategory: String, newDueDate: Date?) {
        if let index = tasks.firstIndex(where: { $0.id == oldTask.id }) {
            var updatedTask = tasks[index]
            updatedTask.title = newTitle
            updatedTask.category = newCategory
            updatedTask.dueDate = newDueDate
            withAnimation {
                tasks[index] = updatedTask
            }
            saveTasks()
            let impactMed = UIImpactFeedbackGenerator(style: .medium)
            impactMed.impactOccurred()
        }
    }

    private func deleteTask(_ task: TaskItem) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            withAnimation {
                tasks.remove(at: index)
            }
            saveTasks()
            let notification = UINotificationFeedbackGenerator()
            notification.notificationOccurred(.success)
        }
    }

    // List'in onDelete modifier'ı için
    private func deleteFromList(at offsets: IndexSet) {
        withAnimation {
            tasks.remove(atOffsets: offsets)
        }
        saveTasks()
        let notification = UINotificationFeedbackGenerator()
        notification.notificationOccurred(.success)
    }

    // Görevleri sürükle-bırak ile taşıma
    private func moveTask(from source: IndexSet, to destination: Int) {
        withAnimation {
            tasks.move(fromOffsets: source, toOffset: destination)
        }
        saveTasks()
    }

    private func toggleCompletion(_ task: TaskItem) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].isCompleted.toggle()
            saveTasks()
            let impactLight = UIImpactFeedbackGenerator(style: .light)
            impactLight.impactOccurred()
            if tasks[index].isCompleted {
                // Görev tamamlandığında konfeti benzeri bir animasyon için buraya kod eklenebilir.
                // Örneğin, dış bir kütüphane (örneğin ConfettiView) veya özel bir ParticleEmitterView.
                // SwiftUI'ın yerleşik bir konfeti modifikasyonu şu anda yok (iOS 15'e kadar).
                // Basitçe bir çıktı verelim:
                print("Görev tamamlandı! 🎉")
            }
        }
    }

    private func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: "tasks")
        }
    }

    private func loadTasks() {
        guard let data = UserDefaults.standard.data(forKey: "tasks") else { return }
        
        do {
            let savedTasks = try JSONDecoder().decode([TaskItem].self, from: data)
            tasks = savedTasks
        } catch {
            print("Veri çözülemedi: \(error.localizedDescription)")
            UserDefaults.standard.removeObject(forKey: "tasks")
            tasks = [] // Bozuk veriyi sil ve boş bir liste ile başla
        }
    }
}

// MARK: - Önizleme
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
