# Online Library

## PHP/MySQL account API

The API source is in `backend/OnlineLibraryApi`. It includes member registration
and sign-in, bearer-token sessions, and an admin-only endpoint for listing and
creating librarian accounts. Public registration always creates a member.

### Local setup

Requirements: PHP 8.1+, PDO MySQL, `mbstring`, MySQL or MariaDB, and Apache with
`.htaccess` support.

1. Copy `backend/OnlineLibraryApi` into your web server document root as
   `OnlineLibraryApi` (for example, `C:\xampp\htdocs\OnlineLibraryApi`).
2. Run `database/schema.sql` against your MySQL server.
3. Configure these environment variables for PHP/Apache. Do not commit the
   database password:

   ```text
   ONLINE_LIBRARY_DB_HOST=127.0.0.1
   ONLINE_LIBRARY_DB_NAME=online_library
   ONLINE_LIBRARY_DB_USER=your_database_user
   ONLINE_LIBRARY_DB_PASSWORD=your_database_password
   ONLINE_LIBRARY_ALLOWED_ORIGINS=http://localhost:8080
   ```

   `ONLINE_LIBRARY_ALLOWED_ORIGINS` accepts a comma-separated list. When
   unset, only localhost/127.0.0.1 browser origins are allowed for development.
   Set explicit origins before deployment. Configure these values for both
   Apache and PHP CLI; Apache's environment does not automatically carry over
   to the separate CLI process.
4. Create the first admin once from the API directory:

   ```powershell
   php .\cli\create_admin.php
   ```

   The command prompts for the admin name and email and generates a strong
   password shown once. Keep it private. Bootstrap refuses to run again after
   an admin exists; there is no public admin registration endpoint.
5. Run the Flutter app with its API base URL pointing to
   `http://localhost/OnlineLibraryApi` (Android emulator uses the app's existing
   `10.0.2.2` default).

After an admin signs in, the app shows **Admin console**, where they can create
and view librarian accounts. Authorization is enforced by the API on every
admin endpoint; hiding the console in Flutter is not the security boundary.

This backend addition covers account authentication and librarian management.
Other existing app API routes for catalog, loans, holds, and title availability
are not included here and still need their own backend implementation.
