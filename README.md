SwiftFlutterBloc

Flutter-style Bloc and Cubit for SwiftUI. Provider, Builder, Listener, Consumer, Selector. Context read and watch. Repository provider. Observer with Change and Transition.

Install

Swift Package Manager
- Xcode
- Add Packages
- https://github.com/<your-username>/SwiftFlutterBloc
- Up to Next Major from 0.1.0

CocoaPods
- Add to Podfile
  pod 'SwiftFlutterBloc', '~> 0.1'
- pod install

Quick start

Counter
--------------------------------
import SwiftUI
import SwiftFlutterBloc

enum CounterEvent { case inc, dec }

@MainActor
final class CounterBloc: Bloc<Int, CounterEvent> {
  init() {
    super.init(0)
    on(CounterEvent.self) { event, emit in
      switch event {
      case .inc: emit(self.state + 1)
      case .dec: emit(max(0, self.state - 1))
      }
    }
  }
}

struct CounterView: View {
  var body: some View {
    BlocProvider(create: CounterBloc()) {
      BlocConsumer(
        blocType: CounterBloc.self,
        selector: { $0.state },
        listenWhen: { old, new in new == 10 && old != 10 },
        listener: { _ in print("hit 10") }
      ) { value in
        WithContext { ctx in
          HStack {
            Button("-") { ctx.read(CounterBloc.self)?.add(.dec) }
            Text("\(value)")
            Button("+") { ctx.read(CounterBloc.self)?.add(.inc) }
          }
        }
      }
    }
  }
}

API map

Flutter → SwiftFlutterBloc
- Cubit<S> → Cubit<S>
- emit → emit
- stream → AsyncStream
- close → close
- Bloc<S, E> → Bloc<S, E>
- add → add
- on<E> → on(E.Type, handler:)
- Change → Change<State>
- Transition → Transition<State, Event>
- BlocObserver → BlocOverrides.current
- BlocProvider → BlocProvider(create:content:)
- MultiBlocProvider → MultiBlocProvider { ... }
- RepositoryProvider → RepositoryProvider
- BlocBuilder → BlocBuilder(blocType:selector:_:)
- BlocListener → .modifier(BlocListener(...))
- BlocConsumer → BlocConsumer(...)
- BlocSelector → BlocSelector(...)
- context.read → WithContext { ctx.read(T.self) }
- context.watch → WithContext { ctx.watch(T.self) }

Versioning
- 0.y early releases
- SemVer for breaking changes

License
- MIT
