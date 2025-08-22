import Foundation

public struct BlocObserver {
  public var onEvent: @Sendable (_ bloc: Any, _ event: Any) -> Void = { _, _ in }
  public var onChange: @Sendable (_ cubit: Any, _ change: Change<Any>) -> Void = { _, _ in }
  public var onTransition: @Sendable (_ bloc: Any, _ transition: Transition<Any, Any>) -> Void = { _, _ in }
  public var onError: @Sendable (_ source: Any, _ error: Error) -> Void = { _, _ in }
  public init() {}
}

public enum BlocOverrides {
  public static var current = BlocObserver()
}
