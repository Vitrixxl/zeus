$CC $F -ffreestanding -nostdlib -static -fno-stack-protector s.c -o prog1
sed 's/_start/begin/' s.c > t.c; $CC $F -ffreestanding -nostartfiles -nostdlib -static -fno-stack-protector t.c -Wl,-e,begin -o prog2
printf 'ENTRY(begin)\nSECTIONS { . = 0x400000 + SIZEOF_HEADERS; .text : { *(.text .text.*) } .rodata : { *(.rodata .rodata.*) } . = ALIGN(4096); .data : { *(.data .data.*) } .bss : { *(.bss .bss.*) } }\n' > k.ld
$CC $F -ffreestanding -nostdlib -static -fno-pic -fno-pie -fno-stack-protector t.c -Wl,-T,k.ld -o prog3 -fuse-ld=bfd
