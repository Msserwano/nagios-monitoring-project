# 🔍 Nagios Core Monitoring Project — Kali Linux

![Nagios](https://img.shields.io/badge/Nagios-Core%204.5.12-blue?style=for-the-badge&logo=linux)
![OS](https://img.shields.io/badge/OS-Kali%20Linux-557C94?style=for-the-badge&logo=kalilinux)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen?style=for-the-badge)
![Hosts](https://img.shields.io/badge/Hosts%20Monitored-4-informational?style=for-the-badge)
![Services](https://img.shields.io/badge/Services%20Monitored-16-informational?style=for-the-badge)

---

## 📌 Project Overview

This project demonstrates a **full end-to-end deployment of Nagios Core 4.5.12** on Kali Linux, including installation, configuration, plugin setup, and live monitoring of servers, network devices, and web services. The goal was to build a production-style IT infrastructure monitoring solution from scratch.

---

## 🎯 Objectives

- Install and configure **Nagios Core** on Kali Linux
- Monitor **4 hosts** and **16 services** in real time
- Set up **email alerting** (notify-host-by-email) for downtime and failures
- Configure **alert history, event logs, and notifications**
- Validate the full monitoring stack end-to-end

---

## 🧰 Tools & Technologies

| Tool | Version | Purpose |
|------|---------|---------|
| Nagios Core | 4.5.12 | Core monitoring engine |
| Nagios Plugins | 2.4.6 | Standard check commands |
| Apache2 | Latest | Web server for Nagios UI |
| Kali Linux | Rolling | Host operating system |
| Bash | - | Custom plugin scripting |

---

## 🖥️ Monitored Infrastructure

### Hosts (4 Total)

| Host | Type | Services Monitored |
|------|------|--------------------|
| `kali-local` | Local Linux Machine | CPU Load, Disk Usage, HTTP, Memory Usage, SSH |
| `localhost` | Local Server | Current Load, Current Users, HTTP, PING, Root Partition, SSH, Swap Usage, Total Processes |
| `my-router` | Network Device | PING |
| `my-website` | Web Server | HTTP Check, HTTPS Check |

### Services (16 Total)

| Host | Service | Check Command |
|------|---------|--------------|
| kali-local | CPU Load | check_load |
| kali-local | Disk Usage | check_disk |
| kali-local | HTTP | check_http |
| kali-local | Memory Usage | check_mem ✅ OK |
| kali-local | SSH | check_ssh |
| localhost | Current Load | check_load |
| localhost | Current Users | check_users |
| localhost | HTTP | check_http |
| localhost | PING | check_ping |
| localhost | Root Partition | check_disk |
| localhost | SSH | check_ssh |
| localhost | Swap Usage | check_swap |
| localhost | Total Processes | check_procs |
| my-router | PING | check_ping |
| my-website | HTTP Check | check_http |
| my-website | HTTPS Check | check_http |

---

## 📁 Project Structure

```
nagios-monitoring-project/
├── configs/
│   ├── nagios.cfg                    # Main Nagios configuration
│   ├── contacts.cfg                  # Alert contacts & notification settings
│   ├── timeperiods.cfg               # Monitoring time periods
│   └── servers/
│       ├── kali-local.cfg            # kali-local host & services
│       ├── localhost.cfg             # localhost host & services
│       ├── my-router.cfg             # Router host & PING check
│       └── my-website.cfg            # Website HTTP/HTTPS checks
├── plugins/
│   └── check_custom_disk.sh          # Custom disk usage check script
├── screenshots/
│   ├── 01-dashboard.png              # Nagios web dashboard
│   ├── 02-tactical-overview.png      # Tactical status overview
│   ├── 03-service-status.png         # All services status
│   ├── 04-alert-history.png          # Alert history log
│   ├── 05-notifications.png          # Contact notifications
│   └── 06-event-log.png              # Current event log
└── README.md
```

---

## ⚙️ Installation

### 1. Update system and install dependencies

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y autoconf gcc libc6 make wget unzip apache2 php \
  libapache2-mod-php libgd-dev libssl-dev
```

### 2. Create Nagios user and group

```bash
sudo useradd nagios
sudo groupadd nagcmd
sudo usermod -aG nagcmd nagios
sudo usermod -aG nagcmd www-data
```

### 3. Download and compile Nagios Core

```bash
cd /tmp
wget https://assets.nagios.com/downloads/nagioscore/releases/nagios-4.5.12.tar.gz
tar -xzf nagios-4.5.12.tar.gz
cd nagios-4.5.12
sudo ./configure --with-command-group=nagcmd
sudo make all
sudo make install
sudo make install-init
sudo make install-config
sudo make install-commandmode
sudo make install-webconf
```

### 4. Set admin password

```bash
sudo htpasswd -c /usr/local/nagios/etc/htpasswd.users nagiosadmin
```

### 5. Install Nagios Plugins

```bash
cd /tmp
wget https://nagios-plugins.org/download/nagios-plugins-2.4.6.tar.gz
tar -xzf nagios-plugins-2.4.6.tar.gz
cd nagios-plugins-2.4.6
sudo ./configure --with-nagios-user=nagios --with-nagios-group=nagios
sudo make && sudo make install
```

### 6. Enable and start services

```bash
sudo systemctl enable nagios apache2
sudo systemctl start nagios apache2
```

---

## 🔧 Configuration

### Main Configuration (`nagios.cfg`)

```ini
cfg_file=/usr/local/nagios/etc/objects/contacts.cfg
cfg_file=/usr/local/nagios/etc/objects/timeperiods.cfg
cfg_dir=/usr/local/nagios/etc/servers/
log_file=/usr/local/nagios/var/nagios.log
check_result_path=/usr/local/nagios/var/spool/checkresults
```

### Contacts Configuration (`contacts.cfg`)

```nagios
define contact {
    contact_name                    nagiosadmin
    alias                           Nagios Admin
    email                           admin@example.com
    service_notification_period     24x7
    host_notification_period        24x7
    service_notification_options    w,u,c,r
    host_notification_options       d,r
    service_notification_commands   notify-service-by-email
    host_notification_commands      notify-host-by-email
}
```

### Router Monitoring (`servers/my-router.cfg`)

```nagios
define host {
    use                     linux-server
    host_name               my-router
    alias                   My Router
    address                 192.168.1.1
    max_check_attempts      3
    check_period            24x7
    notification_interval   30
    notification_period     24x7
}

define service {
    use                     generic-service
    host_name               my-router
    service_description     PING
    check_command           check_ping!100.0,20%!500.0,60%
}
```

### Website Monitoring (`servers/my-website.cfg`)

```nagios
define host {
    use                     linux-server
    host_name               my-website
    alias                   My Website
    address                 192.168.1.20
    max_check_attempts      3
    check_period            24x7
    notification_interval   30
    notification_period     24x7
}

define service {
    use                     generic-service
    host_name               my-website
    service_description     HTTP Check
    check_command           check_http
}

define service {
    use                     generic-service
    host_name               my-website
    service_description     HTTPS Check
    check_command           check_http!-S
}
```

---

## 🔌 Custom Plugin

### Custom Disk Usage Check (`plugins/check_custom_disk.sh`)

```bash
#!/bin/bash
USAGE=$(df / | grep / | awk '{print $5}' | sed 's/%//')

if [ $USAGE -ge 90 ]; then
  echo "CRITICAL - Disk usage is ${USAGE}%"
  exit 2
elif [ $USAGE -ge 75 ]; then
  echo "WARNING - Disk usage is ${USAGE}%"
  exit 1
else
  echo "OK - Disk usage is ${USAGE}%"
  exit 0
fi
```

```bash
sudo chmod +x /usr/local/nagios/libexec/check_custom_disk.sh
```

---

## 🔍 Verify Configuration

```bash
sudo /usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
```

Expected output:
```
Total Warnings: 0
Total Errors:   0
Things look okay - No serious problems were detected during the pre-flight check
```

```bash
sudo systemctl restart nagios
```

---

## 🌐 Accessing the Dashboard

```
http://127.0.0.1/nagios
```

Login with:
- **Username:** `nagiosadmin`
- **Password:** *(set during installation)*

---

## 📸 Screenshots

### 1. Nagios Dashboard
> Nagios Core 4.5.12 running — Daemon active with PID 69907

![Dashboard](screenshots/01-dashboard.png)

---

### 2. Tactical Status Overview
> 4 hosts monitored, 16 active service checks, 0 network outages, monitoring performance stats live

![Tactical Overview](screenshots/02-tactical-overview.png)

---

### 3. Service Status — All Hosts
> All 16 services displayed across kali-local, localhost, my-router, and my-website with last check times and durations

![Service Status](screenshots/03-service-status.png)

---

### 4. Alert History
> Real-time alert log showing service and host state changes — Memory Usage OK at 30.2%, HOST DOWN alerts logged

![Alert History](screenshots/04-alert-history.png)

---

### 5. Contact Notifications
> HOST DOWN notifications sent to nagiosadmin via notify-host-by-email for all monitored hosts

![Notifications](screenshots/05-notifications.png)

---

### 6. Event Log
> Full event log showing Nagios startup (PID 69907), worker process registration, and host notifications

![Event Log](screenshots/06-event-log.png)

---

## ✅ Results

| Item | Result |
|------|--------|
| Nagios Core Installation | ✅ Success |
| Apache2 Web Interface | ✅ Running |
| Hosts Monitored | ✅ 4 Hosts |
| Services Monitored | ✅ 16 Services |
| Alert History Logging | ✅ Active |
| Email Notifications | ✅ Configured |
| Custom Plugin | ✅ Integrated |
| Event Log | ✅ Functional |
| Config Validation | ✅ 0 Errors |

---

## 📚 Key Learnings

- How Nagios Core's polling engine and object definitions work
- Writing and integrating custom Nagios plugins in Bash
- Configuring multiple host types: Linux servers, routers, and web services
- Managing alert escalation, notification logic, and contact groups
- Reading and interpreting Nagios event logs and alert history
- Troubleshooting dependency and configuration errors in a Linux environment

---

## 🔗 References

- [Nagios Core Documentation](https://www.nagios.org/documentation/)
- [Nagios Plugin Development Guidelines](https://nagios-plugins.org/doc/guidelines.html)
- [Nagios Core GitHub](https://github.com/NagiosEnterprises/nagioscore)

---

 👤 Author
SSERWANO MORIS
sserwanomoris@gmail.com
🔗 [LinkedIn]https://www.linkedin.com/in/sserwano-moris-09a44b239/  
🐙 [GitHub](https://github.com/msserwano)

---

> *This project was completed as part of hands-on IT infrastructure and network monitoring training on Kali Linux. All screenshots are from a live running Nagios instance.*
