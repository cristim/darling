// Darling sends no feedback, so there is never an evaluation: these are the types that Photos, Reminders and the
// Feedback overlay name.
public final class FBKSEvaluation {
    public struct FormResponse: Equatable {}

    public enum Subject {}

    public enum Action {
        case reportConcern
    }

    public var formResponse: FormResponse? {
        nil
    }
}
