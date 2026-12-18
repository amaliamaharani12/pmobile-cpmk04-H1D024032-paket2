# Kitty Watchlist - Koleksi & Watchlist Film

Aplikasi Flutter CRUD dengan backend Supabase (PostgreSQL, Auth, Row Level Security, dan Storage) menggunakan arsitektur MVC + GetX untuk Ujian CPMK 04 Pemrograman Mobile.

- **Nama**: Amalia Maharani
- **NIM**: H1D024032 (Nomor urut 32 -> Paket 2)
- **Paket**: Paket 2 - Koleksi & Watchlist Film
- **Repository**: `pmobile-cpmk04-H1D024032-paket2`
- **Link Video YouTube**: [Akan diisi setelah video direkam]

---

## Deskripsi Singkat Aplikasi

**Kitty Watchlist** adalah aplikasi pencatat koleksi dan watchlist film pribadi bertema pastel biru-ungu-pink dengan ikon kucing. Setiap pengguna dapat mendaftar dan login dengan email, lalu mengelola daftar film miliknya sendiri yang tersimpan aman di cloud (Supabase):

- Daftar film berbentuk **grid poster** dengan 2 tab: **Watchlist** (belum ditonton) dan **Sudah Ditonton**.
- Pencarian judul di server (`.ilike()`), pengurutan di server (`.order()` berdasarkan terbaru, judul, tahun, atau rating), pull-to-refresh (`RefreshIndicator`), dan pagination 10 data per halaman (`.range()`).
- Unggah poster film dari galeri ke Supabase Storage bucket `posters` (folder per `user_id`), otomatis menghapus poster lama saat poster diganti atau film dihapus.
- Validasi ganda (form Flutter dan CHECK/UNIQUE constraint PostgreSQL), penanganan error berbahasa Indonesia (termasuk error `23505` -> *"Film sudah ada di koleksi."*), serta konfirmasi hapus memakai `Get.dialog` dan notifikasi snackbar.

---

## Status Fitur (F1 - F3)

| Kode | Fitur Khusus Paket 2 | Status |
| :--- | :--- | :--- |
| F1 | Unggah poster dari galeri (`image_picker`) ke Supabase Storage bucket `posters` (folder per `user_id`, dengan storage policy); poster lama dihapus saat diganti atau film dihapus. | Selesai |
| F2 | Tab **Watchlist** (belum ditonton) dan **Sudah Ditonton**; rating bintang (1-5) hanya bisa diisi bila sudah ditonton. | Selesai |
| F3 | Urutkan berdasarkan `rating` / `tahun` / `judul` / `terbaru` (naik/turun) memakai `.order()` Supabase. | Selesai |

---

## Cara Setup Supabase

