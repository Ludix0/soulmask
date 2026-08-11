#!/bin/bash

# ── 1. Ajustement UID/GID ──────────────────────────────────────────────────
USER_ID=${PUID:-1000}
GROUP_ID=${PGID:-1000}

echo "Ajustement de l'utilisateur steam vers UID: $USER_ID et GID: $GROUP_ID..."
groupmod -g $GROUP_ID steam
usermod -u $USER_ID -g $GROUP_ID steam

mkdir -p "${SAVE_DIR}"
chown -R steam:steam /home/steam/soulmask_server 2>/dev/null || true
chown -R steam:steam /home/steam/soulmask_saves  2>/dev/null || true
chown -R steam:steam /home/steam/

# ── 2. Mise à jour via SteamCMD ───────────────────────────────────────────
if [ "$UPDATE_ON_START" = "true" ] || [ ! -f "${SERVER_DIR}/WSServer.sh" ]; then
    echo "--- Mise à jour du serveur Soulmask (SteamCMD App: 3017300) ---"
    if [ -n "$STEAM_USER" ]; then
        echo "--- Connexion avec le compte Steam: $STEAM_USER ---"
        LOGIN_ARGS=(+login "$STEAM_USER" "$STEAM_PASSWORD")
    else
        LOGIN_ARGS=(+login anonymous)
    fi
    for i in 1 2 3; do
        gosu steam /home/steam/steamcmd/steamcmd.sh \
            +@sSteamCmdForcePlatformType linux \
            +force_install_dir ${SERVER_DIR} \
            "${LOGIN_ARGS[@]}" \
            +app_update 3017300 validate \
            +quit && break
        echo "--- Tentative $i échouée, nouvel essai dans 10s ---"
        sleep 10
    done
else
    echo "--- Saut de la mise à jour (UPDATE_ON_START=false) ---"
fi

# ── 3. Construction des arguments de lancement ─────────────────────────────
cd ${SERVER_DIR}
chmod +x WSServer.sh 2>/dev/null || true

LAUNCH_ARGS=(
    "${LEVEL_NAME:-Level01_Main}"
    -server
    -log
    -UTF8Output
    -forcepassthrough
    -SteamServerName="${SERVER_NAME:-Ludix_Soulmask_FR}"
    -MaxPlayers=${MAX_PLAYERS:-20}
    -Port=${GAME_PORT:-8777}
    -QueryPort=${QUERY_PORT:-27015}
    -EchoPort=${ECHO_PORT:-18888}
    -MULTIHOME=${MULTIHOME:-0.0.0.0}
    -adminpsw="${ADMIN_PASSWORD:-adminPleaseChangeMe}"
    -saving=${SAVING_INTERVAL:-600}
    -backup=${BACKUP_INTERVAL:-900}
    -GongHuiMaxMember=${GONGHUI_MAX_MEMBER:-50}
)

# Mode PvP / PvE
if [ "$PVP_MODE" = "true" ]; then
    LAUNCH_ARGS+=(-pvp)
else
    LAUNCH_ARGS+=(-pve)
fi

# Mot de passe de connexion (optionnel — serveur public si vide)
if [ -n "$SERVER_PASSWORD" ]; then
    LAUNCH_ARGS+=(-PSW="${SERVER_PASSWORD}")
fi

# Backup forcé au démarrage (optionnel)
if [ "$INIT_BACKUP" = "true" ]; then
    LAUNCH_ARGS+=(-initbackup)
fi

# Mods Steam Workshop (optionnel, ex: "123456,789012")
if [ -n "$MOD_IDS" ]; then
    LAUNCH_ARGS+=(-mod="${MOD_IDS}")
fi

# RCON (optionnel — n'est activé que si un mot de passe est fourni)
if [ -n "$RCON_PASSWORD" ]; then
    LAUNCH_ARGS+=(-rconpsw="${RCON_PASSWORD}" -rconport=${RCON_PORT:-19000})
fi

# ── 4. Lancement du serveur ────────────────────────────────────────────────
exec gosu steam ./WSServer.sh "${LAUNCH_ARGS[@]}"
