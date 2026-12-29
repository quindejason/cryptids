# icons.sh name 'json' glow [back bloom]
cd /tmp; n=$1; j=$2; g=$3; shift 3; python3 cr.py /tmp/icon.py "$(python3 -c "import json,sys;d=json.loads(sys.argv[1]);d['out']='/tmp/ic/raw_$n.png';print(json.dumps(d))" "$j")" > /tmp/ic/$n.txt 2>&1; grep "SIZE\|rror" /tmp/ic/$n.txt; python3 /tmp/iconfin.py /tmp/ic/raw_$n.png /tmp/ic/$n.png $g $@
