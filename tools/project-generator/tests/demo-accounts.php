<?php
// Local test doubles for the WordPress API; does not require an installed site.
define('ABSPATH', __DIR__);
class WP_CLI {
    public static function error($message) { throw new RuntimeException($message); }
}
function get_role($role) { return (object)['name'=>$role]; }
function get_user_by($field,$value) { return $GLOBALS['users'][$value] ?? false; }
function get_user_meta($id,$key,$single) { return $GLOBALS['meta'][$id][$key] ?? ''; }
function email_exists($email) {
    foreach ($GLOBALS['users'] as $user) if ($user->user_email === $email) return $user->ID;
    return false;
}
function wp_insert_user($user) {
    $id=++$GLOBALS['last_id'];
    $GLOBALS['users'][$user['user_login']]=(object)[
        'ID'=>$id,'user_email'=>$user['user_email'],'roles'=>[$user['role']],
        'user_pass'=>password_hash($user['user_pass'],PASSWORD_DEFAULT),
    ];
    $GLOBALS['meta'][$id]=$user['meta_input'];
    return $id;
}
function is_wp_error($value) { return false; }
function wp_check_password($password,$hash,$id) { return password_verify($password,$hash); }
function assert_demo($condition,$message) {
    if (!$condition) throw new RuntimeException($message);
}
function run_demo($target,$jpef_seed) {
    $args=[$target];
    ob_start();
    try { require __DIR__.'/../generators/wordpress/demo-accounts.php'; return ob_get_contents(); }
    finally { ob_end_clean(); }
}
$seed=str_repeat('a',64);
$users=[];$meta=[];$last_id=87;
run_demo('1',$seed);
assert_demo(count($users)===4 && !isset($users['jpef_prueba_customer']),'Editorial scope');
$users=[];$meta=[];
$first=run_demo('2',$seed);
assert_demo(count($users)===6,'WooCommerce role count');
assert_demo($users['jpef_prueba_shop_manager']->roles===['shop_manager'],'Shop role');
$customer=$users['jpef_prueba_customer'];
$expected=hash_hmac('sha256','jpef_prueba_customer',$seed);
assert_demo($customer->ID>87 && password_verify($expected,$customer->user_pass),'Random local key respected');
assert_demo($first===run_demo('2',$seed) && $users['jpef_prueba_customer']->ID===$customer->ID,'Retry retained users and keys');
$customer->user_pass=password_hash('manually-changed',PASSWORD_DEFAULT);
assert_demo(str_contains(run_demo('2',$seed),'(modificada;'),'Manual key retained');
$meta[$customer->ID]=[];
$before=$last_id;
try {
    run_demo('2',$seed);
    throw new LogicException('Expected collision');
} catch (RuntimeException $ex) {
    assert_demo(str_contains($ex->getMessage(),'conflicto'),'Non-managed user collision');
    assert_demo($last_id===$before && password_verify('manually-changed',$customer->user_pass),'Protected account unchanged');
}
echo "PASS: scoped predefined roles, idempotence, manual credential and unmanaged-account preservation.\n";
