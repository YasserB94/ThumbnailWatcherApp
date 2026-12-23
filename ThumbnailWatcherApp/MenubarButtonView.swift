//
//  MenubarButtonView.swift
//  ThumbnailWatcherApp
//
//  Created by Yasser Bal on 23/12/2026.
//

import SwiftUI

struct MenubarButtonView: View {
    let title: String
    let sysImage: String
    let shortcut: Character
    let action: ()-> Void
    var body: some View {
        Button(action:action) {
            HStack{
                Label(self.title, systemImage: self.sysImage)
                Spacer()
                Text("⌘\(String(self.shortcut).uppercased())")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .keyboardShortcut(KeyEquivalent(self.shortcut))
        
    }
}

#Preview {
    MenubarButtonView(title: "Preview", sysImage: "apple", shortcut: "0", action: {})
}
