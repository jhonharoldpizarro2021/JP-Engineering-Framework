jpef_demo_prepare() {
    local assets="$FRAMEWORK_ROOT/tools/project-generator/generators/wordpress/demo-assets"
    tar -C "$assets" -cf - portada.jpg accesorios.jpg computacion.jpg hogar.jpg movilidad.jpg SOURCES.txt |
        custom_app sh -c 'set -eu; mkdir -p /tmp/jpef-demo-assets; tar -xf - -C /tmp/jpef-demo-assets' ||
        fail 'No se pudieron copiar las imagenes demo locales'
}
jpef_demo_finish() {
    local target="$1" accounts="$custom_dir/ACCESOS-DEMO.local.txt" tmp role login pass
    local roles=(editor author contributor subscriber)
    [[ "$target" != 2 ]] || roles+=(shop_manager customer)
    if [[ "$target" != 2 ]]; then
        custom_app sh -c 'set -eu; f=$(mktemp); trap "rm -f \"$f\"" EXIT; cat > "$f"; wp --allow-root --path=/var/www/html eval-file "$f"' \
            < "$FRAMEWORK_ROOT/tools/project-generator/generators/wordpress/demo.php" || fail 'Demo editorial incompleta'
    fi
    if [[ ! -f "$accounts" ]]; then
        tmp=$(mktemp "$custom_dir/.jpef-demo-accounts.XXXXXX") || fail 'No se pudo crear registro privado de accesos'
        {
            printf 'Solo entorno local de prueba\nURL: %s\nAdministracion: %s/wp-admin/\n' "$base_url" "$base_url"
            [[ "$target" != 2 ]] || printf 'Cuenta de cliente: %s/?page_id=%s\n' "$base_url" "$(custom_wp option get woocommerce_myaccount_page_id)"
            if [[ -r "$custom_dir/admin-credentials.txt" ]]; then
                printf '\nRol: administrator\n'; cat "$custom_dir/admin-credentials.txt"
            else
                printf '\nLa clave de un administrador preexistente no se modifica.\n'
            fi
            for role in "${roles[@]}"; do
                login="jpef_prueba_$role"
                if custom_wp user get "$login" --field=ID >/dev/null 2>&1; then
                    printf '\nRol: %s | Usuario: %s (existente; clave intacta)\n' "$role" "$login"
                    continue
                fi
                pass=$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')
                if ! printf '%s\n' "$pass" | custom_wp user create "$login" "$login@example.test" --role="$role" --prompt=user_pass >/dev/null; then
                    rm -f -- "$tmp"; fail 'No se pudo crear una cuenta demo'
                fi
                printf '\nRol: %s\nUsuario: %s\nClave: %s\n' "$role" "$login" "$pass"
            done
        } > "$tmp"
        mv -- "$tmp" "$accounts" || fail 'No se pudo guardar el registro privado de accesos'
    fi
    printf 'Accesos demo privados: %s\n' "$accounts"
}
