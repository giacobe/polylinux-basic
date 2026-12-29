#!/bin/sh
# The manifest is issued before boot. It contains instance hashes, never passwords.
INSTANCE_MANIFEST=${INSTANCE_MANIFEST:-/etc/polylinux-lab1-instance}
export INSTANCE_MANIFEST

load_instance_v12() {
    [ -r "$INSTANCE_MANIFEST" ] || poly_die 'Lab 1 instance manifest is missing'
    [ "$(wc -l < "$INSTANCE_MANIFEST")" -eq 15 ] || poly_die 'invalid instance manifest length'
    version=$(sed -n '1p' "$INSTANCE_MANIFEST")
    [ "$version" = 'lab1-instance-v1.2' ] || poly_die 'unsupported instance manifest'
    USER_ID=$(sed -n '2p' "$INSTANCE_MANIFEST")
    currentDate=$(sed -n '3p' "$INSTANCE_MANIFEST")
    EXERCISE_CODE=$(sed -n '4p' "$INSTANCE_MANIFEST")
    THEME_INDEX=$(sed -n '5p' "$INSTANCE_MANIFEST")
    [ "$(normalize_email "$USER_ID")" = "$USER_ID" ] && validate_email "$USER_ID" || poly_die 'invalid instance email'
    validate_iso_date "$currentDate" || poly_die 'invalid instance date'
    [ "$(exercise_code_from_date "$currentDate")" = "$EXERCISE_CODE" ] || poly_die 'invalid instance exercise code'
    case "$THEME_INDEX" in 0|1|2|3|4|5|6|7|8|9|10|11|12|13|14|15) ;; *) poly_die 'invalid instance theme' ;; esac
    index=6
    while [ "$index" -le 15 ]; do
        value=$(sed -n "${index}p" "$INSTANCE_MANIFEST")
        case "$value" in *[!0123456789abcdef]*|'') poly_die 'invalid instance hash' ;; esac
        [ "${#value}" -eq 64 ] || poly_die 'invalid instance hash length'
        index=$((index + 1))
    done
    export USER_ID currentDate EXERCISE_CODE THEME_INDEX
}
