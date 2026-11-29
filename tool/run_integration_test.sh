#!/usr/bin/env bash
# Runs the committed example integration suite in a disposable macOS app.
set -euo pipefail

package_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
flutter_bin="${FLUTTER_BIN:-flutter}"
harness_dir="$(mktemp -d "${TMPDIR:-/tmp}/router_observer_integration.XXXXXX")"

cleanup() {
  if [[ "${KEEP_INTEGRATION_HARNESS:-0}" == "1" ]]; then
    printf 'Integration harness retained at %s\n' "$harness_dir"
  else
    # This path is created exclusively by mktemp above.
    rm -rf -- "$harness_dir"
  fi
}
trap cleanup EXIT

# Keep the example's relative dependency and analyzer include pointing at the
# same package files they use in the checkout.
cp -R "$package_root/lib" "$package_root/pubspec.yaml" \
  "$package_root/analysis_options.yaml" "$harness_dir/"
app_dir="$harness_dir/example"
"$flutter_bin" create --empty --no-pub --platforms=macos \
  --project-name=router_observer_example "$app_dir"
cp -R "$package_root/example/lib" "$package_root/example/integration_test" \
  "$package_root/example/pubspec.yaml" "$package_root/example/analysis_options.yaml" \
  "$app_dir/"

cd "$app_dir"
"$flutter_bin" pub get
"$flutter_bin" analyze --fatal-infos
"$flutter_bin" test integration_test/navigation_test.dart -d macos --reporter expanded
