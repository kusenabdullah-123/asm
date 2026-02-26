default rel
section .data
    ; --- DATA STATIS ---
    msg_start   db "Server menyala di Port 9001...", 10
    len_start   equ $ - msg_start
    
    msg_recv    db "--- PESAN MASUK DARI HEAP ---", 10
    len_recv    equ $ - msg_recv

    msg_ok      db "HTTP/1.1 200 OK", 13, 10
                db "Content-Length: 2", 13, 10
                db 13, 10
                db "OK"
    len_ok      equ $ - msg_ok

    ; --- STRUKTUR SOCKADDR_IN ---
    struk_alamat:
        dw 2        ; AF_INET
        dw 0x2923   ; Port 9001 (Big Endian)
        dd 0        ; INADDR_ANY
        dq 0        ; Padding

section .bss
    server_socket resq 1
    base_heap     resq 1  ; Tempat nyimpen alamat awal Heap

section .text
global main

main:
    ; ==========================================================
    ; 1. INISIALISASI HEAP AWAL
    ; Kita tanya dulu ke Kernel: "Ujung memori saya dimana?"
    ; ==========================================================
    mov rax, 12         ; Syscall BRK
    xor rdi, rdi        ; Argumen 0 = Cuma tanya posisi
    syscall
    mov [base_heap], rax ; Simpan titik awal Heap (Base Pointer)

    ; Cetak pesan start
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_start
    mov rdx, len_start
    syscall

    ; ==========================================================
    ; 2. SETUP SOCKET (Socket -> Bind -> Listen)
    ; ==========================================================
    ; A. SOCKET
    mov rax, 41
    mov rdi, 2
    mov rsi, 1
    mov rdx, 0
    syscall
    mov [server_socket], rax ; Simpan Socket ID di memori

    ; B. BIND
    mov rax, 49
    mov rdi, [server_socket]
    mov rsi, struk_alamat
    mov rdx, 16
    syscall

    ; C. LISTEN
    mov rax, 50
    mov rdi, [server_socket]
    mov rsi, 10
    syscall

; ==============================================================
; 3. THE INFINITE LOOP (SERVER LOOP)
; Di sinilah server "Hidup" selamanya
; ==============================================================
accept_loop:
    
    ; A. ACCEPT (Blocking Wait)
    ; Server tidur disini sampai ada 'curl' masuk
    mov rax, 43         
    mov rdi, [server_socket]
    mov rsi, 0
    mov rdx, 0
    syscall
    
    ; Cek error (kalau di-interrupt signal)
    cmp rax, 0
    jl accept_loop      ; Kalau error, coba lagi (robustness)

    mov r12, rax        ; R12 = Client Socket (File Handle)

    ; ==========================================================
    ; 4. HEAP ALLOCATION (MALLOC MANUAL)
    ; Kita minta lahan 4096 Byte (4KB) untuk nampung pesan
    ; ==========================================================
    
    ; Ambil posisi heap awal yang aman
    mov rdi, [base_heap] 
    add rdi, 4096       ; Kita mau geser batas 4KB ke atas
    
    mov rax, 12         ; Syscall BRK (Extend Memory)
    syscall
    
    ; RAX sekarang adalah ujung baru.
    ; Tapi kita butuh pointer ke AWAL lahan tadi.
    mov r13, [base_heap] ; R13 sekarang adalah POINTER BUFFER HEAP KITA

    ; ==========================================================
    ; 5. READ (Baca dari Client -> Masukkan ke Heap)
    ; ==========================================================
    mov rax, 0          ; Syscall Read
    mov rdi, r12        ; Dari Client
    mov rsi, r13        ; Ke alamat HEAP (R13)
    mov rdx, 4096       ; Maksimal 4KB
    syscall

    mov r14, rax        ; R14 = Jumlah byte yang terbaca

    ; ==========================================================
    ; 6. PRINT KE CONSOLE (Bukti Data ada di Heap)
    ; ==========================================================
    
    ; Header "Pesan Masuk"
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_recv
    mov rdx, len_recv
    syscall

    ; Isi Pesan (Dari Heap)
    mov rax, 1
    mov rdi, 1          ; Ke Layar Server (Stdout)
    mov rsi, r13        ; Ambil data dari HEAP
    mov rdx, r14        ; Sejumlah byte yang terbaca
    syscall

    ; Cetak Newline biar rapi
    mov rax, 1
    mov rdi, 1
    push 10             ; Push karakter newline ke stack sementara
    mov rsi, rsp        ; Print dari stack
    mov rdx, 1
    syscall
    pop rax             ; Bersihkan stack

    ; ==========================================================
    ; 7. RESPON KE CLIENT (Biar curl gak bengong)
    ; ==========================================================
    mov rax, 1
    mov rdi, r12        ; Ke Client
    mov rsi, msg_ok
    mov rdx, len_ok
    syscall

    ; ==========================================================
    ; 8. CLEANUP (CLOSE & FREE)
    ; ==========================================================
    
    ; Close Client Socket
    mov rax, 3
    mov rdi, r12
    syscall

    ; HEAP FREE (Penting!)
    ; Kita kembalikan posisi BRK ke posisi awal (Reset Memory)
    ; Supaya RAM server tidak bocor (Memory Leak)
    mov rax, 12
    mov rdi, [base_heap] ; Balikin batas ke titik nol
    syscall

    ; ==========================================================
    ; 9. LOOPING
    ; ==========================================================
    jmp accept_loop     ; Balik ke atas, tunggu korban berikutnya!
