# Static Content Deploy

Deploy Magento static content from a prepared Magento root. The caller supplies PHP, Composer dependencies and enabled modules, normally by running [Setup DI Compile](../setup-di-compile/README.md) first. No database or `setup:install` is needed for an uninstalled build.

## Inputs

| Input | Required | Default | Description |
| --- | --- | --- | --- |
| `path` | No | `.` | Magento root directory. |
| `locales` | No | `en_US` | Whitespace-separated locales matching `^[a-z]{2,3}(_[A-Za-z]{2,4})*$`; carriage returns are stripped. |
| `jobs` | No | `'4'` | Parallel deployment jobs, from 1 to 32 (no leading zeros). |

No outputs. Runs `php -d memory_limit=-1 bin/magento setup:static-content:deploy -f` with the selected jobs and locales, without area or theme restrictions.

## Usage

```yaml
- uses: graycoreio/github-actions-magento2/setup-di-compile@main
  with:
    path: ${{ steps.setup-magento.outputs.path }}
- uses: graycoreio/github-actions-magento2/static-content-deploy@main
  with:
    path: ${{ steps.setup-magento.outputs.path }}
    locales: 'en_US de_DE'
    jobs: '4'
```

With an env.php without db/install keys, or with no env.php, the PHP helper adds only missing `scopes` and `themes` keys to `app/etc/config.php`. Missing scopes receive default single-store scopes; missing themes receive all registered themes. Existing keys, including existing scopes/themes and enabled modules, are preserved. If both sections already exist, config.php is left byte-identical. An env.php that does not return an array fails with a clear error. Updates use a temporary file in `app/etc` and an atomic rename, preserving file permissions.

If either key exists, including a null value, the helper skips preparation and leaves `config.php` byte-identical. Deployment then uses the store's existing configuration and any services it requires. The helper prints which path it takes. Extension code that connects to a database during compilation or deployment can still fail.

For extensions installed from Composer path repositories, set `COMPOSER_MIRROR_PATH_REPOS: 1` on the Composer install step so files are copied into the Magento root rather than symlinked outside it.

The runtime helper uses PHP and SimpleXML supplied by the caller; Node is not required by the action. Its local regression tests use Node 24 and PHP: `node --test static-content-deploy/test/deploy.mjs`.
