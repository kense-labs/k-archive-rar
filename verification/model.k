import std;
import archive_rar from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for ver_i in 3 {
        for unp_i in 4 {
            for trunc in 2 {
                let unp = if unp_i == 0 { 4 } else if unp_i == 1 { 10 } else if unp_i == 2 { 20 } else { 40 };
                var buf: u8[>..] = [];
                buf.push(0x52); buf.push(0x61); buf.push(0x72); buf.push(0x21);
                buf.push(0x1a); buf.push(0x07);
                if ver_i == 0 {
                    buf.push(0x00); // RAR4
                } else if ver_i == 1 {
                    buf.push(0x01); buf.push(0x00); // RAR5
                } else {
                    buf.push(0x99); // invalid
                }
                buf.push(0x74);
                buf.push(2); // packed=2
                buf.push(unp as! u8);
                buf.push(0);
                buf.push(1);
                buf.push(97);
                buf.push(1);
                if trunc == 0 { buf.push(2); }
                let expected = ver_i < 2 && trunc == 0 && unp <= 2 * 10;
                var lst = archive_rar::RarListing { .. };
                let rc = archive_rar::list_entries(buf[..], 10, lst);
                let actual = rc == 0;
                let post = if expected {
                    lst.entry_count == 1 && lst.total_unpacked == unp
                } else {
                    lst.entry_count == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
    let good: u8[16] = [0x52, 0x61, 0x72, 0x21, 0x1a, 0x07, 0x01, 0x00, 0x74, 2, 10, 0, 1, 97, 1, 2];
    var pk: i64 = 0;
    var upk: i64 = 0;
    let frc = archive_rar::find_entry(good, "a", 10, pk, upk);
    var tp: i64 = 0;
    let trc = archive_rar::total_packed(good, 10, tp);
    let rt_ok = archive_rar::detect_version(good) == 5 && archive_rar::is_rar(good) &&
                frc == 0 && pk == 2 && upk == 10 && trc == 0 && tp == 2;
    law(idx, true, frc == 0 && trc == 0, rt_ok);
}
