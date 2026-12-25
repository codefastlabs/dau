/// Keeps a large value on the heap, behind one reference, with the semantics of a plain property.
/// An engine is some 750 bytes, and in a Debug build every call on a struct that holds engines
/// copies the whole struct to the stack. For values set rarely: each change allocates.
@propertyWrapper
struct Boxed<Value: Sendable>: Sendable {
    private final class Storage: Sendable {
        let value: Value
        init(_ value: Value) { self.value = value }
    }

    private var storage: Storage

    init(wrappedValue: Value) { storage = Storage(wrappedValue) }

    var wrappedValue: Value {
        get { storage.value }
        set { storage = Storage(newValue) }
    }
}
