// Offline test of the larp-mod crash guard (no game): a fake host faults on a stale handle.
#include "../src/natives.hpp"
#include <cstdio>
namespace natives = vise_menu::natives;

namespace {
int g_calls_with_stale = 0;
std::unordered_set<uint64_t> g_bad;
int g_total_calls = 0;
constexpr vise::NativeHandle kStale{0x39E37A60807504F5ull, 0x2020E6B1A923Full};
constexpr vise::NativeHandle kAlive{0x39E37A60807504F5ull, 0x2023B6B1A9248ull};
constexpr uint64_t kDoesEntityExist = 0xD1F0E9882BD42914ull;
constexpr uint64_t kOther = 0x1111111111111111ull;
constexpr uint64_t kFlaky = 0x2222222222222222ull;

vise_status_t VISE_CALL fake_invoke(void*, uint64_t hash, vise_native_ctx_v1* c) {
    ++g_total_calls;
    if (hash == kFlaky) return VISE_ERR_INTERNAL;  // always faults, no handle args
    if (c->arg_count >= 2 && g_bad.count(c->args[1]) != 0u) return VISE_ERR_INTERNAL;
    if (c->arg_count >= 2 && c->args[0] == kStale.lo && c->args[1] == kStale.hi) {
        ++g_calls_with_stale;
        return VISE_ERR_INTERNAL;  // what the trampoline returns after an access violation
    }
    c->return_count = 1;
    c->returns[0] = 1;
    return VISE_OK;
}
vise_status_t VISE_CALL fake_query(void*, vise_str_view_t, int32_t* out) { *out = 1; return VISE_OK; }
void VISE_CALL fake_log(void*, vise_log_level_t, vise_str_view_t m) { std::printf("  log: %.*s\n", (int)m.len, m.data); }

int g_fail = 0;
void check(bool ok, const char* what) {
    std::printf("%s  %s\n", ok ? "OK  " : "FAIL", what);
    if (!ok) ++g_fail;
}
} // namespace

int main() {
    vise_host_api_v1 host{};
    host.size = sizeof(host);
    host.abi_major = VISE_ABI_MAJOR;
    host.abi_minor = VISE_ABI_MINOR;
    host.log = &fake_log;
    host.query_capability = &fake_query;
    host.invoke_native = &fake_invoke;
    natives::Invoker inv;
    inv.bind(&host);

    // 1) The crash pattern: the same stale handle checked every tick.
    for (int tick = 0; tick < 100; ++tick) (void)inv.call<bool>(kDoesEntityExist, kStale);
    check(g_calls_with_stale == 1, "stale handle reaches the game once, not 100 times");
    check(!inv.call<bool>(kDoesEntityExist, kStale), "stale handle now reads as 'does not exist'");

    // 2) Any other native with that handle is not sent either.
    const int before = g_total_calls;
    inv.call<void>(kOther, kStale, true);
    check(g_total_calls == before, "other natives with the stale handle are skipped");

    // 3) Live handles keep working.
    check(inv.call<bool>(kDoesEntityExist, kAlive), "a live handle still works");

    // 4) Deleting an entity poisons its handle before anything can reuse it.
    vise::NativeHandle doomed{0x39E37A60807504F5ull, 0x2025960000001ull};
    natives::AlignedHandle buf(doomed);
    inv.call<void>(natives::hash::DELETE_PED, &buf);
    const int before_del = g_total_calls;
    (void)inv.call<bool>(kDoesEntityExist, doomed);
    check(g_total_calls == before_del, "handle of a deleted ped is never sent again");

    // 5) A few bad handles must NOT switch off DOES_ENTITY_EXIST for everything else.
    for (uint64_t k = 1; k <= 3; ++k) {
        g_bad.insert(0xBAD0000000000000ull + k);
        (void)inv.call<bool>(kDoesEntityExist, vise::NativeHandle{0x39E37A60807504F5ull, 0xBAD0000000000000ull + k});
    }
    check(!natives::NativeGuard::instance().is_blocked(kDoesEntityExist), "3 bad handles do not switch DOES_ENTITY_EXIST off");
    check(inv.call<bool>(kDoesEntityExist, kAlive), "live handles keep working after bad ones");

    // 6) ...but a flood of bad handles is capped (last line of defence).
    for (uint64_t k = 4; k <= 40; ++k) {
        g_bad.insert(0xBAD0000000000000ull + k);
        (void)inv.call<bool>(kDoesEntityExist, vise::NativeHandle{0x39E37A60807504F5ull, 0xBAD0000000000000ull + k});
    }
    check(natives::NativeGuard::instance().is_blocked(kDoesEntityExist), "flood of bad handles is capped");
    check(natives::NativeGuard::instance().total_faults() == natives::NativeGuard::kMaxHandleFaultsPerNative,
          "at most 8 handle faults ever reach the game");

    // 7) A native that faults with no handle is switched off after 3 faults.
    const uint64_t before_flaky = natives::NativeGuard::instance().total_faults();
    for (int i = 0; i < 50; ++i) inv.call<void>(kFlaky);
    check(natives::NativeGuard::instance().is_blocked(kFlaky), "flaky native switched off");
    check(natives::NativeGuard::instance().total_faults() - before_flaky == 3, "only 3 of 50 flaky calls reached the game");

    // 8) One on-screen notice per burst.
    check(natives::NativeGuard::instance().take_notice(), "notice raised");
    check(!natives::NativeGuard::instance().take_notice(), "notice shown once");

    std::printf("%s\n", g_fail ? "FALHOU" : "TODOS OS TESTES PASSARAM");
    return g_fail;
}
