# Install shared system configuration and packages, then enable automatic updates.
# Run after installing Debian; container skips automatic update registration.

set -eu
test "$(whoami)" != "root" && exec sudo -E sh "$0" "$@"
cd "$(dirname "$0")"

if [ -S /run/systemd/journal/stdout ] && command -v systemd-cat >/dev/null; then
    [ "${BASE_INSTALL_JOURNAL-}" = 1 ] || exec env BASE_INSTALL_JOURNAL=1 systemd-cat -t base-install sh ./install.sh "$@"
    echo "Starting base install (revision $(git rev-parse --short HEAD 2>/dev/null || echo unknown))"
    trap 'echo "Base install finished (exit $?)"' EXIT
fi

export DEBIAN_FRONTEND="noninteractive"
export NEEDRESTART_SUSPEND="1"

# Bootstrap HTTPS before modernizing APT sources.
apt update
apt install --yes ca-certificates
apt modernize-sources --assume-yes

# Install configuration
install -m 755 desktop.sh /usr/bin/desktop
cp -r etc/. /etc/
set -a; . /etc/environment; set +a
rm -f /etc/skel/.bashrc /etc/skel/.bash_profile /etc/skel/.bash_login /etc/skel/.profile /etc/skel/.codex/AGENTS.md
rm -f /etc/skel/.config/git/config /etc/skel/.config/lesskey /etc/skel/.config/direnv/direnv.toml /etc/skel/.config/micro/settings.json /etc/skel/.config/micro/bindings.json
rm -f /etc/npmrc /etc/pip.conf /etc/profile.d/uv.sh

# Install packages
# Clear stale signed indexes.
rm -f /var/lib/apt/lists/*_InRelease
apt update
apt install --yes $(cat packages) tini
install -d -o root -g root -m 0700 /var/crash

# Install deb-get
curl -L https://raw.githubusercontent.com/wimpysworld/deb-get/main/deb-get | bash -s install deb-get

# Install packages
deb-get install tailcat glab
if [ "${1-}" != "container" ]; then
    deb-get install youtube-music
fi
curl -fL https://astral.sh/uv/install.sh | env UV_INSTALL_DIR="/usr/bin" sh
UV_TOOL_DIR="/usr/lib/uv/tools" UV_TOOL_BIN_DIR="/usr/bin" uv tool install huggingface_hub
# The standalone CLI release includes the Firecracker guest init.
cua_installer=$(mktemp)
curl -fsSL https://cua.ai/install.sh -o "$cua_installer"
sh "$cua_installer" --cli-only --prefix /usr --no-onboarding --yes
rm -f "$cua_installer"

npm install --global --no-fund @openai/codex
npm install --global --prefix /usr --no-fund --allow-scripts=@anthropic-ai/claude-code @anthropic-ai/claude-code
npm uninstall --global agent-browser
npm install --global --no-fund @playwright/cli
if [ "${1-}" != "container" ]; then
    sh ./install-ardia.sh
    sh ./install-cua-spaces.sh
fi
npm install --global --no-fund @pnp/cli-microsoft365
npm install --global --no-fund --allow-scripts=@stripe/cli @stripe/cli
npm install --global --no-fund --allow-scripts=@railway/cli @railway/cli
npm install --global --no-fund --allow-scripts=esbuild,workerd cf
npm install --global --prefix /usr --no-fund @cloudflare/speedtest@1.14.2 playwright-core@1.64.1
install -m 755 speedtest.mjs /usr/bin/cloudflare-speedtest

# Resume an armed agent thread at boot.
resume_job='@reboot root exec /bin/sh "$HOME/respawn.sh"'
grep -Fqx "$resume_job" /etc/crontab || printf '%s\n' "$resume_job" >> /etc/crontab

# Update every 30 minutes on hosts; rebuild containers to update packages.
if [ "${1-}" != "container" ]; then
    apt install --yes qemu-system-x86 qemu-utils ovmf passt iptables
    install -o root -g root -m 0644 upgrade.sh /usr/libexec/system-upgrade
    sed -i '/^[^#]*root .*sh "\$REPO\/base\/upgrade\.sh"$/d' /etc/crontab
    install -o root -g root -m 0644 system-upgrade.cron /etc/cron.d/system-upgrade
fi
