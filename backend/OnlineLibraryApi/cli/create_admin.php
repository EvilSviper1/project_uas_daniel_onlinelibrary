<?php
declare(strict_types=1);

require_once __DIR__ . '/../src/bootstrap.php';

if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

try {
    $pdo = database();
    $lock = (int) $pdo->query(
        "SELECT GET_LOCK('online_library_initial_admin', 10)",
    )->fetchColumn();
    if ($lock !== 1) {
        throw new RuntimeException('Could not acquire the admin setup lock.');
    }

    try {
        $count = (int) $pdo->query(
            "SELECT COUNT(*) FROM users WHERE role = 'admin'",
        )->fetchColumn();
        if ($count !== 0) {
            throw new RuntimeException(
                'An admin already exists; bootstrap can only run once.',
            );
        }

        $fullName = trim((string) readline('Admin full name: '));
        $email = strtolower(trim((string) readline('Admin email: ')));
        if ($fullName === '' || mb_strlen($fullName) > 120) {
            throw new RuntimeException('Enter a name of 1 to 120 characters.');
        }
        if (
            strlen($email) > 254 ||
            filter_var($email, FILTER_VALIDATE_EMAIL) === false
        ) {
            throw new RuntimeException('Enter a valid email address.');
        }

        $password = rtrim(
            strtr(base64_encode(random_bytes(24)), '+/', '-_'),
            '=',
        );
        $adminId = createAccount($pdo, $fullName, $email, $password, 'admin');

        fwrite(STDOUT, "Admin account created (ID $adminId).\n");
        fwrite(STDOUT, "Temporary password (shown once): $password\n");
        fwrite(STDOUT, "Store this password securely; it is shown only once.\n");
    } finally {
        $pdo->query("SELECT RELEASE_LOCK('online_library_initial_admin')");
    }
} catch (Throwable $error) {
    fwrite(STDERR, "Admin setup failed: {$error->getMessage()}\n");
    exit(1);
}
