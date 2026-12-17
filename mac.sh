#!/bin/bash
# Instala o SEEK.srch demo no MetaTrader 5 do Mac: acha toda pasta MQL5/Indicators e copia o arquivo. Nao mexe em mais nada.
# Acha: MT5 oficial (.dmg), CrossOver, Whisky, PlayOnMac, Wineskin, Wine do Homebrew (~/.wine) e outras pastas wine.
URL=https://edersonmath7-create.github.io/seek-srch-demo/SEEK.srch-demo.ex5
n=0
for b in "$HOME/Library/Application Support" "$HOME/.wine" "$HOME/Library/PlayOnMac" "$HOME/Library/Containers/com.isaacmarovitz.Whisky" "$HOME/Applications" "/Applications" "$HOME/Wine Files" "$HOME/.local/share/wineprefixes"; do
  [ -d "$b" ] || continue
  while IFS= read -r d; do
    if curl -fsSL -o "$d/SEEK.srch-demo.ex5" "$URL"; then n=$((n+1)); echo "SEEK instalado em: $d"; fi
  done < <(find "$b" -maxdepth 14 -type d -path "*/MQL5/Indicators" 2>/dev/null)
done
echo
if [ $n -gt 0 ]; then
  echo "PRONTO. Feche o MetaTrader 5 com Cmd+Q, abra de novo e procure o SEEK em Navegador > Indicadores."
else
  echo "Nao achei o MetaTrader 5 de Mac."
  echo "1) Instale pelo instalador oficial: https://download.mql5.com/cdn/web/metaquotes.software.corp/mt5/MetaTrader5.dmg"
  echo "2) Abra o MT5 uma vez, feche, e rode este comando de novo."
  echo "Obs.: o MT5 pelo navegador ou o app de iPhone nao aceitam indicadores."
fi
