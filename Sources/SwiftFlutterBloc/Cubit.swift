import Foundation
import Combine

@MainActor
open class Cubit<State>: ObservableObject {
  @Published public private(set) var state: State
  private var cont: AsyncStream<State>.Continuation?
  public private(set) var stream: AsyncStream<State>

  public init(_ initial: State) {
    self.state = initial
    var c: AsyncStream<State>.Continuation?
    self.stream = AsyncStream<State> { cont in c = cont }
    self.cont = c
    self.emit(initial)
  }

  deinit { close() }

  open func emit(_ newState: State) {
    BlocOverrides.current.onChange(self, Change(currentState: state, nextState: newState) as! Change<Any>)
    self.state = newState
    cont?.yield(newState)
  }

  open func close() {
    cont?.finish()
    cont = nil
  }
}
