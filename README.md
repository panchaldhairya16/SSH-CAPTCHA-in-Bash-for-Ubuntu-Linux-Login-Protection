# SSH-CAPTCHA-in-Bash-for-Ubuntu-Linux-Login-Protection

<div align="center">

<img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=700&size=28&pause=1000&color=00FF41&center=true&vCenter=true&width=600&lines=SSH+CAPTCHA+in+Bash;Block+Bots.+Protect+Servers.;Human+Verification+at+Login." alt="Typing SVG" />

<br/>

<img src="https://img.shields.io/badge/Platform-Ubuntu%20%7C%20Linux-orange?style=for-the-badge&logo=ubuntu&logoColor=white"/>
<img src="https://img.shields.io/badge/Shell-Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white"/>
<img src="https://img.shields.io/badge/Security-SSH%20Hardening-red?style=for-the-badge&logo=openssh&logoColor=white"/>
<img src="https://img.shields.io/badge/License-MIT-blue?style=for-the-badge"/>
<img src="https://img.shields.io/badge/PRs-Welcome-brightgreen?style=for-the-badge"/>

<br/><br/>

> **A lightweight Bash script that injects a math-based CAPTCHA challenge into SSH login — blocking bots and brute-force attacks before they ever get a shell.**

<br/>

```
╔══════════════════════════════════════╗
║       ===  SSH CAPTCHA  ===          ║
║  Prove you are human to log in.      ║
║                                      ║
║  What is 4 + 7?  > _                 ║
╚══════════════════════════════════════╝
```

</div>

---

## ⚡ Why SSH CAPTCHA?

Every second, automated bots hammer SSH ports with credential stuffing and brute-force attacks. Firewalls and `fail2ban` help — but they react *after* the attempt. **SSH CAPTCHA stops bots at the door** by requiring something simple for humans, impossible for scripted logins.

| Feature | Details |
|---|---|
| 🤖 **Blocks automated brute-force** | Bots can't solve interactive math prompts |
| 🖥️ **Works with interactive SSH logins** | Seamless for human users |
| 🪶 **Zero dependencies** | Pure Bash — no Python, no packages needed |
| 🔧 **scp / rsync / sftp compatible** | Non-interactive tools pass through unaffected |
| 🐧 **Universal Linux support** | Works on Ubuntu, Debian, RHEL, and more |

---

## 🎬 How It Works

```
┌─────────────────────────────────────────────────────────┐
│                                                         │
│   $ ssh user@your-server                                │
│                                                         │
│         ↓                                               │
│                                                         │
│   ╔═══════════ SSH CAPTCHA ═══════════╗                 │
│   ║  Prove you are human to log in.  ║                 │
│   ║  What is 4 + 7?  > 11            ║                 │
│   ╚═══════════════════════════════════╝                 │
│                                                         │
│         ↓ Correct                  ↓ Wrong              │
│                                                         │
│   ✅ Success! Access Granted.   ❌ Connection Terminated │
│   user@server:~$                                        │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

**Three-step verification flow:**

1. **SSH Login Attempt** — User connects to the server
2. **Math Challenge** — A random arithmetic problem is presented interactively
3. **Validate Answer** — Correct answer grants shell access; wrong answer kills the connection immediately

---

## 🚀 Quick Start

### Prerequisites

- Ubuntu / Debian / RHEL-based Linux
- SSH server (`openssh-server`) installed and running
- `sudo` / root access

---

### 📦 Installation

**Step 1 — Clone the repository**

```bash
git clone https://github.com/panchaldhairya16/SSH-CAPTCHA-in-Bash-for-Ubuntu-Linux-Login-Protection.git
cd SSH-CAPTCHA-in-Bash-for-Ubuntu-Linux-Login-Protection
```

**Step 2 — Save the script**

```bash
sudo cp ssh_captcha.sh /usr/local/bin/ssh_captcha.sh
```

**Step 3 — Make it executable**

```bash
sudo chmod +x /usr/local/bin/ssh_captcha.sh
```

**Step 4 — Hook it into SSH (choose one method)**

**Option A — Per-user via `.bashrc`** *(easiest)*
```bash
echo '/usr/local/bin/ssh_captcha.sh' >> ~/.bashrc
```

**Option B — Global enforcement via `sshd_config`** *(recommended for production)*
```bash
# Edit /etc/ssh/sshd_config and add:
ForceCommand /usr/local/bin/ssh_captcha.sh

# Then restart SSH
sudo systemctl restart sshd
```

**Step 5 — Test your SSH login**

```bash
ssh user@your-server
# You should now see the CAPTCHA challenge!
```

---

## 🔬 Script Walkthrough

```bash
#!/bin/bash
# ===================================================
#         SSH CAPTCHA — Human Verification
# ===================================================

