#!/bin/sh
set -eu
cd "$(dirname "$0")"
INSTALL_ROOT=$(pwd)
origInstallDir=$INSTALL_ROOT
LAB_ID='polylinux-basic'
LAB_TITLE='Basic Linux Commands'
export INSTALL_ROOT origInstallDir LAB_ID LAB_TITLE
. "$INSTALL_ROOT/resources.sh"
. "$INSTALL_ROOT/polylinux-common.sh"
. "$INSTALL_ROOT/instance-v1.2.sh"
load_instance_v12
NON_INTERACTIVE=0
NO_LOGIN=0
for arg in "$@"; do
    case "$arg" in
        --non-interactive) NON_INTERACTIVE=1 ;;
        --no-login) NO_LOGIN=1 ;;
        *) die "unknown option: $arg" ;;
    esac
done
validate_email "$USER_ID" || die 'invalid email address after normalization'
validate_iso_date "$currentDate" || die 'CURRENT_DATE must be YYYY-MM-DD'
export USER_ID EXERCISE_CODE
THEME_HEX=$(printf '%x' "$THEME_INDEX")
export THEME_HEX
THEME_OFFSET=$THEME_INDEX
THEME_STEP=0
THEME_DICTIONARY_ROOT=/run/polylinux/$LAB_ID/theme-dictionaries
export THEME_OFFSET THEME_STEP THEME_DICTIONARY_ROOT
prepare_theme_dictionaries "$THEME_DICTIONARY_ROOT"
for cmd in adduser awk base64 cat chmod chown cp cut date find grep head id mkdir mv passwd printf rm sed sha256sum sleep sort su tail touch tr uniq wc; do command_required "$cmd"; done
mkdir -p /home
LEGACY_DIRECT=1
export LEGACY_DIRECT
cp "$INSTALL_ROOT/profile" /etc/profile
for helper in nextlevel prevlevel; do
    cp "$INSTALL_ROOT/$helper" "/usr/bin/$helper"
    chmod 755 "/usr/bin/$helper"
done
. "$INSTALL_ROOT/polylinux-parallel-runtime.sh"
prepare_standard_accounts
echo "Exercise code: $EXERCISE_CODE"
start_standard_levels
