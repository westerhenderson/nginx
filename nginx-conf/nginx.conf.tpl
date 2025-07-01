# Global Nginx settings
error_log /var/log/nginx/global-nginx_err.log debug;
pid /var/run/nginx.pid;

# Event settings
events {
    worker_connections 1024;
    multi_accept on;
    use epoll;
}

# HTTP settings
http {
    log_format main '$remote_addr - $remote_user [$time_local] "$request" '
                    '$status $body_bytes_sent "$http_referer" '
                    '"$http_user_agent" "$http_x_forwarded_for"';
                    

    large_client_header_buffers 4 16k;
    fastcgi_buffers 16 16k;
    fastcgi_buffer_size 32k;
    fastcgi_busy_buffers_size 64k;
    fastcgi_temp_file_write_size 64k;
    
    fastcgi_max_temp_file_size 256k;
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    types_hash_max_size 2048;

    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    gzip on;
    gzip_disable "msie6";
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 5;
    gzip_buffers 16 8k;
    gzip_http_version 1.1;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;

    # Security headers
    add_header X-Content-Type-Options nosniff;
    add_header X-Frame-Options SAMEORIGIN;
    add_header X-XSS-Protection "1; mode=block";
    add_header Referrer-Policy "no-referrer-when-downgrade";
    
    # Adds a Set-Cookie header to the response, with specific attributes.
    # If enabled, it will set the Path, HttpOnly, and Secure flags on cookies for security.
    # The HttpOnly flag helps mitigate cross-site scripting (XSS) attacks by preventing 
    # client-side scripts from accessing the cookie. The Secure flag ensures cookies are only sent over HTTPS connections.
    add_header Set-Cookie "Path=/; HttpOnly; Secure";

    # Define upstream for PHP-FPM
    upstream php-fpm {
        # server ${PHP_FPM_HOST}:${PHP_FPM_PORT};
        server ${DRUPAL_IP}:9000;
    }

    # Include site-specific server block
    include /etc/nginx/conf.d/*.conf;
}
