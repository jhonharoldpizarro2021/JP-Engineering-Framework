log() {
    printf '\n[JP Framework] %s\n' "$1"
}

fail() {
    printf '\n[JP Framework] ERROR: %s\n' "$1" >&2
    exit 1
}
