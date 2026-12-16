#!/usr/bin/env bash
set -euo pipefail

if [[ ! "$STATIC_CONTENT_JOBS" =~ ^[1-9][0-9]*$ ]] ||
   [[ ${#STATIC_CONTENT_JOBS} -gt 2 || "$STATIC_CONTENT_JOBS" -gt 32 ]]; then
  echo '::error::jobs must be a positive integer between 1 and 32.'
  exit 1
fi

STATIC_CONTENT_LOCALES="${STATIC_CONTENT_LOCALES//$'\r'/}"
read -r -a locales <<< "${STATIC_CONTENT_LOCALES//$'\n'/ }"
if [[ ${#locales[@]} -eq 0 ]]; then
  echo '::error::locales must contain at least one locale.'
  exit 1
fi

for locale in "${locales[@]}"; do
  if [[ ! "$locale" =~ ^[a-z]{2,3}(_[A-Za-z]{2,4})*$ ]]; then
    echo '::error::locales must match ^[a-z]{2,3}(_[A-Za-z]{2,4})*$.'
    exit 1
  fi
done

php "$ACTION_PATH/static-content-config.php" "$PWD"
php -d memory_limit=-1 bin/magento setup:static-content:deploy -f --jobs="$STATIC_CONTENT_JOBS" "${locales[@]}"
