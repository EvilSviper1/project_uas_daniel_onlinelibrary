# Online Library

The Flutter app uses the PHP API at `http://localhost/OnlineLibraryApi` by
default (Android emulator uses `10.0.2.2`). In the current local setup, that API
is served from `D:\xampp\htdocs\OnlineLibraryApi` and uses the existing
`online_library` MySQL database.

## Admin setup

The full-library API used by this local XAMPP setup is maintained outside this
Flutter repository. Its admin-only endpoint lists and creates librarian
accounts. Public registration continues to create member accounts only.

To create the first admin, start MySQL/Apache in XAMPP and run this from
PowerShell:

```powershell
Set-Location 'D:\xampp\htdocs\OnlineLibraryApi'
php .\cli\create_admin.php
```

If the email belongs to an active member, the command asks you to type
`PROMOTE` and keeps that account's existing password and profile. Otherwise, it
asks for a name and creates an account with a generated password shown once.
It refuses to run once an admin exists. After signing in, use **Admin console**
in the desktop header or the admin icon on mobile to manage librarian accounts.
If you already had an app session open when the role changed, sign out and sign
back in with the account's existing password so Flutter reloads the admin role.

The active API already has the library schema and existing database connection
configuration; do not replace it with a new schema. Admin API access is checked
server-side, not just hidden in Flutter navigation.
