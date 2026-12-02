# kafka sync: the plan, who reads what it destroys, the name typed, the change - and the revert that puts prod back.
Output demo/tapes/out/05-kafka-sync.gif
Source demo/tapes/setup.tape

# The project file trusted already, staging written down as 02 left it, and somebody reading orders.created.
Hide
Type "kurkik trust --yes > /dev/null && kurkik kafka export staging --overwrite > /dev/null && (./reader.sh &) && sleep 5 && clear"
Enter
Sleep 8s
Show
Set Height 960

Type "kurkik kafka sync staging-kafka.yaml prod --dry-run; echo exit $?"
Enter
Sleep 7s
Type "clear"
Enter
Type "kurkik kafka sync staging-kafka.yaml prod --overwrite --force --delete-topic shipments.dispatched"
Enter
Sleep 7s
Type "prod"
Sleep 1s
Enter
Sleep 12s
Type "clear"
Enter
Type "kurkik kafka diff staging-kafka.yaml prod --kinds changed,missing; echo exit $?"
Enter
Sleep 5s
Type "kurkik kafka sync history prod"
Enter
Sleep 3s
# The newest snapshot, as history lists it first.
Type "kurkik kafka sync revert $(kurkik kafka sync history prod -o json | grep -m1 '\"snapshot\"' | cut -d'\"' -f4) --force"
Enter
Sleep 8s
Type "prod"
Sleep 1s
Enter
Sleep 12s

Hide
Type "pkill -f 'kafka-console-consumer.sh' ; clear"
Enter
Show
