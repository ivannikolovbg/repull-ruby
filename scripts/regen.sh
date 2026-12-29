#!/usr/bin/env bash
# Regenerate the Ruby SDK from the live OpenAPI spec.
#
# 1. Snapshots https://api.repull.dev/openapi.json -> openapi/v1.json, unmodified.
#    The snapshot must stay byte-for-byte the live spec: the Spec freshness check
#    (scripts/check-spec-freshness.py, shared with every SDK repo) compares it to
#    the live API, so any change written back into it shows up as drift.
# 2. Normalizes a temporary copy for the generator (never the snapshot) — strips overly narrow string enums that the live
#    API is known to violate (e.g. Reservation.platform = "test-flows",
#    Reservation.status = "accept"). The Ruby generator emits unconditional
#    enum-validating setters, so any out-of-list value crashes deserialization.
#    We accept all string values and let consumers compare against constants
#    of their own choosing.
# 3. Regenerates lib/repull/ via openapi-generator-cli (Ruby template).
#
# Requires: bash, curl, python3, npx (Node.js), Java (openapi-generator runtime).

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SPEC_URL="${REPULL_SPEC_URL:-https://api.repull.dev/openapi.json}"
SPEC_PATH="$ROOT/openapi/v1.json"
GEN_OUT="$(mktemp -d)"
# The generator's normalized copy of the spec (same pattern as repull-php's
# prepare-spec.php): transforms below apply here, not to $SPEC_PATH.
GEN_SPEC="$(mktemp --suffix=.json)"
# The gem version lives in lib/repull/version.rb (bumped by the spec-refresh
# release step); regenerating must never reset it.
GEM_VERSION="${GEM_VERSION:-$(sed -n "s/.*VERSION = '\([^']*\)'.*/\1/p" "$ROOT/lib/repull/version.rb")}"

trap 'rm -rf "$GEN_OUT" "$GEN_SPEC"' EXIT

echo "==> snapshotting spec from $SPEC_URL"
curl --fail --silent --show-error -o "$SPEC_PATH" "$SPEC_URL"

echo "==> preparing the generator's copy of the spec (drop narrow string enums, patch missing path params, hoist long inline schemas)"
python3 - "$SPEC_PATH" "$GEN_SPEC" <<'PY'
import json, sys
spec = json.load(open(sys.argv[1]))
out_path = sys.argv[2]
removed = 0
for name, schema in spec.get('components', {}).get('schemas', {}).items():
    for prop_name, prop in (schema.get('properties') or {}).items():
        if isinstance(prop, dict) and 'enum' in prop and prop.get('type') == 'string':
            prop.pop('enum')
            removed += 1
print(f'dropped {removed} string enums')

# The live spec's POST /v1/reviews/{id}/reply omits the `id` path-parameter
# declaration (present in the path template, missing from `parameters`),
# which fails openapi-generator's spec validation. Patch it in-place, mirroring
# the declaration style used by sibling {id}-scoped write routes (e.g.
# /v1/channels/airbnb/alterations/{id}/accept). Remove this patch once the
# live spec declares the parameter itself.
patched = 0
for path_tpl, item in spec.get('paths', {}).items():
    if '{id}' not in path_tpl:
        continue
    for method, op in item.items():
        if method not in ('get', 'post', 'put', 'patch', 'delete') or not isinstance(op, dict):
            continue
        params = op.get('parameters', [])
        if any(isinstance(p, dict) and p.get('in') == 'path' and p.get('name') == 'id' for p in params):
            continue
        params.append({
            'name': 'id',
            'in': 'path',
            'required': True,
            'schema': {'type': 'string'},
            'description': 'Resource id from the path.',
        })
        op['parameters'] = params
        patched += 1
        print(f'patched missing path param: {method.upper()} {path_tpl}')
print(f'patched {patched} missing path-parameter declarations')

# RubyGems rejects files whose name is over 100 bytes, and openapi-generator
# names a deeply nested inline schema after its whole path. Move such schemas
# into components/schemas under a short name (same shape, just a $ref).
HOIST = [
    ('/v1/reservations/guest-misconduct-categories', 'get',
     ['responses', '200', 'content', 'application/json', 'schema', 'properties', 'data', 'items',
      'properties', 'additionalFields', 'items', 'properties', 'possibleValues', 'items'],
     'GuestMisconductFieldPossibleValue'),
    ('/v1/channels/booking/charges', 'get',
     ['responses', '200', 'content', 'application/json', 'schema', 'properties', 'data', 'properties',
      'propertyCharges', 'items', 'properties', 'chargePeriods', 'items', 'properties', 'configuration'],
     'BookingChargeConfiguration'),
    ('/v1/channels/expedia/listings/{id}/connectivity', 'get',
     ['responses', '200', 'content', 'application/json', 'schema', 'properties', 'data', 'properties',
      'connectivity', 'properties', 'providers', 'oneOf', 0, 'items', 'properties', 'services', 'items'],
     'ExpediaConnectivityProviderService'),
]
for path_tpl, method, keys, name in HOIST:
    node = spec.get('paths', {}).get(path_tpl, {}).get(method)
    for k in keys[:-1]:
        # Integer keys index into lists (e.g. a oneOf branch).
        if isinstance(k, int):
            node = node[k] if isinstance(node, list) and k < len(node) else None
        else:
            node = node.get(k) if isinstance(node, dict) else None
    if not isinstance(node, dict) or not isinstance(node.get(keys[-1]), dict) or '$ref' in node[keys[-1]]:
        print(f'hoist skipped (shape changed): {name}')
        continue
    spec.setdefault('components', {}).setdefault('schemas', {})[name] = node[keys[-1]]
    node[keys[-1]] = {'$ref': f'#/components/schemas/{name}'}
    print(f'hoisted inline schema -> {name}')

json.dump(spec, open(out_path, 'w'), indent=2)
PY

echo "==> generating ruby client into $GEN_OUT"
npx --yes @openapitools/openapi-generator-cli@latest generate \
  -i "$GEN_SPEC" \
  -g ruby \
  -o "$GEN_OUT" \
  --additional-properties=gemName=repull,moduleName=Repull,gemVersion="$GEM_VERSION"

# RubyGems' tar writer rejects any file whose basename is over 100 bytes
# (Gem::Package::TooLongFileName), so `gem build` fails on a deeply nested
# inline schema. Fail here, with the name, instead of at release time, and add
# it to HOIST in the normalize step above.
too_long=$(cd "$GEN_OUT" && find lib spec -type f | awk -F/ 'length($NF) > 100 {print}')
if [ -n "$too_long" ]; then
  echo "ERROR: generated file names over 100 bytes (gem build would fail):" >&2
  echo "$too_long" >&2
  exit 1
fi

echo "==> syncing lib/ + docs/"
rm -rf "$ROOT/lib/repull" "$ROOT/lib/repull.rb" "$ROOT/docs"
cp -R "$GEN_OUT/lib/repull" "$ROOT/lib/repull"
cp    "$GEN_OUT/lib/repull.rb" "$ROOT/lib/repull.rb"
cp -R "$GEN_OUT/docs" "$ROOT/docs"

echo "==> done. review with: git diff -- lib/ docs/ openapi/"
