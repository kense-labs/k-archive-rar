import std;
import archive_rar from "..";

fn main() {
    var lst = archive_rar::RarListing { .. };
    // RAR5 sig (8 bytes) + entry(packed=2, unpacked=10, nlen=1, "a", 2 payload bytes)
    let good: u8[16] = [0x52, 0x61, 0x72, 0x21, 0x1a, 0x07, 0x01, 0x00, 0x74, 2, 10, 0, 1, 97, 1, 2];
    assert(archive_rar::list_entries(good, 10, lst) == 0);
    assert(lst.version == 5 && lst.entry_count == 1 && lst.total_unpacked == 10);

    // Ratio bomb (packed=2, unpacked=100, max_ratio=10) blocked
    var bomb = good;
    bomb[10] = 100;
    let rc_b = archive_rar::list_entries(bomb, 10, lst);
    assert(rc_b == 2 && archive_rar::rar_diagnostic(rc_b) == "compression_ratio_exceeded");

    // Bad magic, RAR4 with end marker, truncated/unknown/zero-packed blocks & diagnostic
    assert(archive_rar::list_entries("bad", 10, lst) == 1);
    let rar4_end: u8[12] = [0x52, 0x61, 0x72, 0x21, 0x1a, 0x07, 0x00, 0x7b, 0, 0, 0, 0];
    assert(archive_rar::list_entries(rar4_end, 10, lst) == 0 && lst.version == 4 && lst.entry_count == 0);
    let tr_blk: u8[10] = [0x52, 0x61, 0x72, 0x21, 0x1a, 0x07, 0x01, 0x00, 0x74, 1];
    assert(archive_rar::list_entries(tr_blk, 10, lst) == 3);
    let bad_t: u8[13] = [0x52, 0x61, 0x72, 0x21, 0x1a, 0x07, 0x01, 0x00, 0x99, 0, 0, 0, 0];
    assert(archive_rar::list_entries(bad_t, 10, lst) == 3);
    let zero_p: u8[13] = [0x52, 0x61, 0x72, 0x21, 0x1a, 0x07, 0x01, 0x00, 0x74, 0, 1, 0, 0];
    assert(archive_rar::list_entries(zero_p, 10, lst) == 3);
    assert(archive_rar::rar_diagnostic(3) == "truncated_block");

    // detect_version, is_rar, find_entry, total_packed
    assert(archive_rar::detect_version(good) == 5 && archive_rar::is_rar(good));
    assert(archive_rar::detect_version(rar4_end) == 4 && !archive_rar::is_rar("bad"));
    var pk: i64 = 0;
    var upk: i64 = 0;
    assert(archive_rar::find_entry(good, "a", 10, pk, upk) == 0 && pk == 2 && upk == 10);
    assert(archive_rar::find_entry(good, "z", 10, pk, upk) == 4);
    assert(archive_rar::rar_diagnostic(4) == "entry_not_found");
    var tp: i64 = 0;
    assert(archive_rar::total_packed(good, 10, tp) == 0 && tp == 2);
    print("E2E OK");
}
