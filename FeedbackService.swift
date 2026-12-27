// Darling sends no feedback, so there is never an evaluation: these are the types that Photos, Reminders and the
// Feedback overlay name.
public final class FBKSEvaluation {
    public struct FormResponse: Equatable {}

    // Nothing here needs a case, but Swift compiles a function that takes an enum without cases to a trap, so Feedback's
    // three reports need one.
    public enum Subject {
        case darlingPlaceholder
    }

    public enum Action {
        case reportConcern
    }

    public var formResponse: FormResponse? {
        nil
    }
}
