# HAIP: the 169.254 addresses on the private network (lab notes)

Symptom: after an OS change, a firewall rule or a network script change, the ASM or database instance
will not start on one node, or the cluster logs show trouble on the private network, although the
private IPs you configured still ping.

Why: since 11.2.0.2, Grid Infrastructure adds Highly Available IP addresses (HAIP) on the private
interfaces. They come from the link-local range 169.254.0.0/16 and you do not configure them yourself.
ASM and the database instances talk over these HAIP addresses, not over the IP you typed during install.
With up to four private interfaces, the traffic is spread across them, and if one interface fails its
HAIP moves to a surviving interface.

Typical causes when HAIP breaks:
- A firewall that blocks 169.254.0.0/16 on the private interfaces.
- The OS adds its own 169.254.0.0/16 (zeroconf) route on another NIC, so HAIP traffic goes the wrong way.
  On Linux, NOZEROCONF=yes in /etc/sysconfig/network stops that.
- Several private NICs in the SAME subnet with strict reverse path filtering (rp_filter=1): set
  rp_filter to 0 or 2 for those NICs. Oracle recommends a separate subnet for each private NIC.
- A subnet, netmask or MTU mismatch between the nodes on the same private interface.
Note: if the database parameter cluster_interconnects is set, the database does not use HAIP.

Where to look: `ip addr` on the private NIC (you should see a 169.254.x.x address next to your own),
`crsctl stat res ora.cluster_interconnect.haip -init`, and `oifcfg getif` for which NIC is the cluster_interconnect.
