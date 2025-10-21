// --- KeyCatcherView.swift ---
// An NSViewRepresentable that catches keyDown events and forwards them to a closure.

import SwiftUI
import AppKit

struct KeyCatcherView: NSViewRepresentable {
    var onKeyDown: (NSEvent) -> Void

    func makeNSView(context: Context) -> KeyCatcherNSView {
        let v = KeyCatcherNSView()
        v.onKeyDown = onKeyDown
        DispatchQueue.main.async {
            v.window?.makeFirstResponder(v)
        }
        return v
    }

    func updateNSView(_ nsView: KeyCatcherNSView, context: Context) { }
}

final class KeyCatcherNSView: NSView {
    var onKeyDown: ((NSEvent) -> Void)?

    override var acceptsFirstResponder: Bool { true }

    override func keyDown(with event: NSEvent) {
        onKeyDown?(event)
    }

    override func mouseDown(with event: NSEvent) {
        self.window?.makeFirstResponder(self)
    }
}

