section .text
global main

main:
    ; --- 1. MALLOC RAW (sys_mmap) ---
    ; Kita mengisi 6 register sebagai "Formulir Pendaftaran" ke Kernel
    
    mov rax, 9          ; Nomor Layanan: 9 (sys_mmap)
    mov rdi, 0          ; Alamat: 0 (Biar Kernel yang cari tanah kosong otomatis)
    mov rsi, 4096       ; Ukuran: 4096 byte (1 Page Memory, ukuran standar Linux)
    mov rdx, 3          ; Hak Akses: 3 (1 untuk Baca + 2 untuk Tulis)
    mov r10, 34         ; Tipe: 34 (Memory Pribadi & Tidak nyambung ke File / Anonymous)
    mov r8, -1          ; File Descriptor: -1 (Karena kita minta RAM, bukan baca file)
    mov r9, 0           ; Offset: 0

    syscall             ; "Tolong eksekusi, Kernel!"
    
    ; KERNEL MEMBALAS:
    ; Register RAX sekarang berisi POINTER (Alamat) ke tanah Heap tersebut!
    ; Misal: RAX sekarang bernilai 0x7f9a10002000
    
    ; Kita simpan pointer ini ke register RBX agar tidak hilang
    mov rbx, rax

    ; --- 2. GUNAKAN TANAHNYA (Tulis Data) ---
    ; Kita pergi ke alamat yang ada di RBX, lalu taruh angka 99 di sana
    mov byte [rbx], 99

    ; --- 3. BACA DATANYA ---
    ; Kita ambil angka 99 itu dari RAM, taruh di register R12 (sebagai simpanan aman)
    xor r12, r12            ; Bersihkan dulu R12 jadi 0
    mov r12b, byte [rbx]    ; Ambil 1 byte dari memori [RBX], masukkan ke r12b (bagian terkecil R12)

    ; --- 4. FREE RAW (sys_munmap) ---
    ; SEBELUM PULANG, KITA WAJIB KEMBALIKAN TANAH INI!
    
    mov rax, 11         ; Nomor Layanan: 11 (sys_munmap)
    mov rdi, rbx        ; Argumen 1: Alamat tanah yang mau dikembalikan (dari RBX)
    mov rsi, 4096       ; Argumen 2: Ukuran yang disewa tadi (4096)
    
    syscall             ; "Ini kuncinya, Kernel. Terima kasih!"

    ; --- 5. EXIT ---
    mov rdi, r12        ; Pindahkan angka 99 (dari R12) ke RDI sebagai Exit Code
    mov rax, 60         ; Syscall 60: sys_exit
    syscall
