import Foundation
import TabularData
setvbuf(stdout, nil, _IONBF, 0)
for v in [[1, 2], [3, nil, 4], [], [nil], [20, 30], [Double.nan], [10, .nan]] as [[Double?]] {
  let c = Column(name: "x", contents: v), f = c.filled(with: 9)
  print("VAL \(v.map { $0.map { "\($0)" } ?? "nil" }) type \(type(of: f)) min \(f.min().map { "\($0)" } ?? "nil") max \(f.max().map { "\($0)" } ?? "nil") sum \(f.sum()) seq \(f.map { $0 }.min().map { "\($0)" } ?? "nil") | column min \(c.min().map { "\($0)" } ?? "nil") max \(c.max().map { "\($0)" } ?? "nil") sum \(c.sum()) mean \(c.mean().map { "\($0)" } ?? "nil")")
}
