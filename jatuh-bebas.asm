default rel                         ; alamat label dibuat relatif terhadap RIP

; --- makro: tulis(label, panjang) = syscall write(1, label, panjang) ---
%macro tulis 2
    mov  eax, 1                     ; RAX = 1 -> nomor syscall write
    mov  edi, 1                     ; RDI = 1 -> file descriptor stdout
    lea  rsi, [%1]                  ; RSI = alamat teks yang dicetak
    mov  edx, %2                    ; RDX = jumlah byte
    syscall                         ; panggil kernel (RCX dan R11 ikut rusak)
%endmacro

section .data
judul     db " KALKULATOR JATUH BEBAS (g = 9.8 m/s^2) ", 10
len_judul equ $ - judul             ; panjang judul dihitung otomatis
tanya     db "Masukkan waktu maksimum (detik, 1-99): "
len_tanya equ $ - tanya
s_t       db "t = "
len_s_t   equ $ - s_t
s_dtk     db " s | v = "
len_dtk   equ $ - s_dtk
s_ms      db " m/s | h = "
len_ms    equ $ - s_ms
s_m       db " m", 10
len_m     equ $ - s_m
s_titik   db "."
salah     db "Input salah! Harus angka 1 sampai 99.", 10
len_salah equ $ - salah

section .bss
buf_in    resb 16                   ; tempat teks yang diketik pengguna
buf_out   resb 24                   ; tempat teks angka hasil konversi

section .text
global _start

_start:
    tulis judul, len_judul          ; cetak judul program
    tulis tanya, len_tanya          ; cetak pertanyaan

    ; ---------- baca input dari keyboard ----------
    xor  eax, eax                   ; RAX = 0 -> syscall read
    xor  edi, edi                   ; RDI = 0 -> stdin
    lea  rsi, [buf_in]              ; RSI = tujuan simpan teks
    mov  edx, 16                    ; RDX = maksimal 16 byte
    syscall                         ; RAX = jumlah byte terbaca

    ; ---------- ubah teks "25" menjadi angka 25 ----------
    xor  r12d, r12d                 ; R12 = hasil angka (callee-saved), mulai 0
    lea  rsi, [buf_in]              ; RSI = penunjuk ke karakter pertama
.baca_digit:
    movzx eax, byte [rsi]           ; EAX = kode ASCII karakter saat ini
    sub  eax, '0'                   ; ubah ASCII jadi nilai 0..9 (selain digit jadi besar)
    cmp  eax, 9                     ; bandingkan dengan 9 (tanpa tanda)
    ja   .cek_rentang               ; kalau > 9, bukan digit -> selesai membaca
    imul r12d, r12d, 10             ; hasil = hasil * 10 (geser satu tempat desimal)
    add  r12d, eax                  ; hasil = hasil + digit
    inc  rsi                        ; maju ke karakter berikutnya
    jmp  .baca_digit                ; ulangi

.cek_rentang:
    cmp  r12d, 1                    ; apakah hasil < 1 ?
    jl   .input_salah               ; ya -> error
    cmp  r12d, 99                   ; apakah hasil > 99 ?
    jg   .input_salah               ; ya -> error

    ; ---------- loop t = 1 sampai t = R12 ----------
    mov  r13d, 1                    ; R13 = t, mulai dari 1 detik
.loop_t:
    cmp  r13d, r12d                 ; t > batas ?
    jg   .selesai                   ; ya -> keluar loop

    tulis s_t, len_s_t              ; cetak "t = "
    mov  rdi, r13                   ; argumen 1 (RDI) = t
    call cetak_angka                ; cetak t sebagai bilangan bulat

    tulis s_dtk, len_dtk            ; cetak " s | v = "
    imul rdi, r13, 98               ; RDI = 98 * t  (= v10)
    call cetak_desimal              ; cetak v10 sebagai "xx.x"

    tulis s_ms, len_ms              ; cetak " m/s | h = "
    mov  rax, r13                   ; RAX = t
    imul rax, r13                   ; RAX = t * t
    imul rdi, rax, 49               ; RDI = 49 * t^2  (= h10)
    call cetak_desimal              ; cetak h10 sebagai "xx.x"

    tulis s_m, len_m                ; cetak " m" + baris baru
    inc  r13                        ; t = t + 1
    jmp  .loop_t                    ; kembali ke awal loop

.input_salah:
    tulis salah, len_salah          ; cetak pesan error
    mov  edi, 1                     ; kode keluar = 1 (gagal)
    jmp  .keluar                    ; lompat ke exit

.selesai:
    xor  edi, edi                   ; kode keluar = 0 (sukses)
.keluar:
    mov  eax, 60                    ; RAX = 60 -> syscall exit
    syscall                         ; program berhenti

; cetak_angka(RDI = bilangan bulat tak bertanda)
cetak_angka:
    mov  rax, rdi                   ; RAX = angka yang dikonversi
    lea  r8, [buf_out + 24]         ; R8 = akhir buffer (isi dari belakang)
    mov  r9d, 10                    ; R9 = pembagi 10
    xor  r10d, r10d                 ; R10 = penghitung jumlah digit
.bagi:
    xor  edx, edx                   ; RDX = 0 (wajib sebelum div, bagian atas dividen)
    div  r9                         ; RAX = RAX / 10, RDX = sisa (0..9)
    add  dl, '0'                    ; ubah sisa jadi karakter ASCII
    dec  r8                         ; mundur satu byte di buffer
    mov  [r8], dl                   ; simpan digit
    inc  r10                        ; jumlah digit + 1
    test rax, rax                   ; apakah hasil bagi sudah 0 ?
    jnz  .bagi                      ; belum -> ambil digit berikutnya
    mov  eax, 1                     ; syscall write
    mov  edi, 1                     ; stdout
    mov  rsi, r8                    ; RSI = awal digit pertama
    mov  rdx, r10                   ; RDX = jumlah digit
    syscall                         ; cetak angka
    ret                             ; kembali ke pemanggil

; cetak_desimal(RDI = nilai dikali 10)
cetak_desimal:
    mov  rax, rdi                   ; RAX = nilai x10
    xor  edx, edx                   ; RDX = 0 sebelum div
    mov  ecx, 10                    ; RCX = pembagi 10
    div  rcx                        ; RAX = bagian bulat, RDX = 1 digit desimal
    push rdx                        ; simpan desimal ke stack (RSP turun 8)
    mov  rdi, rax                   ; argumen 1 = bagian bulat
    call cetak_angka                ; cetak bagian bulat
    tulis s_titik, 1                ; cetak tanda "."
    pop  rax                        ; ambil desimal kembali (RSP naik 8)
    add  al, '0'                    ; ubah jadi karakter ASCII
    mov  [buf_out], al              ; simpan 1 karakter di buffer
    mov  eax, 1                     ; syscall write
    mov  edi, 1                     ; stdout
    lea  rsi, [buf_out]             ; RSI = alamat karakter
    mov  edx, 1                     ; 1 byte
    syscall                         ; cetak digit desimal
    ret                             ; kembali ke pemanggil