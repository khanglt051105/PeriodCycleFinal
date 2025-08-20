//
//  AuraCycleApp.swift
//  AuraCycle
//
//  Created by Tấn Khang Lâm on 8/18/25.
//

import SwiftUI
import SwiftData
import FirebaseCore


class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()
    return true
  }
}
@main
struct AuraCycleApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

       // Create an instance of the AuthenticationManager
       @StateObject private var authManager = AuthenticationManager()

    // This sets up the database for the entire app.
    let modelContainer: ModelContainer = {
        let schema = Schema([CycleDay.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(authManager)
        }
        .modelContainer(modelContainer)
    }
}
