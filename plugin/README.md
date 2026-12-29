# Ferrosa Memory provider for Hermes Agent

This folder is the plugin that `setup.sh` copies into Hermes. The
[README of this repository](https://github.com/ferrosadb/ferrosa-hermes#readme)
shows how to install and use it.

## How it works

The plugin is a Hermes `MemoryProvider`. It calls the HTTP endpoint of Ferrosa
Memory and needs no other package.

| Hermes calls | The plugin calls | Purpose |
| --- | --- | --- |
| `prefetch` | `hybrid_search` | find stored facts for the message |
| `sync_turn` | `smart_ingest` | store the message and the answer |
| `on_memory_write` | `smart_ingest` | copy what Hermes saves in its own memory |
| `on_session_end` | `run_consolidation` | connect related facts |
| `system_prompt_block` | `get_stats` | tell the model how much is stored |

It sends the Hermes session id with each call. A search covers the current
session and everything that all sessions share.

The plugin adds no tools to Hermes. On Hermes versions with skill providers, it
also lists the skills that are stored in Ferrosa Memory.

## Address of the server

The plugin uses the first of these that is set:

1. `FERROSA_MEMORY_URL`
2. `url` in `~/.hermes/plugins/ferrosa/config.json`, which `setup.sh` writes
3. `http://ferrosa_user:ferrosa_user@127.0.0.1:18765/mcp`

The third is a development address. A new Ferrosa Memory listens on port 8765
and has no such user, so always set the address.

## Files

- `__init__.py`: the provider
- `plugin.yaml`: name and version for Hermes
