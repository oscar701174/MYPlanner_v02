//
//  ProfileSectionView.swift
//  MYPlanner_v02
//
//  Settings section for user profile management
//

import SwiftUI

struct ProfileSectionView: View {
    @AppStorage("userName") private var userName: String = "Friend"
    @State private var showEditSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("프로필")
                .font(.appSubheading)
                .foregroundColor(.textPrimary)

            // Profile Card
            Button {
                showEditSheet = true
            } label: {
                HStack(spacing: 16) {
                    // Avatar
                    avatarView

                    // Name
                    VStack(alignment: .leading, spacing: 4) {
                        Text(userName)
                            .font(.appBodyMedium)
                            .foregroundColor(.textPrimary)

                        Text("탭하여 이름 변경")
                            .font(.appSmall)
                            .foregroundColor(.textMuted)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.textMuted)
                }
                .padding(16)
                .background(Color.cardBackground)
                .cornerRadius(12)
            }
        }
        .padding(16)
        .background(Color.strokeDark.opacity(0.3))
        .cornerRadius(16)
        .sheet(isPresented: $showEditSheet) {
            ProfileEditSheet(currentName: userName) { newName in
                userName = newName
            }
        }
    }

    private var avatarView: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "1B3A5C"), Color(hex: "24324A")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 56, height: 56)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.accentCyan, Color.accentMint],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )

            Text(String(userName.prefix(1)).uppercased())
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.accentCyan, Color.accentMint],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
}

// MARK: - Profile Edit Sheet

struct ProfileEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    let currentName: String
    let onSave: (String) -> Void

    @State private var name: String = ""
    @FocusState private var isNameFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                VStack(spacing: 32) {
                    // Avatar Preview
                    avatarPreview

                    // Name Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("이름")
                            .font(.appSmall)
                            .foregroundColor(.textMuted)

                        TextField("이름을 입력하세요", text: $name)
                            .font(.appBody)
                            .foregroundColor(.textPrimary)
                            .padding(16)
                            .background(Color.cardBackground)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(isNameFocused ? Color.accentCyan : Color.strokeDark, lineWidth: 1)
                            )
                            .focused($isNameFocused)
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                }
                .padding(.top, 32)
            }
            .navigationTitle("프로필 수정")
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
                        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmedName.isEmpty {
                            onSave(trimmedName)
                        }
                        dismiss()
                    }
                    .foregroundColor(.accentCyan)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
        .preferredColorScheme(.dark)
        .onAppear {
            name = currentName
        }
    }

    private var avatarPreview: some View {
        ZStack {
            Circle()
                .fill(Color.accentCyan.opacity(0.1))
                .frame(width: 120, height: 120)

            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "1B3A5C"), Color(hex: "24324A")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 88, height: 88)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.accentCyan, Color.accentMint],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                )

            if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Image(systemName: "person.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accentCyan, Color.accentMint],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            } else {
                Text(String(name.prefix(1)).uppercased())
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accentCyan, Color.accentMint],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
        }
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        ProfileSectionView()
            .padding()
    }
    .preferredColorScheme(.dark)
}
