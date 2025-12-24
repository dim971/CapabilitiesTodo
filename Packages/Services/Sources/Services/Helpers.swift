import Foundation

public typealias Action = () -> Void

public func compose(_ actions: Action...) -> Action {
    { actions.forEach { $0() } }
}

public func compose(_ actions: [Action]) -> Action {
    { actions.forEach { $0() } }
}

public func when(_ condition: @escaping () -> Bool, perform action: @escaping Action) -> Action {
    { guard condition() else { return }; action() }
}

public func when(_ condition: @autoclosure @escaping () -> Bool, perform action: @escaping Action) -> Action {
    when(condition, perform: action)
}

public func withLoading(_ action: @escaping Action, setLoading: @escaping (Bool) -> Void) -> Action {
    {
        setLoading(true)
        defer { setLoading(false) }
        action()
    }
}

public func withLogging(_ name: String, _ action: @escaping Action) -> Action {
    {
        print("➡️ \(name)")
        action()
        print("⬅️ \(name)")
    }
}
