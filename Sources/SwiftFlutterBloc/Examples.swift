import SwiftUI

public enum CounterEvent { case inc, dec }

@MainActor
public final class CounterBloc: Bloc<Int, CounterEvent> {
  public override init(_ initial: Int = 0) {
    super.init(initial)
    on(CounterEvent.self) { event, emit in
      switch event {
      case .inc: emit(self.state + 1)
      case .dec: emit(max(0, self.state - 1))
      }
    }
  }
}

public struct CounterScreen: View {
  public init() {}
  public var body: some View {
    BlocProvider(create: CounterBloc()) {
      VStack(spacing: 12) {
        BlocConsumer(blocType: CounterBloc.self,
                     selector: { $0.state },
                     listenWhen: { old, new in new == 10 && old != 10 },
                     listener: { _ in print("Reached 10") }) { value in
          HStack {
            WithContext { ctx in
              Button("-") { ctx.read(CounterBloc.self)?.add(.dec) }
              Text("\(value)").frame(minWidth: 60)
              Button("+") { ctx.read(CounterBloc.self)?.add(.inc) }
            }
          }
        }
      }
      .padding()
    }
  }
}
