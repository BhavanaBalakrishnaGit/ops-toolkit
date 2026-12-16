# Runbook: Site Is Down Troubleshooting Decision Tree

**Memory Trick:** **D**on't **R**each **P**ast **F**ire, **T**hink **A**pplication (`DNS -> Route -> Port -> Firewall -> TLS -> App`)

Replace `example.com`, `<SERVER_IP>`, and `443` with your target values during an incident.

---

## Step 1: DNS (Does the domain resolve to an IP?)
* **Command:**
  ```bash
  dig +short example.com A
  ```
* **If it fails (empty output or `NXDOMAIN`):** DNS is broken or hasn't propagated. Test against a public resolver (`dig @1.1.1.1 +short example.com A`) and check your domain registrar/DNS provider records.
* **If it returns the expected IP:** Move to **Step 2**.

---

## Step 2: Route (Can traffic reach the server's network?)
* **Command:**
  ```bash
  ping -c 3 <SERVER_IP>
  # If ICMP/ping is blocked, trace the network path:
  traceroute -n <SERVER_IP>
  ```
* **If it fails (`100% packet loss` or stops at an intermediate hop):** There is a routing table issue (`ip r`), a disconnected network interface (`ip a`), or a cloud VPC/gateway outage.
* **If packets reach the server (or stop right at the server's edge):** Move to **Step 3**.

---

## Step 3: Port (Is the service listening on the server?)
*(Run this directly on the target server via SSH)*
* **Command:**
  ```bash
  ss -tulpn | grep -E ':80|:443'
  ```
* **If it fails (no output):** The web server (Nginx, Apache, Python, Node) is stopped or crashed, or it is bound only to `127.0.0.1` instead of `0.0.0.0`. Restart/inspect the service (`systemctl status <service>`).
* **If it shows `LISTEN` on `0.0.0.0:443` or `*:443`:** Move to **Step 4**.

---

## Step 4: Firewall (Is the port open from the outside?)
*(Run this from your local machine or an external test box)*
* **Command:**
  ```bash
  nc -zv -w 5 <SERVER_IP> 443
  ```
* **If it fails (`Connection timed out` or `Connection refused`):** Even though the app is listening (Step 3), a firewall is dropping packets. Check local firewall rules (`sudo ufw status` or `sudo iptables -L -n`) and cloud Security Groups / NACLs.
* **If it outputs `succeeded!`:** Move to **Step 5**.

---

## Step 5: TLS (Is the SSL/TLS certificate valid?)
* **Command:**
  ```bash
  openssl s_client -connect example.com:443 -servername example.com </dev/null 2>/dev/null | openssl x509 -noout -dates -issuer -subject
  ```
* **If it fails (handshake error, wrong domain in `subject`, or `notAfter` date is in the past):** The SSL certificate is expired, misconfigured, or missing SNI. Renew the certificate (e.g., `certbot renew`) and reload the web server.
* **If the dates are valid and the subject matches:** Move to **Step 6**.

---

## Step 6: App (Is the application returning healthy HTTP responses?)
* **Command:**
  ```bash
  curl -ILs -w "HTTP Status: %{http_code}\nTotal Time: %{time_total}s\n" -o /dev/null https://example.com
  ```
* **If it fails (`500 Internal Server Error`, `502 Bad Gateway`, `503`, `404`):** The network and TLS layers are healthy, but the application code, reverse proxy upstream, or database is failing. Check application and web server error logs (e.g., `journalctl -u <service> -n 50` or `/var/log/nginx/error.log`).
* **If it returns `HTTP Status: 200`:** The site is up and healthy!
