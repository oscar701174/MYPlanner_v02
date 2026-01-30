//
//  ExpressionCardView.swift
//  MYPlanner_v02
//
//  Expression card component for home screen
//

import SwiftUI

struct ExpressionCardView: View {
    let time: String
    let title: String
    let subtitle: String
    let tag: String
    let onPractice: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Card content
            VStack(alignment: .leading, spacing: 8) {
                // Time and Title
                Text("\(time) \(title)")
                    .font(.appSubheading)
                    .foregroundColor(.textPrimary)
                    .accessibilityIdentifier(HomeScreenIdentifiers.meetingTitleLabel)

                // Subtitle
                Text(subtitle)
                    .font(.appCaption)
                    .foregroundColor(.textMuted)
                    .accessibilityIdentifier(HomeScreenIdentifiers.meetingSubtitleLabel)

                // Tag
                Text(tag)
                    .font(.appSmall)
                    .foregroundColor(.accentCyan)
                    .accessibilityIdentifier(HomeScreenIdentifiers.businessTag)

                Spacer()
                    .frame(height: 16)

                // Practice Button
                Button(action: onPractice) {
                    Text("Practice")
                        .font(.appButtonSmall)
                        .foregroundColor(.appBackground)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.accentCyan)
                        .cornerRadius(16)
                }
                .accessibilityLabel("Practice")
                .accessibilityIdentifier(HomeScreenIdentifiers.practiceButton)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)

            // Avatar
            Image("avatar")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 120, height: 140)
                .padding(.top, 20)
                .padding(.trailing, 8)
                .allowsHitTesting(false)
                .accessibilityIdentifier(HomeScreenIdentifiers.avatarImage)
        }
        .frame(height: 180)
        .clipped()
        .background(Color.cardBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.strokeAccent.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Convenience Initializer
extension ExpressionCardView {
    init(onPractice: @escaping () -> Void) {
        self.time = "09:00"
        self.title = "Team Meeting"
        self.subtitle = "Prepare for the meeting"
        self.tag = "Business"
        self.onPractice = onPractice
    }
}

#Preview {
    ExpressionCardView {
        print("Practice tapped")
    }
    .padding()
    .background(Color.appBackground)
}
