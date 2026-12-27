// Copyright (C) 2026 Lubos Dolezel
//
// TeaDB.framework. The framework has no public way to create a table, so compile this file together with its sources,
// not against the built framework:
//   swiftc -Xcc -fmodule-map-file=overlays/TeaDB/shims/module.modulemap overlays/TeaDB/TeaDB.swift \
//       overlays/tests/teadb.swift -lsqlite3
// (top-level code: name this file main.swift). It prints one line per check and PASS when all hold.
import Foundation

var failures = 0
func check(_ name: String, _ ok: Bool) {
    if ok { print("ok: \(name)") } else { print("FAIL: \(name)"); failures += 1 }
}
func throwsError(_ body: () throws -> Void) -> Bool {
    do { try body(); return false } catch { return true }
}

struct City: Equatable {
    let name: String
    let rank: Int64
}
func table(_ database: Database, _ name: String = "city") -> Table<City> {
    Table(database, name) { row in
        guard case .text(let name) = row["name"], case .integer(let rank) = row["rank"] else {
            throw DatabaseError(code: 0, message: "bad row")
        }
        return City(name: name, rank: rank)
    }
}

let directory = NSTemporaryDirectory() + "teadb-test-\(getpid())"
try! FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(atPath: directory) }
let path = directory + "/cities.db"

check("opening a missing file fails", throwsError { _ = try Database(path: path) })

let hostile = "O'Brien \"x\" `y`; DROP TABLE city; --"
let withNul = "a\0b"
do {
    let database = try! Database(path: path, create: true)
    try! database.execute("CREATE TABLE city (name TEXT, rank INTEGER, capital INTEGER)")
    for (name, rank, capital) in [("Oslo", 2, true), ("Bergen", 3, false), (hostile, 1, false), (withNul, 4, true)] {
        try! database.execute("INSERT INTO city VALUES (?, ?, ?)",
                              [.text(name), .integer(Int64(rank)), .integer(capital ? 1 : 0)])
    }
}

let database = try! Database(path: path)
let cities = table(database)
check("rows survive reopening", try! cities.query.all().count == 4)
check("where with a string that has quotes",
      try! cities.query.where("name" == hostile, orderBy: nil, limit: nil) == [City(name: hostile, rank: 1)])
check("a NUL does not cut a value", try! cities.query.first("name" == withNul, orderBy: nil)?.rank == 4
      && cities.query.first("name" == "a", orderBy: nil) == nil)
let capitals = try! cities.query.where("capital" == true, orderBy: .descending("rank"), limit: nil)
check("where with a Bool, ordered descending", capitals.map(\.rank) == [4, 2])
check("limit", try! cities.query.where("capital" == true, orderBy: .descending("rank"), limit: 1).map(\.rank) == [4])
check("limit 0 and a negative limit give nothing",
      try! cities.query.where("capital" == false, orderBy: nil, limit: 0).isEmpty
      && cities.query.where("capital" == false, orderBy: nil, limit: -1).isEmpty)
check("first takes the order", try! cities.query.first("capital" == false, orderBy: .descending("rank"))?.name == "Bergen")
check("first without a match is nil", try! cities.query.first("name" == "Rome", orderBy: nil) == nil)
check("an unknown column throws", throwsError { _ = try cities.query.first("nosuch" == "nosuch", orderBy: nil) })
check("an unknown order column throws",
      throwsError { _ = try cities.query.first("name" == "Oslo", orderBy: .descending("nosuch")) })
check("a column name with a backtick is one identifier",
      throwsError { _ = try cities.query.first("name` = name OR `name" == "x", orderBy: nil) })
struct Unknown: QueryValueType {}
check("an unknown value type throws", throwsError { _ = try cities.query.first("name" == Unknown(), orderBy: nil) })
check("a missing table throws", throwsError { _ = try table(database, "none").query.all() })
try! cities.delete.all()
check("delete removes all rows", try! cities.query.all().isEmpty)
check("delete persists", try! table(Database(path: path)).query.all().isEmpty)

let corrupt = directory + "/corrupt.db"
try! Data(repeating: 0x41, count: 4096).write(to: URL(fileURLWithPath: corrupt))
check("a file that is no database fails to open", throwsError { _ = try Database(path: corrupt) })

let column = Column<String>("name")
check("a column starts empty and holds a value", column.value == nil && { column.value = "v"; return column.value == "v" }())
check("a column describes itself by its name", column.description == "name")

print(failures == 0 ? "PASS" : "FAIL: \(failures) checks")
