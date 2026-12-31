# Rolling patch traps: binaries patched, database not (lab notes)

Symptom: a Release Update was applied "successfully" on all nodes, but a fix still does not work, or
dba_registry_sqlpatch does not show the new patch.

Why: a database RU has two parts. First the binaries in each Oracle home (node by node in a rolling
patch, so the cluster stays up). Then the SQL part inside the database, applied by datapatch. In RAC,
datapatch runs ONCE, after all nodes run the new binaries, with all PDBs open. If it is skipped, or its errors are missed, the
binaries are new and the dictionary is old.

Other traps:
- Not every patch is rolling. Read the patch README before you plan downtime.
- In-place patching changes the home you are running from. Out-of-place patching (prepare a new,
  already patched home, then switch) makes the downtime per node much shorter and gives an easy way back.
- Grid Infrastructure and database homes are separate homes (opatchauto can patch both in one run); check both with `opatch lspatches`.

Check after every patch:
  select con_id, patch_id, action, status, action_time from cdb_registry_sqlpatch order by action_time;
  (run in the root: cdb_ shows every container, dba_ only the one you are in)
  opatch lspatches   (in each home, on each node)
Status must be SUCCESS for the new patch in every container.
