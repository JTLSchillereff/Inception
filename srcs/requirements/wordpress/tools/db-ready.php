<?php
// No exception text or password is printed during readiness probes.
mysqli_report(MYSQLI_REPORT_OFF);
$password = @file_get_contents('/run/wordpress/db_password');
if ($password === false) {
    exit(1);
}
$db = mysqli_init();
$db->options(MYSQLI_OPT_CONNECT_TIMEOUT, 2);
if (!@$db->real_connect(
    getenv('DB_HOST'), getenv('DB_USER'), trim($password), getenv('DB_NAME'), 3306
)) {
    exit(1);
}
exit($db->query('SELECT 1') === false ? 1 : 0);
