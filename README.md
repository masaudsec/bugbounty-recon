<div align="center">

<img src="https://img.shields.io/badge/Kali%20Linux-557C94?style=for-the-badge&logo=kalilinux&logoColor=white" />
<img src="https://img.shields.io/badge/Ubuntu-E95420?style=for-the-badge&logo=ubuntu&logoColor=white" />
<img src="https://img.shields.io/badge/Parrot%20OS-15E0ED?style=for-the-badge&logo=linux&logoColor=black" />
<img src="https://img.shields.io/badge/Go-00ADD8?style=for-the-badge&logo=go&logoColor=white" />
<img src="https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white" />
<img src="https://img.shields.io/badge/Shell_Script-121011?style=for-the-badge&logo=gnu-bash&logoColor=white" />
<img src="https://img.shields.io/badge/license-MIT-green?style=for-the-badge" />

# 🚀 MasaudSec — Automated Bug Bounty Recon

**A fully automated, end-to-end Bug Bounty reconnaissance pipeline for serious hunters.**

*Subdomain enumeration · Port scanning · DNS resolution · Parameter mining · Takeover detection · And more.*

[Website](https://masaudsec.com) · [Report a Bug](https://github.com/masaudsec/recon/issues) · [Request a Feature](https://github.com/masaudsec/recon/issues)

</div>

---

## 📖 Overview

MasaudSec Recon automates the most tedious parts of bug bounty reconnaissance into a single, streamlined pipeline. Instead of running a dozen tools manually and stitching their outputs together, one command does it all — from subdomain discovery to vulnerability surface mapping.

> **Platform:** Any Debian-based Linux — Kali, Ubuntu, Parrot OS, and more  
> **Author:** [masaudsec.com](https://masaudsec.com)

---

## ✨ Features

- **Subdomain Enumeration** — powered by `subfinder`, `assetfinder`, `amass`, `chaos`, and `OneForAll`
- **DNS Resolution** — validate live subdomains with `dnsx`
- **HTTP Probing** — fingerprint live web assets using `httpx`
- **Port Scanning** — fast port discovery via `naabu`
- **ASN Mapping** — map IP ranges and ASNs with `asnmap`
- **Web Crawling** — spider endpoints and parameters with `katana`
- **Parameter Mining** — extract and deduplicate params using `uro` and `Gxss`
- **Subdomain Takeover Detection** — automated checks via `subzy`
- **Clean Output Management** — incremental de-duplication with `anew`

---

## 🛠️ Required Tools

| Category | Tools |
|---|---|
| **System** | `curl`, `jq`, `nmap`, `git`, `python3`, `pipx`, `golang` |
| **ProjectDiscovery** | `subfinder`, `httpx`, `naabu`, `dnsx`, `katana`, `chaos`, `asnmap` |
| **Tomnomnom** | `assetfinder`, `anew` |
| **Takeover & Params** | `subzy`, `Gxss`, `uro` |
| **Heavy Enumerators** | `OneForAll`, `amass` |

---

## ⚙️ Installation

Follow each step carefully. All commands are designed for **Debian-based Linux distributions** (Kali, Ubuntu, Parrot OS, etc.).

### Step 1 — Update System & Install Base Packages

```bash
sudo apt update -y
sudo apt install -y curl jq nmap git golang python3 python3-pip python3-venv pipx
```

### Step 2 — Configure Go Environment

Most recon tools are Go-based. Add Go's binary path to your shell so tools are accessible globally.

**Kali / Parrot OS (Zsh):**
```bash
echo 'export PATH=$PATH:$HOME/go/bin' >> ~/.zshrc
source ~/.zshrc
```

**Ubuntu / Debian (Bash):**
```bash
echo 'export PATH=$PATH:$HOME/go/bin' >> ~/.bashrc
source ~/.bashrc
```

### Step 3 — Install Go-Based Tools

> ⏳ This may take a few minutes depending on your internet speed.

```bash
# ProjectDiscovery Suite
go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest
go install -v github.com/projectdiscovery/naabu/v2/cmd/naabu@latest
go install -v github.com/projectdiscovery/dnsx/cmd/dnsx@latest
go install -v github.com/projectdiscovery/katana/cmd/katana@latest
go install -v github.com/projectdiscovery/chaos-client/cmd/chaos@latest
go install -v github.com/projectdiscovery/asnmap/cmd/asnmap@latest

# Tomnomnom Tools
go install -v github.com/tomnomnom/assetfinder@latest
go install -v github.com/tomnomnom/anew@latest

# Other Security Tools
go install -v github.com/KathanP19/Gxss@latest
go install -v github.com/LukaSikic/subzy@latest
go install -v github.com/owasp-amass/amass/v4/...@master
```

### Step 4 — Install Uro (Parameter Cleaner)

```bash
pipx install uro
pipx ensurepath
```

> 💡 If `uro` is not found after installation, restart your terminal or run `source ~/.zshrc` (Kali/Parrot) or `source ~/.bashrc` (Ubuntu/Debian).

### Step 5 — Install OneForAll

OneForAll is a heavy Python-based enumerator. It runs safely inside a virtual environment to prevent dependency conflicts:

```bash
# Clone and move to /opt
git clone https://github.com/shmilylty/OneForAll.git
sudo mv OneForAll /opt/
cd /opt/OneForAll

# Set up virtual environment and install dependencies
sudo python3 -m venv venv
sudo ./venv/bin/pip install -r requirements.txt
sudo ./venv/bin/pip install --upgrade fire

# Create a global wrapper so you can call it from anywhere
echo '#!/bin/bash' | sudo tee /usr/local/bin/oneforall
echo 'cd /opt/OneForAll && ./venv/bin/python3 oneforall.py "$@"' | sudo tee -a /usr/local/bin/oneforall
sudo chmod +x /usr/local/bin/oneforall

# Return home
cd ~
```

---

## 🎯 Usage

Once all tools are installed, you're ready to hunt.

**1. Give the script executable permissions:**

```bash
chmod +x recon.sh
```

**2. Run against your target:**

```bash
./recon.sh target.com
```

That's it. The pipeline handles the rest.

---

## 📁 Output Structure

```
results/
└── target.com/
    ├── subdomains.txt       # All discovered subdomains
    ├── live_hosts.txt       # HTTP-responsive hosts
    ├── open_ports.txt       # Port scan results
    ├── dns_resolved.txt     # DNS-validated subdomains
    ├── crawled_urls.txt     # Spidered endpoints
    ├── parameters.txt       # Extracted parameters
    └── takeovers.txt        # Potential subdomain takeovers
```

---

## ⚠️ Legal Disclaimer

This tool is intended for **authorized security testing and bug bounty programs only**. Always ensure you have explicit written permission before running any reconnaissance against a target. The author is not responsible for any misuse or damage caused by this tool.

**Only hack what you're allowed to hack.**

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome. Feel free to open an issue or submit a pull request.

1. Fork the repository
2. Create your feature branch: `git checkout -b feature/awesome-feature`
3. Commit your changes: `git commit -m 'Add awesome feature'`
4. Push to the branch: `git push origin feature/awesome-feature`
5. Open a Pull Request

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.

---

<div align="center">

Made with ❤️ by [MasaudSec](https://masaudsec.com) · Happy Hacking 🚀

</div>
