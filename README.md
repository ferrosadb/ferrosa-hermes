# Ferrosa Memory for Hermes Agent

This plugin gives [Hermes Agent](https://hermes-agent.nousresearch.com) a
memory that lasts. Hermes sends every message to Ferrosa Memory, and before it
answers, it gets the stored facts that fit your question. The facts are in your
own database, and other agents that use the same Ferrosa Memory see them too.

The built-in memory of Hermes, `MEMORY.md` and `USER.md`, keeps working.

## What you need

- macOS on Apple silicon, or Linux.
- [Hermes Agent](https://hermes-agent.nousresearch.com/docs), installed for
  your user. The `hermes` command must work in your terminal.
- [Ferrosa Memory](https://github.com/ferrosadb/ferrosa-memory) with its HTTP
  server running on this machine. The page
  [Memory over HTTP](https://www.ferrosa.ai/productdocs/memory/http-and-tenants.html)
  shows how to start it. The commands below use the address, the user name `me`
  and the password file from that page.
- `git`, `curl` and Python 3.

## Install

Get this repository.

<!-- step: readme#clone -->
```bash
git clone https://github.com/ferrosadb/ferrosa-hermes.git
cd ferrosa-hermes
```

Tell the setup script where your memory is. The address holds your password, so
read it from the file and do not type it.

<!-- step: readme#url -->
```bash
export FERROSA_MEMORY_URL="http://me:$(cat ~/.ferrosa-memory/config/my-password)@127.0.0.1:8765/mcp"
```

Install the plugin and turn it on.

<!-- step: readme#setup -->
```bash
./setup.sh --no-hooks
```

You should see:

<!-- output: readme#setup.txt -->
```text
Detected Hermes layout: host (plugin dir: /home/you/.hermes/hermes-agent/plugins/memory/ferrosa)
=== Installing ferrosa memory provider plugin ===
...
✓ Set memory.provider = ferrosa in /home/you/.hermes/config.yaml
...
[OK] Plugin installed (provider: ferrosa)

=== Verifying ferrosa-memory MCP connectivity ===
[OK] ferrosa-memory is reachable

=== Setup complete ===
...
```

The script copies the plugin into Hermes, selects it as the memory provider, and
saves the address in `~/.hermes/plugins/ferrosa/config.json`. Only you can read
that file. You can run the script again after an update of Hermes or of this
repository.

Open a new terminal and check it there. The plugin now uses the saved address.

<!-- step: readme#status terminal=second -->
```bash
hermes memory status
```

You should see, among other lines:

<!-- output: readme#status.txt -->
```text
...
  Provider:  ferrosa

  Plugin:    installed ✓
  Status:    available ✓
...
```

`available` means that Hermes reached the memory server and logged in.

## Use it

Start a new Hermes session and talk to it as usual. To see the memory at work,
tell Hermes something in one session and ask about it in the next. This command
needs a model that you have set up in Hermes.

Needs a model account:

<!-- step: readme#chat role=not-run title="Needs a model account" reason="calls a language model that needs an account" -->
```bash
hermes chat --oneshot -q "Remember that we release on Tuesdays."
```

What happens on its own:

| When | What the plugin does |
| --- | --- |
| before each answer | searches the memory with your message and adds the best five results |
| after each answer | stores your message and the answer, up to 800 characters each |
| when Hermes saves something to its own memory | stores a copy |
| when the session ends | asks Ferrosa Memory to connect related facts |

If the memory server does not answer when a session starts, Hermes shows a
warning and works without it until the next session. If the server stops later,
the chat goes on without these facts and shows no error. `hermes memory status`
tells you.

## Settings

| Setting | Meaning |
| --- | --- |
| `FERROSA_MEMORY_URL` | Address of the memory server, with user name and password. It wins over the saved address. |
| `FERROSA_MEMORY_SKILL_LIST_LIMIT` | Most skills to list from the memory. The default is 200. |

Set `FERROSA_MEMORY_URL` when you run `setup.sh`. The built-in address uses port
18765 and a user that a new Ferrosa Memory does not have.

If your password contains `@`, `:`, `/` or `%`, write those characters in
percent-encoding, for example `%40` for `@`.

> **Keep the connection on this machine.** With an `https://` address, the
> plugin does not check the certificate of the server. Do not use it across a
> network that you do not trust.

## Session hooks

Hermes does not need session hooks: the plugin does the same work. That is why
the command above uses `--no-hooks`. To connect Claude Code or Codex to the same
memory, use `fmem harness setup` from Ferrosa Memory.

## Troubleshooting

- **`ERROR: Hermes Agent not found.`** Install Hermes first. If it is not in
  `~/.hermes`, set `HERMES_HOME` to its folder.
- **`[WARN] ferrosa-memory health check failed`** The memory server is not
  running, or the address is wrong.
- **`Status: not available`** The server answers but refuses the login, or it
  does not answer. Set `FERROSA_MEMORY_URL` again and repeat the setup.
- **`ERROR: the session hooks need ...`** You left out `--no-hooks`.

## Remove it

This keeps everything that is stored in Ferrosa Memory.

<!-- step: readme#off -->
```bash
hermes memory off
rm -r ~/.hermes/hermes-agent/plugins/memory/ferrosa ~/.hermes/plugins/ferrosa
```

## Development

`plugin/` holds the provider and `setup.sh` installs it. The commands in this
file come from `docs/readme/steps.sh`, and CI runs them against a real Hermes
and a real memory server. [scripts/docs/README.md](scripts/docs/README.md)
explains how to change them.

## License

MIT. See [LICENSE](LICENSE).
