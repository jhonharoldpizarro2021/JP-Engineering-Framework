<?php
if (!defined('ABSPATH') || !class_exists('WP_CLI')) exit(1);

// One account table; the actual installer administrator is recorded separately.
$accounts = [
    ['editor','jpef_prueba_editor',false],
    ['author','jpef_prueba_author',false],
    ['contributor','jpef_prueba_contributor',false],
    ['subscriber','jpef_prueba_subscriber',false],
    ['shop_manager','jpef_prueba_shop_manager',true],
    ['customer','jpef_prueba_customer',true],
];
$target = $args[0] ?? '';
if (!in_array($target, ['1','2'], true) || !preg_match('/^[0-9a-f]{64}$/D', $jpef_seed ?? '')) {
    WP_CLI::error('Configuración privada de cuentas demo inválida.');
}
$selected = array_filter($accounts, static fn($account) => !$account[2] || $target === '2');
foreach ($selected as [$role,$login]) {
    $existing = get_user_by('login', $login);
    $email = "$login@example.test";
    if (!get_role($role) || ($existing && (
        get_user_meta($existing->ID, '_jpef_demo_role', true) !== $role ||
        !in_array($role, $existing->roles, true) || $existing->user_email !== $email
    )) || (!$existing && email_exists($email))) {
        WP_CLI::error("Cuenta o rol demo en conflicto: $login. No se modifica la cuenta existente.");
    }
}
foreach ($selected as [$role,$login]) {
    $password = hash_hmac('sha256', $login, $jpef_seed);
    $existing = get_user_by('login', $login);
    if (!$existing) {
        $id = wp_insert_user([
            'user_login'=>$login, 'user_email'=>"$login@example.test",
            'user_pass'=>$password, 'role'=>$role, 'meta_input'=>['_jpef_demo_role'=>$role],
        ]);
        if (is_wp_error($id)) WP_CLI::error("No se pudo crear cuenta demo: $login");
    }
    printf("\nRol: %s\nUsuario: %s\nClave: %s\n", $role, $login,
        !$existing || wp_check_password($password, $existing->user_pass, $existing->ID)
            ? $password : '(modificada; se conserva la clave actual)');
}
