# AppDimens example app

One SwiftUI app for iPhone, iPad and Mac that shows every feature of the library, with the code next to its result.

## Run

1. Open `AppDimensExample.xcodeproj` with Xcode 16 or later.
2. Choose a simulator or **My Mac** and press Run. The app uses the package in this repository, so there is nothing to install.

It needs iOS 16 or macOS 13. To run it on your iPhone or iPad, choose your team in *Signing & Capabilities* first.

## Screens

| Screen | Shows | Code |
| --- | --- | --- |
| Window | Size, orientation, scale, split view and font scale, live | [`WindowPage.swift`](AppDimensExample/Pages/WindowPage.swift) |
| Strategies | All 14 strategies, the three axes, aspect ratio and split view options | [`StrategiesPage.swift`](AppDimensExample/Pages/StrategiesPage.swift) |
| Conditions and rotation | Values per orientation, device and size, and axis swap | [`ConditionsPage.swift`](AppDimensExample/Pages/ConditionsPage.swift) |
| Text | Sizes with and without Dynamic Type | [`TextPage.swift`](AppDimensExample/Pages/TextPage.swift) |
| Percentages | Parts of the window or of any length | [`PercentPage.swift`](AppDimensExample/Pages/PercentPage.swift) |
| Auto resize | The largest text or square that fits a box | [`ResizePage.swift`](AppDimensExample/Pages/ResizePage.swift) |
| Custom in code | Your own curves, factors, formulas and presets | [`CustomCodePage.swift`](AppDimensExample/Pages/CustomCodePage.swift), [`Brand.swift`](AppDimensExample/Model/Brand.swift) |
| Custom from JSON | A document to edit and load | [`CustomJSONPage.swift`](AppDimensExample/Pages/CustomJSONPage.swift), [`strategies.json`](AppDimensExample/strategies.json) |
| Physical units | A ruler to calibrate, millimetres, centimetres and inches | [`UnitsPage.swift`](AppDimensExample/Pages/UnitsPage.swift) |
| Short accessors | `16.sdp` without passing a configuration | [`AmbientPage.swift`](AppDimensExample/Pages/AmbientPage.swift) |
| UIKit and AppKit | The library without SwiftUI | [`PlatformViewsPage.swift`](AppDimensExample/Pages/PlatformViewsPage.swift) |
| Metal | The same factors inside a shader | [`MetalPage.swift`](AppDimensExample/Pages/MetalPage.swift) |

The bar at the bottom of most screens resolves the values as if the window were another one (phone, tablet, television, car, watch) or the text size another one. Rotating the device or resizing the Mac window works too.

To open a screen directly, pass the launch argument `-demoPage strategies`. The names are in [`DemoPage.swift`](AppDimensExample/Model/DemoPage.swift).

## Tests

`AppDimensExampleUITests` opens every screen, rotates the device, changes the text size and checks the numbers. GitHub runs it on an iPhone and an iPad simulator, and builds and opens the app on macOS. The screenshots are in the `example-app` artifact of each run of the *Example app* workflow.
