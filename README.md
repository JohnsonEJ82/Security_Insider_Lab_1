# Security Insider Lab I: Group 8

University of Passau, WiSe 26/27. Justlyn Kaniyanthara Johnson, Aayush Kapoor.

| Lab | Topic | Run | Time |
|---|---|---|---|
| 1 | Networking, Wireshark, attacks and defenses (report only) | none | none |
| 2 | ML for DDoS detection (LR, Decision Tree) | `bash Lab2/run.sh` | ~1 min |
| 3 | 5 classical + 3 neural models compared; XDP programs | `bash Lab3/run.sh` | 10–30 min |
| 4 | In-kernel detection and blocking with eBPF/XDP; web UI; Docker | `bash Lab4/run.sh` | 5–10 min |

## Requirements

- **Ubuntu** (tested on 26.04, kernel 7.0), x86-64, 8 GB RAM, 8 GB free disk, internet, sudo. WSL is not supported (Lab 4 needs a full kernel); use a VM.
- **Docker Engine 28.1+** with the Compose plugin (Lab 4).

## 1. Install (once)

```bash
sudo apt install git git-lfs curl make clang llvm libbpf-dev gcc-multilib bpftool iproute2 tcpdump docker.io docker-compose-v2
git lfs install
curl -LsSf https://astral.sh/uv/install.sh | sh     # uv: Python 3.12 + packages; open a new terminal afterwards
sudo usermod -aG docker $USER                       # then log out and back in
```

If `docker version` reports a server version below 28.1, install Docker's own release instead: `curl -fsSL https://get.docker.com | sudo sh`.

**xdp-tools** (only for Lab 4 Task 1), built from source:

```bash
sudo apt install libelf-dev libpcap-dev zlib1g-dev m4 pkg-config build-essential
git clone --recurse-submodules https://github.com/xdp-project/xdp-tools.git ~/xdp-tools
cd ~/xdp-tools && ./configure && make && sudo make install && sudo ldconfig
```

## 2. Clone

Use `git clone`; a ZIP download contains only placeholders instead of the datasets.

```bash
git clone https://github.com/JohnsonEJ82/Security_Insider_Lab_1.git
cd Security_Insider_Lab_1
git lfs pull                 # ~350 MB; `git lfs ls-files` should show 5 files marked '*'
```

## 3. Check the setup

```bash
bash check_setup.sh
```

Lists anything missing with the command that fixes it. It changes nothing.

> [!IMPORTANT]
> **Lab 4:** if `br_netfilter` is loaded (the check warns about it), run this once per boot, otherwise the live cycle sees no traffic:
> ```bash
> sudo sysctl -w net.bridge.bridge-nf-call-iptables=0
> ```

## 4. Run

All commands from the repository root.

| Lab | Command | Expected at the end |
|---|---|---|
| 2 | `bash Lab2/run.sh` | `flows classified : 547`, `DDoS (alerts) : 0`, `31 passed` |
| 3 | `bash Lab3/run.sh` (`--quick` for a short smoke run) | `86 passed`, `== 5/5 Done` |
| 4 | `bash Lab4/run.sh` | `167 passed`, `19 passed`, `RESULT: all checks PASSED`, JSON lines with `"result": "Normal"`, `== 9/9 Done` |

Lab 2 and the classical models of Lab 3 reproduce the report exactly. The Lab 3 neural networks can differ by a few flows between machines. The LSTM step of Lab 3 runs for several minutes without output.

**Lab 4 after `run.sh`** (the containers keep running; run from `Lab4/`):

```bash
docker compose exec ids python3 script/agent.py --iface ext0 --model ALL --timespan 30   # Task 2: live cycle
sudo bash xdp_tools/task1_demo.sh 2>&1 | tee xdp_tools/logs/task1_demo.log              # Task 1: xdp-tools demo
docker compose down                                                                      # stop
```

- **Task 3, web UI:** open http://172.28.0.2:8080 on the same machine. Choose `ext0`, timespan 30, model ALL, replay 20, then Start. Live flows show Normal; the 10 replayed DDoS flows show Malicious and are blocked.
- **Task 1 demo:** runs in a temporary network namespace. `(exit status … tolerated)` and `No XDP program loaded!` are expected output.

## Results

| Lab | Results | Report |
|---|---|---|
| 1 | | [Lab1/G8.Report1.pdf](Lab1/G8.Report1.pdf) |
| 2 | `Lab2/outputs/task4/` | [Lab2/report/G8.Report2.pdf](Lab2/report/G8.Report2.pdf) |
| 3 | `Lab3/outputs/metrics/comparison_test.md`, `Lab3/outputs/figures/` | [Lab3/report/G8.Report3.pdf](Lab3/report/G8.Report3.pdf) |
| 4 | `Lab4/outputs/metrics/`, `Lab4/outputs/realtime/` | [Lab4/report/G8.Report4.pdf](Lab4/report/G8.Report4.pdf) |

Runs overwrite the committed `outputs/`; `git restore .` brings them back. Each lab's README has the details.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `... is missing or a git-lfs pointer` | `git lfs pull` (or re-clone if you downloaded a ZIP) |
| `uv: command not found` | Open a new terminal after installing uv |
| `permission denied ... docker.sock` | `sudo usermod -aG docker $USER`, then log out and in |
| Lab 4: no `"result"` lines, 0 flows, or `run.sh` prints a `WARNING` | `sudo sysctl -w net.bridge.bridge-nf-call-iptables=0`, then rerun the agent command |
| `Pool overlaps with other one on this address space` | `docker network ls`, then `docker network rm` the one using 172.28.0–2.x |
| `Unable to locate package bpftool` (older Ubuntu) | `sudo apt install linux-tools-common linux-tools-$(uname -r)` |
| Web UI does not open | Containers must be up (`docker compose up -d` in `Lab4/`), and the browser must be on the same machine |

## License

See [LICENSE](LICENSE).
