//
//  StatusBarView.swift
//  MYPlanner_v02
//
//  Reusable status bar component
//

import SwiftUI

struct StatusBarView: View {
    var body: some View {
        HStack {
            Text(currentTime)
                .font(.appTime)
                .foregroundColor(.textPrimary)

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(Color.appBackground)
    }

    private var currentTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm"
        return formatter.string(from: Date())
    }
}

#Preview {
    StatusBarView()
        .background(Color.appBackground)
}
