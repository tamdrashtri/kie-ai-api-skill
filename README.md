# Kie.ai API Skill

Agent skill for working with the [Kie.ai](https://kie.ai) API through local OpenAPI specs and [`openapi-to-cli`](https://www.npmjs.com/package/openapi-to-cli).

## Install

With the Vercel Labs `skills` CLI:

```bash
npx skills add tamdrashtri/kie-ai-api-skill -g -a codex -y
```

Or from a local clone:

```bash
npx skills add . -g -a codex -y
```

## Setup

```bash
export KIE_API_KEY="your_kie_api_key"
./scripts/setup_ocli_profile.sh
```

The setup script harvests Kie.ai's public OpenAPI blocks into `~/.kie-ai-openapi` if needed, then creates an `openapi-to-cli` profile named `kie`.

## Use

```bash
npx openapi-to-cli commands --query "generate video" --limit 10
npx openapi-to-cli kie_api_v1_veo_generate --help
```

## Notes

Kie.ai reuses some paths for many marketplace models, especially `POST /api/v1/jobs/createTask`. The merged spec is useful for discovery, while the generated `specs/` directory preserves model-specific schemas.

No API keys are included in this repository.
