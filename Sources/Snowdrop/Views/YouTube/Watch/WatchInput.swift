import AppKit
import GameController

enum WatchAction: Equatable {
    case up, down, left, right
    case select
    case back
    case previousTab, nextTab
    case playPause
    case seekBack, seekForward
}

@MainActor
final class WatchInputHub {
    static let shared = WatchInputHub()

    var handler: ((WatchAction) -> Bool)?

    private var keyMonitor: Any?
    private var observers: [NSObjectProtocol] = []
    private var repeatTask: Task<Void, Never>?
    private var heldDirection: WatchAction?

    private static let stickThreshold: Float = 0.6

    private init() {}

    func start() {
        guard self.keyMonitor == nil else { return }
        self.keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, self.handleKey(event) else { return event }
            return nil
        }
        let center = NotificationCenter.default
        self.observers = [
            center.addObserver(forName: .GCControllerDidConnect, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { WatchInputHub.shared.attachAll() }
            },
            center.addObserver(forName: .GCControllerDidDisconnect, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { WatchInputHub.shared.setHeld(nil) }
            },
            center.addObserver(forName: NSApplication.didResignActiveNotification, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { WatchInputHub.shared.setHeld(nil) }
            },
        ]
        self.attachAll()
    }

    func stop() {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        self.keyMonitor = nil
        for observer in self.observers {
            NotificationCenter.default.removeObserver(observer)
        }
        self.observers = []
        self.setHeld(nil)
        for controller in GCController.controllers() {
            controller.extendedGamepad?.valueChangedHandler = nil
        }
    }

    private func handleKey(_ event: NSEvent) -> Bool {
        guard self.handler != nil,
              !(event.window?.firstResponder is NSText),
              event.modifierFlags.intersection([.command, .control, .option]).isEmpty
        else { return false }
        let action: WatchAction
        switch event.keyCode {
        case 126: action = .up
        case 125: action = .down
        case 123: action = event.modifierFlags.contains(.shift) ? .seekBack : .left
        case 124: action = event.modifierFlags.contains(.shift) ? .seekForward : .right
        case 36, 76: action = .select
        case 53: action = .back
        case 33: action = .previousTab
        case 30: action = .nextTab
        case 49: action = .playPause
        default: return false
        }
        return self.send(action)
    }

    private func attachAll() {
        for controller in GCController.controllers() {
            guard let pad = controller.extendedGamepad else { continue }
            pad.valueChangedHandler = { gamepad, element in
                MainActor.assumeIsolated { WatchInputHub.shared.padChanged(gamepad, element) }
            }
        }
    }

    private func padChanged(_ pad: GCExtendedGamepad, _ element: GCControllerElement) {
        switch element {
        case pad.buttonA where pad.buttonA.isPressed: self.send(.select)
        case pad.buttonB where pad.buttonB.isPressed: self.send(.back)
        case pad.buttonY where pad.buttonY.isPressed: self.send(.playPause)
        case pad.buttonMenu where pad.buttonMenu.isPressed: self.send(.back)
        case pad.leftShoulder where pad.leftShoulder.isPressed: self.send(.previousTab)
        case pad.rightShoulder where pad.rightShoulder.isPressed: self.send(.nextTab)
        case pad.leftTrigger where pad.leftTrigger.isPressed: self.send(.seekBack)
        case pad.rightTrigger where pad.rightTrigger.isPressed: self.send(.seekForward)
        case pad.dpad, pad.leftThumbstick:
            self.setHeld(Self.direction(of: pad))
        default: break
        }
    }

    private static func direction(of pad: GCExtendedGamepad) -> WatchAction? {
        let dpad = pad.dpad
        if dpad.up.isPressed { return .up }
        if dpad.down.isPressed { return .down }
        if dpad.left.isPressed { return .left }
        if dpad.right.isPressed { return .right }
        let x = pad.leftThumbstick.xAxis.value, y = pad.leftThumbstick.yAxis.value
        guard max(abs(x), abs(y)) > Self.stickThreshold else { return nil }
        if abs(x) > abs(y) { return x > 0 ? .right : .left }
        return y > 0 ? .up : .down
    }

    private func setHeld(_ direction: WatchAction?) {
        guard direction != self.heldDirection else { return }
        self.heldDirection = direction
        self.repeatTask?.cancel()
        self.repeatTask = nil
        guard let direction else { return }
        self.send(direction)
        self.repeatTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(380))
            while !Task.isCancelled {
                guard let self, self.heldDirection == direction else { return }
                self.send(direction)
                try? await Task.sleep(for: .milliseconds(110))
            }
        }
    }

    @discardableResult
    private func send(_ action: WatchAction) -> Bool {
        self.handler?(action) ?? false
    }
}
