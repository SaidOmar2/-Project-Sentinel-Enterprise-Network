# HQ-Staff-PC (VLAN 10)
ip addr add 10.1.10.10/24 dev eth0 && ip link set eth0 up && ip route add default via 10.1.10.1

# HQ-Server (VLAN 20)
ip addr add 10.1.20.10/24 dev eth0 && ip link set eth0 up && ip route add default via 10.1.20.1

# Suricata-IDS (VLAN 99)
ip addr add 10.1.99.10/24 dev eth0 && ip link set eth0 up && ip route add default via 10.1.99.1

# Branch-PC (VLAN 30)
ip addr add 10.2.30.10/24 dev eth0 && ip link set eth0 up && ip route add default via 10.2.30.1
