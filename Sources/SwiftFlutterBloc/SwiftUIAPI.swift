import SwiftUI
import Combine

// MARK: - Registry

public final class BlocRegistry: ObservableObject {
  @Published private var storage: [ObjectIdentifier: AnyObject] = [:]
  public init() {}

  public func register<B: ObservableObject>(_ type: B.Type, instance: B) {
    storage[ObjectIdentifier(type)] = instance
    objectWillChange.send()
  }

  public func resolve<B: ObservableObject>(_ type: B.Type) -> B? {
    storage[ObjectIdentifier(type)] as? B
  }
}

private struct BlocRegistryKey: EnvironmentKey {
  static let defaultValue = BlocRegistry()
}
public extension EnvironmentValues {
  var blocRegistry: BlocRegistry {
    get { self[BlocRegistryKey.self] }
    set { self[BlocRegistryKey.self] = newValue }
  }
}

// MARK: - Providers

public struct BlocProvider<B: ObservableObject, Content: View>: View {
  @Environment(\.blocRegistry) private var registry
  @StateObject private var bloc: B
  private let content: () -> Content

  public init(create: @autoclosure @escaping () -> B, @ViewBuilder content: @escaping () -> Content) {
    _bloc = StateObject(wrappedValue: create())
    self.content = content
  }

  public var body: some View {
    content()
      .environmentObject(bloc)
      .onAppear { registry.register(B.self, instance: bloc) }
  }
}

public struct MultiBlocProvider<Content: View>: View {
  private let content: () -> Content
  public init(@ViewBuilder content: @escaping () -> Content) { self.content = content }
  public var body: some View { content() }
}

// MARK: - RepositoryProvider

public final class RepositoryContainer: ObservableObject {
  private var storage: [ObjectIdentifier: Any] = [:]
  public init() {}
  public func register<R>(_ type: R.Type, _ value: R) { storage[ObjectIdentifier(type)] = value }
  public func resolve<R>(_ type: R.Type) -> R { storage[ObjectIdentifier(type)] as! R }
}

private struct RepoKey: EnvironmentKey { static let defaultValue = RepositoryContainer() }
public extension EnvironmentValues {
  var repositories: RepositoryContainer {
    get { self[RepoKey.self] }
    set { self[RepoKey.self] = newValue }
  }
}
public struct RepositoryProvider<Content: View>: View {
  private let container: RepositoryContainer
  private let content: () -> Content
  public init(_ container: RepositoryContainer = .init(), @ViewBuilder content: @escaping () -> Content) {
    self.container = container; self.content = content
  }
  public var body: some View { content().environment(\.repositories, container) }
}

// MARK: - Builder, Listener, Consumer, Selector

public struct BlocBuilder<B: ObservableObject, S: Equatable, Content: View>: View {
  @EnvironmentObject private var bloc: B
  private let selector: (B) -> S
  private let build: (S) -> Content
  @State private var selected: S

  public init(blocType _: B.Type, selector: @escaping (B) -> S, @ViewBuilder _ build: @escaping (S) -> Content) {
    self.selector = selector; self.build = build
    self._selected = State(initialValue: { fatalError("selected set in .task") }())
  }

  public var body: some View {
    let s = selector(bloc)
    return build(selected)
      .task { selected = s }
      .onReceive(bloc.objectWillChange) { _ in
        let new = selector(bloc)
        if new != selected { selected = new }
      }
  }
}

public struct BlocListener<B: ObservableObject, S: Equatable>: ViewModifier {
  @EnvironmentObject private var bloc: B
  private let selector: (B) -> S
  private let listenWhen: ((S, S) -> Bool)?
  private let listener: (S) -> Void
  @State private var prev: S?

  public init(selector: @escaping (B) -> S, listenWhen: ((S, S) -> Bool)? = nil, listener: @escaping (S) -> Void) {
    self.selector = selector; self.listenWhen = listenWhen; self.listener = listener
  }

  public func body(content: Content) -> some View {
    content
      .onAppear { prev = selector(bloc) }
      .onReceive(bloc.objectWillChange) { _ in
        let next = selector(bloc)
        if let p = prev {
          if listenWhen?(p, next) ?? true { listener(next) }
        }
        prev = next
      }
  }
}

public struct BlocConsumer<B: ObservableObject, S: Equatable, Content: View>: View {
  private let builder: BlocBuilder<B, S, Content>
  private let listener: BlocListener<B, S>

  public init(blocType: B.Type, selector: @escaping (B) -> S, listenWhen: ((S, S) -> Bool)? = nil, listener: @escaping (S) -> Void, @ViewBuilder builder: @escaping (S) -> Content) {
    self.builder = BlocBuilder(blocType: blocType, selector: selector, builder)
    self.listener = BlocListener(selector: selector, listenWhen: listenWhen, listener: listener)
  }
  public var body: some View { builder.modifier(listener) }
}

public struct BlocSelector<B: ObservableObject, S: Equatable, Content: View>: View {
  @EnvironmentObject private var bloc: B
  private let selector: (B) -> S
  private let build: (S) -> Content
  @State private var selection: S

  public init(blocType _: B.Type, selector: @escaping (B) -> S, @ViewBuilder _ build: @escaping (S) -> Content) {
    self.selector = selector; self.build = build
    self._selection = State(initialValue: { fatalError("set in body") }())
  }

  public var body: some View {
    let s = selector(bloc)
    return build(selection)
      .task { selection = s }
      .onReceive(bloc.objectWillChange) { _ in
        let new = selector(bloc); if new != selection { selection = new }
      }
  }
}

// MARK: - Context

public struct BlocContext {
  public let registry: BlocRegistry
  public let repositories: RepositoryContainer
  public func read<B: ObservableObject>(_ type: B.Type) -> B? { registry.resolve(type) }
  public func watch<B: ObservableObject>(_ type: B.Type) -> B? { registry.resolve(type) } // watching happens via SwiftUI
  public func repo<R>(_ type: R.Type) -> R { repositories.resolve(type) }
}

public struct WithContext<Content: View>: View {
  @Environment(\.blocRegistry) private var registry
  @Environment(\.repositories) private var repos
  private let content: (BlocContext) -> Content
  public init(_ content: @escaping (BlocContext) -> Content) { self.content = content }
  public var body: some View { content(BlocContext(registry: registry, repositories: repos)) }
}
