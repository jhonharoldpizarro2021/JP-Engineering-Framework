# Use the official PHP Docker stable major alias, not a release API or a
# numerical sort of tags (which can select prereleases). Docker resolves it.
resolve_php_version() {
    printf '%s\n' 8
}
