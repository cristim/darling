import Foundation

extension IndexSet {
    /// `nil` if a range starts below 0.
    @available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
    public init?(integersIn indices: RangeSet<Element>) {
        self.init()
        for range in indices.ranges {
            guard range.lowerBound >= 0 else { return nil }
            insert(integersIn: range)
        }
    }
  
}
