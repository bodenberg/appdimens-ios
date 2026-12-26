import AppDimensDynamic
import SwiftUI

@main
struct AppDimensExampleApp: App {
    var body: some Scene {
        WindowGroup {
            // Once per window: measures it and gives the configuration to every view below.
            HomeView().appDimens()
        }
    }
}
