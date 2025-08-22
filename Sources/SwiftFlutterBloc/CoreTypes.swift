import Foundation

public struct Change<State> {
  public let currentState: State
  public let nextState: State
  public init(currentState: State, nextState: State) {
    self.currentState = currentState
    self.nextState = nextState
  }
}

public struct Transition<State, Event> {
  public let currentState: State
  public let event: Event
  public let nextState: State
  public init(currentState: State, event: Event, nextState: State) {
    self.currentState = currentState
    self.event = event
    self.nextState = nextState
  }
}
