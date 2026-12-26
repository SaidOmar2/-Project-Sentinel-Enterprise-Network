# --- HQ-Core-SW (802.1Q Access Ports & SPAN Port Mirroring) ---
ovs-vsctl set port eth2 tag=10
ovs-vsctl set port eth3 tag=20
ovs-vsctl set port eth4 tag=99
ovs-vsctl -- --id=@m create mirror name=span-mirror select-all=true output-port=$(ovs-vsctl get port eth4 _uuid) -- set bridge br0 mirrors=@m

# --- Branch-SW ---
ovs-vsctl set port eth2 tag=30
