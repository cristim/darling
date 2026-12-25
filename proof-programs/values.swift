import Foundation
import TabularData
setvbuf(stdout, nil, _IONBF, 0)
func p(_ l: String, _ v: Any?) { print("VAL", l, "=>", v.map { "\($0)" } ?? "nil") }
var f = DataFrame(); f.append(column: Column(name: "name", contents: ["a","b","c","d"])); f.append(column: Column(name: "age", contents: [10,20,30,40]))
let ad = f.filter(on: ColumnID("age", Int.self)) { ($0 ?? 0) >= 20 }
p("filter rows indices", Array(ad.rows.indices)); p("filter rows start/end", (ad.rows.startIndex, ad.rows.endIndex)); p("filter first name", ad.rows.first?["name"]); p("filter shape", ad.shape)
p("filter row.index", ad.rows.map(\.index)); p("filter column slice indices", Array(ad["age", Int.self].indices))
let odd = f.filter(on: ColumnID("age", Int.self)) { ($0 ?? 0) == 20 || ($0 ?? 0) == 40 }
p("gap rows indices", Array(odd.rows.indices)); p("gap start/end/count", (odd.rows.startIndex, odd.rows.endIndex, odd.rows.count)); p("gap names", odd.rows.map { $0["name"] as? String ?? "nil" }); p("gap column indices", Array(odd["age", Int.self].indices)); p("gap materialized", Array(DataFrame(odd).rows.indices))
p("gap column values", odd["age", Int.self].map { $0 ?? -1 }); p("gap index after 1", odd.rows.index(after: 1))
p("suffix indices", Array(f.suffix(1).rows.indices)); p("suffix2 indices", Array(f.suffix(2).rows.indices)); p("prefix indices", Array(f.prefix(2).rows.indices)); p("range slice indices", Array(f[1..<3].rows.indices)); p("range slice column indices", Array(f[1..<3]["age", Int.self].indices))
p("slice of slice", Array(f[1..<4].prefix(2).rows.indices)); p("sorted indices", Array(f.sorted(on: "age", Int.self, order: .descending).rows.indices)); p("grouped", f.grouped(by: ColumnID("name", String.self)).map { Array($0.group.rows.indices) })
let sp = f.randomSplit(by: 0.5, seed: 1); p("split", (Array(sp.0.rows.indices), Array(sp.1.rows.indices)))
var lit: DataFrame = ["x": [1,2,3], "y": ["p",nil,"r"]]; p("literal order", lit.columns.map(\.name)); 
p("description of slice", ad)
func csvErr(_ d: Data, rows: Range<Int>? = nil) { do { let r = try DataFrame(csvData: d, rows: rows); print("VAL csv no error =>", r.shape, r.columns.map { ($0.name, $0.wrappedElementType, $0.map { $0 ?? "nil" }) }) } catch { print("VAL csv error =>", type(of: error), error, "|", String(reflecting: error)) } }
csvErr(Data("a\n1\n".utf8), rows: 0..<5); csvErr(Data("a\n1\n2\n".utf8), rows: 1..<9); csvErr(Data("a\n1\n".utf8), rows: 3..<5); csvErr(Data("a\n1\n".utf8), rows: 1..<1); csvErr(Data("a\n1\n".utf8), rows: 0..<2)
csvErr(Data([0x61,0x0A,0xFF,0x0A])); csvErr(Data([0xFF,0x0A,0x31,0x0A])); csvErr(Data([0x61,0x2C,0x62,0x0A,0x31,0x2C,0xC3,0x28,0x0A])); csvErr(Data([0x61,0x0A,0x78,0x0A,0x79,0xFF,0x0A]))
var o = DataFrame(); o.append(column: Column(name: "n", contents: [1,2,nil])); o.append(column: Column(name: "s", contents: ["a,b","say \"x\"","line\nbreak"])); o.append(column: Column(name: "b", contents: [true,false,nil])); o.append(column: Column(name: "d", contents: [Date(timeIntervalSince1970: 0), nil, Date(timeIntervalSince1970: 86400.5)]))
func w(_ l: String, _ x: CSVWritingOptions) { do { print("VAL write", l, "=>", String(decoding: try o.csvRepresentation(options: x), as: UTF8.self).debugDescription) } catch { print("VAL write", l, "threw", error) } }
var x = CSVWritingOptions(includesHeader: false, nilEncoding: "-", trueEncoding: "yes", falseEncoding: "no", newline: "\r\n", delimiter: ";"); w("semicolon", x); x.dateFormatter = { _ in "D" }; w("semicolon+date", x)
w("newline only", CSVWritingOptions(newline: "\r\n")); w("delimiter only", CSVWritingOptions(delimiter: ";")); w("nil only", CSVWritingOptions(nilEncoding: "-")); w("tab", CSVWritingOptions(delimiter: "\t"))
let src = #"[{"id":1,"price":1.5,"ok":true,"when":"2021-03-04","tags":["a","b"],"name":"x"},{"id":2,"price":3,"ok":false,"when":null,"tags":[],"name":"y","extra":{"k":1}}]"#
for i in 0..<3 { let j = try DataFrame(jsonData: Data(src.utf8)); p("json order \(i)", j.columns.map(\.name)); if i == 0 { for c in j.columns { p("json type \(c.name)", (c.wrappedElementType, c.map { $0 ?? "nil" })) } } }
for (t, ty) in [(#"[{"a":1},{"a":"x"}]"#, ["a": JSONType.integer]), (#"[{"a":"x"}]"#, ["a": .integer]), (#"[{"a":1.5}]"#, ["a": .integer]), (#"[{"a":1}]"#, ["a": .string]), (#"[{"a":1},{"a":"x"}]"#, ["a": .double]), (#"[{"a":1}]"#, ["a": .boolean]), (#"[{"a":"nope"}]"#, ["a": .date]), (#"[{"a":1}]"#, ["a": .date])] { do { let j = try DataFrame(jsonData: Data(t.utf8), types: ty); p("json typed \(t) \(ty)", j.columns.map { ($0.wrappedElementType, $0.map { $0 ?? "nil" }) }) } catch { p("json typed \(t) \(ty) threw", "\(type(of: error)) \(String(reflecting: error)) | \(error)") } }
var li = DataFrame(); li.append(column: Column(name: "id", contents: [1,2,3])); li.append(column: Column(name: "v", contents: [[1,2],[],[3]] as [[Int]])); let fl = li.explodingColumn(ColumnID("v", [Int].self)); p("explode", fl); p("explode ids", fl["id"].map { $0 ?? "nil" })
var ln = DataFrame(); ln.append(column: Column<Int>(name: "id", contents: [1,2])); ln.append(column: Column<[Int]>(name: "v", contents: [nil,[3]])); p("explode nil", ln.explodingColumn(ColumnID("v", [Int].self)))
var l = DataFrame(); l.append(column: Column(name: "id", contents: [1,2])); l.append(column: Column(name: "only", contents: ["a","b"])); l.append(column: Column(name: "v", contents: [10,20]))
var r = DataFrame(); r.append(column: Column(name: "id", contents: [2,3])); r.append(column: Column(name: "v", contents: [7,8])); r.append(column: Column(name: "w", contents: [1.5,2.5]))
for k in [JoinKind.inner, .left, .right, .full] { p("join \(k)", l.joined(r, on: "id", kind: k)) }
var r2 = DataFrame(); r2.append(column: Column(name: "id", contents: [2,3])); r2.append(column: Column(name: "w", contents: [1.5,2.5])); p("join no collision", l.joined(r2, on: "id", kind: .inner).columns.map(\.name))
p("anycolumn", l["only"]); p("column", Column(name: "n", contents: [1,nil,3])); p("columnslice", l["v", Int.self][0..<1]); p("anycolumnslice", l[0..<1]["v"])
var fs = lit[1..<3]; let last = fs.rows[2]; fs.rows[1] = last; p("slice write base", fs.base["x"].map { $0 ?? "nil" }); p("slice write slice", fs["x"].map { $0 ?? "nil" })
