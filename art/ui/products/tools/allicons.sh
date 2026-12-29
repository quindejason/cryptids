S=${1:-12}; cd /tmp
one(){ bash icons.sh "$@"; }
one Ember "{\"blend\":\"/tmp/we/rigged.blend\",\"samples\":$S,\"at\":[0.05,-0.6,8.5],\"h\":5.7,\"yaw\":12,\"up\":-3}" 1,.33,.07 &
one Ghost "{\"blend\":\"/tmp/bw/rigged.blend\",\"samples\":$S,\"at\":[0,-0.5,7.6],\"h\":4.7,\"yaw\":-16,\"up\":0}" .35,.62,1 &
one Coal "{\"blend\":\"/tmp/kc/rigged.blend\",\"samples\":$S,\"at\":[0,-1.4,7.9],\"h\":5.6,\"yaw\":-16,\"up\":-2}" 1,.36,.08 &
one BlackIce "{\"blend\":\"/tmp/yi/rigged.blend\",\"samples\":$S,\"at\":[0,-1,6.85],\"h\":5.9,\"yaw\":-14,\"up\":2,\"key\":2.2}" .3,.6,1 & wait
one Straw "{\"blend\":\"/tmp/ssd/rigged.blend\",\"samples\":$S,\"at\":[0.12,-0.8,9.55],\"h\":3.7,\"yaw\":14,\"up\":-6,\"key\":2.0}" 1,.42,.1 &
one Drowned "{\"blend\":\"/tmp/drd/rigged.blend\",\"samples\":$S,\"at\":[0,-0.5,7.72],\"h\":4.3,\"yaw\":10,\"up\":-11,\"key\":2.5}" .1,.7,.95 &
one Fireflies "{\"blend\":\"/tmp/ij/posed.blend\",\"samples\":$S,\"at\":[0,0,0.50],\"h\":1.45,\"fill\":[0.012,0.014,0.02],\"light\":0.7,\"yaw\":10,\"up\":14,\"roll\":-7}" .5,.85,.15 .20 1.5 &
one Grave "{\"blend\":\"/tmp/ig/posed.blend\",\"samples\":$S,\"at\":[0.02,0,0.72],\"h\":1.95,\"yaw\":12,\"up\":6,\"roll\":-6}" .15,.55,1 & wait
one Specimen "{\"blend\":\"/tmp/isp/posed.blend\",\"samples\":$S,\"at\":[0,0,0.78],\"h\":2.05,\"yaw\":10,\"up\":4,\"roll\":-6}" .1,.85,.55 &
one Closed "{\"blend\":\"/tmp/ic1/posed.blend\",\"samples\":$S,\"at\":[0,0,1.0],\"h\":9.0,\"yaw\":0,\"up\":48,\"roll\":8}" 1,.38,.1 &
one Burnt "{\"blend\":\"/tmp/ia/posed.blend\",\"samples\":$S,\"at\":[0.25,-0.9,3.55],\"h\":3.9,\"yaw\":18,\"up\":-4}" 1,.42,.08 &
one Crows "{\"blend\":\"/tmp/crow/crow.blend\",\"samples\":$S,\"at\":[0.1,-0.75,0.0],\"h\":1.75,\"yaw\":-38,\"up\":4,\"dup\":[[[1.83,4.9,1.5],[10,-20,-20]],[[5.3,3.5,1.35],[10,25,10]],[[7.0,4.7,-1.3],[15,-15,-40]],[[2.7,8.0,-1.3],[-10,-25,-30]],[[6.0,7.2,2.9],[20,15,0]]]}" .85,.12,.06 & wait
bash sheet.sh Ember Ghost Coal BlackIce Straw Drowned Fireflies Grave Specimen Closed Burnt Crows
