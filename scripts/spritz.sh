#!/bin/sh
# spritz.sh: talk to Spritz Depot's publishing API with the user's access token.
#
#   spritz.sh check   FILE.json   validate; prints the manifest (YAML), publishes nothing
#   spritz.sh publish FILE.json   publish or update in the site's own bàcaro; prints JSON
#   spritz.sh mine                the user's published apps (JSON)
#   spritz.sh show    ID          one published app with its manifest (JSON)
#   spritz.sh public  ID          the catalog's public entry (no token needed)
#   spritz.sh withdraw ID         take an app down: only after the user says so
#
# The token is read from $SPRITZ_TOKEN_FILE (default ~/.config/spritz-depot/token)
# and passed to curl on stdin, so it never appears in arguments, logs or output.
# SPRITZ_URL overrides the server (default https://spritzdepot.desktoponfire.com).
set -eu
BASE=${SPRITZ_URL:-https://spritzdepot.desktoponfire.com}
TOKEN_FILE=${SPRITZ_TOKEN_FILE:-$HOME/.config/spritz-depot/token}

die() { echo "spritz.sh: $*" >&2; exit 1; }

api() { # METHOD PATH [BODY-FILE]
    [ -s "$TOKEN_FILE" ] || die "no token in $TOKEN_FILE: copy it from Spritz Depot's \"My data\" page (it lasts 7 days)"
    set -- "$1" "$2" "${3:-}"
    if [ -n "$3" ]; then
        printf 'Authorization: Bearer %s\n' "$(tr -d ' \n\r' < "$TOKEN_FILE")" |
            curl -sS -X "$1" -H @- -H 'Content-Type: application/json' \
                 --data-binary @"$3" -w '\nHTTP %{http_code}\n' "$BASE$2"
    else
        printf 'Authorization: Bearer %s\n' "$(tr -d ' \n\r' < "$TOKEN_FILE")" |
            curl -sS -X "$1" -H @- -w '\nHTTP %{http_code}\n' "$BASE$2"
    fi
}

json() { [ -f "${1:-}" ] || die "no such file: ${1:-}"; python3 -I -m json.tool "$1" >/dev/null || die "$1 is not valid JSON"; }

case "${1:-}" in
    check)    json "${2:-}"; api POST /publish "$2" ;;
    publish)  json "${2:-}"; api POST /publications "$2" ;;
    mine)     api GET /publications ;;
    show)     api GET "/publications/${2:?ID}" ;;
    withdraw) api DELETE "/publications/${2:?ID}" ;;
    public)   curl -sS -w '\nHTTP %{http_code}\n' "$BASE/cicheto/${2:?ID}" ;;
    *) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
