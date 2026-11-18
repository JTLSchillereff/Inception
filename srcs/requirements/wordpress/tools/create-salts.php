<?php
// Called only while preparing a fresh website volume, as www-data.
umask(0077);
$file = fopen('/var/www/html/wp-salts.php', 'x');
if ($file === false) {
    throw new RuntimeException('Could not create WordPress authentication salts.');
}
fwrite($file, "<?php\n");
foreach ([
    'AUTH_KEY', 'SECURE_AUTH_KEY', 'LOGGED_IN_KEY', 'NONCE_KEY',
    'AUTH_SALT', 'SECURE_AUTH_SALT', 'LOGGED_IN_SALT', 'NONCE_SALT',
] as $name) {
    fwrite($file, 'define(' . var_export($name, true) . ', '
        . var_export(bin2hex(random_bytes(32)), true) . ");\n");
}
fclose($file);
