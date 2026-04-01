import Foundation
import SQLite3

// MARK: - UsageStore

/// Lightweight SQLite store for launch recency and frequency.
/// Lives at ~/Library/Application Support/Candelabra/usage.db
final class UsageStore {

    private var db: OpaquePointer?

    init() {
        openDatabase()
        createTableIfNeeded()
    }

    deinit {
        sqlite3_close(db)
    }

    // MARK: - Public

    func recordLaunch(itemId: String) {
        let now = Date().timeIntervalSince1970
        let sql = """
            INSERT INTO usage (item_id, launch_count, last_used)
            VALUES (?, 1, ?)
            ON CONFLICT(item_id) DO UPDATE SET
                launch_count = launch_count + 1,
                last_used = ?
            """
        execute(sql, bindings: [.text(itemId), .real(now), .real(now)])
    }

    func recencyBoost(for itemId: String) -> Double {
        guard let lastUsed = queryDouble(
            "SELECT last_used FROM usage WHERE item_id = ?",
            bindings: [.text(itemId)]
        ) else { return 1.0 }

        let age = Date().timeIntervalSince1970 - lastUsed
        let sevenDays: Double = 7 * 24 * 3600
        return max(0.5, 1.0 - (age / sevenDays) * 0.5)
    }

    func frequencyBoost(for itemId: String) -> Double {
        guard let count = queryDouble(
            "SELECT launch_count FROM usage WHERE item_id = ?",
            bindings: [.text(itemId)]
        ) else { return 1.0 }

        return 1.0 + log(count + 1) * 0.1
    }

    // MARK: - Internals

    private enum Binding {
        case text(String)
        case real(Double)
    }

    private func openDatabase() {
        let dir = FileManager.default.urls(
            for: .applicationSupportDirectory, in: .userDomainMask
        ).first!.appendingPathComponent("Candelabra", isDirectory: true)

        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let path = dir.appendingPathComponent("usage.db").path

        if sqlite3_open(path, &db) != SQLITE_OK {
            db = nil
        }
    }

    private func createTableIfNeeded() {
        let sql = """
            CREATE TABLE IF NOT EXISTS usage (
                item_id TEXT PRIMARY KEY,
                launch_count INTEGER DEFAULT 0,
                last_used REAL DEFAULT 0
            )
            """
        execute(sql, bindings: [])
    }

    private func execute(_ sql: String, bindings: [Binding]) {
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return }
        defer { sqlite3_finalize(stmt) }

        for (i, binding) in bindings.enumerated() {
            let idx = Int32(i + 1)
            switch binding {
            case .text(let v): sqlite3_bind_text(stmt, idx, (v as NSString).utf8String, -1, nil)
            case .real(let v): sqlite3_bind_double(stmt, idx, v)
            }
        }
        sqlite3_step(stmt)
    }

    private func queryDouble(_ sql: String, bindings: [Binding]) -> Double? {
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return nil }
        defer { sqlite3_finalize(stmt) }

        for (i, binding) in bindings.enumerated() {
            let idx = Int32(i + 1)
            switch binding {
            case .text(let v): sqlite3_bind_text(stmt, idx, (v as NSString).utf8String, -1, nil)
            case .real(let v): sqlite3_bind_double(stmt, idx, v)
            }
        }

        guard sqlite3_step(stmt) == SQLITE_ROW else { return nil }
        return sqlite3_column_double(stmt, 0)
    }
}
