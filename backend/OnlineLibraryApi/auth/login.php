<?php
declare(strict_types=1);

require_once __DIR__ . '/../src/bootstrap.php';

runApi(function (): void {
    requireMethod('POST');
    $data = requestData();
    $email = requireEmail($data);
    $password = (string) ($data['password'] ?? '');

    $pdo = database();
    $statement = $pdo->prepare(
        'SELECT id, full_name, email, password_hash, role
         FROM users
         WHERE email = :email AND is_active = 1',
    );
    $statement->execute(['email' => $email]);
    $user = $statement->fetch();
    if ($user === false || !password_verify($password, $user['password_hash'])) {
        throw new ApiError(401, 'Email or password is incorrect.');
    }

    $token = issueAccessToken($pdo, (int) $user['id']);
    sendSuccess([
        'id' => (int) $user['id'],
        'full_name' => $user['full_name'],
        'email' => $user['email'],
        'role' => $user['role'],
        'access_token' => $token,
    ], 'Signed in successfully.');
});
