printf 'SECTIONS { .tbl : { table_start = .; KEEP(*(.tbl)) table_end = .; } } INSERT AFTER .data; PROVIDE(alias_of = from_script);\n' > x.ld; $CC $F a.c -Wl,-T,x.ld -o prog -fuse-ld=bfd
