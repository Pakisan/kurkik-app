# Changelog

All notable changes to kurkik are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and kurkik adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html). Early-access (`-eap.N`) and release-candidate (`-rc.N`)
builds are prereleases. Each one stops working on a set date.

## [Unreleased]

## [1.0.0-eap.2] - 2026-12-02

The Kafka and Pulsar support in this release is versioned 1.0.0-rc.1.

### Added

- Kafka export writes `x-kurkik.kafka` on every server, channel, operation and message:
  - the broker settings that differ from their defaults, and each topic's overrides;
  - consumer groups of every type (classic, consumer, share, streams), with their settings;
  - ACLs (`--acls`);
  - each subject's compatibility level.

  Settings are read against a catalog generated from kafka-clients 4.4.0. JSON Schemas are published for every
  `x-kurkik.kafka` object.
- `kurkik kafka diff` compares a document with a cluster, or two clusters, by area: `--configs`, `--acls`, `--groups`,
  `--schemas` or `--all`.
- `kurkik kafka sync` changes configuration (topic, broker and group settings), ACLs, groups and schemas, each with
  its revert. `--dry-run` asks Kafka to validate whatever it can (`validateOnly`), and anything it can't is reported
  as `not rehearsed`.
- Pulsar export writes `x-kurkik.pulsar` on the server, channels, operations and messages:
  - one server per cluster, including the clusters it replicates with;
  - every policy a namespace sets, and the brokers' settings that differ from their defaults;
  - grants and tenant admins (`--acls`), and subscriptions and producers (`--consumers`);
  - functions, sources and sinks;
  - schemas from Pulsar's registry or from an Apicurio Registry.
- `kurkik pulsar export --package` / `--packages` names the package each function, source or sink runs from.
- Pulsar settings catalogs for 4.0.14 and 5.0.0, generated from the release jars.
- `kurkik pulsar diff` compares by area: `--configs`, `--acls`, `--consumers`, `--schemas`, `--functions`,
  `--connectors` or `--all`.
- `kurkik pulsar migrate-diff` compares a 4.0 cluster with a 5.0 one, in either direction:
  - it finds what a migration left behind;
  - it maps every broker, client, producer, consumer and reader setting between the lines: renamed, retyped,
    replaced, added and removed, and defaults that moved;
  - it marks topics that became persistent for a re-check;
  - `--strict` reports migrations that need a person as drift.
- `kurkik pulsar sync` syncs every area:
  - configuration: every namespace policy export writes, and the brokers' dynamic settings;
  - ACLs: grants, tenant admins and allowed clusters;
  - consumers: subscriptions;
  - schemas: uploaded, appended to, or replaced with `--replace-schemas`;
  - functions, and connectors (sources and sinks), deployed and updated from their packages.
- A Pulsar revert deletes a tenant or namespace that the sync created, but only when nothing else is in it. Otherwise
  it keeps it and says what is still there.
- Connection previews for Amazon SNS and SQS, in the terminal UI and in MCP.
- The terminal UI's diff dialogs for Kafka and Pulsar, a migrate-diff dialog for Pulsar, and review of a sync's or a
  revert's plan.
- The MCP tool `asyncapi_sync_plan` shows what a Kafka or Pulsar sync would do, without applying anything.
- MCP `asyncapi_compare` takes `areas` for Kafka and Pulsar, and `migration: true` for Pulsar 4.0 against 5.0.
- MCP `asyncapi_export` takes `packages` for Pulsar.

### Changed

- Commands are grouped by protocol: `kurkik kafka|pulsar|sns|sqs scan|export|diff`, `kurkik kafka sync`,
  `kurkik pulsar sync` and `kurkik pulsar migrate-diff`. Each protocol has its own flags, and a connection of another
  protocol is refused with the name of the command that takes it.
- Pulsar 4.0.14 is the minimum 4.x broker. An older 4.0.x is still read, with a warning.
- `kurkik pulsar diff` compares within one Pulsar line. Given a 4.x and a 5.x, it warns and points to `migrate-diff`.
- `kurkik pulsar sync` refuses a document from the other Pulsar line.
- A JSON and an Avro schema with the same content show in a diff as "content equal, format differs". Sync warns before
  it replaces one with the other, and never converts.
- Kafka diff honours the topic prefixes a document owns.

### Removed

- `kurkik topology`, `kurkik export` and `kurkik diff`. Use `kurkik <protocol> scan|export|diff`.

### Fixed

- Kafka diff:
  - a hand-written document no longer drifts on server names;
  - a named server is no longer read as a broker id.
- Kafka export keeps Avro's `"default": null` in a payload schema.
- Export:
  - text that reads as a number stays text;
  - a setting no binding field holds is reported once, with how many channels carry it.
- Kafka reads:
  - a read is retried twice, so two consumer groups on Kafka 2.x can be read;
  - a request never outlasts the whole read, so `--timeout` under 10s works.
- Pulsar export:
  - the producers of a partitioned topic are named;
  - geo-replication's cursors and producers, and a processor's instances, are no longer reported as clients;
  - the function worker's own topics are reported as Pulsar's.
- Pulsar reads a topic written through Apicurio's serde from the named registry.
- Pulsar 5.0 package calls work.
- The Pulsar admin clients' warnings no longer leak into kurkik's output.
- SNS subscription policies keep their `null` values in the exported document.
- A cancelled read stops at once: Kafka lets go of the cluster, the AWS reads leave no thread behind, and Pulsar
  reports it as cancelled.

## [1.0.0-eap.1] - 2026-11-02

The first early-access release. It works until 2026-12-02T12:42:41Z.

### Added

- Reads Kafka, Apache Pulsar, Amazon SNS and Amazon SQS, and writes what it finds as an AsyncAPI 3.0 document.
- `kurkik conn`: named connections, with secrets kept in the OS keychain.
- `kurkik topology <conn>`: what the system says about itself, as a tree, JSON or YAML (`--details`, `--acls`).
- `kurkik export <conn>`: the same, as an AsyncAPI 3.0 document.
- `kurkik diff`: a document against a connection, two connections or two documents. Exit code 2 on drift.
- `kurkik kafka sync` and `kurkik pulsar sync` make a cluster match a document: the plan, your consent, a snapshot,
  then the change, and `revert` to put it back.
- `kurkik tui`: the terminal UI, also opened by plain `kurkik` on a terminal.
- `kurkik mcp`: read-only tools for agents, over stdio.
- `kurkik doctor` and `kurkik completion bash|zsh`.

[Unreleased]: https://github.com/Pakisan/kurkik-app/releases
[1.0.0-eap.2]: https://github.com/Pakisan/kurkik-app/releases/tag/v1.0.0-eap.2
[1.0.0-eap.1]: https://github.com/Pakisan/kurkik-app/releases/tag/v1.0.0-eap.1
