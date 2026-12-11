//
//  AuthPromptView.swift
//  ZoneScope
//
//  Created by Stephen Roe on 3/12/26.
//

import SwiftUI

struct AuthPromptView: View {
    let action: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.fill")
                .font(.system(size: 60))
                .foregroundStyle(.red)
            Text("Heart Rate Access Required")
                .font(.title2.bold())
            Text("""
                ZoneScope reads your workouts, heart rate, resting heart rate and date of birth \
                to show the time you spend in each training zone. Your age is used only to \
                estimate your maximum heart rate. Nothing leaves your device.
                """)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            Button("Grant Access", action: action)
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
