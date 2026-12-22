<?php
declare(strict_types=1);

final class ApiError extends RuntimeException
{
    public function __construct(
        public readonly int $httpStatus,
        string $message,
    ) {
        parent::__construct($message);
    }
}

if (PHP_SAPI !== 'cli') {
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    header('Vary: Origin');

    $origin = $_SERVER['HTTP_ORIGIN'] ?? '';
    if ($origin !== '') {
        $configuredOrigins = array_filter(array_map(
            'trim',
            explode(',', getenv('ONLINE_LIBRARY_ALLOWED_ORIGINS') ?: ''),
        ));
        $isLocalDevelopmentOrigin = preg_match(
            '/^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/i',
            $origin,
        ) === 1;
        $isAllowedOrigin = $configuredOrigins !== []
            ? in_array($origin, $configuredOrigins, true)
            : $isLocalDevelopmentOrigin;

        if (!$isAllowedOrigin) {
            http_response_code(403);
            echo json_encode([
                'status' => 'error',
                'message' => 'This origin is not allowed.',
            ]);
            exit;
        }

        header("Access-Control-Allow-Origin: $origin");
        header('Access-Control-Allow-Headers: Content-Type, Authorization');
        header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
    }

    if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
}

function sendJson(int $status, array $body): never
{
    if (PHP_SAPI !== 'cli') {
        http_response_code($status);
    }
    echo json_encode($body, JSON_UNESCAPED_SLASHES);
    exit;
}

function sendSuccess(array $data, string $message = 'Request completed.'): never
{
    sendJson(200, [
        'status' => 'success',
        'message' => $message,
        'data' => $data,
    ]);
}

function runApi(callable $handler): void
{
    try {
        $handler();
    } catch (ApiError $error) {
        sendJson($error->httpStatus, [
            'status' => 'error',
            'message' => $error->getMessage(),
        ]);
    } catch (Throwable $error) {
        error_log((string) $error);
        sendJson(500, [
            'status' => 'error',
            'message' => 'The server could not complete the request.',
        ]);
    }
}

function database(): PDO
{
    static $connection;
    if ($connection instanceof PDO) {
        return $connection;
    }

    $host = getenv('ONLINE_LIBRARY_DB_HOST') ?: '';
    $name = getenv('ONLINE_LIBRARY_DB_NAME') ?: '';
    $user = getenv('ONLINE_LIBRARY_DB_USER') ?: '';
    $password = getenv('ONLINE_LIBRARY_DB_PASSWORD');
    if ($host === '' || $name === '' || $user === '' || $password === false) {
        throw new RuntimeException('Database environment is not configured.');
    }

    $connection = new PDO(
        "mysql:host=$host;dbname=$name;charset=utf8mb4",
        $user,
        $password,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ],
    );

    return $connection;
}

function requireMethod(string $method): void
{
    if (($_SERVER['REQUEST_METHOD'] ?? '') !== $method) {
        throw new ApiError(405, 'This HTTP method is not supported.');
    }
}

function requestData(): array
{
    $decoded = json_decode(file_get_contents('php://input') ?: '', true);
    if (!is_array($decoded)) {
        throw new ApiError(400, 'The request body must be a JSON object.');
    }
    return $decoded;
}

function requireText(array $data, string $key, int $maxLength): string
{
    $value = trim((string) ($data[$key] ?? ''));
    if ($value === '' || mb_strlen($value) > $maxLength) {
        throw new ApiError(400, 'A required field is missing or too long.');
    }
    return $value;
}

function requireEmail(array $data): string
{
    $email = requireText($data, 'email', 254);
    if (filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
        throw new ApiError(400, 'Enter a valid email address.');
    }
    return strtolower($email);
}

function requirePassword(array $data): string
{
    $password = (string) ($data['password'] ?? '');
    if (strlen($password) < 8 || strlen($password) > 1024) {
        throw new ApiError(400, 'Password must be at least 8 characters.');
    }
    return $password;
}

function passwordHash(string $password): string
{
    $algorithm = defined('PASSWORD_ARGON2ID')
        ? PASSWORD_ARGON2ID
        : PASSWORD_DEFAULT;
    $hash = password_hash($password, $algorithm);
    if ($hash === false) {
        throw new RuntimeException('Password hashing failed.');
    }
    return $hash;
}

function authorizationHeader(): string
{
    $headers = function_exists('getallheaders') ? getallheaders() : [];
    foreach ($headers as $name => $value) {
        if (strcasecmp((string) $name, 'Authorization') === 0) {
            return (string) $value;
        }
    }
    return (string) ($_SERVER['HTTP_AUTHORIZATION'] ?? '');
}

function authenticatedUser(): array
{
    $header = authorizationHeader();
    if (!preg_match('/^Bearer ([a-f0-9]{64})$/i', $header, $matches)) {
        throw new ApiError(401, 'Sign in is required.');
    }

    $statement = database()->prepare(
        'SELECT u.id, u.full_name, u.email, u.role
         FROM access_tokens t
         INNER JOIN users u ON u.id = t.user_id
         WHERE t.token_hash = :token_hash
           AND t.expires_at > UTC_TIMESTAMP()
           AND t.revoked_at IS NULL
           AND u.is_active = 1',
    );
    $statement->execute(['token_hash' => hash('sha256', $matches[1])]);
    $user = $statement->fetch();
    if ($user === false) {
        throw new ApiError(401, 'Your session has expired. Sign in again.');
    }
    return $user;
}

function requireAdmin(): array
{
    $user = authenticatedUser();
    if ($user['role'] !== 'admin') {
        throw new ApiError(403, 'Administrator access is required.');
    }
    return $user;
}

function issueAccessToken(PDO $pdo, int $userId): string
{
    $token = bin2hex(random_bytes(32));
    $statement = $pdo->prepare(
        'INSERT INTO access_tokens (user_id, token_hash, expires_at)
         VALUES (:user_id, :token_hash, DATE_ADD(UTC_TIMESTAMP(), INTERVAL 30 DAY))',
    );
    $statement->execute([
        'user_id' => $userId,
        'token_hash' => hash('sha256', $token),
    ]);
    return $token;
}

function createAccount(PDO $pdo, string $fullName, string $email, string $password, string $role): int
{
    try {
        $statement = $pdo->prepare(
            'INSERT INTO users (full_name, email, password_hash, role)
             VALUES (:full_name, :email, :password_hash, :role)',
        );
        $statement->execute([
            'full_name' => $fullName,
            'email' => $email,
            'password_hash' => passwordHash($password),
            'role' => $role,
        ]);
    } catch (PDOException $error) {
        if ($error->getCode() === '23000') {
            throw new ApiError(409, 'An account with that email already exists.');
        }
        throw $error;
    }

    return (int) $pdo->lastInsertId();
}
