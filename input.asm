section .bss
    ; Kita pesan lahan kosong di RAM sebesar 50 byte (muat 50 huruf)
    ; Ini untuk menampung ketikan dari keyboard.
    buffer resb 50

section .text
    global main

main:
    ; --- 1. MINTA KERNEL BACA KEYBOARD (sys_read) ---
    mov rax, 0          ; Layanan 0 = sys_read
    mov rdi, 0          ; File Descriptor 0 = STDIN (Keyboard)
    mov rsi, buffer     ; Alamat RAM Kosong (Tolong taruh hurufnya di sini, Bos)
    mov rdx, 50         ; Maksimal baca 50 huruf (Biar nggak jebol/Overflow)
    syscall

    ; --- 2. KERNEL BEKERJA ---
    ; Saat instruksi syscall di atas jalan, programmu akan PAUSE.
    ; Layar terminal akan berkedip menunggu kamu ngetik dan pencet ENTER.
    ; Setelah ENTER ditekan, Kernel mengisi 'buffer' dengan hurufmu,
    ; dan RAX akan berisi JUMLAH HURUF yang berhasil diketik.

    ; Pindahkan jumlah huruf asli dari RAX ke R8 (buat simpanan sementara)
    mov r8, rax

    ; --- 3. MINTA KERNEL CETAK KE LAYAR (sys_write) ---
    mov rax, 1          ; Layanan 1 = sys_write
    mov rdi, 1          ; File Descriptor 1 = STDOUT (Monitor)
    mov rsi, buffer     ; Alamat RAM yang mau dicetak (Sekarang sudah ada isinya)
    mov rdx, r8         ; Cetak sebanyak huruf yang tadi diketik (yang kita simpan di R8)
    syscall

    ; --- 4. EXIT ---
    mov rax, 60         ; Layanan 60 = sys_exit
    mov rdi, 0          ; Exit code 0
    syscall
