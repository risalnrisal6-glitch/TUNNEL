#!/bin/bash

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

echo "Setting up host..."

apt update -y
apt install wireguard iptables-persistent -y

mkdir -p /etc/wireguard
cd /etc/wireguard

wg genkey | tee privatekey | wg pubkey > publickey

PRIVATE_KEY=$(cat privatekey)
PUBLIC_KEY=$(cat publickey)

echo ""
echo "📌 HOST PUBLIC KEY:"
echo $PUBLIC_KEY
echo ""

cat > /etc/wireguard/wg0.conf <<EOF
[Interface]
Address = 192.168.50.1/24
ListenPort = 51820
PrivateKey = $PRIVATE_KEY

PostUp = iptables -t nat -A POSTROUTING -j MASQUERADE
PostUp = iptables -A FORWARD -i wg0 -j ACCEPT
PostUp = iptables -A FORWARD -o wg0 -j ACCEPT

PostDown = iptables -t nat -D POSTROUTING -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT
PostDown = iptables -D FORWARD -o wg0 -j ACCEPT
EOF

echo ""
echo "Paste CLIENT Public Keys (type 'done' to finish):"

COUNT=2

while true; do
    read -p "Client Key: " KEY
    [ "$KEY" == "done" ] && break

    IP="192.168.50.$COUNT"

    cat >> /etc/wireguard/wg0.conf <<EOF

[Peer]
PublicKey = $KEY
AllowedIPs = $IP/32
EOF

    # AUTO 50 PORT RANGE
    START_PORT=$((40000 + (COUNT-2)*50))
    END_PORT=$((START_PORT + 49))

    echo "Assigning $START_PORT-$END_PORT → $IP"

    iptables -t nat -A PREROUTING -p tcp --dport $START_PORT:$END_PORT -j DNAT --to $IP
    iptables -t nat -A PREROUTING -p udp --dport $START_PORT:$END_PORT -j DNAT --to $IP

    iptables -A FORWARD -p tcp -d $IP --dport $START_PORT:$END_PORT -j ACCEPT
    iptables -A FORWARD -p udp -d $IP --dport $START_PORT:$END_PORT -j ACCEPT

    COUNT=$((COUNT+1))
done

echo 1 > /proc/sys/net/ipv4/ip_forward
sed -i 's/#net.ipv4.ip_forward=1/net.ipv4.ip_forward=1/' /etc/sysctl.conf

systemctl enable wg-quick@wg0
systemctl restart wg-quick@wg0

netfilter-persistent save

echo ""
echo "✅ HOST READY (24/7)"
wg
