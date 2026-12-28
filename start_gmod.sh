#!/bin/bash
cd /opt/gmod/server || exit 1
exec ./srcds_run -game garrysmod \
  -condebug \
  +ip 0.0.0.0 \
  +maxplayers 100 \
  +gamemode darkrp \
  +map rp_muhosransk_winter \
  +rcon_password "CHANGE_ME_RCON_PASSWORD" \
  -port 27015 \
  +exec server.cfg
