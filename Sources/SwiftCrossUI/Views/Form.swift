/// A container for grouping controls used for data entry, such as in settings
/// or inspectors.
public struct Form<Content: View>: View {
    /// The content of the form.
    private var content: Content

    /// Creates a form with the given content.
    ///
    /// - Parameter content: A view builder that creates the content of this
    ///   form.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, content: content)
                .padding()
        }
    }
}
