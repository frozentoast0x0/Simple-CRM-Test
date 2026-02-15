//
//  SalesApp.swift
//  Sales
//
//  Created by Sagar on 2026-02-05.
//  Simple Sales Recorder - SwiftData with optional iCloud.
//

import SwiftUI
import SwiftData

@main
struct SalesApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Product.self,
            Customer.self,
            Sale.self,
            SaleLineItem.self,
            Expense.self,
        ])
        let useiCloud = UserDefaults.standard.bool(forKey: "iCloudSyncEnabled")
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: useiCloud ? .automatic : .none
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            // Schema changed (e.g. Product.detail added); use a new store name so the app can launch.
            let fallbackConfig = ModelConfiguration(
                "default_v2",
                schema: schema,
                isStoredInMemoryOnly: false,
                allowsSave: true,
                groupContainer: .automatic,
                cloudKitDatabase: useiCloud ? .automatic : .none
            )
            do {
                return try ModelContainer(for: schema, configurations: [fallbackConfig])
            } catch {
                fatalError("Could not create ModelContainer: \(error)")
            }
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(sharedModelContainer)
    }
}
