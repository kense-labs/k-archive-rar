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
    print("E2E OK");
}
