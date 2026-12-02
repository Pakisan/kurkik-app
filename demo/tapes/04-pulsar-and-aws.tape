# Two Pulsar client lines in one run - and what a function worker runs on one - and an SQS dead-letter queue.
Output demo/tapes/out/04-pulsar-and-aws.gif
Source demo/tapes/setup.tape

# The project file trusted already, as 01 left it.
Hide
Type "kurkik trust --yes > /dev/null && clear"
Enter
Sleep 2s
Show

Type "kurkik pulsar scan shop-staging --namespace shop/orders"
Enter
Sleep 5s
Type "clear"
Enter
Type "kurkik pulsar diff shop-staging shop-prod --consumers"
Enter
Sleep 5s
Type "clear"
Enter
Type "kurkik sqs scan queues-prod"
Enter
Sleep 4s
Type "kurkik sqs diff queues-staging queues-prod"
Enter
Sleep 5s
Type "kurkik sns scan topics-prod --consumers"
Enter
Sleep 4s
