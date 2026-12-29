#!/usr/bin/env bash
# Every command shown in README.md, in page order.
# scripts/docs/README.md describes the format.

# tag::clone[]
git clone https://github.com/ferrosadb/ferrosa-hermes.git
cd ferrosa-hermes
# end::clone[]

# tag::url[]
export FERROSA_MEMORY_URL="http://me:$(cat ~/.ferrosa-memory/config/my-password)@127.0.0.1:8765/mcp"
# end::url[]

# tag::setup[]
./setup.sh --no-hooks
# end::setup[]

# tag::status[]
hermes memory status
# end::status[]

# tag::chat[]
hermes chat --oneshot -q "Remember that we release on Tuesdays."
# end::chat[]

# tag::off[]
hermes memory off
rm -r ~/.hermes/hermes-agent/plugins/memory/ferrosa ~/.hermes/plugins/ferrosa
# end::off[]
