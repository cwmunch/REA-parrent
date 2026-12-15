#!/bin/bash
# Installs REA (rea-agents) with Ghidra 12.2 in a Claude Code cloud container.
# Used as the cloud environment's setup script; runs as root.
set -uo pipefail
GHIDRA_DIR=/opt/ghidra_12.2_PUBLIC
GHIDRA_ZIP=ghidra_12.2_PUBLIC_20261016.zip
GHIDRA_SHA256=2c2cd776db3c1f6a097ba418922378ac3649cadd5e844a6f5f088ae628a7be67
REA_VERSION=7.1.0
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
npm install -g --no-fund --no-audit "rea-agents@$REA_VERSION" || echo "WARN: rea-agents install failed"
export GHIDRA_INSTALL_DIR="$GHIDRA_DIR" JAVA_HOME=/usr/lib/jvm/java-25-openjdk-amd64
(cd /tmp && rea setup --skill-client claude_code --yes --json >/dev/null 2>&1) || echo "WARN: REA skill install failed"
exit 0
