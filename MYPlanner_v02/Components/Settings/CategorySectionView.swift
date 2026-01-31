//
//  CategorySectionView.swift
//  MYPlanner_v02
//
//  Settings section for managing schedule categories
//  Supports add, edit, delete, and reorder operations
//

import SwiftUI
import SwiftData

struct CategorySectionView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CustomCategory.order) private var categories: [CustomCategory]

    @State private var showAddSheet = false
    @State private var editingCategory: CustomCategory?
    @State private var showDeleteAlert = false
    @State private var categoryToDelete: CustomCategory?
    @State private var schedulesAffectedCount: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Text("카테고리 관리")
                    .font(.appSubheading)
                    .foregroundColor(.textPrimary)

                Spacer()

                Button {
                    showAddSheet = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text("추가")
                    }
                    .font(.appSmall)
                    .foregroundColor(.accentCyan)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.accentCyan.opacity(0.15))
                    .cornerRadius(8)
                }
            }

            // Category List
            VStack(spacing: 0) {
                ForEach(categories) { category in
                    categoryRow(category)

                    if category.id != categories.last?.id {
                        Divider()
                            .background(Color.strokeDark)
                    }
                }
            }
            .background(Color.cardBackground)
            .cornerRadius(12)

            // Footer
            Text("최소 1개의 카테고리가 필요합니다. 삭제 시 해당 카테고리의 일정은 '기타'로 이전됩니다.")
                .font(.appSmall)
                .foregroundColor(.textMuted)
                .padding(.horizontal, 4)
        }
        .padding(16)
        .background(Color.strokeDark.opacity(0.3))
        .cornerRadius(16)
        .sheet(isPresented: $showAddSheet) {
            CategoryEditSheet(mode: .add) { name, englishName, icon, color in
                addCategory(name: name, englishName: englishName, icon: icon, color: color)
            }
        }
        .sheet(item: $editingCategory) { category in
            CategoryEditSheet(
                mode: .edit(category),
                initialName: category.name,
                initialEnglishName: category.englishName,
                initialIcon: category.iconName,
                initialColor: category.colorHex
            ) { name, englishName, icon, color in
                updateCategory(category, name: name, englishName: englishName, icon: icon, color: color)
            }
        }
        .alert("카테고리 삭제", isPresented: $showDeleteAlert) {
            Button("삭제", role: .destructive) {
                if let category = categoryToDelete {
                    deleteCategory(category)
                }
            }
            Button("취소", role: .cancel) {
                categoryToDelete = nil
                schedulesAffectedCount = 0
            }
        } message: {
            if schedulesAffectedCount > 0 {
                Text("'\(categoryToDelete?.name ?? "")'를 삭제하시겠습니까?\n\n이 카테고리를 사용하는 \(schedulesAffectedCount)개의 일정이 '기타' 카테고리로 이전됩니다.")
            } else {
                Text("'\(categoryToDelete?.name ?? "")'를 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.")
            }
        }
        .onAppear {
            initializeCategoriesIfNeeded()
        }
    }

    // MARK: - Category Row

    private func categoryRow(_ category: CustomCategory) -> some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: category.iconName)
                .font(.system(size: 16))
                .foregroundColor(category.color)
                .frame(width: 32, height: 32)
                .background(category.color.opacity(0.15))
                .cornerRadius(8)

            // Name
            VStack(alignment: .leading, spacing: 2) {
                Text(category.name)
                    .font(.appBody)
                    .foregroundColor(.textPrimary)

                Text(category.englishName)
                    .font(.appSmall)
                    .foregroundColor(.textMuted)
            }

            Spacer()

            // Default badge
            if category.isDefault {
                Text("기본")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.textMuted)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.strokeDark)
                    .cornerRadius(4)
            }

            // Edit button
            Button {
                editingCategory = category
            } label: {
                Image(systemName: "pencil")
                    .font(.system(size: 14))
                    .foregroundColor(.textSecondary)
            }

            // Delete button (마지막 카테고리만 보호)
            if categories.count > 1 {
                Button {
                    let service = CategoryService(modelContext: modelContext)
                    schedulesAffectedCount = service.countSchedulesUsingCategory(category)
                    categoryToDelete = category
                    showDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundColor(.accentRecording)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Actions

    private func initializeCategoriesIfNeeded() {
        let service = CategoryService(modelContext: modelContext)
        service.initializeDefaultCategories()
    }

    private func addCategory(name: String, englishName: String, icon: String, color: String) {
        let service = CategoryService(modelContext: modelContext)
        service.addCategory(name: name, englishName: englishName, iconName: icon, colorHex: color)
    }

    private func updateCategory(_ category: CustomCategory, name: String, englishName: String, icon: String, color: String) {
        let service = CategoryService(modelContext: modelContext)
        service.updateCategory(category, name: name, englishName: englishName, iconName: icon, colorHex: color)
    }

    private func deleteCategory(_ category: CustomCategory) {
        let service = CategoryService(modelContext: modelContext)
        _ = service.deleteCategory(category)
        categoryToDelete = nil
    }
}

// MARK: - Category Edit Sheet

struct CategoryEditSheet: View {
    @Environment(\.dismiss) private var dismiss

    enum Mode: Identifiable {
        case add
        case edit(CustomCategory)

        var id: String {
            switch self {
            case .add: return "add"
            case .edit(let cat): return cat.id.uuidString
            }
        }
    }

    let mode: Mode
    let onSave: (String, String, String, String) -> Void

    @State private var name: String
    @State private var englishName: String
    @State private var selectedIcon: String
    @State private var selectedColor: String

    init(
        mode: Mode,
        initialName: String = "",
        initialEnglishName: String = "",
        initialIcon: String = "tag.fill",
        initialColor: String = "00D4FF",
        onSave: @escaping (String, String, String, String) -> Void
    ) {
        self.mode = mode
        self.onSave = onSave
        _name = State(initialValue: initialName)
        _englishName = State(initialValue: initialEnglishName)
        _selectedIcon = State(initialValue: initialIcon)
        _selectedColor = State(initialValue: initialColor)
    }

    private var title: String {
        switch mode {
        case .add: return "카테고리 추가"
        case .edit: return "카테고리 수정"
        }
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Preview
                        previewSection

                        // Name Input
                        nameSection

                        // Icon Selection
                        iconSection

                        // Color Selection
                        colorSection
                    }
                    .padding(16)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") {
                        dismiss()
                    }
                    .foregroundColor(.textSecondary)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        onSave(
                            name.trimmingCharacters(in: .whitespacesAndNewlines),
                            englishName.trimmingCharacters(in: .whitespacesAndNewlines),
                            selectedIcon,
                            selectedColor
                        )
                        dismiss()
                    }
                    .foregroundColor(.accentCyan)
                    .disabled(!isValid)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .preferredColorScheme(.dark)
    }

    // MARK: - Sections

    private var previewSection: some View {
        VStack(spacing: 12) {
            Text("미리보기")
                .font(.appSmall)
                .foregroundColor(.textMuted)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 12) {
                Image(systemName: selectedIcon)
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: selectedColor))
                    .frame(width: 44, height: 44)
                    .background(Color(hex: selectedColor).opacity(0.15))
                    .cornerRadius(10)

                VStack(alignment: .leading, spacing: 4) {
                    Text(name.isEmpty ? "카테고리 이름" : name)
                        .font(.appBodyMedium)
                        .foregroundColor(name.isEmpty ? .textMuted : .textPrimary)

                    Text(englishName.isEmpty ? "English Name" : englishName)
                        .font(.appSmall)
                        .foregroundColor(.textMuted)
                }

                Spacer()
            }
            .padding(16)
            .background(Color.cardBackground)
            .cornerRadius(12)
        }
    }

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("이름")
                .font(.appSmall)
                .foregroundColor(.textMuted)

            VStack(spacing: 12) {
                TextField("카테고리 이름 (한글)", text: $name)
                    .font(.appBody)
                    .foregroundColor(.textPrimary)
                    .padding(14)
                    .background(Color.cardBackground)
                    .cornerRadius(10)

                TextField("English Name (영문)", text: $englishName)
                    .font(.appBody)
                    .foregroundColor(.textPrimary)
                    .padding(14)
                    .background(Color.cardBackground)
                    .cornerRadius(10)
            }
        }
    }

    private var iconSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("아이콘")
                .font(.appSmall)
                .foregroundColor(.textMuted)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 5), spacing: 12) {
                ForEach(CustomCategory.availableIcons, id: \.self) { icon in
                    Button {
                        selectedIcon = icon
                    } label: {
                        Image(systemName: icon)
                            .font(.system(size: 18))
                            .foregroundColor(selectedIcon == icon ? Color(hex: selectedColor) : .textSecondary)
                            .frame(width: 44, height: 44)
                            .background(selectedIcon == icon ? Color(hex: selectedColor).opacity(0.2) : Color.cardBackground)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(selectedIcon == icon ? Color(hex: selectedColor) : Color.clear, lineWidth: 2)
                            )
                    }
                }
            }
        }
    }

    private var colorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("색상")
                .font(.appSmall)
                .foregroundColor(.textMuted)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 6), spacing: 12) {
                ForEach(CustomCategory.availableColors, id: \.self) { color in
                    Button {
                        selectedColor = color
                    } label: {
                        Circle()
                            .fill(Color(hex: color))
                            .frame(width: 40, height: 40)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: selectedColor == color ? 3 : 0)
                            )
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                    .opacity(selectedColor == color ? 1 : 0)
                            )
                    }
                }
            }
        }
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        CategorySectionView()
            .padding()
    }
    .preferredColorScheme(.dark)
    .modelContainer(for: [CustomCategory.self], inMemory: true)
}
