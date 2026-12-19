#!/bin/bash
# Instala o SEEK.srch demo no MetaTrader 5 do Mac ou do Linux e, se a pessoa aceitar, liga a busca de versões novas uma vez por dia.
# Uso: curl -fsSL https://edersonmath7-create.github.io/seek-srch-demo/instalar.sh | bash
R="$HOME/.seek"; mkdir -p "$R"; S="$R/atualizar.sh"
cat > "$S" <<'FIM'
#!/bin/bash
# Troca o SEEK.srch-demo.ex5 quando sai versão nova no site. Baixa somente esse arquivo e confere o SHA-256 antes de trocar.
BASE=https://edersonmath7-create.github.io/seek-srch-demo
NOME=SEEK.srch-demo.ex5
R="$(cd "$(dirname "$0")" && pwd)"; T="$R/baixado.tmp"
trap 'rm -f "$T"' EXIT
anota() { echo "$(date '+%Y-%m-%d %H:%M') $1" >> "$R/atualiza.log"; [ "$INSTALAR" = 1 ] && echo "$1"; return 0; }
baixa() { if command -v curl >/dev/null 2>&1; then curl -fsSL -m 180 -o "$2" "$1"; else wget -q -T 60 -O "$2" "$1"; fi; }
soma() { if command -v sha256sum >/dev/null 2>&1; then sha256sum < "$1"; else shasum -a 256 < "$1"; fi | cut -d' ' -f1; }
INSTALAR=0; [ "$1" = instalar ] && INSTALAR=1
baixa "$BASE/versao.txt" "$T" || { anota "erro: sem acesso ao site"; exit 1; }
read -r V SHA < "$T"; SHA="${SHA%$'\r'}"
[[ "$V" =~ ^[0-9]+\.[0-9]+$ && "$SHA" =~ ^[0-9a-f]{64}$ ]] || { anota "erro: versao.txt fora do formato"; exit 1; }
velhas=(); achou=0
for b in "$HOME/Library/Application Support" "$HOME/Library/PlayOnMac" "$HOME/Library/Containers/com.isaacmarovitz.Whisky" \
         "$HOME/Applications" "/Applications" "$HOME/Wine Files" \
         "$HOME/.mt5" "$HOME/.wine" "$HOME/.local/share/wineprefixes" "$HOME/.local/share/bottles" "$HOME/.var/app/com.usebottles.bottles" \
         "$HOME/Games" "$HOME/.PlayOnLinux" "$HOME/.local/share/lutris" "$HOME/.steam" "$HOME/.local/share/Steam/steamapps/compatdata"; do
  [ -d "$b" ] || continue
  while IFS= read -r d; do
    # Na rotina do dia, mexe somente onde o SEEK já existe: quem apagou continua sem ele.
    [ $INSTALAR = 1 ] || [ -f "$d/$NOME" ] || continue
    achou=1
    if [ ! -f "$d/$NOME" ] || [ "$(soma "$d/$NOME")" != "$SHA" ]; then velhas+=("$d"); fi
  done < <(find "$b" -maxdepth 14 -type d -path "*/MQL5/Indicators" 2>/dev/null)
done
[ $achou = 1 ] || { anota "Não achei o MetaTrader 5 com o SEEK."; exit 2; }
if [ ${#velhas[@]} -eq 0 ]; then [ $INSTALAR = 1 ] && anota "SEEK $V já está em dia."; exit 0; fi
baixa "$BASE/$NOME" "$T" || { anota "erro: não baixou o SEEK"; exit 1; }
[ "$(soma "$T")" = "$SHA" ] || { anota "erro: SHA-256 diferente, nada foi trocado"; exit 1; }
ok=1
for d in "${velhas[@]}"; do if cp "$T" "$d/$NOME"; then ok=0; anota "SEEK $V em: $d"; else anota "falhou em: $d"; fi; done
exit $ok
FIM
bash "$S" instalar; r=$?
if [ $r = 2 ]; then
  if [ "$(uname)" = "Darwin" ]; then
    echo "1) Instale pelo instalador oficial: https://download.mql5.com/cdn/web/metaquotes.software.corp/mt5/MetaTrader5.dmg"
  else
    echo "1) Instale pelo script oficial: https://download.mql5.com/cdn/web/metaquotes.software.corp/mt5/mt5linux.sh"
  fi
  echo "2) Abra o MT5 uma vez, feche, e rode este comando de novo."
  echo "Obs.: o MT5 pelo navegador e os apps de celular não aceitam indicadores."
fi
[ $r = 0 ] || exit $r
q=n
if { exec 3</dev/tty; } 2>/dev/null; then printf "Quer que o SEEK se atualize sozinho, uma vez por dia? (s/n) "; read -r q <&3; exec 3<&-; fi
case "$q" in [sS]*)
  if [ "$(uname)" = "Darwin" ]; then
    P="$HOME/Library/LaunchAgents/com.seek.atualiza.plist"; mkdir -p "$HOME/Library/LaunchAgents"
    cat > "$P" <<FIM
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>com.seek.atualiza</string>
<key>ProgramArguments</key><array><string>/bin/bash</string><string>$S</string></array>
<key>RunAtLoad</key><true/>
<key>StartCalendarInterval</key><dict><key>Hour</key><integer>12</integer><key>Minute</key><integer>0</integer></dict>
</dict></plist>
FIM
    launchctl unload "$P" 2>/dev/null
    launchctl load "$P" && echo "Ligado. Para parar: launchctl unload \"$P\" && rm \"$P\""
  elif command -v crontab >/dev/null 2>&1; then
    ( crontab -l 2>/dev/null | grep -v '/.seek/atualizar.sh'; echo "0 12 * * * /bin/bash \"$S\"" ) | crontab - && echo "Ligado. Para parar: crontab -e e apague a linha do .seek"
  else echo "Este sistema não tem agendador (cron): a atualização automática ficou desligada."; fi ;;
esac
echo "PRONTO. Feche o MetaTrader 5, abra de novo e procure o SEEK em Navegador > Indicadores."
