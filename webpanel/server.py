#!/usr/bin/env python3
import base64
import json
import os
import socket
import struct
import subprocess
import threading
import time
from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = 2828
DATA_DIR = "/opt/gmod/webpanel/data"
DETECTIONS_FILE = os.path.join(DATA_DIR, "detections.json")
SCHEDULES_FILE = os.path.join(DATA_DIR, "schedules.json")
WEB_PROMOS_FILE = "/opt/gmod/server/garrysmod/data/web_promos.txt"
AC_CFG_FILE = "/opt/gmod/server/garrysmod/data/ac_config.txt"
GMOD_DET_FILE = "/opt/gmod/server/garrysmod/data/ac_detections.txt"
GMOD_SCR_DIR = "/opt/gmod/server/garrysmod/data/ac_screens"
ONLINE_FILE = "/opt/gmod/server/garrysmod/data/online_players.txt"

DB_USER = "justrp_db"
DB_PASS = "CHANGE_ME_DB_PASSWORD"
DB_NAME = "justrp_db"
RCON_HOST = "127.0.0.1"
RCON_PORT = 27015
RCON_PASS = "CHANGE_ME_RCON_PASSWORD"

os.makedirs(DATA_DIR, exist_ok=True)
os.makedirs(os.path.dirname(WEB_PROMOS_FILE), exist_ok=True)
LOCK = threading.Lock()

