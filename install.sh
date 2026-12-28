#!/usr/bin/env bash
# Instala a automação do OBS: comandos em ~/.local/bin e o hook do Claude Code.
# Pode rodar de novo quando quiser (não duplica nada).
set -euo pipefail
AQUI="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin"
mkdir -p "$BIN"

# 1) comandos: links para este repositório (atualizar o repo atualiza os comandos)
for f in obsctl obs-claude-hook; do
  chmod +x "$AQUI/bin/$f"
  ln -sfn "$AQUI/bin/$f" "$BIN/$f"
done
echo "✓ comandos em $BIN: obsctl, obs-claude-hook"

# 2) hooks do Claude Code (mescla com o settings.json existente):
#    SessionStart em qualquer abertura (nova, retomada, limpa) + UserPromptSubmit como reforço,
#    para quando o app reabre uma conversa sem disparar SessionStart.
python3 - "$BIN/obs-claude-hook" <<'EOF'
import json, os, sys
hook = sys.argv[1]
p = os.path.expanduser("~/.claude/settings.json")
os.makedirs(os.path.dirname(p), exist_ok=True)
d = json.load(open(p)) if os.path.exists(p) else {}
hooks = d.setdefault("hooks", {})
for evento in ("SessionStart", "UserPromptSubmit"):
    lista = [e for e in hooks.get(evento, [])
             if not any("obs-claude-hook" in h.get("command", "") for h in e.get("hooks", []))]
    lista.append({"hooks": [{"type": "command", "command": hook, "args": [], "timeout": 15}]})
    hooks[evento] = lista
json.dump(d, open(p, "w"), indent=2, ensure_ascii=False)
print("✓ hooks SessionStart e UserPromptSubmit em ~/.claude/settings.json")
EOF

# 3) WebSocket do OBS (Flatpak). Só dá para mudar com o OBS fechado.
CFG="$HOME/.var/app/com.obsproject.Studio/config/obs-studio/plugin_config/obs-websocket/config.json"
if [ -f "$CFG" ]; then
  if "$BIN/obsctl" status 2>/dev/null | grep -qE "parado|gravando|pausado"; then
    echo "✓ WebSocket do OBS respondendo"
  elif pgrep -x obs >/dev/null; then
    echo "! feche o OBS e rode de novo para garantir o WebSocket ligado (ou ligue em Ferramentas → Configurações do WebSocket)"
  else
    python3 - "$CFG" <<'EOF'
import json, sys
p = sys.argv[1]; d = json.load(open(p))
if not d.get("server_enabled"):
    d["server_enabled"] = True; json.dump(d, open(p, "w"), indent=2)
print("✓ WebSocket do OBS ligado")
EOF
  fi
else
  echo "! não achei a config do OBS Flatpak; abra o OBS uma vez e ligue o WebSocket em Ferramentas"
fi
mkdir -p "$HOME/Vídeos/Registros"
echo "Pronto. Teste: obsctl status"
