//
//  ScheduleCardView.swift
//  MYPlanner_v02
//
//  일정 카드 컴포넌트
//

import SwiftUI

struct ScheduleCardView: View {
    let schedule: Schedule
    var onTap: (() -> Void)?

    var body: some View {
        Button {
            onTap?()
        } label: {
            HStack(spacing: 12) {
                // Category Icon (CustomCategory 우선 사용)
                Image(systemName: schedule.categoryIcon)
                    .font(.system(size: 16))
                    .foregroundColor(schedule.categoryColor)
                    .frame(width: 36, height: 36)
                    .background(schedule.categoryColor.opacity(0.15))
                    .cornerRadius(8)

                // Title and Memo
                VStack(alignment: .leading, spacing: 4) {
                    Text(schedule.title)
                        .font(.appBody)
                        .foregroundColor(.textPrimary)
                        .lineLimit(1)

                    if !schedule.memo.isEmpty {
                        Text(schedule.memo)
                            .font(.appSmall)
                            .foregroundColor(.textSecondary)
                            .lineLimit(1)
                    }
                }

                Spacer()

                // Expression Count or Arrow
                if schedule.hasExpressions {
                    HStack(spacing: 4) {
                        Text("\(schedule.expressions.count)")
                            .font(.appSmall)
                            .foregroundColor(.accentCyan)

                        Text("표현")
                            .font(.appSmall)
                            .foregroundColor(.textSecondary)
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.textMuted)
            }
            .padding(16)
            .background(Color.surfaceBackground)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()

        VStack(spacing: 12) {
            ScheduleCardView(
                schedule: Schedule(
                    title: "제품 회의 준비",
                    category: .meeting,
                    memo: "Q1 로드맵 발표"
                )
            )

            ScheduleCardView(
                schedule: Schedule(
                    title: "요가 수업",
                    category: .health
                )
            )
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
