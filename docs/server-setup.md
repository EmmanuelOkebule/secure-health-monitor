# Server Setup

EC2 Ubuntu 26.04 (t3.micro) in the public subnet, with `web-sg` and the `monitor-ec2-role` instance profile.

## Packages
```bash
sudo apt update && sudo apt install -y nginx mysql-client unzip bc
sudo snap install aws-cli --classic
aws sts get-caller-identity   # should show assumed-role/monitor-ec2-role
```

## Non-root user
```bash
sudo adduser --disabled-password --gecos "" monitor
sudo mkdir -p /home/monitor/.ssh
sudo cp ~/.ssh/authorized_keys /home/monitor/.ssh/
sudo chown -R monitor:monitor /home/monitor/.ssh
sudo chmod 700 /home/monitor/.ssh
sudo chmod 600 /home/monitor/.ssh/authorized_keys
sudo usermod -aG adm,systemd-journal monitor
```

## SSH hardening
```bash
sudo tee /etc/ssh/sshd_config.d/00-hardening.conf <<'CONF'
PasswordAuthentication no
PermitRootLogin no
CONF
sudo sshd -t && sudo systemctl restart ssh
sudo sshd -T | grep -E 'passwordauthentication|permitrootlogin'
```

## Verification
- Key login as `monitor` works
- `ssh -o PubkeyAuthentication=no monitor@<ip>` is rejected (`Permission denied (publickey)`)
- `sudo -l` as `monitor` shows no sudo rights

## Log inspection
```bash
tail -n 20 /var/log/auth.log
journalctl -u ssh --since "10 minutes ago" | tail
top -bn1 | head -15
df -h /
```

## Status page
```bash
echo "<h1>Health Monitor</h1><p>Server is up.</p>" | sudo tee /var/www/html/index.html
```
