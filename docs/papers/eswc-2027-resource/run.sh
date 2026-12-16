#!/bin/sh
# Runs the examples of the Resources Track paper with the command-line JAR of
# SPARQL-Generate 2.6.4 and compares each output with the recorded one.
#   ./run.sh path/to/sparql-generate-2.6.4.jar
# The JAR: https://github.com/sparql-generate/sparql-generate/releases/tag/v2.6.4
# The translator (for rml/): a checkout of rml-to-sparql-generate at v0.5.5 in
# $RML2SG (by default, cloned from GitHub into a temporary directory). Java 17 or later: $JAVA.
set -u
JAR=${1:?usage: run.sh sparql-generate-2.6.4.jar}
JAR=$(cd "$(dirname "$JAR")" && pwd)/$(basename "$JAR")
JAVA=${JAVA:-java}
HERE=$(cd "$(dirname "$0")" && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
if [ -z "${RML2SG:-}" ]; then
  RML2SG=$TMP/rml-to-sparql-generate
  git -c advice.detachedHead=false clone -q --depth 1 --branch v0.5.5 https://github.com/sparql-generate/rml-to-sparql-generate.git "$RML2SG"
fi
status=0
check() { # name, exit status, output, expected
  if [ "$2" -eq 0 ] && cmp -s "$3" "$4"; then echo "ok   $1"; else echo "FAIL $1"; status=1; fi
}
sg() { "$JAVA" -jar "$JAR" -l ERROR "$@"; }

cd "$HERE/transit"
sg -d . -q generate.rqg -fo NQUADS | LC_ALL=C sort > "$TMP/generate.nq"
st=$?
# output.ttl, laid out by hand for the figure, read back by the engine as N-Triples.
mkdir -p "$TMP/ttl/dataset" && cp output.ttl "$TMP/ttl/dataset/default.ttl"
echo 'GENERATE { ?s ?p ?o } WHERE { ?s ?p ?o }' > "$TMP/ttl/all.rqg"
(cd "$TMP/ttl" && sg -d . -q all.rqg -fo NQUADS) | LC_ALL=C sort > "$TMP/expected_generate.nq"
check "transit/generate.rqg (GENERATE, FROM GENERATE of a named GENERATE, iterators, WHERE)" $st "$TMP/generate.nq" "$TMP/expected_generate.nq"
sg -d . -q template.rqg > "$TMP/template.md"
check "transit/template.rqg (TEMPLATE, FROM GENERATE, named TEMPLATE, FUNCTION)" $? "$TMP/template.md" output.md

# RML: the mapping translated by rml-to-sparql-generate, then the generated query; the
# recorded rml/generated.rqg (variable names vary from one translation to the next; the
# IRIs of the triples maps, in comments, are replaced by mapping.ttl) gives the same output.
cd "$HERE/rml"
mkdir -p "$TMP/rml/dataset" && cp mapping.ttl "$TMP/rml/dataset/default.ttl" && cp -r data "$TMP/rml/"
cp -r "$RML2SG/rml2sparql-generate.rqg" "$RML2SG/templates" "$RML2SG/iterators" "$TMP/rml/"
(cd "$TMP/rml" && sg -d . -q rml2sparql-generate.rqg -b http://example.com/base/ -o out.rqg)
sg -d "$TMP/rml/data" -q ../out.rqg -b http://example.com/base/ -fo NQUADS | LC_ALL=C sort > "$TMP/rml.nq"
check "rml/mapping.ttl (translated: a join through FROM GENERATE)" $? "$TMP/rml.nq" expected_output.nq
sg -d data -q ../generated.rqg -b http://example.com/base/ -fo NQUADS | LC_ALL=C sort > "$TMP/rml2.nq"
check "rml/generated.rqg (the recorded translation)" $? "$TMP/rml2.nq" expected_output.nq

# transit-rml: the RML-Core equivalent of transit/generate.rqg, translated, gives output.ttl.
cd "$HERE/transit-rml"
mkdir -p "$TMP/trml/dataset" "$TMP/trml/data" && cp mapping.ttl "$TMP/trml/dataset/default.ttl" && cp lines.json stops.csv "$TMP/trml/data/"
cp -r "$RML2SG/rml2sparql-generate.rqg" "$RML2SG/templates" "$RML2SG/iterators" "$TMP/trml/"
(cd "$TMP/trml" && sg -d . -q rml2sparql-generate.rqg -b http://example.com/base/ -o out.rqg)
sg -d "$TMP/trml/data" -q ../out.rqg -b http://example.com/base/ -fo NQUADS | LC_ALL=C sort > "$TMP/trml.nq"
check "transit-rml/mapping.ttl (translated: the same output as transit/generate.rqg)" $? "$TMP/trml.nq" "$TMP/expected_generate.nq"
exit $status
