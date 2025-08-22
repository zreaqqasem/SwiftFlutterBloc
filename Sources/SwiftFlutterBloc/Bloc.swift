import Foundation

@MainActor
open class Bloc<State, Event>: Cubit<State> {
  public typealias Emitter = (_ next: State) -> Void
  public typealias Handler<E> = @Sendable (_ event: E, _ emit: @escaping Emitter) async -> Void

  private let queue = EventQueue<Event>()
  private var loopTask: Task<Void, Never>?
  private var handlers: [(Any) async -> Void] = []

  public override init(_ initial: State) {
    super.init(initial)
    loopTask = Task { await loop() }
  }

  public func add(_ event: Event) {
    BlocOverrides.current.onEvent(self, event)
    Task { await queue.enqueue(event) }
  }

  public func on<E>(_ type: E.Type, handler: @escaping Handler<E>) {
    handlers.append { [weak self] any in
      guard let self, let e = any as? E else { return }
      await handler(e) { next in
        let t = Transition(currentState: self.state, event: any, nextState: next)
        BlocOverrides.current.onTransition(self, t as! Transition<Any, Any>)
        self.emit(next)
      }
    }
  }

  private func loop() async {
    for await event in queue.stream {
      for h in handlers { await h(event) }
    }
  }

  public override func close() {
    super.close()
    loopTask?.cancel()
    loopTask = nil
  }
}

private actor EventQueue<Event> {
  private var buffer: [Event] = []
  private var waiters: [CheckedContinuation<Event, Never>] = []

  var stream: AsyncStream<Event> {
    AsyncStream { cont in
      Task {
        while true {
          if let e = await self.next() { cont.yield(e) }
        }
      }
    }
  }

  func enqueue(_ e: Event) {
    if let c = waiters.popLast() { c.resume(returning: e) }
    else { buffer.append(e) }
  }

  private func next() async -> Event? {
    if !buffer.isEmpty { return buffer.removeFirst() }
    return await withCheckedContinuation { (c: CheckedContinuation<Event, Never>) in
      waiters.append(c)
    }
  }
}
