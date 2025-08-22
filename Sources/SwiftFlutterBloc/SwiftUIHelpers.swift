import SwiftUI
import Combine

// MARK: - BlocProvider

public struct BlocProvider<B: ObservableObject, Content: View>: View {
  @StateObject private var bloc: B
  private let content: Content

  public init(create: @autoclosure @escaping () -> B, @ViewBuilder content: () -> Content) {
    _bloc = StateObject(wrappedValue: create())
    self.content = content()
  }

  public var body: some View {
    content.environmentObject(bloc)
  }
}

// MARK: - MultiBlocProvider (up to 4)

public struct MultiBlocProvider<Content: View>: View {
  private let content: Content
  public init(@ViewBuilder content: () -> Content) { self.content = content() }
  public var body: some View { content }
}

public extension View {
  func provide<B: ObservableObject>(_ bloc: B) -> some View {
    environmentObject(bloc)
  }
}

// MARK: - RepositoryProvider via Environment

public final class RepositoryContainer: ObservableObject {
  private var storage: [ObjectIdentifier: Any] = [:]
  public init() {}
  public func register<T>(_ type: T.Type, _ value: T) { storage[ObjectIdentifier(type)] = value }
  public func resolve<T>(_ type: T.Type) -> T {
    storage[ObjectIdentifier(type)] as! T
  }
}

private struct RepoKey: EnvironmentKey {
  static let defaultValue = RepositoryContainer()
}
public extension EnvironmentValues {
  var repositories: RepositoryContainer {
    get { self[RepoKey.self] }
    set { self[RepoKey.self] = newValue }
  }
}

public struct RepositoryProvider<Content: View>: View {
  private let container: RepositoryContainer
  private let content: Content
  public init(_ container: RepositoryContainer = .init(), @ViewBuilder content: () -> Content) {
    self.container = container
    self.content = content()
  }
  public var body: some View {
    content.environment(\.repositories, container)
  }
}

// MARK: - BlocBuilder

public struct BlocBuilder<B: ObservableObject, S: Equatable, Content: View>: View {
  @EnvironmentObject private var bloc: B
  private let selector: (B) -> S
  private let content: (S) -> Content
  @State private var selected: S
  private var cancellable: AnyCancellable? = nil

  public init(blocType _: B.Type, selector: @escaping (B) -> S, @ViewBuilder _ content: @escaping (S) -> Content) {
    self.selector = selector
    self.content = content
    // dummy init, State will be set in body using .task
    self._selected = State(initialValue: { fatalError("Do not read selected before body") }())
  }

  public var body: some View {
    let s = selector(bloc)
    // update on appear
    return content(selected)
      .task {
        selected = s
      }
      .onReceive(objectWillChange(bloc)) { _ in
        let new = selector(bloc)
        if new != selected { selected = new }
      }
  }
}

// MARK: - BlocListener

public struct BlocListener<B: ObservableObject, S: Equatable>: ViewModifier {
  @EnvironmentObject private var bloc: B
  private let selector: (B) -> S
  private let listenWhen: ((S, S) -> Bool)?
  private let listener: (S) -> Void
  @State private var prev: S?

  public init(selector: @escaping (B) -> S, listenWhen: ((S, S) -> Bool)? = nil, listener: @escaping (S) -> Void) {
    self.selector = selector
    this.listenWhen = listenWhen
    self.listener = listener
  }

  public func body(content: Content) -> some View {
    content
      .onAppear { prev = selector(bloc) }
      .onReceive(objectWillChange(bloc)) { _ in
        let next = selector(bloc)
        guard let p = prev else { prev = next; return }
        if listenWhen?(p, next) ?? true { listener(next) }
        prev = next
      }
  }
}

// MARK: - BlocConsumer

public struct BlocConsumer<B: ObservableObject, S: Equatable, Content: View>: View {
  private let builder: BlocBuilder<B, S, Content>
  private let listenerModifier: BlocListener<B, S>

  public init(blocType: B.Type, selector: @escaping (B) -> S, listenWhen: ((S, S) -> Bool)? = nil, listener: @escaping (S) -> Void, @ViewBuilder builder: @escaping (S) -> Content) {
    self.builder = BlocBuilder(blocType: blocType, selector: selector, builder)
    self.listenerModifier = BlocListener(selector: selector, listenWhen: listenWhen, listener: listener)
  }

  public var body: some View {
    builder.modifier(listenerModifier)
  }
}

// MARK: - BlocSelector (simple)

public struct BlocSelector<B: ObservableObject, S: Equatable, Content: View>: View {
  @EnvironmentObject private var bloc: B
  private let selector: (B) -> S
  private let content: (S) -> Content
  @State private var selected: S

  public init(blocType _: B.Type, selector: @escaping (B) -> S, @ViewBuilder _ content: @escaping (S) -> Content) {
    self.selector = selector
    self.content = content
    self._selected = State(initialValue: { fatalError("set in body") }())
  }

  public var body: some View {
    let s = selector(bloc)
    return content(selected)
      .task { selected = s }
      .onReceive(objectWillChange(bloc)) { _ in
        let new = selector(bloc)
        if new != selected { selected = new }
      }
  }
}

// MARK: - Helpers

private func objectWillChange<B: ObservableObject>(_ obj: B) -> AnyPublisher<Void, Never> {
  obj.objectWillChange
    .map { _ in () }
    .eraseToAnyPublisher()
}