def load_json(path, default):
    try:
        with open(path, "r", encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return default

def save_json(path, data):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

def run_mysql(sql):
    p = subprocess.run(
        ["mysql", "-u", DB_USER, f"-p{DB_PASS}", DB_NAME, "-B", "-N", "-e", sql],
        capture_output=True, text=True
    )
    return p.returncode, p.stdout, p.stderr

def rcon_exec(cmd):
    try:
        s = socket.create_connection((RCON_HOST, RCON_PORT), timeout=4)
        def pkt(req_id, ptype, body):
            b = body.encode("utf-8") + b"\x00\x00"
            return struct.pack("<iii", len(b) + 8, req_id, ptype) + b
        s.sendall(pkt(1, 3, RCON_PASS))
        s.recv(4096)
        s.sendall(pkt(2, 2, cmd))
        s.settimeout(0.6)
        out = b""
        try:
            while True:
                ch = s.recv(4096)
                if not ch: break
                out += ch[12:-2]
        except Exception:
            pass
        s.close()
        return True, out.decode("utf-8", "replace")
    except Exception as e:
        return False, str(e)

def steam64_to_sid(sid64_str):
    try:
        val = int(sid64_str)
        y = val & 1
        z = (val - 76561197960265728 - y) // 2
        return f"STEAM_0:{y}:{z}"
    except Exception:
        return sid64_str

def normalize_steamid(raw):
    raw = raw.strip()
    if raw.startswith("7656") and raw.isdigit():
        return steam64_to_sid(raw), raw
    if raw.upper().startswith("STEAM_"):
        parts = raw.upper().split(":")
        if len(parts) == 3 and parts[1].isdigit() and parts[2].isdigit():
            y, z = int(parts[1]), int(parts[2])
            s64 = str(76561197960265728 + z * 2 + y)
            return f"STEAM_0:{y}:{z}", s64
    return raw, raw

def give_donate_player(raw_sid, amount):
    sid, sid64 = normalize_steamid(raw_sid)
    amt = int(amount)
    esc = sid.replace("'", "''")
    sql = (
        f"INSERT INTO KylDonate_Players (SteamID, Balance) VALUES ('{esc}', {amt}) "
        f"ON DUPLICATE KEY UPDATE Balance = COALESCE(Balance, 0) + {amt};"
    )
    run_mysql(sql)
    rcon_exec(f'lua_run local p=player.GetBySteamID("{sid}") or player.GetBySteamID64("{sid64}") if IsValid(p) then p:SetNWInt("kyl_balance", p:GetNWInt("kyl_balance",0)+({amt})) p:ChatPrint("Вам выдано +{amt} донат ₽!") end')

def give_donate_all_online(amount):
    amt = int(amount)
    rcon_exec(f'lua_run for _,p in ipairs(player.GetAll()) do if IsValid(p) and not p:IsBot() and KylDonate and KylDonate.AddDonateCoins then KylDonate.AddDonateCoins(p:SteamID(), {amt}) p:ChatPrint("Раздача от администрации: +{amt} донат ₽!") end end')

def scheduler_loop():
    while True:
        time.sleep(5)
        now = datetime.now().strftime("%Y-%m-%d %H:%M")
        with LOCK:
            scheds = load_json(SCHEDULES_FILE, [])
            changed = False
            for item in scheds:
                if not item.get("done") and item.get("run_at", "") <= now:
                    give_donate_all_online(item["amount"])
                    item["done"] = True
                    item["executed_at"] = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
                    changed = True
            if changed:
                save_json(SCHEDULES_FILE, scheds)

threading.Thread(target=scheduler_loop, daemon=True).start()

LOADING_HTML = """<!DOCTYPE html><html><head><meta charset="utf-8"><style>html,body{margin:0;padding:0;width:100%;height:100%;overflow:hidden;background:#000 url('/loading_bg.jpg') center center / cover no-repeat;}</style></head><body></body></html>"""

HTML_PAGE = r"""<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="UTF-8">
<title>JustRP Anti-Cheat & Admin Panel</title>
<style>
  body { font-family: 'Segoe UI', sans-serif; background: #111216; color: #e6e8ee; margin: 0; padding: 20px; }
  h1 { margin: 0 0 18px; font-size: 22px; color: #ff4d4d; }
  .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 16px; margin-bottom: 20px; }
  .card { background: #1a1c23; border: 1px solid #2b2e3b; border-radius: 10px; padding: 16px; }
  .card h2 { margin: 0 0 12px; font-size: 16px; color: #fff; }
  input, button { padding: 8px 10px; border-radius: 6px; border: 1px solid #333746; background: #121319; color: #fff; font-size: 13px; }
  input { width: calc(100% - 22px); margin-bottom: 8px; }
  button { background: #c23838; border: none; cursor: pointer; font-weight: 600; }
  button:hover { background: #df4444; }
  button.green { background: #2d8a56; }
  button.green:hover { background: #36a366; }
  table { width: 100%; border-collapse: collapse; font-size: 13px; }
  th, td { text-align: left; padding: 8px; border-bottom: 1px solid #262936; }
  th { color: #9aa1b2; }
  .badge { padding: 2px 7px; border-radius: 4px; background: #c23838; font-size: 11px; font-weight: 600; }
  .msg { margin-top: 8px; font-size: 12px; color: #7ae582; }
</style>
</head>
<body>
<h1>JustRP — Anti-Cheat & Admin Panel (:2828)</h1>

<div class="grid">
  <div class="card">
    <h2>Выдать донат игроку</h2>
    <input id="don_sid" placeholder="STEAM_0:1:... или SteamID64">
    <input id="don_amt" type="number" placeholder="Сумма донат ₽">
    <button class="green" onclick="giveDonate()">Выдать донат</button>
    <div id="don_msg" class="msg"></div>
  </div>

  <div class="card">
    <h2>Массовая выдача доната (всем онлайн)</h2>
    <input id="mass_amt" type="number" placeholder="Сумма донат ₽">
    <button class="green" onclick="giveMassNow()">Выдать всем онлайн СЕЙЧАС</button>
    <div style="margin-top:10px;">
      <input id="mass_time" placeholder="Время YYYY-MM-DD HH:MM (необяз.)">
      <button onclick="scheduleMass()">Запланировать выдачу</button>
    </div>
    <div id="mass_msg" class="msg"></div>
  </div>

  <div class="card">
    <h2>Создать промокод</h2>
    <input id="pr_code" placeholder="Код (например JUST500)">
    <input id="pr_don" type="number" placeholder="Донат ₽" value="0">
    <input id="pr_mon" type="number" placeholder="Игровые ₽" value="0">
    <input id="pr_max" type="number" placeholder="Макс. активаций" value="50">
    <button class="green" onclick="createPromo()">Создать промокод</button>
    <div id="pr_msg" class="msg"></div>
  </div>

  <div class="card">
    <h2>Снятие бана (Unban)</h2>
    <input id="unban_sid" placeholder="STEAM_0:1:... или SteamID64">
    <button class="green" onclick="unbanPlayer()">Разбанить</button>
    <div id="unban_msg" class="msg"></div>
  </div>

  <div class="card">
    <h2>Настройки античита</h2>
    <label style="display:block;margin:4px 0"><input type="checkbox" id="ac_enabled" style="width:auto"> Античит включён</label>
    <label style="display:block;margin:4px 0"><input type="checkbox" id="ac_antiaim" style="width:auto"> Anti-Aim</label>
    <label style="display:block;margin:4px 0"><input type="checkbox" id="ac_aimbot" style="width:auto"> Aimbot / SilentSnap</label>
    <label style="display:block;margin:4px 0"><input type="checkbox" id="ac_spinbot" style="width:auto"> Spinbot</label>
    <label style="display:block;margin:4px 0"><input type="checkbox" id="ac_bhop" style="width:auto"> Auto-Bhop</label>
    <label style="display:block;margin:4px 0"><input type="checkbox" id="ac_speedhack" style="width:auto"> Speedhack</label>
    <label style="display:block;margin:4px 0"><input type="checkbox" id="ac_cslua" style="width:auto"> CSLua / Читы клиента</label>
    <button class="green" style="margin-top:8px" onclick="saveAC()">Сохранить настройки</button>
    <div id="ac_msg" class="msg"></div>
  </div>

  <div class="card">
    <h2>Тестовые игроки (боты)</h2>
    <input id="bot_name" placeholder="Name (никнейм)">
    <input id="bot_sid" placeholder="SteamID (необязательно)">
    <button class="green" onclick="addBot()">Зайдёт</button>
    <div id="bot_msg" class="msg"></div>
    <div style="margin-top:10px;display:flex;gap:8px;align-items:center">
      <select id="bot_sel" style="flex:1;padding:8px;border-radius:6px;border:1px solid #333746;background:#121319;color:#fff"></select>
      <button onclick="kickSelBot()">Удалить</button>
    </div>
    <table style="margin-top:10px">
      <thead><tr><th>Ник</th><th>SteamID</th><th>Тип</th><th></th></tr></thead>
      <tbody id="bots_body"></tbody>
    </table>
    <div style="margin-top:10px;display:flex;justify-content:space-between;align-items:center">
      <span id="online_cnt" style="font-size:13px;color:#9aa1b2">Игроков онлайн: 0</span>
      <button onclick="kickAllBots()">Удалить всех</button>
    </div>
  </div>

  <div class="card">
    <h2>Скринграб игрока с сайта</h2>
    <input id="sg_sid" placeholder="STEAM_0:1:... или SteamID64">
    <button class="green" onclick="reqScreen()">Сделать скриншот</button>
    <div id="sg_msg" class="msg"></div>
  </div>

  <div class="card">
    <h2>Курс криптовалют (выше / ниже)</h2>
    <input id="cr_ticker" placeholder="Тикер (напр. RUSSIA106, BTC, TON, HMSTR)" value="RUSSIA106">
    <input id="cr_price" type="number" placeholder="Новая цена в ₽ (напр. 10000)" value="10000">
    <button class="green" onclick="setCryptoPrice()">Установить курс</button>
    <button onclick="resetCryptoPrice()">Сбросить к рынку</button>
    <div id="cr_msg" class="msg"></div>
  </div>
</div>

<div class="card" style="margin-bottom:16px;">
  <h2>Детекты античита (обновляется каждые 5 сек)</h2>
  <table>
    <thead><tr><th>Время</th><th>Игрок</th><th>SteamID</th><th>Тип</th><th>Детали</th><th>Скрин</th><th>Действие</th></tr></thead>
    <tbody id="ac_body"></tbody>
  </table>
</div>

<div class="card">
  <h2>Активные баны (ba_bans)</h2>
  <table>
    <thead><tr><th>SteamID64</th><th>Ник</th><th>Причина</th><th>Админ</th><th>Действие</th></tr></thead>
    <tbody id="bans_body"></tbody>
  </table>
</div>

<script>
async function post(url, data) {
  const r = await fetch(url, { method: 'POST', headers: {'Content-Type':'application/json'}, body: JSON.stringify(data) });
  return r.json();
}
async function giveDonate() {
  const res = await post('/api/donate', { steamid: don_sid.value, amount: don_amt.value });
  don_msg.textContent = res.message || 'OK';
}
async function giveMassNow() {
  const res = await post('/api/donate_all', { amount: mass_amt.value });
  mass_msg.textContent = res.message || 'OK';
}
async function scheduleMass() {
  const res = await post('/api/donate_schedule', { amount: mass_amt.value, run_at: mass_time.value });
  mass_msg.textContent = res.message || 'OK';
}
async function createPromo() {
  const res = await post('/api/promo', { code: pr_code.value, donate: pr_don.value, money: pr_mon.value, max_uses: pr_max.value });
  pr_msg.textContent = res.message || 'OK';
}
async function unbanPlayer(sid) {
  const target = sid || unban_sid.value;
  const res = await post('/api/unban', { steamid: target });
  unban_msg.textContent = res.message || 'OK';
  refresh();
}
async function addBot() {
  const res = await post('/api/bot_add', { name: bot_name.value, steamid: bot_sid.value });
  bot_msg.textContent = res.message || 'OK';
  setTimeout(refresh, 500);
}
async function kickBot(uid) {
  const res = await post('/api/bot_kick', { userid: uid });
  bot_msg.textContent = res.message || 'OK';
  setTimeout(refresh, 500);
}
async function kickSelBot() {
  if (bot_sel.value) await kickBot(bot_sel.value);
}
async function kickAllBots() {
  const res = await post('/api/bot_kickall', {});
  bot_msg.textContent = res.message || 'OK';
  setTimeout(refresh, 500);
}
async function saveAC() {
  const cfg = {
    enabled: ac_enabled.checked,
    antiaim: ac_antiaim.checked,
    aimbot: ac_aimbot.checked,
    spinbot: ac_spinbot.checked,
    bhop: ac_bhop.checked,
    speedhack: ac_speedhack.checked,
    cslua: ac_cslua.checked,
  };
  const res = await post('/api/ac_config', cfg);
  ac_msg.textContent = res.message || 'Сохранено!';
}
async function reqScreen() {
  const res = await post('/api/screengrab_req', { steamid: sg_sid.value });
  sg_msg.textContent = res.message || 'OK';
  setTimeout(refresh, 2500);
}
async function setCryptoPrice() {
  const res = await post('/api/crypto_set', { ticker: cr_ticker.value, price: cr_price.value });
  cr_msg.textContent = res.message || 'OK';
}
async function resetCryptoPrice() {
  const res = await post('/api/crypto_reset', { ticker: cr_ticker.value });
  cr_msg.textContent = res.message || 'OK';
}
async function banPlayer(sid64, reason) {
  await post('/api/ban', { steamid: sid64, reason: reason || 'Anti-Cheat Detection' });
  refresh();
}
async function refresh() {
  const r = await fetch('/api/state');
  const d = await r.json();
  const newHtml = (d.detections || []).slice().reverse().map(x =>
    `<tr><td>${x.time||''}</td><td>${x.name||''}</td><td>${x.steamid||''}</td><td><span class="badge">${x.type||''}</span></td><td>${x.details||''}</td><td>${x.screen ? `<a href="/screens/${x.screen}" target="_blank"><img src="/screens/${x.screen}" style="height:48px;border-radius:4px;border:1px solid #333"></a>` : '...'}</td><td><button onclick="banPlayer('${x.steamid64}','[AC] ${x.type}')">Забанить</button></td></tr>`
  ).join('');
  if (d.ac_cfg && !window._acLoaded) {
    window._acLoaded = true;
    ac_enabled.checked = !!d.ac_cfg.enabled;
    ac_antiaim.checked = !!d.ac_cfg.antiaim;
    ac_aimbot.checked = !!d.ac_cfg.aimbot;
    ac_spinbot.checked = !!d.ac_cfg.spinbot;
    ac_bhop.checked = !!d.ac_cfg.bhop;
    ac_speedhack.checked = !!d.ac_cfg.speedhack;
    ac_cslua.checked = !!d.ac_cfg.cslua;
  }
  const ol = d.online || [];
  online_cnt.textContent = 'Игроков онлайн: ' + ol.length;
  const prevSel = bot_sel.value;
  bot_sel.innerHTML = ol.map(p => `<option value="${p.userid}">${p.name} (${p.is_bot ? 'Бот' : 'Игрок'})</option>`).join('');
  if (prevSel) bot_sel.value = prevSel;
  bots_body.innerHTML = ol.map(p =>
    `<tr><td>${p.name}</td><td>${p.steamid}</td><td>${p.is_bot ? 'Бот' : 'Игрок'}</td><td><button onclick="kickBot(${p.userid})">Удалить</button></td></tr>`
  ).join('');
  bans_body.innerHTML = (d.bans || []).map(b =>
    `<tr><td>${b.steamid}</td><td>${b.name}</td><td>${b.reason}</td><td>${b.admin}</td><td><button class="green" onclick="unbanPlayer('${b.steamid}')">Разбанить</button></td></tr>`
  ).join('');
}
refresh();
setInterval(refresh, 5000);
</script>
</body>
</html>
"""

class Handler(BaseHTTPRequestHandler):
    def _json(self, code, obj):
        body = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path.startswith("/screens/"):
            fname = os.path.basename(self.path.split("?", 1)[0])
            fpath = os.path.join(DATA_DIR, "screens", fname)
            if not os.path.isfile(fpath): fpath = os.path.join(GMOD_SCR_DIR, fname)
            if not os.path.isfile(fpath) and fname.endswith(".jpg"): fpath = os.path.join(GMOD_SCR_DIR, fname[:-4] + ".dat")
            if os.path.isfile(fpath):
                b = open(fpath, "rb").read()
                self.send_response(200)
                self.send_header("Content-Type", "image/jpeg")
                self.send_header("Content-Length", str(len(b)))
                self.end_headers()
                self.wfile.write(b)
                return
            self._json(404, {"error": "not found"})
            return
        if self.path.startswith("/kobil.png"):
            b = open("/opt/gmod/webpanel/data/kobil.png", "rb").read()
            self.send_response(200)
            self.send_header("Content-Type", "image/png")
            self.send_header("Content-Length", str(len(b)))
            self.end_headers()
            self.wfile.write(b)
            return
        if self.path.startswith("/loading_bg.jpg"):
            b = open("/opt/gmod/webpanel/data/loading_bg.jpg", "rb").read()
            self.send_response(200)
            self.send_header("Content-Type", "image/jpeg")
            self.send_header("Content-Length", str(len(b)))
            self.end_headers()
            self.wfile.write(b)
            return
        elif self.path.startswith("/loading"):
            b = LOADING_HTML.encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(b)))
            self.end_headers()
            self.wfile.write(b)
            return
        if self.path == "/" or self.path == "/index.html":
            b = HTML_PAGE.encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(b)))
            self.end_headers()
            self.wfile.write(b)
        elif self.path == "/api/state":
            with LOCK:
                dets = load_json(GMOD_DET_FILE, []) or load_json(DETECTIONS_FILE, [])
                scheds = load_json(SCHEDULES_FILE, [])
            _, out, _ = run_mysql("SELECT steamid, COALESCE(name,''), COALESCE(reason,''), COALESCE(a_name,'') FROM ba_bans ORDER BY id DESC LIMIT 30;")
            bans = []
            for line in out.strip().splitlines():
                parts = line.split("\t")
                if len(parts) >= 4:
                    bans.append({"steamid": parts[0], "name": parts[1], "reason": parts[2], "admin": parts[3]})
            ac_cfg = load_json(AC_CFG_FILE, {"enabled":True,"antiaim":True,"aimbot":True,"spinbot":True,"bhop":True,"speedhack":True,"cslua":True})
            online = load_json(ONLINE_FILE, [])
            self._json(200, {"detections": dets[-100:], "bans": bans, "schedules": scheds[-20:], "ac_cfg": ac_cfg, "online": online})
        else:
            self._json(404, {"error": "not found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0))
        raw = self.rfile.read(length).decode("utf-8", "replace")
        try:
            data = json.loads(raw) if raw else {}
        except Exception:
            data = {}

        if self.path == "/api/screengrab":
            det_id = os.path.basename(str(data.get("id", "")))
            b64 = data.get("image_b64", "")
            if det_id and b64:
                sdir = os.path.join(DATA_DIR, "screens")
                os.makedirs(sdir, exist_ok=True)
                fname = f"{det_id}.jpg"
                with open(os.path.join(sdir, fname), "wb") as sf:
                    sf.write(base64.b64decode(b64))
                with LOCK:
                    dets = load_json(GMOD_DET_FILE, []) or load_json(DETECTIONS_FILE, [])
                    for d in dets:
                        if d.get("id") == det_id:
                            d["screen"] = fname
                    save_json(DETECTIONS_FILE, dets)
            self._json(200, {"ok": True})

        elif self.path == "/api/detect":
            with LOCK:
                dets = load_json(GMOD_DET_FILE, []) or load_json(DETECTIONS_FILE, [])
                dets.append(data)
                dets = dets[-300:]
                save_json(DETECTIONS_FILE, dets)
            self._json(200, {"ok": True})

        elif self.path == "/api/ban":
            sid, sid64 = normalize_steamid(data.get("steamid", ""))
            reason = str(data.get("reason", "Anti-Cheat")).replace('"', "'")
            rcon_exec(f'ba ban "{sid}" 0 {reason}')
            rcon_exec(f'kickid "{sid}" Banned: {reason}')
            self._json(200, {"ok": True, "message": f"Забанен {sid}"})

        elif self.path == "/api/unban":
            sid, sid64 = normalize_steamid(data.get("steamid", ""))
            run_mysql(f"DELETE FROM ba_bans WHERE steamid = '{sid64}' OR steamid = '{sid}';")
            rcon_exec(f'ba unban "{sid}"')
            self._json(200, {"ok": True, "message": f"Разбанен {sid64}"})

        elif self.path == "/api/donate":
            give_donate_player(data.get("steamid", ""), int(data.get("amount", 0)))
            self._json(200, {"ok": True, "message": f"Выдано +{data.get('amount')} донат ₽"})

        elif self.path == "/api/donate_all":
            amt = int(data.get("amount", 0))
            give_donate_all_online(amt)
            self._json(200, {"ok": True, "message": f"Выдано всем онлайн +{amt} донат ₽"})

        elif self.path == "/api/donate_schedule":
            amt = int(data.get("amount", 0))
            run_at = str(data.get("run_at", "")).strip()
            with LOCK:
                scheds = load_json(SCHEDULES_FILE, [])
                scheds.append({"amount": amt, "run_at": run_at, "done": False})
                save_json(SCHEDULES_FILE, scheds)
            self._json(200, {"ok": True, "message": f"Запланировано +{amt} на {run_at}"})

        elif self.path == "/api/bot_add":
            bname = str(data.get("name", "TestBot")).strip().replace('"', "'") or "TestBot"
            bsid = str(data.get("steamid", "")).strip().replace('"', "'")
            rcon_exec(f'just_bot_add "{bname}" "{bsid}"')
            self._json(200, {"ok": True, "message": f"Бот {bname} заходит..."})

        elif self.path == "/api/bot_kick":
            uid = int(data.get("userid", 0))
            rcon_exec(f'just_bot_kick {uid}')
            self._json(200, {"ok": True, "message": f"Удалён #{uid}"})

        elif self.path == "/api/bot_kickall":
            rcon_exec('just_bot_kickall')
            self._json(200, {"ok": True, "message": "Все тестовые боты удалены"})

        elif self.path == "/api/ac_config":
            cfg = {
                "enabled": bool(data.get("enabled", True)),
                "antiaim": bool(data.get("antiaim", True)),
                "aimbot": bool(data.get("aimbot", True)),
                "spinbot": bool(data.get("spinbot", True)),
                "bhop": bool(data.get("bhop", True)),
                "speedhack": bool(data.get("speedhack", True)),
                "cslua": bool(data.get("cslua", True)),
            }
            save_json(AC_CFG_FILE, cfg)
            rcon_exec("justac_reloadcfg")
            self._json(200, {"ok": True, "message": "Настройки античита применены!"})

        elif self.path == "/api/screengrab_req":
            sid, sid64 = normalize_steamid(data.get("steamid", ""))
            rcon_exec(f'justac_screengrab {sid64}')
            self._json(200, {"ok": True, "message": f"Запрос скриншота отправлен для {sid64}"})

        elif self.path == "/api/crypto_set":
            ticker = str(data.get("ticker", "")).strip().upper()
            price = float(data.get("price", 0))
            rcon_exec(f"ch_crypto_setprice {ticker} {price}")
            self._json(200, {"ok": True, "message": f"Курс {ticker} установлен: {price} ₽"})

        elif self.path == "/api/crypto_reset":
            ticker = str(data.get("ticker", "")).strip().upper()
            rcon_exec(f"ch_crypto_resetprice {ticker}")
            self._json(200, {"ok": True, "message": f"Курс {ticker} сброшен к рынку"})

        elif self.path == "/api/promo":
            code = str(data.get("code", "")).strip()
            if not code:
                return self._json(400, {"ok": False, "message": "Укажите код"})
            with LOCK:
                promos = load_json(WEB_PROMOS_FILE, {})
                promos[code] = {
                    "donate": int(data.get("donate", 0)),
                    "money": int(data.get("money", 0)),
                    "max_uses": int(data.get("max_uses", 50)),
                }
                save_json(WEB_PROMOS_FILE, promos)
            rcon_exec("lua_run if KylPromos and KylPromos.ReloadWebPromos then KylPromos.ReloadWebPromos() end")
            self._json(200, {"ok": True, "message": f"Промокод {code} создан и активирован!"})

        else:
            self._json(404, {"error": "not found"})

    def log_message(self, format, *args):
        pass

if __name__ == "__main__":
    ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
