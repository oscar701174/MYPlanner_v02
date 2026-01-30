//
//  SectionRowView.swift
//  MYPlanner_v02
//
//  Reusable section row component (Calendar, Words)
//  Independent component with built-in accessibility support
//

import SwiftUI

struct SectionRowView: View {
    // MARK: - Properties
    let icon: String
    let title: String
    let accessibilityID: String
    let action: () -> Void

    // MARK: - Initializer
    init(
        icon: String,
        title: String,
        accessibilityID: String = "",
        action: @escaping () -> Void = {}
    ) {
        self.icon = icon
        self.title = title
        self.accessibilityID = accessibilityID
        self.action = action
    }

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            HStack {
                Text("\(icon)  \(title)")
                    .font(.appBodyMedium)
                    .foregroundColor(.textPrimary)

                Spacer()

                Text("›")
                    .font(.system(size: 20))
                    .foregroundColor(.textMuted)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 18)
            .background(Color.cardBackground)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityIdentifier(accessibilityID)
        .accessibilityLabel("\(title) section")
        .accessibilityHint("Double tap to open \(title)")
    }
}

#Preview {
    VStack(spacing: 16) {
        SectionRowView(icon: "📅", title: "Calendar")
        SectionRowView(icon: "📝", title: "Words") {
            print("Words tapped")
        }
    }
    .padding()
    .background(Color.appBackground)
}
