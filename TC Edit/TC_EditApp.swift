//
//  TC_EditApp.swift
//  TC Edit
//
//  Created by Tufan Cakir on 13.09.25.
//

import SwiftUI

@main
struct TC_EditApp: App {
    init() {
        FilterStorage.ensureFileExists() // 💾 sorgt für Kopie beim ersten Start
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
