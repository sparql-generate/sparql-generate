# Examples of the ESWC 2027 Resources Track paper

The queries of the figures of the paper "SPARQL-Generate 2: Language, Engines and Tooling for
Knowledge Graph and Text Generation" (ESWC 2027 Resources Track), with their inputs and their
recorded outputs. `run.sh` runs them with the command-line JAR of SPARQL-Generate 2.6.4 and
compares each output with the recorded one; for `rml/`, it first translates the mapping with
rml-to-sparql-generate 0.5.4.

```sh
./run.sh path/to/sparql-generate-2.6.4.jar
# JAVA=...    a Java other than `java` (17 or later)
# RML2SG=...  a checkout of rml-to-sparql-generate at v0.5.4 (by default, cloned from GitHub)
```

The JAR is an asset of the [release 2.6.4](https://github.com/sparql-generate/sparql-generate/releases/tag/v2.6.4).

| Folder | Query | Constructs | Output |
|---|---|---|---|
| `transit/` | `generate.rqg` (Fig. 1, left) | `GENERATE` with nested queries, a `GRAPH` block per line, a call of the named `GENERATE` query `queryset/stop.rqg` with arguments, a graph built by `FROM GENERATE` and joined by a nested query | `expected_generate.nq` (sorted N-Quads) |
| | `template.rqg` (Fig. 2, left) | `TEMPLATE` calling the named `TEMPLATE` query `queryset/stops.rqg`, which calls the `FUNCTION` query `queryset/label.rqg` | `expected_template.md` |
| | `queryset/stop-info.rqg` | a named `SELECT` query, called as an iterator by both queries | |
| `rml/` | `mapping.ttl` | an RML-Core mapping with a join, translated into `generated.rqg` | `expected_output.nq` |

In `transit/`, `sparql-generate-conf.json` maps the IRIs of the documents and of the named
queries to files. The documentation has the same queries, run by the test suite of the engine:
`docs/examples/calls-generate` and `docs/examples/calls-template` (page *Calls between queries*).
