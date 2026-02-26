section .data
    ; --- 1. MEMBUAT ARRAY DI RAM ---
    ; 'dd' berarti Define Double-word (4 byte / 32-bit Integer).
    ; Ini akan menaruh angka 10, 20, 30 secara berurutan berdempetan di RAM.
    nilai dd 10, 20, 30

section .text
    global main

main:
    ; --- 2. PERSIAPAN POINTER ---
    mov rbx, nilai      ; RBX = Alamat Dasar array (Misal: 0x600000)
    mov rcx, 99          ; RCX = Index yang kita mau (Index 1)

    ; --- 3. THE MAGIC: PENGAMBILAN DATA (Memory Access) ---
    ; Rumus: Ambil data di alamat (RBX + (RCX * 4))
    
    mov eax, [rbx + rcx*4]  
    
    ; Penjelasan RAW Baris di atas:
    ; 1. CPU hitung: RCX (1) * 4 = 4.
    ; 2. CPU hitung: RBX (0x600000) + 4 = 0x600004.
    ; 3. CPU pergi ke alamat 0x600004.
    ; 4. Baca 4 byte dari sana (isinya angka 20).
    ; 5. Taruh angka 20 ke register EAX.

    ; --- 4. SELESAI ---
    ; Kita kembalikan EAX (20) ke OS
    mov rdi, rax        ; Pindahkan hasil (20) ke RDI (Argumen untuk sys_exit)
    mov rax, 60         ; Syscall: Exit
    syscall
