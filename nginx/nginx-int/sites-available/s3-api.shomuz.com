server {
    listen 80;
    server_name s3-api.shomuz.com;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    http2 on;
    server_name s3-api.shomuz.com;
    include snippets/tls-shomuz.conf;

    client_max_body_size 0;            # S3 objects can be any size
    proxy_request_buffering off;       # stream uploads straight to RustFS
    proxy_buffering off;               # stream downloads too

    location / {
        proxy_pass http://192.168.20.100:9000;
        proxy_http_version 1.1;
        proxy_set_header Host              $host;
        proxy_set_header X-Real-IP         $remote_addr;
        proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
