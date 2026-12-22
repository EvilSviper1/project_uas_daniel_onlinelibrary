<?php
declare(strict_types=1);

require_once __DIR__ . '/../src/bootstrap.php';

runApi(function (): void {
    requireAdmin();
    $method = $_SERVER['REQUEST_METHOD'] ?? '';

    if ($method === 'GET') {
        $statement = database()->query(
            "SELECT id, full_name, email, created_at
             FROM users
             WHERE role = 'librarian'
             ORDER BY created_at DESC, id DESC",
        );
        sendSuccess($statement->fetchAll());
    }

    if ($method === 'POST') {
        $data = requestData();
        $fullName = requireText($data, 'full_name', 120);
        $email = requireEmail($data);
        $password = requirePassword($data);
        $userId = createAccount(
            database(),
            $fullName,
            $email,
            $password,
            'librarian',
        );
        sendJson(201, [
            'status' => 'success',
            'message' => 'Librarian account created.',
            'data' => ['id' => $userId],
        ]);
    }

    throw new ApiError(405, 'This HTTP method is not supported.');
});
