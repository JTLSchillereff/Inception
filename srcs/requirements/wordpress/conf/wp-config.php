<?php
// Public settings arrive through Compose; the password is staged in RAM at startup.
function inception_setting(string $name): string
{
    $value = getenv($name);
    if ($value === false || $value === '') {
        throw new RuntimeException('Required WordPress setting missing: ' . $name);
    }
    return $value;
}

define('DB_NAME', inception_setting('DB_NAME'));
define('DB_USER', inception_setting('DB_USER'));
define('DB_HOST', inception_setting('DB_HOST'));
$password = @file_get_contents('/run/wordpress/db_password');
if ($password === false || trim($password) === '') {
    throw new RuntimeException('WordPress database secret is unavailable.');
}
define('DB_PASSWORD', trim($password));
unset($password);
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');

require __DIR__ . '/wp-salts.php';
$table_prefix = 'wp_';
define('WP_HOME', 'https://' . inception_setting('DOMAIN_NAME'));
define('WP_SITEURL', WP_HOME);
define('FORCE_SSL_ADMIN', true);
define('DISALLOW_FILE_EDIT', true);
define('WP_DEBUG', false);
define('WP_AUTO_UPDATE_CORE', false);

if (!defined('ABSPATH')) {
    define('ABSPATH', __DIR__ . '/');
}
require_once ABSPATH . 'wp-settings.php';
