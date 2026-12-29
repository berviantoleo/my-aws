#!/usr/bin/env bash
# Fails when a secret Terraform variable has a default, or when
# supabase_service_role_key is not marked sensitive = true.
# Checked files: modules/beanstalk-admin/variables.tf and variable.tf (root).
set -euo pipefail

cd "$(dirname "$0")/.."

FILES=("modules/beanstalk-admin/variables.tf" "variable.tf")
SECRETS=("supabase_anon_key" "supabase_service_role_key")
MUST_BE_SENSITIVE="supabase_service_role_key"

status=0

for file in "${FILES[@]}"; do
  if [[ ! -f "$file" ]]; then
    echo "ERROR: $file not found" >&2
    status=1
    continue
  fi

  for name in "${SECRETS[@]}"; do
    # Prints "found", "default", and/or "sensitive" for top-level attributes of the variable block.
    result=$(awk -v name="$name" '
      {
        line = $0
        sub(/#.*/, "", line)
        sub(/\/\/.*/, "", line)
      }
      !inblock && line ~ ("^[[:space:]]*variable[[:space:]]+\"" name "\"[[:space:]]*\\{") {
        inblock = 1; depth = 0; print "found"
      }
      inblock {
        if (depth == 1 && line ~ /^[[:space:]]*default[[:space:]]*=/) print "default"
        if (depth == 1 && line ~ /^[[:space:]]*sensitive[[:space:]]*=[[:space:]]*true[[:space:]]*$/) print "sensitive"
        n = gsub(/\{/, "{", line); m = gsub(/\}/, "}", line)
        depth += n - m
        if (depth <= 0) inblock = 0
      }
    ' "$file")

    if ! grep -qx found <<<"$result"; then
      echo "ERROR: $file does not declare variable \"$name\"" >&2
      status=1
      continue
    fi
    if grep -qx default <<<"$result"; then
      echo "ERROR: $file: secret variable \"$name\" must not have a default" >&2
      status=1
    fi
    if [[ "$name" == "$MUST_BE_SENSITIVE" ]] && ! grep -qx sensitive <<<"$result"; then
      echo "ERROR: $file: variable \"$name\" must set sensitive = true" >&2
      status=1
    fi
  done
done

if [[ $status -eq 0 ]]; then
  echo "OK: secret variables have no defaults and supabase_service_role_key is sensitive."
fi
exit $status
