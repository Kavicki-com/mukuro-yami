# fotos de salas em paralelo e folha de contato
S="C:/Users/aluga.com/Documents/mukuro-yami/build/revisao"; G="/c/Users/aluga.com/Documents/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe"; cd /c/Users/aluga.com/Documents/mukuro-yami; cp tools/mapas/foto_sala.gd $S/foto_sala.gd
a=("$@"); n=${#a[@]}; m=$(( (n+1)/2 )); for k in 0 1; do p=("${a[@]:$((k*m)):$m}"); [ ${#p[@]} -gt 0 ] && (timeout 50 "$G" --path godot --script $S/foto_sala.gd -- $S/fs ${p[@]} 2>&1 | grep -E "ERROR|WARNING: .*sala" | sort | uniq -c | head -8) & done; wait