1. Buat project baru di [supabase.com](https://supabase.com) (paket Free).
2. Buka **SQL Editor > New query**, salin seluruh isi file [`supabase/schema.sql`](supabase/schema.sql), lalu klik **Run**. Skrip ini membuat:
   - Tabel `public.film` beserta constraint `CHECK` dan `UNIQUE (user_id, judul)`.
   - Row Level Security (`RLS`) dan 4 policy (`select`, `insert`, `update`, `delete`) berbasis `auth.uid() = user_id`.
   - Bucket Storage `posters` (public, limit 2 MB, hanya gambar) dan 4 storage policy per folder `user_id`.
3. Jalankan aplikasi terlebih dahulu atau daftarkan akun lewat halaman **Register** (atau melalui **Authentication > Users** di dashboard Supabase).
4. Buka [`supabase/seed.sql`](supabase/seed.sql), ubah variabel `email_a` (dan opsional `email_b` untuk demo RLS dua akun) sesuai email yang sudah didaftarkan, lalu jalankan di **SQL Editor** untuk mengisi minimal 12 data contoh.
5. Buka **Project Settings > API**, salin **Project URL** dan **anon public key**.
6. Salin file `.env.example` menjadi `.env` di root project, lalu isi:

```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

> Catatan: File `.env` tidak di-commit ke Git. Jangan pernah menaruh `service_role` key di dalam aplikasi atau repository.

---

## Cara Menjalankan Aplikasi

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

---

## Jawaban Pertanyaan Konsep (Paket 2)

### 1. Bagaimana storage policy membatasi user hanya bisa mengunggah ke foldernya sendiri? Tunjukkan SQL policy-mu.

Pada bucket `posters`, setiap file diunggah dengan struktur path `<user_id>/<timestamp>.<ext>` (contoh: `a1b2c3d4-.../1765350000000.jpg`). Supabase menyediakan fungsi `storage.foldername(name)` yang memecah path objek menjadi array nama folder, sehingga elemen pertama `(storage.foldername(name))[1]` berisi nama folder teratas (`user_id` pemilik).

Dengan membandingkan elemen pertama tersebut terhadap `auth.uid()::text` di klausa `WITH CHECK` (untuk `INSERT`/`UPDATE`) dan `USING` (untuk `SELECT`/`UPDATE`/`DELETE`), PostgreSQL menolak permintaan unggah atau hapus jika user mencoba menulis ke folder milik user lain.

SQL policy yang digunakan pada [`supabase/schema.sql`](supabase/schema.sql):

```sql
create policy "poster lihat folder sendiri" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'posters'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "poster unggah folder sendiri" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'posters'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "poster ubah folder sendiri" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'posters'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'posters'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "poster hapus folder sendiri" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'posters'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
```

### 2. Apa perbedaan bucket public dan private di Supabase Storage? Mana yang kamu pakai dan mengapa?

- **Bucket Public**: File dapat diakses langsung melalui URL publik (`/storage/v1/object/public/<bucket>/<path>`) tanpa perlu header otorisasi atau signed URL. Cocok digunakan langsung oleh widget `Image.network(posterUrl)`. Meski pembacaan URL publik terbuka, operasi tulis (`INSERT`, `UPDATE`, `DELETE`) dan listing tetap dijaga oleh storage policy pada tabel `storage.objects`.
- **Bucket Private**: File tidak bisa diakses lewat URL publik biasa. Setiap kali ingin menampilkan gambar, aplikasi harus meminta *signed URL* sementara (`createSignedUrl`) atau mengirim token JWT di header HTTP.

**Yang dipakai**: **Bucket Public (`posters`)**. Alasannya, poster film di aplikasi ini disimpan URL-nya di kolom `film.poster_url` dan ditampilkan langsung di grid menggunakan `Image.network` tanpa perlu memanggil `createSignedUrl` berulang kali untuk setiap kartu film. Keamanan unggah, ubah, dan hapus file tetap terkunci per `user_id` lewat storage policy.

### 3. Mengapa `Future` + `async`/`await` diperlukan saat memanggil Supabase? Apa yang terjadi pada UI bila tidak ada indikator loading?

Permintaan ke Supabase (query PostgreSQL, login Auth, atau unggah poster ke Storage) berjalan melalui jaringan internet sehingga memerlukan waktu tunggu dan bersifat asinkron. Dart menggunakan `Future` untuk merepresentasikan nilai yang baru tersedia di masa depan, serta `async`/`await` agar kode tetap terbaca sekuensial tanpa memblokir *main UI thread* (60/120 fps tetap berjalan lancar).

Jika pemanggilan tersebut tidak disertai indikator loading:
1. Pengguna tidak mendapat umpan balik visual bahwa aplikasi sedang memproses permintaan, sehingga aplikasi terasa macet atau tidak merespons.
2. Pengguna bisa mengetuk tombol simpan/hapus/daftar berkali-kali secara bersamaan, memicu permintaan ganda ke server (misalnya memunculkan error duplikat `23505` atau unggah poster berulang).
3. Saat halaman baru dibuka dan data belum datang, UI akan langsung menampilkan keadaan kosong (*empty state*) sesaat sebelum data tiba dan tiba-tiba berkedip muncul.

---

## Screenshot Aplikasi & Dashboard Supabase

### 1. Login
![Halaman Login](screenshots/01_login.jpeg)

### 2. Register
![Halaman Register](screenshots/02_register.jpeg)

### 3. Daftar Film - Tab Watchlist (Grid Poster)
![Grid Poster Watchlist](screenshots/03_watchlist_grid.jpeg)

### 4. Daftar Film - Tab Sudah Ditonton (Urut Judul & Rating)
![Grid Poster Sudah Ditonton](screenshots/04_sudah_ditonton.jpeg)

### 5. Form Tambah / Ubah Film
![Form Tambah Ubah Film](screenshots/05_form_film.jpeg)

### 6. Detail Film
![Halaman Detail Film](screenshots/06_detail_film.jpeg)

### 7. Supabase Table Editor (`public.film`)
![Table Editor Supabase](screenshots/07_supabase_table_editor.jpeg)

### 8. Supabase Policies (Row Level Security)
![Policies RLS Supabase](screenshots/08_supabase_policies.jpeg)
