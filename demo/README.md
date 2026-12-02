# kurkik demo

![kurkik: doctor, trusting the project's connections, and the terminal UI on a Kafka cluster](assets/kurkik-demo.gif)

A staging and a prod of Apache Kafka, Apache Pulsar, Amazon SNS and Amazon SQS, plus Pulsar prod's disaster-recovery
cluster, running in Docker on your machine, a little apart from each other, and a connections file that names them.
Use it for a first look at kurkik, a talk or a recording. Everything kurkik does here only reads, except the seed
script and the two optional syncs at the end, which put back what they change.

The recording above shows `kurkik doctor`, the project's connections going from `untrusted` to `ok`, and the terminal UI
on the Kafka prod cluster: overview, topics, brokers, consumer groups, ACLs and schemas.

## Prerequisites

- **kurkik 1.0.0-eap.2 or newer, installed** with `curl -fsSL https://kurkik.pavelon.dev/install.sh | sh` (see
  [Install](../README.md#install)). `kurkik version` must show an `ends:` date that has not passed: past it, every
  command exits with code 77 until you install a newer release. The demo uses whatever `kurkik` is on your `PATH` (or
  `~/.kurkik/bin`); nothing is built.
- **Docker with Compose v2** (`docker compose version`). The whole stack needs about **6.5 GB** of memory in Docker, and
  the first start pulls about 3.2 GB of images. To run one system, see [One system at a time](#one-system-at-a-time).
- **bash and curl.** macOS or Linux; on Windows, use WSL.
- **Free ports** 19092, 29092, 18080, 28080, 38080, 18081 and 14566. They are off the defaults on purpose, so a Kafka, a
  Pulsar or a LocalStack of your own that is already running is left alone.

## Start

Run these from the root of this repository.

```bash
docker compose -f demo/docker-compose.yml up -d --wait   # the systems; the first time it pulls the images
demo/seed.sh                                             # fills them with an "orders" platform; about 3 minutes
source demo/env.sh                                       # this shell: kurkik, and kurkik's files kept under demo/.state
cd demo && kurkik                                        # the terminal UI
```

`env.sh` prints the version of the kurkik it found, and when that release stops working. It sets the shell up so that
your own `~/.config/kurkik` is neither read nor written: the connections file, the trust records and the snapshots a
sync writes all go under `demo/.state`. Open a new shell to get your own settings back.

The project's connections have to be trusted before kurkik uses them, since the file could have come from anybody:

```bash
kurkik conn ls     # nine connections, all "untrusted"
kurkik trust       # what the file would contact, and which variables it reads; answer y
kurkik conn ls     # all "ok"
```

## What is launched

| Service | Address | Image | Is |
|---|---|---|---|
| `kafka-staging` | `localhost:19092` | `apache/kafka:4.4.0` | the staging Kafka cluster |
| `kafka-prod` | `localhost:29092` | `apache/kafka:4.4.0` | the prod Kafka cluster; it enforces ACLs |
| `registry` | `http://localhost:18081` | `apicurio/apicurio-registry-mem:2.6.5.Final` | prod's schema registry, in memory |
| `pulsar-staging` | `http://localhost:18080` | `apachepulsar/pulsar:4.0.14` | Pulsar on the 4.0 LTS line |
| `pulsar-prod` | `http://localhost:28080` | `apachepulsar/pulsar:5.0.0` | Pulsar 5.0 |
| `pulsar-dr` | `http://localhost:38080` | `apachepulsar/pulsar:5.0.0` | prod's disaster-recovery cluster, on prod's line: what a Pulsar sync brings into line |
| `localstack` | `http://localhost:14566` | `localstack/localstack:4.9` | SNS and SQS; staging is account `111111111111`, prod `222222222222` |

Nothing is kept: `down` forgets all of it. Each service has a small heap and a memory limit. The Pulsar clusters run
their function worker, so they have functions, a source and a sink to show.

`seed.sh` fills them with an "orders" platform whose staging and prod have drifted apart:

- **Kafka:** prod has 12 partitions of `orders.created` where staging has 6, keeps `orders.paid` a day rather than a week,
  has no `payments.refunded`, and has a `shipments.dispatched` staging does not. Prod grants each service what it uses
  and denies `analytics` the customers topic.
- **Schema registry:** prod's holds the orders' Avro schemas, a customer's key and JSON value, and a shared `Money` record.
- **Pulsar:**
  - The partitions of `shop/orders/paid` and the namespace's message TTL differ. Prod has a `refunds` topic and an
    `audit` subscription that staging lacks. Both have 25 orders on `created` that nobody has read.
  - Both run the demo's processors: the function `enrich` (`created` to `enriched`), the function `normalise`, which
    reads through a SerDe of its own, and the source `ticks`. Prod runs `enrich` twice over, and only staging has the
    sink `audit-log`.
  - The disaster-recovery cluster is behind: `shop/orders` sets nothing, `paid` has 8 partitions to prod's 6, and a
    `legacy` topic that prod has since dropped is still there.
- **SQS:** prod's `orders-queue` hides messages for 60 s rather than 30 and gives up after 3 receives rather than 5, and
  prod has an `audit-queue` that anyone may send to.
- **SNS:** prod has a `shipments` topic, and its `orders` subscription delivers wrapped where staging's is raw.

The files here:

- `docker-compose.yml` starts the systems; `seed.sh` fills them, and is safe to run again.
- `pulsar/kurkik-processors.jar` holds the Pulsar function, source, sink and SerDe that `seed.sh` deploys. It's a few
  kilobytes of Java 17 classes, built from kurkik's sources.
- `.kurkik/connections.yaml` names nine connections, and holds no secret:
  - Kafka: `staging` and `prod`;
  - Pulsar: `shop-staging`, `shop-prod` and `shop-dr`;
  - SQS: `queues-staging` and `queues-prod`;
  - SNS: `topics-staging` and `topics-prod`.
- `env.sh` sets up the shell, as above. `reader.sh` keeps a consumer reading `orders.created` on prod, so a group has a
  member: `./reader.sh &` from `demo/`, and `kill %1` to stop it.

## Try it

From `demo/`, after `source demo/env.sh` and trusting the connections:

```bash
kurkik doctor                                        # what this installation can reach
kurkik conn test prod                                # does it answer
kurkik kafka scan prod --groups                      # topics, the settings somebody changed, who reads them
kurkik kafka scan prod --all                         # every setting and where it comes from, the ACLs, the registry
kurkik pulsar scan shop-prod --all                   # the same for Pulsar, with its functions, source and sink
kurkik sns scan topics-prod --all                    # SNS; kurkik sqs scan queues-prod for SQS
kurkik kafka export staging                          # staging written down as an AsyncAPI 3.0 document
kurkik kafka diff staging-kafka.yaml prod            # that document against prod: exit 2, drift
kurkik kafka diff staging prod --all                 # two clusters, ACLs, groups and schemas too
kurkik pulsar diff shop-staging shop-prod --consumers   # a Pulsar 4.0 cluster against a 5.0 one
kurkik pulsar migrate-diff shop-staging shop-prod    # the same two, every setting mapped between 4.0 and 5.0
kurkik sqs diff queues-staging queues-prod           # sns diff topics-staging topics-prod for SNS
kurkik                                               # the terminal UI
```

Exit codes: `0` no drift, `2` drift, `3` nothing drifted but something stayed unchecked.

`kurkik pulsar diff` across a 4.0 and a 5.0 cluster leaves broker settings out, because they were renamed and their
defaults moved between the lines. It warns about this and names `migrate-diff`, which compares across the lines.

### Sync Kafka: staging's document into prod, and back

Start somebody reading first, so the plan has a reader to name:

```bash
./reader.sh &
kurkik kafka sync staging-kafka.yaml prod --dry-run      # the plan, and what each change costs; Kafka validates it
kurkik kafka sync staging-kafka.yaml prod --overwrite --force --delete-topic shipments.dispatched
                                                         # names who is reading what it destroys, asks for "prod" typed
kurkik kafka diff staging-kafka.yaml prod --kinds changed,missing
                                                         # only prod's authorizer is left: a broker file sets it
kurkik kafka sync history prod                           # the syncs that can be reverted
kurkik kafka sync revert <the snapshot> --force          # prod back as it was
kill %1
```

### Sync Pulsar: one line at a time

Sync brings a cluster in line only with a document of its own Pulsar line. Staging's 4.0 document is refused on prod's
5.0, so prod's own document goes into its disaster-recovery cluster:

```bash
kurkik pulsar export shop-staging
kurkik pulsar sync shop-staging-pulsar.yaml shop-prod --dry-run   # refused: 4.0 into 5.0; it points to migrate-diff
kurkik pulsar export shop-prod --acls --consumers
kurkik pulsar sync shop-prod-pulsar.yaml shop-dr --all --dry-run  # the plan; Pulsar has no rehearsal, the plan is all of it
kurkik pulsar sync shop-prod-pulsar.yaml shop-dr --all --overwrite --force --delete-topic persistent://shop/orders/legacy
                                                                  # asks for "shop-dr" typed
kurkik pulsar diff shop-prod-pulsar.yaml shop-dr --all --kinds changed,missing
                                                                  # only the processors are left
kurkik pulsar sync history shop-dr
kurkik pulsar sync revert <the snapshot> --force                  # shop-dr back as it was
```

Sync leaves the functions and the source alone and says why. Pulsar never reports which package a processor runs
from, so the document has to name it (`kurkik pulsar export --package`).

In the terminal UI, the same syncs are `s` on `prod` or `shop-dr`, and `u` lists what can be reverted.

Add `--yes` to a sync or revert where nobody can type the cluster's name. To run them again from the start, seed again.

## One system at a time

`seed.sh` skips what is not running, so a demo of one system needs only that one:

```bash
docker compose -f demo/docker-compose.yml up -d --wait kafka-staging kafka-prod registry      # about 1.8 GB
docker compose -f demo/docker-compose.yml up -d --wait localstack                             # about 0.5 GB
docker compose -f demo/docker-compose.yml up -d --wait pulsar-staging pulsar-prod pulsar-dr   # about 4.2 GB
demo/seed.sh
```

## Stop, and start over

```bash
docker compose -f demo/docker-compose.yml down   # the systems forget everything
rm -rf demo/.state                               # kurkik forgets the trust, the user file and the snapshots
```

## If something goes wrong

- **Every command exits 77:** this kurkik release has stopped working. Install a newer one.
- **`Unmatched argument` for `kurkik kafka scan` or `kurkik pulsar diff`:** the installed kurkik is older than
  1.0.0-eap.2, whose commands are grouped by protocol. Run the install script again.
- **A container was killed:** Docker's VM ran out of memory. Give it more, or start one system.
- **A Pulsar container exits after `docker compose stop` and `start`:** a standalone keeps its old address in its
  data. Recreate it, then seed again: `docker compose -f demo/docker-compose.yml up -d --wait --force-recreate
  pulsar-staging` (or whichever one it was).
- **A port is in use:** something on this machine uses one of the ports above. Stop it, or edit the port in
  `docker-compose.yml` and in `.kurkik/connections.yaml`.
- **`seed.sh` says "skipped: ... is not running":** start that service, then run `seed.sh` again.
- **A connection is `untrusted`:** run `kurkik trust`.

Report anything else as an [issue](https://github.com/Pakisan/kurkik-app/issues), with the output of `kurkik version`
and `kurkik doctor`.

## Record the GIFs again

The GIFs are made with [VHS](https://github.com/charmbracelet/vhs) (`brew install vhs`, which brings ttyd and ffmpeg).
Start the systems and seed them, then from the root of this repository:

```bash
vhs demo/tapes/tour.tape     # about 3 minutes, Kafka only; writes demo/assets/kurkik-demo.gif
```

The walkthrough, a part each, is recorded into `demo/tapes/out/`. Run them in this order: `03` compares against the
document `02` exports.

```bash
vhs demo/tapes/01-connections.tape
vhs demo/tapes/02-topology-export-diff.tape
vhs demo/tapes/03-terminal-ui.tape
vhs demo/tapes/04-pulsar-and-aws.tape
vhs demo/tapes/05-kafka-sync.tape      # changes prod, and puts it back
vhs demo/tapes/06-pulsar-sync.tape     # staging into prod refused, prod into shop-dr, and back
```

`tapes/setup.tape` is the look they share. They use the `kurkik` on your `PATH`, and show paths under your checkout, so
record them from a directory whose path you are happy to publish. Expect to adjust a `Sleep` or two to your machine.
