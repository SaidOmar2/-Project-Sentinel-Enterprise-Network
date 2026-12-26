# --- ISP-Router ---
ip addr add 203.0.113.1/30 dev eth0
ip addr add 203.0.113.5/30 dev eth1
ip link set eth0 up && ip link set eth1 up
sysctl -w net.ipv4.ip_forward=1

# --- HQ-Edge-FW (WAN, VLAN Gateways, IPsec VPN, Zero-Trust ACLs) ---
ip addr add 203.0.113.2/30 dev eth0
ip link set eth0 up && ip link set eth1 up
ip route add default via 203.0.113.1
sysctl -w net.ipv4.ip_forward=1

ip link add link eth1 name eth1.10 type vlan id 10
ip link add link eth1 name eth1.20 type vlan id 20
ip link add link eth1 name eth1.99 type vlan id 99
ip addr add 10.1.10.1/24 dev eth1.10
ip addr add 10.1.20.1/24 dev eth1.20
ip addr add 10.1.99.1/24 dev eth1.99
ip link set eth1.10 up && ip link set eth1.20 up && ip link set eth1.99 up

# IPsec Site-to-Site Tunnel (AES-256-GCM)
ip xfrm state add src 203.0.113.2 dst 203.0.113.6 proto esp spi 0x1001 mode tunnel aead 'rfc4106(gcm(aes))' 0x111111111111111111111111111111111111111111111111111111111111111100000001 128
ip xfrm state add src 203.0.113.6 dst 203.0.113.2 proto esp spi 0x1002 mode tunnel aead 'rfc4106(gcm(aes))' 0x222222222222222222222222222222222222222222222222222222222222222200000002 128
ip xfrm policy add src 10.1.0.0/16 dst 10.2.30.0/24 dir out tmpl src 203.0.113.2 dst 203.0.113.6 proto esp mode tunnel
ip xfrm policy add src 10.2.30.0/24 dst 10.1.0.0/16 dir in tmpl src 203.0.113.6 dst 203.0.113.2 proto esp mode tunnel
ip xfrm policy add src 10.2.30.0/24 dst 10.1.0.0/16 dir fwd tmpl src 203.0.113.6 dst 203.0.113.2 proto esp mode tunnel
ip route add 10.2.30.0/24 via 203.0.113.1

# Zero-Trust Micro-Segmentation (Isolate VLAN 99 Management/IDS)
ip rule add from 10.1.10.0/24 to 10.1.99.0/24 prohibit
ip rule add from 10.2.30.0/24 to 10.1.99.0/24 prohibit

# --- Branch-Edge-FW (WAN, VLAN 30 Gateway, IPsec VPN) ---
ip addr add 203.0.113.6/30 dev eth0
ip link set eth0 up && ip link set eth1 up
ip route add default via 203.0.113.5
sysctl -w net.ipv4.ip_forward=1

ip link add link eth1 name eth1.30 type vlan id 30
ip addr add 10.2.30.1/24 dev eth1.30
ip link set eth1.30 up

ip xfrm state add src 203.0.113.6 dst 203.0.113.2 proto esp spi 0x1002 mode tunnel aead 'rfc4106(gcm(aes))' 0x222222222222222222222222222222222222222222222222222222222222222200000002 128
ip xfrm state add src 203.0.113.2 dst 203.0.113.6 proto esp spi 0x1001 mode tunnel aead 'rfc4106(gcm(aes))' 0x111111111111111111111111111111111111111111111111111111111111111100000001 128
ip xfrm policy add src 10.2.30.0/24 dst 10.1.0.0/16 dir out tmpl src 203.0.113.6 dst 203.0.113.2 proto esp mode tunnel
ip xfrm policy add src 10.1.0.0/16 dst 10.2.30.0/24 dir in tmpl src 203.0.113.2 dst 203.0.113.6 proto esp mode tunnel
ip xfrm policy add src 10.1.0.0/16 dst 10.2.30.0/24 dir fwd tmpl src 203.0.113.2 dst 203.0.113.6 proto esp mode tunnel
ip route add 10.1.0.0/16 via 203.0.113.5
