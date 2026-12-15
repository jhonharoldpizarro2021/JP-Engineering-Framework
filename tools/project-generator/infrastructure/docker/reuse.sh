#!/usr/bin/env bash
# Package volume holds download archives only, not site data, configurations or credentials.
jpef_refresh_image() {
    local ref="$1" key stamp previous=0 now
    mkdir -p "$RUNTIME_ROOT/image-checks"
    key=$(printf '%s' "$ref" | sha256sum | cut -d' ' -f1)
    stamp="$RUNTIME_ROOT/image-checks/$key"
    now=$(date +%s)
    if [[ -f $stamp ]]; then read -r previous < "$stamp" || previous=0; fi
    [[ $previous =~ ^[0-9]+$ ]] || previous=0
    if docker image inspect "$ref" >/dev/null 2>&1 && ((now-previous>=0 && now-previous<3600)); then
        printf '[Imagen local] %s\n' "$ref"
        return
    fi
    printf '[Comprobar versión y descargar capas faltantes] %s\n' "$ref"
    docker pull "$ref" || fail "No se pudo comprobar o descargar $ref; no se cambia la aplicación existente."
    printf '%s\n' "$now" > "$stamp"
}
jpef_prepare_images() {
    local target=$1 ref images actual checksum fingerprint
    if [[ $target != 6 && ! -f "$custom_dir/Dockerfile" ]]; then fail 'No se encuentra Dockerfile'; fi
    images=$(custom_compose config --images) || fail 'No se pudieron identificar imágenes'
    while IFS= read -r ref; do
        [[ -n $ref && $ref != jpef-local-php:* && $ref != "jp-custom-$custom_name-app" ]] || continue
        jpef_refresh_image "$ref"
    done <<< "$images"
    [[ $target != 6 ]] || return 0
    if ! grep -q 'JPEF_APP_IMAGE' "$custom_dir/compose.yml"; then
        # Older Custom projects retain their original Compose settings and data.
        custom_compose build app
        return
    fi
    fingerprint=''
    while IFS= read -r ref; do
        [[ -n $ref ]] || continue
        jpef_refresh_image "$ref"
        actual=$(docker image inspect --format '{{.Id}}' "$ref") || fail "Sin identidad local para $ref"
        fingerprint+="${ref}=${actual}"$'\n'
    done < <(awk '/^FROM /{print $2} /^COPY --from=/{v=$2;sub(/^--from=/,"",v); print v}' "$custom_dir/Dockerfile" | sort -u)
    checksum=$({ cat "$custom_dir/Dockerfile" "$custom_dir/php.ini" "$custom_dir/install-extensions.sh"; printf '%s' "$fingerprint"; } | sha256sum | cut -d' ' -f1)
    export JPEF_APP_IMAGE="jpef-local-php:${checksum}"
    if docker image inspect "$JPEF_APP_IMAGE" >/dev/null 2>&1; then
        printf '[Imagen PHP reutilizada] %s\n' "$JPEF_APP_IMAGE"
    else
        printf '[Construir imagen PHP] %s\n' "$JPEF_APP_IMAGE"
        custom_compose build app
    fi
}
