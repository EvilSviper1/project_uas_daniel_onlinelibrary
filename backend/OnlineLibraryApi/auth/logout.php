<?php
declare(strict_types=1);

require_once __DIR__ . '/../src/bootstrap.php';

runApi(function (): void {
    requireMethod('POST');
    $user = authenticatedUser();
    $header = authorizationHeader();
    preg_match('/^Bearer ([a-f0-9]{64})$/i', $header, $matches);

    $statement = database()->prepare(
        'UPDATE access_tokens
         SET revoked_at = UTC_TIMESTAMP()
         WHERE user_id = :user_id AND token_hash = :token_hash AND revoked_at IS NULL',
    );
    $statement->execute([
        'user_id' => $user['id'],
        'token_hash' => hash('sha256', $matches[1]),
    ]);
    sendSuccess([], 'Signed out successfully.');
});
