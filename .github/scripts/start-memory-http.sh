#!/usr/bin/env bash
# Start Ferrosa Memory over HTTP on port 8765 as the user "me", the way the page
# "Memory over HTTP" of Ferrosa Memory describes. CI only: a reader follows that
# page. Needs a running Ferrosa Database and an installed Ferrosa Memory.
set -euo pipefail

cd ~/.ferrosa-memory/config
umask 077
openssl rand -hex 16 > my-password
[ -s ferrosa-memory.tenant-id ] || python3 -c 'import uuid; print(uuid.uuid4())' > ferrosa-memory.tenant-id

cat > http-auth.toml << EOF
[[principal]]
username = "me"
password_sha256 = "$(tr -d '\n' < my-password | openssl dgst -sha256 -r | cut -d ' ' -f 1)"
tenant_id = "$(tr -d '\n' < ferrosa-memory.tenant-id)"
EOF

# Keep the database settings that the installer wrote. Replace the server part.
python3 - << 'EOF'
import re
from pathlib import Path

config = Path.cwd()
sections = re.split(r"(?m)^(?=\[)", (config / "ferrosa-memory.toml").read_text())
kept = [s for s in sections[1:] if not s.startswith(("[server]", "[judge]", "[viz]"))]
server = f"""[server]
transport = "http"
bind_addr = "127.0.0.1"
http_port = 8765
auth_file = "{config}/http-auth.toml"

[judge]
enabled = false

[viz]
enabled = false

"""
(config / "http.toml").write_text(server + "".join(kept))
EOF

systemd-run --user --unit=ferrosa-memory-http \
  ~/.ferrosa-memory/bin/ferrosa-memory-mcp --config ~/.ferrosa-memory/config/http.toml
curl -fsS --retry 60 --retry-delay 1 --retry-connrefused -o /dev/null http://127.0.0.1:8765/healthz/ready
echo "Ferrosa Memory is ready on port 8765"
