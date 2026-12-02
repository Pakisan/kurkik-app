# pulsar sync: one Pulsar line at a time - staging's 4.0 document is refused on prod's 5.0 - then prod's document into its
# disaster-recovery cluster, on the same line: the plan, the name typed, the change, the diff - and the revert.
Output demo/tapes/out/06-pulsar-sync.gif
Source demo/tapes/setup.tape

# The project file trusted already, and both documents written down.
Hide
Type "kurkik trust --yes > /dev/null && kurkik pulsar export shop-staging --overwrite > /dev/null && kurkik pulsar export shop-prod --acls --consumers --overwrite > /dev/null && clear"
Enter
Sleep 10s
Show
Set Height 960

Type "kurkik pulsar sync shop-staging-pulsar.yaml shop-prod --dry-run; echo exit $?"
Enter
Sleep 8s
Type "clear"
Enter
Type "kurkik pulsar sync shop-prod-pulsar.yaml shop-dr --all --dry-run; echo exit $?"
Enter
Sleep 12s
Type "clear"
Enter
Type "kurkik pulsar sync shop-prod-pulsar.yaml shop-dr --all --overwrite --force --delete-topic persistent://shop/orders/legacy"
Enter
Sleep 14s
Type "shop-dr"
Sleep 1s
Enter
Sleep 40s
Type "clear"
Enter
Type "kurkik pulsar diff shop-prod-pulsar.yaml shop-dr --all --kinds changed,missing; echo exit $?"
Enter
Sleep 10s
Type "kurkik pulsar sync history shop-dr"
Enter
Sleep 3s
# The newest snapshot, as history lists it first.
Type `kurkik pulsar sync revert $(kurkik pulsar sync history shop-dr -o json | grep -m1 '"snapshot"' | cut -d'"' -f4) --force`
Enter
Sleep 12s
Type "shop-dr"
Sleep 1s
Enter
Sleep 40s
