#!/bin/bash
# Instala o SEEK.srch demo no MetaTrader 5 do Mac ou do Linux: acha toda pasta MQL5/Indicators e copia o arquivo. Nao mexe em mais nada.
# Mac: MT5 oficial (.dmg), CrossOver, Whisky, PlayOnMac, Wineskin. Linux e ChromeOS: script oficial da MetaQuotes (~/.mt5), Wine (~/.wine),
# Bottles, Lutris, PlayOnLinux, Steam/Proton. Uso: curl -fsSL https://edersonmath7-create.github.io/seek-srch-demo/instalar.sh | bash
URL=https://edersonmath7-create.github.io/seek-srch-demo/SEEK.srch-demo.ex5
baixa() { if command -v curl >/dev/null 2>&1; then curl -fsSL -o "$1" "$URL"; else wget -qO "$1" "$URL"; fi; }
n=0
for b in "$HOME/Library/Application Support" "$HOME/Library/PlayOnMac" "$HOME/Library/Containers/com.isaacmarovitz.Whisky" \
         "$HOME/Applications" "/Applications" "$HOME/Wine Files" \
         "$HOME/.mt5" "$HOME/.wine" "$HOME/.local/share/wineprefixes" "$HOME/.local/share/bottles" "$HOME/.var/app/com.usebottles.bottles" \
         "$HOME/Games" "$HOME/.PlayOnLinux" "$HOME/.local/share/lutris" "$HOME/.steam" "$HOME/.local/share/Steam/steamapps/compatdata"; do
  [ -d "$b" ] || continue
  while IFS= read -r d; do
    if baixa "$d/SEEK.srch-demo.ex5"; then n=$((n+1)); echo "SEEK instalado em: $d"; fi
  done < <(find "$b" -maxdepth 14 -type d -path "*/MQL5/Indicators" 2>/dev/null)
done
echo
if [ $n -gt 0 ]; then
  echo "PRONTO. Feche o MetaTrader 5, abra de novo e procure o SEEK em Navegador > Indicadores."
else
  echo "Nao achei o MetaTrader 5."
  if [ "$(uname)" = "Darwin" ]; then
    echo "1) Instale pelo instalador oficial: https://download.mql5.com/cdn/web/metaquotes.software.corp/mt5/MetaTrader5.dmg"
  else
    echo "1) Instale pelo script oficial: https://download.mql5.com/cdn/web/metaquotes.software.corp/mt5/mt5linux.sh"
  fi
  echo "2) Abra o MT5 uma vez, feche, e rode este comando de novo."
  echo "Obs.: o MT5 pelo navegador e os apps de celular nao aceitam indicadores."
fi
