---
name: flutter-auditable-storage
description: Implement and audit tiered local storage in Flutter apps following .ai/engineering/tech-stacks/flutter.md section 4 and .ai/data-protection.md 2.4. Use only in stack-flutter repositories.
---

# Flutter Auditable Storage

Follow `.ai/engineering/tech-stacks/flutter.md` section 4 and `.ai/data-protection.md` 2.4 for all rules and data classifications.

## 1. Implementation steps

1.1 **Secrets and keys (`.ai/data-protection.md` 2.4):**
1.1.1 Configure `flutter_secure_storage` with `AndroidOptions(resetOnError: false)`.
1.1.2 On iOS, configure `KeychainAccessibility.unlocked_this_device` and `synchronizable: false` (Keychain items are protected by these flags, not excluded as files).

1.2 **L3, L4, and L5 data (`.ai/engineering/tech-stacks/flutter.md` 4.3):**
1.2.1 Configure `drift` with `sqlite3` (`hooks.user_defines.sqlite3.source: sqlcipher` in `pubspec.yaml`).
1.2.2 Pass the 256-bit key from `flutter_secure_storage` and assert `PRAGMA cipher_version` is non-empty on database open; fail fast if empty.
1.2.3 Execute database operations in a background isolate and use sequential, versioned schema migrations.

1.3 **L1 and L2 data (`.ai/engineering/tech-stacks/flutter.md` 4.3–4.4):**
1.3.1 Use `shared_preferences` only for L1 data and non-identifying app flags.
1.3.2 Store L2 data in app-private storage (encrypted if the contract requires it).

1.4 **Cloud backup exclusion (`.ai/engineering/tech-stacks/flutter.md` 4.5):**
1.4.1 On Android, exclude L3–L5 data directories and the `flutter_secure_storage` file in `AndroidManifest.xml` / `data_extraction_rules.xml`.
1.4.2 On iOS, set `NSURLIsExcludedFromBackupKey` on L3–L5 data directories.

## 2. Audit checklist

2.1 Confirm `pubspec.yaml` uses `sqlite3` with `source: sqlcipher` and no unencrypted SQLite package is used for L3–L5 data.

2.2 Confirm `resetOnError: false`, `unlocked_this_device`, and `synchronizable: false` are set in the secure storage wrapper.

2.3 Confirm `shared_preferences` contains no L2–L5 data, identifiers, or secrets.

2.4 Confirm storage errors map to typed error classes without logging query payloads, values, or personal/health data.
