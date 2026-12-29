# numera os desenhos de cada referência (3 por linha): bash numera.sh pasta
cd "$1"; mkdir -p num
for f in *.png; do
  n=6; case $f in capanga*|lanceiro*|samurai*|veterano*|arqueiro*|brutamontes*|fantasma*) ;; *) n=9;; esac
  r=$((n/3)); d=""; for i in $(seq 0 $((n-1))); do d="$d,drawtext=fontfile='C\\:/Windows/Fonts/arialbd.ttf':text='$((i+1))':fontsize=44:fontcolor=black:x=w*$((i%3))/3+14:y=h*$((i/3))/$r+12"; done
  ffmpeg -v error -y -threads 1 -i $f -vf "${d#,}" -frames:v 1 -update 1 num/$f &
  while [ $(jobs -r | wc -l) -ge 6 ]; do sleep .05; done
done; wait; ls num | wc -l
