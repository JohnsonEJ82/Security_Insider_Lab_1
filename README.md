# Security Insider Lab I

Course: Security Insider Lab I, University of Passau, WiSe 26/27. Group G8.

| Lab | Title | Description | README | Task spec |
|---|---|---|---|---|
| 1 | Networking Basics, Monitoring Tools, Network Attacks and Defense, and Machine Learning | Research and Wireshark measurements, attack and defense survey | [Lab1/README.md](Lab1/README.md) | [Lab1/lab-1.pdf](Lab1/lab-1.pdf) |
| 2 | Machine Learning for Network Attack Detection | Pipelines on CICIDS2017 (Friday DDoS) | [Lab2/README.md](Lab2/README.md) | [Lab2/lab-2.pptx](Lab2/lab-2.pptx) |
| 3 | Training ML and DL models for DDoS detection | 5 classical and 3 neural models compared; XDP blocklist and rate limiter | [Lab3/README.md](Lab3/README.md) | [Lab3/Security_Insider_lab_3.pptx](Lab3/Security_Insider_lab_3.pptx) |
| 4 | DDoS defense with eBPF/XDP | In-kernel flow features, DT/XGBoost classification and source blocking in one XDP program; Docker test stack and web UI | [Lab4/README.md](Lab4/README.md) | [Lab4/Lab-4.pptx](Lab4/Lab-4.pptx) |

## 1. Install the prerequisites (once)

Tested on Ubuntu (kernel 7.0, Docker 29.1).

```bash
# git-lfs: the datasets are stored with Git LFS
sudo apt install git-lfs
git lfs install

# uv: creates the Python 3.12 environments of Labs 2-4
curl -LsSf https://astral.sh/uv/install.sh | sh     # or: python3 -m pip install --user uv
source ~/.local/bin/env                              # or open a new terminal

# Lab 3 and Lab 4 XDP builds
sudo apt install clang llvm libbpf-dev gcc-multilib bpftool iproute2 make
```

Lab 4 also needs Docker Engine 28.1+ with the Compose plugin, and your user in the `docker` group. Lab 4 Task 1 needs [xdp-tools](https://github.com/xdp-project/xdp-tools) installed from source (see [Lab4/README.md](Lab4/README.md)).

## 2. Clone (do not download the ZIP)

GitHub's "Download ZIP" does not include Git LFS files: the datasets would be 130-byte placeholders and every `run.sh` stops with an error. Clone instead:

```bash
git clone https://github.com/JohnsonEJ82/Security_Insider_Lab_1.git
cd Security_Insider_Lab_1
git lfs pull
git lfs ls-files        # every line must show '*' (downloaded), not '-'
```

## 3. Run

```bash
bash Lab2/run.sh            # about 1 min
bash Lab3/run.sh            # full run, about 11 min on 12 CPU cores (--quick: smoke run)
bash Lab4/run.sh            # leaves the Docker stack up (stop with: cd Lab4 && docker compose down)
```

> [!IMPORTANT]
> **Lab 4 live traffic:** if `lsmod | grep br_netfilter` prints anything, run this once per boot **before** `bash Lab4/run.sh`. Otherwise the client's requests never reach the IDS and the live cycle classifies 0 flows:
> ```bash
> sudo sysctl -w net.bridge.bridge-nf-call-iptables=0
> ```

A run regenerates the tracked `outputs/` folders, so they show up in `git status`; `git restore .` puts back the committed results. Expected results and step-by-step commands are in each lab's README.

## License

See [LICENSE](LICENSE).
