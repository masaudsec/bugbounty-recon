# 🚀 MasaudSec Automated Bug Bounty Recon
Official Website: masaudsec.com
This script is a fully automated Bug Bounty reconnaissance pipeline. Before running it, you must ensure that specific tools are installed on your Kali Linux system; otherwise, the script will throw errors.
Follow the steps below line-by-line to ensure your system is 100% ready for this ultimate recon automation.

🛠️ Required Tools List
To run this script successfully, the following tools are required:
System Tools: curl, jq, nmap, git, python3, pipx, golang
ProjectDiscovery Tools: subfinder, httpx, naabu, dnsx, katana, chaos, asnmap
Tomnomnom Tools: assetfinder, anew
Subdomain Takeover & Param Mining: subzy, Gxss, uro
Heavy Enumerators: oneforall, amass

💻 Step-by-Step Installation Commands for Kali Linux
Open your terminal and execute the following commands:
Step 1: Update System & Install Basic Packages
First, update your system and install the essential system tools:

sudo apt update -y
sudo apt install -y curl jq nmap git golang python3 python3-pip python3-venv pipx

Step 2: Set up Go Environment Path
Most of the recon tools are built using the Go programming language. To run them globally from anywhere in your terminal, you need to set up the Go path:

echo 'export PATH=$PATH:$HOME/go/bin' >> ~/.zshrc
source ~/.zshrc

Step 3: Install Go-Based Tools (Fast Installation)
Now, install all the Go-based tools in one go. (Note: This process might take a few minutes depending on your internet speed):

# ProjectDiscovery Tools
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

Step 4: Install Uro (Parameter Cleaner)
We use pipx to safely install Python packages in Kali Linux without breaking system environments:

pipx install uro
pipx ensurepath

(Note: If you get a "command not found" error for uro later, simply restart your terminal or run source ~/.zshrc).
Step 5: Install OneForAll (Globally)
OneForAll is a heavy Python tool. To avoid package conflicts, we will install it in a Virtual Environment inside the /opt directory and make it globally accessible:

# Clone the repository into /opt
git clone https://github.com/shmilylty/OneForAll.git
sudo mv OneForAll /opt/
cd /opt/OneForAll

# Create a virtual environment and install requirements safely
sudo python3 -m venv venv
sudo ./venv/bin/pip install -r requirements.txt
sudo ./venv/bin/pip install --upgrade fire

# Create a global command wrapper to run it from anywhere
echo '#!/bin/bash' | sudo tee /usr/local/bin/oneforall
echo 'cd /opt/OneForAll && ./venv/bin/python3 oneforall.py "$@"' | sudo tee -a /usr/local/bin/oneforall
sudo chmod +x /usr/local/bin/oneforall

# Return to your home directory
cd ~


🎯 How to Run the Recon Script
Once all the tools are installed, you are completely ready to launch your automation!
Give the script executable permissions:
Bash
chmod +x recon.sh


Run the script against your target domain:

./recon.sh target.com


Enjoy the automation and Happy Hacking! 🚀

