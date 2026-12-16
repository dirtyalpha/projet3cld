#!/bin/bash

multipass launch --name vm1 --zone zone1 --cloud-init vm-app.yml
multipass launch --name vm2 --zone zone2 --cloud-init vm-app.yml
multipass launch --name lb --zone zone3 --cloud-init vm-haproxy.yml

WEB_A_IP=$(multipass info vm1 --format csv | awk -F, 'NR>1 {print $5}')
WEB_B_IP=$(multipass info vm2 --format csv | awk -F, 'NR>1 {print $5}')
WEB_C_IP=$(multipass info vm3 --format csv | awk -F, 'NR>1 {print $5}')
# Test avec de simples serveurs nginx
cat << EOF > haproxy.cfg

frontend http_front
    bind *:80
    default_backend http_back

backend http_back
    balance roundrobin
    server web-a $WEB_A_IP:5085 check
    server web-b $WEB_B_IP:5085 check
    server web-c $WEB_C_IP:5085 check
EOF

multipass transfer haproxy.cfg lb:
multipass exec lb -- sudo mv /home/ubuntu/haproxy.cfg /etc/haproxy/haproxy.cfg
multipass exec lb -- sudo systemctl restart haproxy

