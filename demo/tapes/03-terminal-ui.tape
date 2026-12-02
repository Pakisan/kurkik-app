# The terminal UI: preview a Kafka, a Pulsar, an SNS and an SQS connection, walk a diff, add a connection in a form, export with a choice.
Output demo/tapes/out/03-terminal-ui.gif
Source demo/tapes/setup.tape

# The project file trusted already, as 01 left it; somebody reading orders.created on prod, so a group has a member.
Hide
Type "kurkik trust --yes > /dev/null && (./reader.sh &) && sleep 5 && clear"
Enter
Sleep 2s
Show
Set Height 900

Type "kurkik"
Enter
Sleep 3s
# prod previewed: whether it answers, and all kurkik sees there - the overview first.
Down
Sleep 500ms
Enter
Sleep 4s
# Its topics, and all of one: every setting and where it comes from, its partitions, its schema, who reads it.
Tab
Sleep 1.5s
Down
Enter
Sleep 2s
Down@300ms 8
Sleep 1s
Escape
Sleep 1s
# Brokers, then groups - the one being read has a member - then who may do what.
Tab
Sleep 1.5s
Tab
Sleep 1.5s
Enter
Sleep 2.5s
Escape
Tab
Sleep 2.5s
# The registry's subjects, linked to their topics, and a schema whole.
Tab
Sleep 1.5s
Down@400ms 3
Enter
Sleep 3s
Escape
Sleep 1s
Escape
Sleep 1s
# shop-prod previewed: Pulsar's own - tenants, namespaces and topics as a tree, a namespace's every policy, a topic's
# backlog and schema, then who subscribes, who may do what, the schemas and the brokers.
Down@300ms 2
Enter
Sleep 4s
Tab
Sleep 2s
Down@400ms 3
Enter
Sleep 3s
Escape
Down
Enter
Sleep 2s
Down@300ms 10
Sleep 1s
Escape
Sleep 1s
Tab
Sleep 2s
Tab
Sleep 2s
Tab
Sleep 1.5s
Enter
Sleep 2.5s
Escape
Tab
Sleep 2s
Escape
Sleep 1s
# topics-prod previewed: SNS's own - whose account it is, the topics and every attribute of one, who subscribes and
# what reaches them, who may publish, and where what cannot be delivered goes.
Down@300ms 4
Enter
Sleep 4s
Tab
Sleep 1.5s
Enter
Sleep 2s
Down@300ms 12
Sleep 1s
Escape
Sleep 1s
Tab
Sleep 1.5s
Enter
Sleep 2.5s
Escape
Tab
Sleep 2s
Tab
Sleep 2s
Escape
Sleep 1s
# queues-prod previewed: SQS's own - how many messages it counts in each queue, every attribute of one, who may send
# to them and the queue anyone may, and the dead letters waiting, with who may send them there.
Up@300ms 2
Enter
Sleep 4s
Tab
Sleep 1.5s
Down@300ms 3
Enter
Sleep 2s
Down@300ms 14
Sleep 1s
Escape
Sleep 1s
Tab
Sleep 2s
Tab
Sleep 1.5s
Enter
Sleep 2.5s
Escape
Sleep 1s
Escape
Sleep 1s
# staging against prod, as a tree; hide what is only on prod, then compare who consumes too.
Up@300ms 5
Type "f"
Sleep 1s
Down
Enter
Sleep 4s
Down@500ms 3
Sleep 1.5s
Type "3"
Sleep 1.5s
Type "3"
Sleep 1s
Type "c"
Sleep 4s
Escape
Sleep 1s
# A new connection: only the fields its choices use, checked as it is typed.
Type "a"
Sleep 1s
Enter
Sleep 1s
Type "orders-dev"
Down
Type "localhost:9"
Sleep 1.5s
Type "092"
Down
Right@600ms 3
Sleep 2s
Escape
Sleep 1s
# An export that says where it writes, and what it does with a document already there.
Type "x"
Sleep 2s
Down@400ms 2
Right
Sleep 2s
Escape
Sleep 1s
Type "q"
Sleep 1s
Hide
Type "pkill -f 'kafka-console-consumer.sh' ; clear"
Enter
Show