# Generate a random math challenge
NUM1=$(( RANDOM % 10 + 1 ))
NUM2=$(( RANDOM % 10 + 1 ))
ANSWER=$(( NUM1 + NUM2 ))

echo ""
echo "========== SSH CAPTCHA =========="
echo "  Prove you are human to log in. "
echo ""

# Prompt user for answer
read -p "  What is $NUM1 + $NUM2? " USER_INPUT

# Validate and grant or deny access
if [[ "$USER_INPUT" == "$ANSWER" ]]; then
    echo ""
    echo "  ✅ Success! Access Granted."
    echo "================================="
    echo ""
    exec $SHELL  # Launch the user's shell
else
    echo ""
    echo "  ❌ Wrong answer. Connection terminated."
    echo "================================="
    exit 1       # Kill the connection
fi
```

---

## 🗺️ Architecture

```
                  Internet
                     │
                     ▼
          ┌──────────────────┐
          │   SSH Port 22    │
          └────────┬─────────┘
                   │
                   ▼
          ┌──────────────────┐
          │  sshd_config     │  ◄── ForceCommand or .bashrc hook
          │  ForceCommand    │
          └────────┬─────────┘
                   │
                   ▼
          ┌──────────────────┐
          │  ssh_captcha.sh  │
          │  (CAPTCHA logic) │
          └────────┬─────────┘
                   │
          ┌────────┴──────────┐
          ▼                   ▼
   Correct Answer         Wrong Answer
   ┌──────────┐           ┌──────────┐
   │  $SHELL  │           │  exit 1  │
   │ launched │           │ conn     │
   └──────────┘           │ killed   │
                          └──────────┘
```

---

## 🔒 Security Considerations

> ⚠️ **This is a defense-in-depth layer, not a standalone security solution.**

| Consideration | Notes |
|---|---|
| **Use alongside key-based auth** | CAPTCHA + SSH keys = layered security |
| **Not a replacement for firewall rules** | Keep `ufw` / `iptables` configured |
| **Non-interactive sessions** | `scp`, `rsync`, and `sftp` bypass the CAPTCHA correctly |
| **Logging** | Consider adding `logger` calls to track failed attempts in syslog |
| **`ForceCommand` caveat** | Applies globally — test in a non-production environment first |

---

## 🛣️ Roadmap & Future Improvements

- [ ] 🔐 **OTP / 2FA Integration** — One-time password support
- [ ] 📱 **Google Authenticator Support** — TOTP-based second factor
- [ ] ⏱️ **Time-based Lockout** — Auto-ban after N failed attempts
- [ ] 📊 **Logging & Monitoring** — Structured logs for SIEM integration
- [ ] 🤖 **AI/ML Anomaly Detection** — Behavioral analysis for suspicious login patterns
- [ ] 🌐 **GeoIP Blocking** — Block connections from high-risk regions

---

## 🤝 Contributing

Contributions are very welcome! Here's how:

```bash
# 1. Fork the repo
# 2. Create your feature branch
git checkout -b feature/otp-integration

# 3. Commit your changes
git commit -m "feat: add OTP support"

# 4. Push to your fork
git push origin feature/otp-integration

# 5. Open a Pull Request 🎉
```

Please follow [conventional commits](https://www.conventionalcommits.org/) and include tests where applicable.

---

## 📄 License

Distributed under the **MIT License**. See [`LICENSE`](LICENSE) for more information.

---

## 👤 Author

**Dhairya Panchal**

[![GitHub](https://img.shields.io/badge/GitHub-panchaldhairya16-181717?style=for-the-badge&logo=github)](https://github.com/panchaldhairya16)

---

<div align="center">

**Small steps to secure servers. Big impact on security. 🔒**

<br/>

![Linux](https://img.shields.io/badge/Linux-FCC624?style=flat-square&logo=linux&logoColor=black)
![Ubuntu](https://img.shields.io/badge/Ubuntu-E95420?style=flat-square&logo=ubuntu&logoColor=white)
![CyberSecurity](https://img.shields.io/badge/CyberSecurity-00A859?style=flat-square&logo=hackthebox&logoColor=white)
![DevOps](https://img.shields.io/badge/DevOps-0078D7?style=flat-square&logo=azuredevops&logoColor=white)
![SSH](https://img.shields.io/badge/SSH-4D4D4D?style=flat-square&logo=openssh&logoColor=white)
![BashScripting](https://img.shields.io/badge/BashScripting-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-232F3E?style=flat-square&logo=amazonaws&logoColor=white)
![OpenSource](https://img.shields.io/badge/OpenSource-3DA639?style=flat-square&logo=opensourceinitiative&logoColor=white)

<br/>

⭐ **If this project helped you, please star the repo!** ⭐

</div>
