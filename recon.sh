#!/bin/bash

# ==========================================
# Colors for Professional Output
# ==========================================
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# ==========================================
# Banner
# ==========================================
echo -e "${GREEN}######################################################################"
echo -e "#                                                                    #"
echo -e "#         BUG BOUNTY RECON METHODOLOGY AUTOMATED BY MASAUDSEC        #"
echo -e "#                  Official Website: masaudsec.com                   #"
echo -e "#                                                                    #"
echo -e "######################################################################${NC}"

TARGET=$1

if [ -z "$TARGET" ]; then
  echo -e "${RED}[!] Usage: ./recon.sh <target.com>${NC}"
  exit 1
fi

echo -e "${BLUE}[*] Initializing Recon for: ${YELLOW}$TARGET${NC}"

# Create Target Directory and move into it
mkdir -p "$TARGET"
cd "$TARGET" || exit

# Download resolvers if not present
if [ ! -f "resolvers.txt" ]; then
    echo -e "${YELLOW}[*] Downloading public resolvers...${NC}"
    curl -s https://raw.githubusercontent.com/trickest/resolvers/main/resolvers.txt -o resolvers.txt
fi

echo -e "${GREEN}[+] Starting Fast Phases... All output will be saved in: $(pwd)${NC}\n"

# ==========================================
# Phase 1: Fast Passive Intelligence
# ==========================================
echo -e "${BLUE}[*] Phase 1: Fast Passive Intelligence${NC}"

echo -e "${YELLOW}  -> Extracting IPs (URLScan)...${NC}"
curl -s "https://urlscan.io/api/v1/search/?q=domain:$TARGET&size=10000" | jq -r '.results[]?.page?.ip//empty' | grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort -u > urlscan_ips.txt

echo -e "${YELLOW}  -> Running Subfinder...${NC}"
subfinder -d $TARGET -all -recursive -silent -o sub_subfinder.txt

echo -e "${YELLOW}  -> Running Assetfinder...${NC}"
assetfinder --subs-only $TARGET > sub_assetfinder.txt

echo -e "${YELLOW}  -> Running CRT.sh...${NC}"
curl -s "https://crt.sh/?q=%25.$TARGET&output=json" | jq -r '.[].name_value' | sed 's/\*\.//g' | sort -u > sub_crtsh.txt

echo -e "${YELLOW}  -> Running Chaos...${NC}"
chaos -d $TARGET -silent > sub_chaos.txt

# Merge Subdomains
echo -e "${YELLOW}  -> Merging all fast subdomains...${NC}"
cat sub_*.txt 2>/dev/null | sort -u | anew allsubs_fast.txt
echo -e "${GREEN}[+] Fast Passive Mapping Completed. Found $(wc -l < allsubs_fast.txt) subdomains.${NC}\n"

# ==========================================
# Phase 2: DNS Resolution
# ==========================================
echo -e "${BLUE}[*] Phase 2: DNS Resolution${NC}"
cat allsubs_fast.txt | dnsx -r resolvers.txt -silent | anew resolved_subs.txt
echo -e "${GREEN}[+] Active Subdomains: $(wc -l < resolved_subs.txt)${NC}\n"

# ==========================================
# Phase 3: Infrastructure & Port Analysis
# ==========================================
echo -e "${BLUE}[*] Phase 3: Infrastructure & Port Analysis${NC}"
naabu -list resolved_subs.txt -top-ports 100 -exclude-ports 80,443 -silent -o naabu_ports.txt
if [ -s naabu_ports.txt ]; then
    echo -e "${YELLOW}  -> Running Nmap on discovered ports...${NC}"
    nmap -sV -sC -iL naabu_ports.txt -oN nmap_details.txt
fi
echo -e "${GREEN}[+] Port Scanning Completed.${NC}\n"

# ==========================================
# Phase 4: Web Probing & Vulnerability Scanning
# ==========================================
echo -e "${BLUE}[*] Phase 4: Web Probing & Vulnerability Scanning${NC}"
echo -e "${YELLOW}  -> Running HTTPX...${NC}"
httpx -list resolved_subs.txt -status-code -title -tech-detect -follow-redirects -silent -o live_web.txt
awk '{print $1}' live_web.txt > live_urls.txt

