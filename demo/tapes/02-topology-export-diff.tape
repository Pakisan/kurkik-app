# The command line: what prod holds, staging written down as AsyncAPI, and what prod does not agree with.
Output demo/tapes/out/02-topology-export-diff.gif
Source demo/tapes/setup.tape

# The project file trusted already, as 01 left it.
Hide
Type "kurkik trust --yes > /dev/null && clear"
Enter
Sleep 2s
Show

Type "kurkik kafka scan prod --groups"
Enter
Sleep 4s
Type "kurkik kafka export staging --overwrite"
Enter
Sleep 3s
Type "kurkik kafka diff staging-kafka.yaml prod; echo exit $?"
Enter
Sleep 5s
Type "clear"
Enter
Type "kurkik kafka diff staging prod; echo exit $?"
Enter
Sleep 5s
Type "kurkik kafka diff staging prod --all --kinds changed,missing,unmanaged; echo exit $?"
Enter
Sleep 5s
