#!/bin/bash
# relay_setup.sh > setup.sh : one script that turns a fresh Ubuntu or Debian server into the relay. Paste it as "user data"
# (also called "initialization scripts") when making the server, or run it there as root. Running it again updates the relay.
cd "$(dirname "$0")/.."
cat <<'A'
#!/bin/bash
# Sets up the relay for online play: one small program on UDP port 24650, started again by itself if it stops.
set -e
mkdir -p /opt/relay
cat > /opt/relay/server.py <<'RELAY_PY'
A
cat relay/server.py; echo RELAY_PY; echo "cat > /etc/systemd/system/hubris-relay.service <<'RELAY_UNIT'"; cat relay/hubris-relay.service
cat <<'A'
RELAY_UNIT
command -v python3 >/dev/null || (apt-get update && apt-get install -y python3)
if command -v ufw >/dev/null && ufw status | grep -q "Status: active"; then ufw allow 24650/udp; fi
systemctl daemon-reload; systemctl enable hubris-relay; systemctl restart hubris-relay
echo "The relay is running."
A
