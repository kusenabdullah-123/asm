section .text
global main         ; Wajib ada! Ini plang pintu masuk untuk GCC/Linux

; ---------------------------------------------------------
; Fungsi: hitung_lokal
; Penjelasan: Membuat 3 variabel lokal di Stack, lalu menjumlahkannya.
; ---------------------------------------------------------
hitung_lokal:
    ; --- PROLOGUE (Bangun Tenda) ---
    push rbp
    mov rbp, rsp

    ; --- GALI RUANG BAWAH TANAH (Alokasi Lokal) ---
    sub rsp, 24                 ; 3 variabel x 8 byte = 24 byte

    ; --- ISI VARIABEL (qword = 64-bit / 8 byte) ---
    mov qword [rbp - 8],  10    ; let a = 10;
    mov qword [rbp - 16], 20    ; let b = 20;
    mov qword [rbp - 24], 0     ; let hasil = 0;

    ; --- MATEMATIKA ---
    mov rax, [rbp - 8]          ; Bawa 10 ke tangan kanan (RAX)
    add rax, [rbp - 16]         ; Tambah 20 ke tangan kanan (RAX = 30)
    mov [rbp - 24], rax         ; Simpan 30 ke variabel 'hasil' di RAM

    ; --- RETURN VALUE ---
    mov rax, [rbp - 24]         ; Taruh hasil akhir (30) ke RAX untuk dibawa pulang

    ; --- EPILOGUE (Hancurkan Ruang Bawah Tanah) ---
    mov rsp, rbp                ; Timbun kembali galian 24 byte (Variabel Mati!)
    pop rbp
    ret

; ---------------------------------------------------------
; Fungsi: main (Pintu Masuk Utama)
; ---------------------------------------------------------
main:
    ; Prologue standar main
    push rbp
    mov rbp, rsp

    ; --- PANGGIL FUNGSI LOKAL ---
    call hitung_lokal           ; Hasilnya (30) akan otomatis ada di RAX

    ; --- EXIT PROGRAM ---
    mov rdi, rax                ; Pindahkan hasil (30) dari RAX ke RDI (sebagai Exit Code)
    mov rax, 60                 ; Syscall 60 = sys_exit
    syscall                     ; "Kernel, matikan saya dan laporkan angka 30!"
