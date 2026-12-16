# Examples of the ESWC 2027 Resources Track paper

The queries of the figures of the paper "SPARQL-Generate 2: Language, Engines and Tooling for
Knowledge Graph and Text Generation" (ESWC 2027 Resources Track), with their inputs and their
recorded outputs. `run.sh` runs them with the command-line JAR of SPARQL-Generate 2.6.4 and
compares each output with the recorded one; for `rml/`, it first translates the mapping with
rml-to-sparql-generate 0.5.5.

```sh
./run.sh path/to/sparql-generate-2.6.4.jar
# JAVA=...    a Java other than `java` (17 or later)
# RML2SG=...  a checkout of rml-to-sparql-generate at v0.5.5 (by default, cloned from GitHub)
```

The JAR is an asset of the [release 2.6.4](https://github.com/sparql-generate/sparql-generate/releases/tag/v2.6.4).

| Folder | Query | Constructs | Output |
|---|---|---|---|
| `transit/` | `generate.rqg` (Fig. 2, top left) | `GENERATE` with a `FROM GENERATE` call of the named `GENERATE` query `stop-info.rqg`, which reads `stops.csv` once into a graph, chained iterators over `lines.json`, and a `WHERE` clause that joins them | `output.ttl` (Fig. 2, top right; laid out by hand, compared triple by triple) |
| | `template.rqg` (Fig. 2, middle left) | `TEMPLATE` with the same `FROM GENERATE` call, calling the named `TEMPLATE` query `stops.rqg`, whose `WHERE` clause reads that graph and which calls the `FUNCTION` query `label.rqg` | `output.md` (Fig. 2, bottom left) |
| | `stop-info.rqg` | a named `GENERATE` query without parameters, called by `FROM GENERATE` in both queries | |
| `transit-rml/` | `mapping.ttl` | the RML-Core equivalent of `transit/generate.rqg`: two triples maps, a template with a multi-valued reference (`{$.stops[*]}`) instead of a join; RML has no equivalent of `template.rqg` | `transit/output.ttl` |
| `rml/` | `mapping.ttl` | an RML-Core mapping with a join, translated into `generated.rqg` | `expected_output.nq` |

In `transit/`, `sparql-generate-conf.json` maps the IRIs of the documents and of the named
queries to files. The documentation has the same `TEMPLATE` query, and a larger `GENERATE` example with nested
queries, `GRAPH` blocks and `FROM GENERATE`, run by the test suite of the engine:
`docs/examples/calls-generate` and `docs/examples/calls-template` (page *Calls between queries*).