echo -e "${YELLOW}  -> Checking Subdomain Takeovers...${NC}"
subzy run --targets resolved_subs.txt > takeover_results.txt
echo -e "${GREEN}[+] Web Probing Completed.${NC}\n"

# ==========================================
# Phase 5: Deep Content & JavaScript Analysis
# ==========================================
echo -e "${BLUE}[*] Phase 5: Deep Content & JavaScript Analysis${NC}"
echo -e "${YELLOW}  -> Crawling with Katana...${NC}"
# FIX: Changed flag to '-kf all' and added check so it doesn't fail
katana -list live_urls.txt -kf all -silent -o katana_urls.txt

echo -e "${YELLOW}  -> Extracting sensitive files and JS...${NC}"
# FIX: Added If condition. Sirf tab grep karega jab katana_urls.txt mein data hoga!
if [ -s katana_urls.txt ]; then
    cat katana_urls.txt | grep -E "\.xls|\.xml|\.xlsx|\.json|\.pdf|\.sql|\.doc|\.zip|\.bak|\.config|\.yaml" | sort -u > sensitive_files.txt
    cat katana_urls.txt | grep "\.js$" | sort -u > js_files.txt
else
    echo -e "${RED}  [!] No URLs crawled. Skipping extraction.${NC}"
fi
echo -e "${GREEN}[+] JS & Content Mining Completed.${NC}\n"

# ==========================================
# Phase 6: Input & Parameter Fuzzing
# ==========================================
echo -e "${BLUE}[*] Phase 6: Input & Parameter Fuzzing${NC}"
echo -e "${YELLOW}  -> Mining parameters for XSS...${NC}"
# FIX: Added If condition
if [ -s katana_urls.txt ]; then
    cat katana_urls.txt | uro | grep "=" | Gxss -p Rxss -o xss_params.txt
fi
echo -e "${GREEN}[+] Parameter Mining Completed.${NC}\n"

echo -e "${GREEN}######################################################################"
echo -e "#    ✅ FAST RECON COMPLETED! YOU CAN START HACKING NOW!             #"
echo -e "######################################################################${NC}\n"

# ==========================================
# Phase 7: Slow & Heavy Enumeration (Amass, ASN, OneForAll)
# ==========================================
echo -e "${BLUE}[*] Phase 7: Slow & Heavy Enumeration (Running at the end)${NC}"

echo -e "${YELLOW}  -> Running ASN mapping (Extracting IPs only)...${NC}"
asnmap -d $TARGET -silent -4 > asn_ips_late.txt

echo -e "${YELLOW}  -> Running OneForAll (This takes time)...${NC}"
oneforall --target $TARGET --brute False run > /dev/null 2>&1
if [ -d "results" ]; then
    grep -oE "([a-zA-Z0-9.-]+)\.$TARGET" results/*.csv | cut -d':' -f2 | sort -u > sub_oneforall_late.txt
    rm -rf results
fi

echo -e "${YELLOW}  -> Running Amass Passive (This takes the most time)...${NC}"
amass enum -passive -d $TARGET -timeout 10 -o sub_amass_late.txt 2>/dev/null

# Merge late findings with earlier findings
cat sub_oneforall_late.txt sub_amass_late.txt 2>/dev/null | sort -u | anew allsubs_fast.txt > new_slow_subs.txt
if [ -s new_slow_subs.txt ]; then
    echo -e "${GREEN}[+] Heavy Enumeration found $(wc -l < new_slow_subs.txt) additional subdomains! Saved in new_slow_subs.txt${NC}"
fi

echo -e "${GREEN}######################################################################"
echo -e "#    🎉 FULL RECON COMPLETED SUCCESSFULLY FOR: $TARGET               #"
echo -e "#    📂 Data is neatly organized in: $(pwd)                          #"
echo -e "######################################################################${NC}"

cd ..
