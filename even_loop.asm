section .data
    pesan_tick db "TICK! (Event Terjadi)", 10  ; 10 = Newline
    panjang_tick equ $ - pesan_tick

section .text
global main

main:
    ; ----------------------------------------------------
    ; INISIALISASI
    ; RBX kita pakai sebagai "Counter Waktu"
    ; ----------------------------------------------------
    xor rbx, rbx        ; RBX = 0

game_loop:
    ; ----------------------------------------------------
    ; 1. MAIN LOOP (Kerja Rutin CPU)
    ; Di sini CPU melakukan tugas biasa (simulasi render game/nunggu user)
    ; ----------------------------------------------------
    inc rbx             ; RBX + 1

    ; ----------------------------------------------------
    ; 2. EVENT DETECTION (Polling)
    ; "Apakah timer sudah sampai batas?"
    ; Kita set batas di 500.000.000 supaya delay-nya terasa manusiawi
    ; ----------------------------------------------------
    cmp rbx, 500000000  
    je handler_timer    ; JIKA SAMA (Event!), Lompat ke Handler

    ; ----------------------------------------------------
    ; 3. LOOPING
    ; Kalau belum ada event, ulang terus.
    ; ----------------------------------------------------
    jmp game_loop


; ========================================================
; EVENT HANDLER AREA (SOP Penanganan)
; ========================================================
handler_timer:
    ; --- SIMULASI INTERRUPT ---
    ; Di hardware asli, CPU otomatis menyimpan state (PUSH ALL).
    ; Di sini, kita lakukan manual kalau perlu (tapi karena simpel, skip aja).
    
    ; 1. Lakukan Aksi (Cetak "TICK!")
    mov rax, 1          ; Syscall Write
    mov rdi, 1          ; Ke Layar (Stdout)
    mov rsi, pesan_tick ; Alamat pesan
    mov rdx, panjang_tick
    push rbx            ; (Safety) Simpan RBX dulu karena syscall bisa merusaknya
    syscall
    pop rbx             ; (Restore) Balikin RBX
    
    ; 2. Reset Kondisi Event (Reset Timer)
    xor rbx, rbx        ; Kembalikan counter jadi 0

    ; 3. Return (Balik ke Main Loop)
    jmp game_loop       ; Di hardware asli, ini pakai 'IRET'
