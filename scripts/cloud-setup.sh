#!/bin/bash
# Installs REA (rea-agents) with Ghidra 12.2, JADX and Apktool in a Claude Code
# cloud container.
# Used as the cloud environment's setup script; runs as root.
set -uo pipefail
GHIDRA_DIR=/opt/ghidra_12.2_PUBLIC
GHIDRA_ZIP=ghidra_12.2_PUBLIC_20261016.zip
GHIDRA_SHA256=2c2cd776db3c1f6a097ba418922378ac3649cadd5e844a6f5f088ae628a7be67
REA_VERSION=7.1.0
TOOLS=/opt/rea-tools
JADX_JAR=jadx-headless-mcp-0.8.0-all.jar
JADX_SHA256=4b9a01c23845c123c217840182d2b5f2c26a7ca20dec3d08810b310fc80a2372
APKTOOL_JAR=apktool_3.0.3.jar
APKTOOL_SHA256=dbf930b076c6b9be08d57c449cacefc3bdd6b71ebd59b3066fc0e1f5b14f9423
# fetch URL DEST SHA256: download once, keep only if the checksum matches.
fetch() {
  if [ -f "$2" ] && echo "$3  $2" | sha256sum -c --quiet - 2>/dev/null; then return 0; fi
  local tmp; tmp=$(mktemp)
  if curl -fsSL --retry 3 -o "$tmp" "$1" && echo "$3  $tmp" | sha256sum -c --quiet -; then
    install -m 644 "$tmp" "$2"
  else
    echo "WARN: download or checksum failed: $1"
  fi
  rm -f "$tmp"
}
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq || true
apt-get install -y -qq openjdk-25-jdk-headless unzip procps || echo "WARN: apt install failed"
if [ ! -x "$GHIDRA_DIR/support/analyzeHeadless" ]; then
  tmp=$(mktemp -d)
  if curl -fsSL --retry 3 -o "$tmp/ghidra.zip" \
      "https://sourceforge.net/projects/ghidra.mirror/files/Ghidra_12.2_build/$GHIDRA_ZIP/download" \
    && echo "$GHIDRA_SHA256  $tmp/ghidra.zip" | sha256sum -c --quiet -; then
    unzip -q "$tmp/ghidra.zip" -d /opt
  else
    echo "WARN: Ghidra download or checksum failed; REA runs without Ghidra"
  fi
  rm -rf "$tmp"
fi
mkdir -p "$TOOLS"
fetch "https://github.com/1013503897/jadx-headless-mcp/releases/download/v0.8.0/$JADX_JAR" \
  "$TOOLS/$JADX_JAR" "$JADX_SHA256"
fetch "https://github.com/iBotPeaches/Apktool/releases/download/v3.0.3/$APKTOOL_JAR" \
  "$TOOLS/$APKTOOL_JAR" "$APKTOOL_SHA256"
printf '#!/bin/sh\nexec java -jar %s "$@"\n' "$TOOLS/$APKTOOL_JAR" > /usr/local/bin/apktool
chmod 755 /usr/local/bin/apktool
npm install -g --no-fund --no-audit "rea-agents@$REA_VERSION" || echo "WARN: rea-agents install failed"
export GHIDRA_INSTALL_DIR="$GHIDRA_DIR" JAVA_HOME=/usr/lib/jvm/java-25-openjdk-amd64
(cd /tmp && rea setup --skill-client claude_code --yes --json >/dev/null 2>&1) || echo "WARN: REA skill install failed"
exit 0
