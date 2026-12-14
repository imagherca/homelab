# RustFS console - https://s3.shomuz.com
# http -> https
server {
    listen 80;
    server_name s3.shomuz.com;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    http2 on;
    server_name s3.shomuz.com;

    include snippets/tls-shomuz.conf;

    client_max_body_size 0;            # uploads through the console's file browser

    # bare root -> console (RustFS returns 403 on /)
    location = / {
        return 302 /rustfs/console/;
    }

    # everything else: console UI, its API calls, OIDC callback
    location / {
        proxy_pass http://192.168.20.100:9001;
        proxy_http_version 1.1;
        proxy_set_header Host              $host;
        proxy_set_header X-Real-IP         $remote_addr;
        proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Upgrade           $http_upgrade;
        proxy_set_header Connection        $connection_upgrade;
    }
}
