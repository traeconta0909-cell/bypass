#!/system/bin/sh
BIN=/data/local/rs/rs_bstkctl.real
PIDF=/data/local/rs/rs_keepauth.pid
if [ "$1" = "start" ]; then
  if [ -f "$PIDF" ] && kill -0 $(cat "$PIDF") 2>/dev/null; then exit 0; fi
  setsid /system/bin/sh "$0" run >/dev/null 2>&1 < /dev/null &
  echo $! > "$PIDF"
  exit 0
fi
while true; do
  S=$($BIN status 2>/dev/null)
  case "$S" in
    *auth=1*)
      ;;
    *)
      $BIN auth >/dev/null 2>&1
      ;;
  esac
  sleep 60
done
