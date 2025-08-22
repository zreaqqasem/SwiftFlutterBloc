import XCTest
@testable import SwiftFlutterBloc

@MainActor
final class SwiftFlutterBlocTests: XCTestCase {
  func testCounterBloc() async {
    let bloc = CounterBloc()
    bloc.add(.inc); bloc.add(.inc); bloc.add(.dec)
    try? await Task.sleep(nanoseconds: 60_000_000)
    XCTAssertEqual(bloc.state, 1)
  }
}
