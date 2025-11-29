import Foundation

enum AppSettings {
    // MARK: - keys
    private static let readKey = "AIJournalReadEnabled"
    private static let writeKey = "AIJournalWriteEnabled"
    private static let requireConfirmKey = "AIJournalWriteRequireConfirmation"
    private static let accessKey = "AIJournalAccessEnabled_Legacy"

    // MARK: - defaults
    private static let defaultRead = true
    private static let defaultWrite = true
    private static let defaultRequireConfirm = true
    private static let defaultAccess = true

    // MARK: - combined legacy access (kept for backward compatibility)
    static var aiJournalAccessEnabled: Bool {
        get { UserDefaults.standard.object(forKey: accessKey) as? Bool ?? defaultAccess }
        set { UserDefaults.standard.set(newValue, forKey: accessKey) }
    }

    // MARK: - explicit read permission
    static var aiJournalReadEnabled: Bool {
        get { UserDefaults.standard.object(forKey: readKey) as? Bool ?? defaultRead }
        set { UserDefaults.standard.set(newValue, forKey: readKey) }
    }

    // MARK: - explicit write permission
    static var aiJournalWriteEnabled: Bool {
        get { UserDefaults.standard.object(forKey: writeKey) as? Bool ?? defaultWrite }
        set { UserDefaults.standard.set(newValue, forKey: writeKey) }
    }

    // MARK: - require confirmation before writing
    static var aiJournalWriteRequireConfirmation: Bool {
        get { UserDefaults.standard.object(forKey: requireConfirmKey) as? Bool ?? defaultRequireConfirm }
        set { UserDefaults.standard.set(newValue, forKey: requireConfirmKey) }
    }
}
