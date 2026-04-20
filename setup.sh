#!/bin/bash

# ===== CONFIG =====
REPO="https://github.com/risalnrisal6-glitch/TUNNEL.git"
DIR="nova-tunnel"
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

echo "Installing dependencies..."
apt update -y
apt install git curl -y

# Clone or update repo
if [ -d "$DIR" ]; then
    echo "Updating existing repo..."
    cd $DIR
    git pull
else
    echo "Cloning repo..."
    git clone $REPO $DIR
    cd $DIR
fi

echo ""
echo "1) Setup HOST (Gateway VPS)"
echo "2) Setup CLIENT (Node VPS)"
echo "3) Update Scripts"
echo "4) Exit"
echo ""

read -p "Choose option: " CHOICE

case $CHOICE in

1)
    echo "Running HOST setup..."
    chmod +x HOST.sh
    ./HOST.sh
    ;;

2)
    echo "Running CLIENT setup..."
    chmod +x CLINT.sh
    ./CLINT.sh
    ;;

3)
    echo "Updating scripts..."
    git pull
    echo "✅ Updated!"
    ;;

4)
    echo "Exit."
    exit
    ;;

*)
    echo "Invalid option!"
    ;;
esac
