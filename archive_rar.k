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
    if rc == 4 { return "entry_not_found"; }
    return "truncated_block";
}

inline fn detect_version(buf: const u8[:]) -> i64 {
    return archive_rar_core::detect_rar_ver(buf);
}

inline fn is_rar(buf: const u8[:]) -> bool {
    return archive_rar_core::detect_rar_ver(buf) != 0;
}

inline fn list_entries(buf: const u8[:], max_ratio: i64, out: RarListing&) -> i64 {
    out.version = 0;
    out.entry_count = 0;
    out.total_unpacked = 0;
    let ver = archive_rar_core::detect_rar_ver(buf);
    if ver == 0 {
        return 1;
    }
    var p:         i64 = if ver == 5 { 8 } else { 7 };
    var entries:   i64 = 0;
    var total_unp: i64 = 0;
    let blen = buf.len;
    while p < blen {
        if p + 5 > blen {
            return 3;
        }
        let btype = buf[p];
        if btype == 0x7b {
            break;
        }
        if btype != 0x74 {
            return 3;
        }
        let packed = buf[p + 1] as i64;
        let unpacked = buf[p + 2] | ((buf[p + 3] as i64) << 8);
        let nlen = buf[p + 4] as i64;
        if packed == 0 || p + 5 + nlen + packed > blen {
            return 3;
        }
        if unpacked > packed * max_ratio {
            return 2;
        }
        entries += 1;
        total_unp += unpacked;
        p += 5 + nlen + packed;
    }
    out.version = ver;
    out.entry_count = entries;
    out.total_unpacked = total_unp;
    return 0;
}

inline fn find_entry(buf: const u8[:], target_name: const u8[:], max_ratio: i64, out_packed: i64&, out_unpacked: i64&) -> i64 {
    out_packed = 0;
    out_unpacked = 0;
    let ver = archive_rar_core::detect_rar_ver(buf);
    if ver == 0 {
        return 1;
    }
    var p: i64 = if ver == 5 { 8 } else { 7 };
    let blen = buf.len;
    while p < blen {
        if p + 5 > blen {
            return 3;
        }
        let btype = buf[p];
        if btype == 0x7b {
            break;
        }
        if btype != 0x74 {
            return 3;
        }
        let packed = buf[p + 1] as i64;
        let unpacked = buf[p + 2] | ((buf[p + 3] as i64) << 8);
        let nlen = buf[p + 4] as i64;
        if packed == 0 || p + 5 + nlen + packed > blen {
            return 3;
        }
        if unpacked > packed * max_ratio {
            return 2;
        }
        if buf[p + 5..p + 5 + nlen] == target_name {
            out_packed = packed;
            out_unpacked = unpacked;
            return 0;
        }
        p += 5 + nlen + packed;
    }
    return 4;
}

inline fn total_packed(buf: const u8[:], max_ratio: i64, out_packed: i64&) -> i64 {
    out_packed = 0;
    let ver = archive_rar_core::detect_rar_ver(buf);
    if ver == 0 {
        return 1;
    }
    var p: i64 = if ver == 5 { 8 } else { 7 };
    var sum: i64 = 0;
    let blen = buf.len;
    while p < blen {
        if p + 5 > blen {
            return 3;
        }
        let btype = buf[p];
        if btype == 0x7b {
            break;
        }
        if btype != 0x74 {
            return 3;
        }
        let packed = buf[p + 1] as i64;
        let unpacked = buf[p + 2] | ((buf[p + 3] as i64) << 8);
        let nlen = buf[p + 4] as i64;
        if packed == 0 || p + 5 + nlen + packed > blen {
            return 3;
        }
        if unpacked > packed * max_ratio {
            return 2;
        }
        sum += packed;
        p += 5 + nlen + packed;
    }
    out_packed = sum;
    return 0;
}
