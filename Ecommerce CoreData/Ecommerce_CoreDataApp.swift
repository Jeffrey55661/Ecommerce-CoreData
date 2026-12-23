//
//  Ecommerce_CoreDataApp.swift
//  Ecommerce CoreData
//
//  Created by Jeffrey Chiang on 2026-02-09.
//

import SwiftUI
import CoreData

@main
struct Ecommerce_CoreDataApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            
            let ctx = persistenceController.container.viewContext
            ContentView()
                .environment(\.managedObjectContext, ctx)
                .environmentObject(EcommerceHolder(ctx))
        }
    }
}
