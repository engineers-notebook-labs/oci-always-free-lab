"""Clean up what the lab no longer needs (Engineer's Notebook, compartment en-lab).

  python cleanup_lab.py          # show what would be removed
  python cleanup_lab.py --yes    # remove it

Removes ONLY: the stopped ODA Simulator VM "oda-sim-flex" (with its boot volume) and the
leftover boot volume of the old "my-free-server" (must be unattached). Keeps lab-arm-vm.
"""
import sys, time, oci

YES = "--yes" in sys.argv
cfg = oci.config.from_file()
idn, cc, bs = oci.identity.IdentityClient(cfg), oci.core.ComputeClient(cfg), oci.core.BlockstorageClient(cfg)
comps = [cfg["tenancy"]] + [c.id for c in idn.list_compartments(cfg["tenancy"], compartment_id_in_subtree=True).data
                            if c.lifecycle_state == "ACTIVE"]
LAB = [c for c in idn.list_compartments(cfg["tenancy"]).data if c.name == "en-lab" and c.lifecycle_state == "ACTIVE"][0].id
ads = [a.name for a in idn.list_availability_domains(cfg["tenancy"]).data]


def storage():
    vols = [v for c in comps for a in ads for v in bs.list_boot_volumes(availability_domain=a, compartment_id=c).data
            if v.lifecycle_state not in ("TERMINATED", "TERMINATING")]
    return vols, sum(v.size_in_gbs for v in vols)


print("== compute in en-lab")
vms = [i for i in cc.list_instances(LAB).data if i.lifecycle_state not in ("TERMINATED", "TERMINATING")]
for i in vms:
    print(f"  {i.display_name:<14} {i.shape:<22} {i.lifecycle_state:<8} -> {'REMOVE' if i.display_name == 'oda-sim-flex' else 'keep'}")
vols, tot = storage()
attached = {a.boot_volume_id for c in comps for a2 in ads for a in cc.list_boot_volume_attachments(a2, c).data
            if a.lifecycle_state == "ATTACHED"}
print(f"== boot volumes: {tot} GB of 200 GB free storage")
for v in vols:
    name = v.display_name.replace(" (Boot Volume)", "")
    print(f"  {name:<14} {v.size_in_gbs:>3} GB  {'attached' if v.id in attached else 'NOT attached'}")
if not YES:
    sys.exit("\n(dry run - add --yes to remove)")

oda = [i for i in vms if i.display_name == "oda-sim-flex"]
if oda:
    print("\n== terminating oda-sim-flex (boot volume too)")
    cc.terminate_instance(oda[0].id, preserve_boot_volume=False)
    t0 = time.time()
    while cc.get_instance(oda[0].id).data.lifecycle_state != "TERMINATED":
        time.sleep(10)
    print(f"  oda-sim-flex TERMINATED in {time.time() - t0:.0f} s")

old = [v for v in vols if v.display_name.startswith("my-free-server") and v.id not in attached]
for v in old:
    print("\n== deleting leftover boot volume of my-free-server (not attached)")
    bs.delete_boot_volume(v.id)
    t0 = time.time()
    while bs.get_boot_volume(v.id).data.lifecycle_state != "TERMINATED":
        time.sleep(5)
    print(f"  deleted in {time.time() - t0:.0f} s")

time.sleep(5)
vols, tot = storage()
print(f"\n== after clean-up: {tot} GB of 200 GB used; left: " + ", ".join(v.display_name.replace(' (Boot Volume)', '') for v in vols))
