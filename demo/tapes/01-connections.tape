# Connections: a committed project file, reviewed and trusted, then listed and tested.
Output demo/tapes/out/01-connections.gif
Source demo/tapes/setup.tape

# From nothing: no trust yet, no user file.
Hide
Type "rm -rf .state staging-kafka.yaml && clear"
Enter
Show

Type "kurkik conn ls"
Enter
Sleep 2s
Type "kurkik trust"
Enter
Sleep 2s
Type "y"
Enter
Sleep 1.5s
Type "kurkik conn ls"
Enter
Sleep 3s
Type "kurkik conn test prod"
Enter
Sleep 3s
Type "kurkik conn test shop-prod"
Enter
Sleep 3s
Hide
Type "source <(kurkik completion bash) && clear"
Enter
Sleep 2s
Show
Type "kurkik kafka scan "
Tab@500ms 2
Sleep 2s
Ctrl+C
Sleep 1s
