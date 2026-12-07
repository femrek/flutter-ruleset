#!/usr/bin/env bash
set -euo pipefail

if [ -d "lib/domain" ] && grep -rE "import 'package:(dio|dart_network_layer|flutter_secure_storage|flutter)" lib/domain; then
  echo "❌ Domain layer must not depend on Data/Flutter packages."
  exit 1
fi

if [ -d "lib/ui" ] && grep -rE "import 'package:(dio|dart_network_layer)" lib/ui; then
  echo "❌ UI layer must not import networking/data packages directly."
  exit 1
fi

echo "✅ Layer boundaries clean."
