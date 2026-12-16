jpef_demo_prepare() {
    local assets="$FRAMEWORK_ROOT/tools/project-generator/generators/wordpress/demo-assets"
    tar -C "$assets" -cf - portada.jpg accesorios.jpg computacion.jpg hogar.jpg movilidad.jpg SOURCES.txt |
        custom_app sh -c 'set -eu; mkdir -p /tmp/jpef-demo-assets; tar -xf - -C /tmp/jpef-demo-assets' ||
        fail 'No se pudieron copiar las imagenes demo locales'
}
jpef_demo_accounts() {
    local target="$1" accounts="$custom_dir/ACCESOS-DEMO.local.txt" tmp secret="$custom_dir/.env.jpef-demo-seed" seed
    if [[ -f "$accounts" ]]; then return 0; fi
    if [[ ! -f "$secret" ]]; then
        (umask 077; set -o noclobber; od -An -N32 -tx1 /dev/urandom | tr -d ' \n' > "$secret") ||
            fail 'No se pudo crear semilla privada de cuentas'
    fi
    seed=$(<"$secret")
    [[ $seed =~ ^[0-9a-f]{64}$ ]] || fail 'Semilla privada de cuentas inválida; no se sobrescribe'
    tmp=$(mktemp "$custom_dir/.env.jpef-demo-accounts.XXXXXX") || fail 'No se pudo crear registro privado de accesos'
    {
        printf 'Solo entorno local de prueba\nURL: %s\nAdministracion: %s/wp-admin/\n' "$base_url" "$base_url"
        if [[ "$target" == 2 ]]; then
            printf 'Cuenta de cliente: %s/?page_id=%s\n' "$base_url" "$(custom_wp option get woocommerce_myaccount_page_id)"
        fi
        if [[ -r "$custom_dir/admin-credentials.txt" ]]; then
            printf '\nRol: administrator\n'; cat "$custom_dir/admin-credentials.txt"
        else
            printf '\nLa clave de un administrador preexistente no se modifica.\n'
        fi
    } > "$tmp"
    if ! {
        printf '<?php\n$jpef_seed = "%s";\n' "$seed"
        tail -n +2 "$FRAMEWORK_ROOT/tools/project-generator/generators/wordpress/demo-accounts.php"
    } | custom_app sh -c 'set -eu; f=$(mktemp); trap "rm -f \"$f\"" EXIT; cat > "$f"; wp --allow-root --path=/var/www/html eval-file "$f" "$1"' _ "$target" >> "$tmp"; then
        rm -f -- "$tmp"; fail 'No se pudieron provisionar las cuentas demo'
    fi
    # Never replace a credentials file written by a concurrent attempt.
    mv -n -- "$tmp" "$accounts" || fail 'No se pudo guardar el registro privado de accesos'
    rm -f -- "$tmp"
}

jpef_demo_finish() {
    local target="$1"
    if [[ "$target" != 2 ]]; then
        custom_app sh -c 'set -eu; f=$(mktemp); trap "rm -f \"$f\"" EXIT; cat > "$f"; wp --allow-root --path=/var/www/html eval-file "$f"' \
            < "$FRAMEWORK_ROOT/tools/project-generator/generators/wordpress/demo.php" || fail 'Demo editorial incompleta'
    fi
    jpef_demo_accounts "$target"
    printf 'Accesos demo privados: %s\n' "$custom_dir/ACCESOS-DEMO.local.txt"
}
