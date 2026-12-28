#!/usr/bin/env bash
# Install patreon2audiobookshelf on a server over ssh. Run it from the dev machine.
# Usage: ./install.sh [--enable-timers] [host]
set -euo pipefail

enable=no
host=audiobookshelf
for arg in "$@"; do
    case $arg in
        --enable-timers) enable=yes ;;
        -*) echo "Usage: $0 [--enable-timers] [host]" >&2; exit 2 ;;
        *) host=$arg ;;
    esac
done

cd "$(dirname "$0")"
stage=$(ssh "$host" mktemp -d)
scp -q patreon2audiobookshelf examples/config.example examples/campaigns.example \
    systemd/patreon2audiobookshelf-*.service systemd/patreon2audiobookshelf-*.timer \
    "$host:$stage/"

# The remote shell gets the stage folder and the timer choice as arguments.
ssh "$host" bash -s -- "$stage" "$enable" <<'REMOTE'
set -euo pipefail
stage=$1 enable=$2
install -m 755 "$stage/patreon2audiobookshelf" /usr/local/bin/patreon2audiobookshelf
install -m 644 "$stage"/patreon2audiobookshelf-*.service "$stage"/patreon2audiobookshelf-*.timer /etc/systemd/system/
install -d -m 700 /etc/patreon2audiobookshelf
install -d -m 755 /var/lib/patreon2audiobookshelf
for name in config campaigns; do
    if [ -e "/etc/patreon2audiobookshelf/$name" ]; then
        echo "Kept the existing /etc/patreon2audiobookshelf/$name."
    else
        install -m 600 "$stage/$name.example" "/etc/patreon2audiobookshelf/$name"
        echo "Installed /etc/patreon2audiobookshelf/$name from the example. Edit it."
    fi
done
if [ ! -e /usr/local/bin/yt-dlp ]; then
    case $(uname -m) in
        aarch64) asset=yt-dlp_linux_aarch64 ;;
        *) asset=yt-dlp_linux ;;
    esac
    # Download to a temporary file first, so a failed download leaves no partial file.
    tmp=$(mktemp /usr/local/bin/.yt-dlp.XXXXXX)
    curl -fsSL -o "$tmp" \
        "https://github.com/yt-dlp/yt-dlp-nightly-builds/releases/latest/download/$asset" ||
        { rm -f "$tmp"; exit 1; }
    chmod 755 "$tmp"
    mv "$tmp" /usr/local/bin/yt-dlp
    echo "Installed yt-dlp $(/usr/local/bin/yt-dlp --version)."
fi
[ -e /etc/patreon2audiobookshelf/cookies.txt ] ||
    echo "Put the Patreon cookie file at /etc/patreon2audiobookshelf/cookies.txt (mode 600)."
rm -rf "$stage"
systemctl daemon-reload
if [ "$enable" = yes ]; then
    systemctl enable --now patreon2audiobookshelf-recent.timer patreon2audiobookshelf-full.timer
    echo "Enabled the timers."
else
    echo "The timers are not enabled. Run again with --enable-timers to enable them."
fi
REMOTE
