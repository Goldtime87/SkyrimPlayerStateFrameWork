# Changelog

## v1.0 – Initial public companion-tool release

- Retains the existing scanner and Explorer features and API catalogue schema 1.1.0.
- Excludes Backup/Backups, Backup_/Backup- and Backups_/Backups- folders,
  SSEBackup variants, SSEDraft, and the existing PSF timestamped backup pattern.
- Adds selectable scanner output directory, overwrite backups and zero-script protection.
- Adds a master-catalogue file picker for the Explorer.
- Stages JSON and native TSV search index together; backs up the previous pair
  and attempts rollback if deployment fails.
- Includes Windows launchers, documentation and GPL v3 license.
- No changes to the Argus framework, ESP, SKSE bridge or Papyrus runtime.
