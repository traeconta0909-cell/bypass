#!/system/bin/sh
/data/local/rs/rs_keepauth.sh start
/data/local/rs/rs_bstkctl.real "$@"
exit $?
