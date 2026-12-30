server {
    listen 80;
    server_name paperless.shomuz.com;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    http2 on;
    server_name paperless.shomuz.com;
    include snippets/tls-shomuz.conf;

    client_max_body_size 200m;          # big PDFs

    location / {
        proxy_pass http://192.168.20.119:8000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
        proxy_read_timeout 300s;        # OCR on long documents can take a while
    }
}
