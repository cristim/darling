import Foundation
import TabularData
var l = DataFrame(); l.append(column: Column(name: "id", contents: [1, 2])); l.append(column: Column(name: "only", contents: ["a", "b"])); l.append(column: Column(name: "v", contents: [10, 20]))
var r = DataFrame(); r.append(column: Column(name: "id", contents: [2, 3])); r.append(column: Column(name: "v", contents: [7, 8])); r.append(column: Column(name: "w", contents: [1.5, 2.5]))
for k in [JoinKind.inner, .left, .right, .full] { let j = l.joined(r, on: "id", kind: k); print("JOIN", k, j.columns.map(\.name)); print(j) }
var r2 = DataFrame(); r2.append(column: Column(name: "id", contents: [2, 3])); r2.append(column: Column(name: "w", contents: [1.5, 2.5]))
print("JOIN no collision", l.joined(r2, on: "id", kind: .inner).columns.map(\.name))
let c = AnyColumn(Column(name: "n", contents: [1, nil, 3])); print("ANYCOLUMN"); print(c); print("COLUMN"); print(Column(name: "n", contents: [1, nil, 3])); print("SLICE"); print(l[0..<1]); print(l["v", Int.self][0..<1])
