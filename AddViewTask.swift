import SwiftUI

struct AddTaskView: View {
    @Environment(\.presentationMode) var presentationMode
    
    @State var newTaskTitle: String
    @State var selectedCategory: String
    @State var dueDate: Date?
    @State var includeTime: Bool
    
    let isEditing: Bool

    var onSave: (String, String, Date?) -> Void
    var onCancel: () -> Void

    let categories = ["Genel", "İş", "Kişisel", "Alışveriş", "Eğitim"]

    // BU INIT BLOĞU VE PARAMETRELERİ KESİNLİKLE DOĞRU VE TAM OLMALI!
    init(newTaskTitle: String, selectedCategory: String, dueDate: Date?, includeTime: Bool, isEditing: Bool, onSave: @escaping (String, String, Date?) -> Void, onCancel: @escaping () -> Void) {
        _newTaskTitle = State(initialValue: newTaskTitle)
        _selectedCategory = State(initialValue: selectedCategory)
        _dueDate = State(initialValue: dueDate)
        _includeTime = State(initialValue: includeTime)
        self.isEditing = isEditing
        self.onSave = onSave
        self.onCancel = onCancel
    }

    // BU BODY BLOĞUNUN KESİNLİKLE VAR OLDUĞUNDAN EMİN OL!
    var body: some View { // <-- BURADA `var body: some View {` satırı OLMALI
        NavigationView {
            Form {
                Section(header: Text("Görev Detayları")) {
                    TextField("Görev başlığını gir...", text: $newTaskTitle)
                    
                    Picker("Kategori", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle(isOn: Binding<Bool>(
                        get: { dueDate != nil },
                        set: { enable in
                            if enable {
                                dueDate = Date()
                                includeTime = true
                            } else {
                                dueDate = nil
                                includeTime = false
                            }
                        }
                    )) {
                        Text("Son Tarih Ekle")
                    }

                    if dueDate != nil {
                        DatePicker("Son Tarih", selection: Binding<Date>(
                            get: { dueDate ?? Date() },
                            set: { newValue in
                                // Tarihi değiştirirken saati koru veya yeniden ayarla
                                if let existingDate = dueDate {
                                    let calendar = Calendar.current
                                    let hour = calendar.component(.hour, from: existingDate)
                                    let minute = calendar.component(.minute, from: existingDate)
                                    var newComponents = calendar.dateComponents([.year, .month, .day], from: newValue)
                                    newComponents.hour = hour
                                    newComponents.minute = minute
                                    dueDate = calendar.date(from: newComponents) ?? newValue
                                } else {
                                    dueDate = newValue
                                }
                            }
                        ), displayedComponents: .date)
                        
                        Toggle(isOn: $includeTime) {
                            Text("Saat Ekle")
                        }

                        if includeTime {
                            DatePicker("Saat", selection: Binding<Date>(
                                get: { dueDate ?? Date() },
                                set: { newValue in
                                    // Saati değiştirirken tarihi koru
                                    let calendar = Calendar.current
                                    let year = calendar.component(.year, from: dueDate ?? Date())
                                    let month = calendar.component(.month, from: dueDate ?? Date())
                                    let day = calendar.component(.day, from: dueDate ?? Date())
                                    var newComponents = calendar.dateComponents([.hour, .minute], from: newValue)
                                    newComponents.year = year
                                    newComponents.month = month
                                    newComponents.day = day
                                    dueDate = calendar.date(from: newComponents) ?? newValue
                                }
                            ), displayedComponents: .hourAndMinute)
                        }
                    }
                }
            }
            .navigationTitle(isEditing ? "Görevi Düzenle" : "Yeni Görev Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        onCancel()
                        let impactSoft = UIImpactFeedbackGenerator(style: .light)
                        impactSoft.impactOccurred()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kaydet") {
                        // Eğer saat ekleme kapalıysa, dueDate'daki saat kısmını sıfırla
                        if !includeTime, var dDate = dueDate {
                            let calendar = Calendar.current
                            dDate = calendar.startOfDay(for: dDate) // Saati 00:00:00 yapar
                            onSave(newTaskTitle, selectedCategory, dDate)
                        } else {
                            onSave(newTaskTitle, selectedCategory, dueDate)
                        }
                        
                        let impactMed = UIImpactFeedbackGenerator(style: .medium)
                        impactMed.impactOccurred()
                    }
                    .disabled(newTaskTitle.isEmpty)
                }
            }
        }
    }
}
