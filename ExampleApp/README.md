ExampleApp skeleton

- Create a new SwiftUI iOS app in Xcode named ExampleApp.
- Add this package by local path or Git URL.
- Replace ContentView.swift with CounterScreen() usage.

ContentView.swift sample:
--------------------------------
import SwiftUI
import SwiftFlutterBloc

struct ContentView: View {
  var body: some View { CounterScreen() }
}
