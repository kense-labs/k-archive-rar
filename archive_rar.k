namespace archive_rar;

import std;
import .internal.archive_rar_core;

struct RarListing {
    version:        i64 = 0,
    entry_count:    i64 = 0,
    total_unpacked: i64 = 0,
}

inline fn rar_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_rar_signature"; }
    if rc == 2 { return "compression_ratio_exceeded"; }
    return "truncated_block";
}

inline fn list_entries(buf: const u8[:], max_ratio: i64, out: RarListing&) -> i64 {
    out = RarListing { .. };
    let ver = archive_rar_core::detect_rar_ver(buf);
    if ver == 0 {
        return 1;
    }
    var p:         i64 = if ver == 5 { 8 } else { 7 };
    var entries:   i64 = 0;
    var total_unp: i64 = 0;
    // Simplified read-only entry headers: [type=0x74, packed_u8, unpacked_u16_le, name_len_u8, name..., payload...]
    while p < buf.len {
        if p + 5 > buf.len {
            return 3;
        }
        let btype = buf[p];
        if btype == 0x7b {
            break; // End of archive marker
        }
        if btype != 0x74 {
            return 3;
        }
        let packed = buf[p + 1] as i64;
        let unpacked = (buf[p + 2]) | ((buf[p + 3] as i64) << 8);
        let nlen = buf[p + 4] as i64;
        if packed == 0 || p + 5 + nlen + packed > buf.len {
            return 3;
        }
        if unpacked > packed * max_ratio {
            return 2;
        }
        entries += 1;
        total_unp += unpacked;
        p += 5 + nlen + packed;
    }
    out = RarListing { version: ver, entry_count: entries, total_unpacked: total_unp };
    return 0;
}
