<?php
// Executed directly over FastCGI by the container health check, outside webroot.
require '/var/www/html/wp-load.php';
global $wpdb;
if (!is_blog_installed() || (string) $wpdb->get_var('SELECT 1') !== '1') {
    http_response_code(503);
    exit('not-ready');
}
header('Content-Type: text/plain');
echo "wordpress-ready\n";
