<?php
declare(strict_types=1);

require_once __DIR__ . '/../src/bootstrap.php';

runApi(function (): void {
    requireMethod('POST');
    $data = requestData();
    $fullName = requireText($data, 'full_name', 120);
    $email = requireEmail($data);
    $password = requirePassword($data);

    $userId = createAccount(database(), $fullName, $email, $password, 'member');
    sendSuccess(['id' => $userId], 'Account created.');
});
