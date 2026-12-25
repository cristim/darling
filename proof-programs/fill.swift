import Foundation
import TabularData
setvbuf(stdout, nil, _IONBF, 0)
for v in [[Double.nan, 1.5, nil, 1.0], [1.5, .nan, nil, 1.0], [nil, .nan, 1.0], [nil, 1.0, .nan], [.nan, 1.0], [1.0, nil, 0.5]] as [[Double?]] {
  let c = Column(name: "x", contents: v), f = c.filled(with: 9)
  print("VAL \(v.map { $0.map { "\($0)" } ?? "nil" }) type \(type(of: f)) min \(f.min().map { "\($0)" } ?? "nil") max \(f.max().map { "\($0)" } ?? "nil") sum \(f.sum()) seq \(f.map { $0 }.min().map { "\($0)" } ?? "nil") | column min \(c.min().map { "\($0)" } ?? "nil") max \(c.max().map { "\($0)" } ?? "nil") sum \(c.sum()) mean \(c.mean().map { "\($0)" } ?? "nil")")
}
