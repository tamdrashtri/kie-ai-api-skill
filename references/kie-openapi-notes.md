# Kie.ai OpenAPI Notes

Default local API bundle:

- Directory: `${KIE_OPENAPI_DIR:-$HOME/.kie-ai-openapi}`
- Merged spec: `kie-ai-openapi.yaml`
- Original per-page specs: `specs/`
- Manifest: `manifest.yaml`
- Harvester: `scripts/harvest_kie_openapi.rb`

The harvester extracts OpenAPI YAML blocks from Kie.ai's public Markdown docs. The merged spec is useful for `openapi-to-cli` command search and general API exploration.

Kie.ai reuses some paths for many marketplace models. The main example is `POST /api/v1/jobs/createTask`, where each model-specific page may define a different schema for the same method/path. OpenAPI cannot represent multiple operations with the same method and path in one document, so the merged spec keeps one representative operation. Use the files in `specs/` for exact model-specific schemas.

Common commands:

```bash
npx openapi-to-cli use kie
npx openapi-to-cli commands --query "generate image" --limit 10
npx openapi-to-cli commands --query "get task details" --limit 10
npx openapi-to-cli commands --query "credits" --limit 5
```

Refresh specs:

```bash
./scripts/harvest_kie_openapi.rb
```

After refreshing, refresh the `ocli` profile:

```bash
./scripts/setup_ocli_profile.sh
```
