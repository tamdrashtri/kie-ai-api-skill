---
name: kie-ai-api
description: Work with Kie.ai APIs through local OpenAPI specs and openapi-to-cli. Use when the user asks to call, inspect, search, configure, generate from, or troubleshoot Kie.ai API endpoints, Kie.ai model APIs, Kie.ai file upload/download APIs, Kie.ai OpenAPI specs, or a local `ocli` profile for Kie.ai.
---

# Kie.ai API

Use this skill to discover and call Kie.ai API endpoints with `openapi-to-cli`.

## Core Workflow

1. Prepare the local OpenAPI bundle and `ocli` profile:
   ```bash
   export KIE_API_KEY="..."
   ./scripts/setup_ocli_profile.sh
   ```
2. Search for the right endpoint:
   ```bash
   npx openapi-to-cli commands --query "generate video" --limit 10
   npx openapi-to-cli commands --query "upload file" --limit 10
   npx openapi-to-cli commands --query "credits" --limit 5
   ```
3. Inspect parameters before calling:
   ```bash
   npx openapi-to-cli kie_api_v1_veo_generate --help
   ```
4. Execute only after the required parameters are clear and the user intends to make the API call.

## Authentication

Never write Kie API keys into skill files, examples, commits, generated docs, or logs. Prefer `KIE_API_KEY` in the current shell:

```bash
export KIE_API_KEY="..."
./scripts/setup_ocli_profile.sh
```

## Spec Selection

Use the merged spec for broad command search:

```bash
${KIE_OPENAPI_DIR:-$HOME/.kie-ai-openapi}/kie-ai-openapi.yaml
```

Use model-specific specs when a marketplace model uses a shared path such as `POST /api/v1/jobs/createTask`. OpenAPI cannot keep multiple different operations with the same method/path in one merged document.

To find source specs:

```bash
./scripts/find_kie_specs.rb veo
./scripts/find_kie_specs.rb "nano banana"
```

Read `references/kie-openapi-notes.md` when you need more detail about duplicate paths, refresh behavior, or file layout.

## Safety

- Treat generation calls as potentially credit-consuming.
- Prefer `--help`, command search, and non-generation utility endpoints before live calls.
- Do not print, summarize, commit, or persist the user's Kie API key.
- Refresh public docs with `./scripts/harvest_kie_openapi.rb` when the local specs are missing or stale.
