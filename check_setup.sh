#!/usr/bin/env bash
# Checks the prerequisites for Labs 2-4 and prints a fix for anything missing. Changes nothing.
cd "$(dirname "$0")"
missing=0
need() { if eval "$2" >/dev/null 2>&1; then echo "OK       $1"; else echo "MISSING  $1  ->  $3"; missing=1; fi; }

APT="sudo apt install clang llvm libbpf-dev gcc-multilib bpftool iproute2 make"
need git      "command -v git"      "sudo apt install git"
need git-lfs  "git lfs version"     "sudo apt install git-lfs && git lfs install"
need uv       "command -v uv"       "curl -LsSf https://astral.sh/uv/install.sh | sh (then open a new terminal)"
need clang    "command -v clang"    "$APT"
need make     "command -v make"     "$APT"
need bpftool  "command -v bpftool || test -x /usr/sbin/bpftool" "$APT"
need libbpf   "test -f /usr/include/bpf/bpf_helpers.h" "$APT"
need docker   "docker info"         "install docker.io, then: sudo usermod -aG docker \$USER and log in again"
need compose  "docker compose version" "sudo apt install docker-compose-v2"

for f in Lab2/Friday-WorkingHours-Afternoon-DDos.csv Lab2/task1_lab2.pcapng Lab2/task2_lab2.pcap_Flow.csv \
         Lab3/Friday-WorkingHours-Afternoon-DDos.csv Lab4/Friday-WorkingHours-Afternoon-DDos.csv; do
  need "$f" "test -f $f && ! head -c 40 $f | grep -q git-lfs" "git lfs pull (clone the repo; a ZIP has no data)"
done

if [ "$(cat /proc/sys/net/bridge/bridge-nf-call-iptables 2>/dev/null)" = 1 ]; then
  echo "WARNING  Lab 4 live traffic is blocked  ->  sudo sysctl -w net.bridge.bridge-nf-call-iptables=0 (once per boot)"
fi
command -v xdp-filter >/dev/null || echo "NOTE     xdp-filter not found: only needed for Lab 4 Task 1 (see README)"
[ "$missing" = 0 ] && echo "All required tools found." || { echo "Fix the MISSING items above and run again."; exit 1; }
