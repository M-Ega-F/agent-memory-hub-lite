# Agent Memory Hub Lite

A small stateless Streamable HTTP MCP server for shared coding-agent memory.

## Required environment variables

- `DATABASE_URL`: PostgreSQL connection string. Use a dedicated Supabase project and SSL.
- `MEMORY_API_TOKEN`: random bearer token, at least 32 characters.
- `GEMINI_API_KEY`: Google AI Studio API key.
- `PORT`: defaults to `8080`.
- `GEMINI_EMBEDDING_MODEL`: defaults to `gemini-embedding-001`.

## Database setup

Run `schema.sql` in the Supabase SQL Editor before deploying. It creates `memory_hub.memories` with `extensions.vector(1536)`. The server asks Gemini for 1536-dimensional embeddings; keep these dimensions in sync.

## Local run

```bash
npm install
cp .env.example .env
# Fill in .env values
npm start
```

## HTTP endpoints

- `GET /health`: public platform health check; runs `SELECT 1` and returns 503 if PostgreSQL is unavailable.
- `POST /mcp`: stateless MCP Streamable HTTP endpoint. Requires `Authorization: Bearer <MEMORY_API_TOKEN>` and `Content-Type: application/json`.

The MCP tools are `save`, `recall`, `context`, `list`, and `forget`.

## Docker

```bash
docker build -t agent-memory-hub-lite .
docker run --rm -p 8080:8080 --env-file .env agent-memory-hub-lite
```

## Northflank

Create a deployment service from this repository using the Dockerfile at the repository root. Add a public HTTP port on internal port `8080`. Set these runtime secrets: `DATABASE_URL`, `MEMORY_API_TOKEN`, and `GEMINI_API_KEY`. Set `PORT=8080` and optionally `GEMINI_EMBEDDING_MODEL=gemini-embedding-001`. Configure the HTTP readiness check as `GET /health` on port `8080`.

Use one instance initially. The PostgreSQL pool is capped at 3 connections and the MCP transport is stateless to keep memory use low.

## OpenCode remote MCP example

Add this to `opencode.json` (replace the URL and token; keep the token in a secret manager or local environment where possible):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "memory": {
        "type": "remote",
        "url": "https://YOUR-NORTHFLANK-DOMAIN/mcp",
        "oauth": false,
        "headers": {
          "Authorization": "Bearer {env:MEMORY_API_TOKEN}"
        }
      }
    }
  }
}
```

Set `MEMORY_API_TOKEN` in the environment where OpenCode runs, then restart OpenCode. This uses the current OpenCode `mcp.servers` remote configuration format. Do not commit a real bearer token or `.env` file.
