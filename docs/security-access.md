# Security and Access

## Data protection

The SQLite database resides in application storage. The source has no account, remote sync, separate app lock or database encryption. Anyone with access to the unlocked app can view all profiles. Configure device screen lock.

Backups use AES-256-GCM and a password-derived key with PBKDF2-HMAC-SHA256, a random salt and a random nonce. A wrong password or modified ciphertext must fail before restore. Passwords are not stored. Losing the password prevents recovery.

## File access

The user selects a destination through the system file picker. A selected provider may sync files to cloud storage. Keep backups private and use a strong password. Device backup behavior also depends on platform settings.

## Release work

- Test wrong-password, tampered-file and malformed-data paths.
- Review app lock and database encryption if shared-device privacy is required.
- Verify notification previews and OS backup settings on both platforms.
- Avoid logging medicine data or passwords.
- Review authorization before implementing any optional adapter.
