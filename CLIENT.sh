#!/bin/bash

# ===== CONFIG =====
HOST_IP="185.224.130.66"
HOST_PUBLIC_KEY="REPLACE_HOST_PUBLIC_KEY"
# ==================

clear
echo "███╗   ██╗ ██████╗ ██╗   ██╗ █████╗ "
echo "████╗  ██║██╔═══██╗██║   ██║██╔══██╗"
echo "██╔██╗ ██║██║   ██║██║   ██║███████║"
echo "██║╚██╗██║██║   ██║╚██╗ ██╔╝██╔══██║"
echo "██║ ╚████║╚██████╔╝ ╚████╔╝ ██║  ██║"
echo "╚═╝  ╚═══╝ ╚═════╝   ╚═══╝  ╚═╝  ╚═╝"
echo ""
echo "        NOVA FORWARDING 🚀"
echo "======================================"
echo ""

echo "Setting up client..."

apt update -y
apt install wireguard ufw -y

mkdir -p /etc/wireguard
cd /etc/wireguard

wg genkey | tee privatekey | wg pubkey > publickey

PRIVATE_KEY=$(cat privatekey)
PUBLIC_KEY=$(cat publickey)

echo ""
echo "📌 CLIENT PUBLIC KEY:"
echo $PUBLIC_KEY
echo ""

# Auto IP assign
LAST_IP=$(shuf -i 2-200 -n 1)
CLIENT_IP="192.168.50.$LAST_IP"

echo "Assigned IP: $CLIENT_IP"

cat > /etc/wireguard/wg0.conf <<EOF
[Interface]
Address = $CLIENT_IP/24
PrivateKey = $PRIVATE_KEY
DNS = 1.1.1.1

[Peer]
PublicKey = $HOST_PUBLIC_KEY
Endpoint = $HOST_IP:51820
AllowedIPs = 192.168.50.0/24
PersistentKeepalive = 25
EOF

systemctl enable wg-quick@wg0
systemctl restart wg-quick@wg0

ufw allow from 192.168.50.0/24
ufw allow 22
ufw --force enable

echo ""
echo "✅ CLIENT READY (24/7)"
echo "IP: $CLIENT_IP"
wg
