section .data
    ; --- 1. INSTANSIASI OBJECT (STRUCT) ---
    ; Kita buat kaplingan tanah bernama 'alucard'.
    ; dd = Define Double-word (4 byte / 32-bit Integer).
    
    alucard: 
        dd 100      ; [Offset + 0] Atribut: HP (Isi awal 100)
        dd 50       ; [Offset + 4] Atribut: Damage (Isi awal 50)

section .text
    global main

; ---------------------------------------------------------
; METHOD: Hero::take_damage
; Menerima 2 argumen:
;   RDI = Pointer "this" (Alamat memori object Hero)
;   RSI = Jumlah damage (amount)
; ---------------------------------------------------------
hero_take_damage:
    ; Prologue standar (opsional untuk fungsi sependek ini, tapi kita biasakan)
    push rbp
    mov rbp, rsp

    ; --- LOGIKA: this->hp = this->hp - amount ---
    
    ; 1. Ambil HP sekarang. 
    ; Karena HP ada di bagian paling depan Object (Offset +0), 
    ; kita cukup baca langsung dari alamat 'this' (RDI).
    ; Kita pakai EAX (32-bit) karena HP ukurannya 4 byte (dd).
    mov eax, [rdi]          ; eax = this->hp (100)

    ; 2. Kurangi dengan damage
    ; ESI adalah versi 32-bit dari RSI.
    sub eax, esi            ; eax = 100 - 15 = 85

    ; 3. Simpan kembali ke dalam Object (Update atribut)
    mov [rdi], eax          ; this->hp = 85

    ; Epilogue
    pop rbp
    ret

; ---------------------------------------------------------
; FUNGSI UTAMA
; ---------------------------------------------------------
main:
    ; --- PERSIAPAN MEMANGGIL METHOD ---
    
    ; Sembunyikan argumen "this" di register RDI.
    ; Inilah alasan kenapa method tahu object mana yang diubah!
    mov rdi, alucard        ; Argumen 1 (this) = Alamat memori 'alucard'
    
    ; Masukkan argumen aslinya
    mov rsi, 15             ; Argumen 2 (amount) = 15
    
    ; Panggil Method!
    call hero_take_damage

    ; --- EXIT PROGRAM ---
    ; Kita ambil sisa HP dari object untuk dijadikan Exit Code
    mov edi, [alucard]      ; Ambil data 4-byte di alamat alucard (HP yang sudah update)
    mov eax, 60             ; Syscall sys_exit
    syscall
