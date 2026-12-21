#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
if [[ -f Feralfile ]]; then
  echo "Fryer already adopted by Feral."
  exit 0
fi
if [[ -n "${FERAL_HOME:-}" ]]; then
  BUNDLE_GEMFILE="$FERAL_HOME/Gemfile" bundle exec ruby -I"$FERAL_HOME/lib" "$FERAL_HOME/exe/feral" init --cpp --target fryer_gallery
else
  feral init --cpp --target fryer_gallery
fi
