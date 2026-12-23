//
//  AddedToast.swift
//  Ecommerce CoreData
//
//  Created by Jeffrey Chiang on 2026-02-09.
//

import SwiftUI


struct AddedSnackbar: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
            Text(text)
                .lineLimit(1)
            Spacer()
        }
        .font(.subheadline)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
        )
    }
}


//struct AddedToast: View {
//    let text: String
//
//    var body: some View {
//        VStack {
//            HStack(spacing: 10) {
//                Image(systemName: "checkmark.circle.fill")
//                Text(text)
//                    .lineLimit(1)
//                Spacer()
//            }
//            .padding(.horizontal, 14)
//            .padding(.vertical, 10)
//            .background(.ultraThinMaterial)
//            .clipShape(RoundedRectangle(cornerRadius: 14))
//            .overlay(
//                RoundedRectangle(cornerRadius: 14)
//                    .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
//            )
//            .padding(.horizontal)
//            .padding(.top, 8)
//
//            Spacer()
//        }
//    }
//}


//#Preview {
//    AddedToast(text: "Toast Added")
//}
