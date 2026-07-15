// OCRTools/Views/SelectionOverlayView.swift
import SwiftUI
import AppKit

struct SelectionOverlayView: View {
    let onSelection: (CGRect) -> Void
    let onCancel: () -> Void

    @State private var startPoint: CGPoint?
    @State private var currentPoint: CGPoint?

    var body: some View {
        ZStack {
            Color.black.opacity(0.1) // slightly dim screen
                .edgesIgnoringSafeArea(.all)

            if let start = startPoint, let current = currentPoint {
                let rect = CGRect(
                    x: min(start.x, current.x),
                    y: min(start.y, current.y),
                    width: abs(current.x - start.x),
                    height: abs(current.y - start.y)
                )

                Path { path in
                    path.addRect(rect)
                }
                .stroke(Color.blue, lineWidth: 2)
                .background(Color.blue.opacity(0.2))
                .position(x: rect.midX, y: rect.midY)
                .frame(width: rect.width, height: rect.height)
            }
        }
        .background(EventView(
            onMouseDown: { point in startPoint = point },
            onMouseDrag: { point in currentPoint = point },
            onMouseUp: { point in
                if let start = startPoint {
                    let rect = CGRect(
                        x: min(start.x, point.x),
                        y: min(start.y, point.y),
                        width: abs(point.x - start.x),
                        height: abs(point.y - start.y)
                    )
                    // If extremely small, consider it a cancel
                    if rect.width > 5 && rect.height > 5 {
                        onSelection(rect)
                    } else {
                        onCancel()
                    }
                } else {
                    onCancel()
                }
            },
            onCancel: onCancel
        ))
        .edgesIgnoringSafeArea(.all)
    }
}

// Representable view to handle raw mouse events
private struct EventView: NSViewRepresentable {
    let onMouseDown: (CGPoint) -> Void
    let onMouseDrag: (CGPoint) -> Void
    let onMouseUp: (CGPoint) -> Void
    let onCancel: () -> Void

    func makeNSView(context: Context) -> EventTrackingView {
        EventTrackingView(onMouseDown: onMouseDown, onMouseDrag: onMouseDrag, onMouseUp: onMouseUp, onCancel: onCancel)
    }

    func updateNSView(_ nsView: EventTrackingView, context: Context) {}
}

private class EventTrackingView: NSView {
    var onMouseDownCallback: (CGPoint) -> Void
    var onMouseDragCallback: (CGPoint) -> Void
    var onMouseUpCallback: (CGPoint) -> Void
    var onCancelCallback: () -> Void

    init(onMouseDown: @escaping (CGPoint) -> Void,
         onMouseDrag: @escaping (CGPoint) -> Void,
         onMouseUp: @escaping (CGPoint) -> Void,
         onCancel: @escaping () -> Void) {
        self.onMouseDownCallback = onMouseDown
        self.onMouseDragCallback = onMouseDrag
        self.onMouseUpCallback = onMouseUp
        self.onCancelCallback = onCancel
        super.init(frame: .zero)

        // Track keyboard events to allow Escape to cancel
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 { // Escape
                self?.onCancelCallback()
                return nil
            }
            return event
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        onMouseDownCallback(point)
    }

    override func mouseDragged(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        onMouseDragCallback(point)
    }

    override func mouseUp(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        onMouseUpCallback(point)
    }
}
