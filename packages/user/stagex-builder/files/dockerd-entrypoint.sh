#!/bin/sh
set -eu

DIND_LOG="${DIND_LOG:-/var/log/dockerd.log}"
DOCKERD_ARGS="${DOCKERD_ARGS:-}"

mkdir -p /var/lib/docker /run "$(dirname "$DIND_LOG")"

echo "starting dockerd-dind"
dockerd \
	--host=unix:///var/run/docker.sock \
	--iptables=true \
	$DOCKERD_ARGS \
	> "$DIND_LOG" 2>&1 &

i=0
while ! docker version >/dev/null 2>&1; do
	i=$((i + 1))
	if [ "$i" -gt 90 ]; then
		echo "dockerd did not become ready"
		tail -n 50 "$DIND_LOG"
		exit 1
	fi
	sleep 1
done

echo "dockerd ready on unix:///var/run/docker.sock"

case "${1:-}" in
	build)
		shift
		exec /usr/local/bin/stagex-build "$@"
		;;
esac

if [ $# -eq 0 ]; then
	exec tail -f /dev/null
fi

exec "$@"