namespace archive_rar_core;

import std;

inline fn detect_rar_ver(buf: const u8[:]) -> i64 {
    if buf.len >= 8
        && buf[0] == 0x52 && buf[1] == 0x61 && buf[2] == 0x72 && buf[3] == 0x21
        && buf[4] == 0x1a && buf[5] == 0x07 && buf[6] == 0x01 && buf[7] == 0x00 {
        return 5;
    }
    if buf.len >= 7
        && buf[0] == 0x52 && buf[1] == 0x61 && buf[2] == 0x72 && buf[3] == 0x21
        && buf[4] == 0x1a && buf[5] == 0x07 && buf[6] == 0x00 {
        return 4;
    }
    return 0;
}
