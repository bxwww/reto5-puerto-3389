# Docker Compose sin privilegios de root (nucleo comun) - SRV-LNX01
Comandos realmente ejecutados (8 dic 2026), como usradmin:
1. cd ~/stack && sudo docker compose down
2. sudo systemctl disable --now docker.service docker.socket   # Docker rootful apagado
3. sudo apt install -y uidmap        # docker-ce-rootless-extras no existe: Docker venia del paquete docker.io de Ubuntu
4. curl -fsSL https://get.docker.com/rootless | sh   # metodo oficial; instala Docker 29.10.1 en ~/bin
   -> fallo por AppArmor (apparmor_restrict_unprivileged_userns=1)
5. Perfil /etc/apparmor.d/home.usradmin.bin.rootlesskit (ver archivo) + sudo systemctl restart apparmor.service
6. export PATH=$HOME/bin:$PATH ; ~/bin/dockerd-rootless-setuptool.sh install
7. ~/.bashrc: export PATH=$HOME/bin:$PATH ; export DOCKER_HOST=unix:///run/user/1000/docker.sock
8. sudo loginctl enable-linger usradmin
9. sudo setcap cap_net_bind_service=ep $HOME/bin/rootlesskit   # permitir puerto 80 sin root
10. systemctl --user restart docker ; docker compose up -d   (sin sudo)
Verificacion: ps -> dockerd usuario usradmin ; docker info -> name=rootless ; curl 10.10.20.20 -> 302
