-- =====================================================================
-- Ujian CPMK 04 Pemrograman Mobile - Paket 2: Koleksi & Watchlist Film
-- File  : supabase/seed.sql
-- Syarat: schema.sql sudah dijalankan, dan akun sudah didaftarkan lewat
--         halaman Register aplikasi (atau Authentication > Add user).
-- Cara  : ganti email di bagian "KONFIGURASI" dengan email akun kalian,
--         lalu jalankan di SQL Editor.
--
-- Akun A mendapat 12 data contoh (minimal 10 sesuai ketentuan).
-- Akun B (opsional) mendapat 3 data contoh untuk demo bukti RLS:
-- login sebagai A tidak akan melihat data B, dan sebaliknya.
-- =====================================================================

do $$
declare
  -- ------------------------- KONFIGURASI -------------------------
  email_a text := 'akun.a@example.com';   -- ganti dengan email akun A
  email_b text := 'akun.b@example.com';   -- ganti dengan email akun B (opsional)
  -- ---------------------------------------------------------------
  uid_a uuid;
  uid_b uuid;
begin
  select id into uid_a from auth.users where email = email_a;
  select id into uid_b from auth.users where email = email_b;

  if uid_a is null then
    raise exception 'Akun % belum terdaftar. Register dulu lewat aplikasi, lalu jalankan ulang seed.sql.', email_a;
  end if;

  -- 12 film untuk akun A.
  -- Aturan: sudah_ditonton = false -> rating null; true -> rating 1-5.
  insert into public.film (user_id, judul, genre, tahun, rating, sudah_ditonton, poster_url)
  values
    (uid_a, 'Spirited Away',               'Animasi',    2001, 5,    true,  null),
    (uid_a, 'Laskar Pelangi',              'Drama',      2008, 5,    true,  null),
    (uid_a, 'Pengabdi Setan',              'Horor',      2017, 4,    true,  null),
    (uid_a, 'Inception',                   'Aksi',       2010, 5,    true,  null),
    (uid_a, 'Cek Toko Sebelah',            'Komedi',     2016, 4,    true,  null),
    (uid_a, 'My Octopus Teacher',          'Dokumenter', 2020, 3,    true,  null),
    (uid_a, 'The Raid',                    'Aksi',       2011, null, false, null),
    (uid_a, 'Your Name',                   'Animasi',    2016, null, false, null),
    (uid_a, 'Agak Laen',                   'Komedi',     2024, null, false, null),
    (uid_a, 'Parasite',                    'Drama',      2019, null, false, null),
    (uid_a, 'Siksa Kubur',                 'Horor',      2024, null, false, null),
    (uid_a, 'Our Planet',                  'Dokumenter', 2019, null, false, null)
  on conflict (user_id, judul) do nothing;

  -- 3 film untuk akun B (hanya bila akun B sudah terdaftar).
  if uid_b is not null then
    insert into public.film (user_id, judul, genre, tahun, rating, sudah_ditonton, poster_url)
    values
      (uid_b, 'Interstellar',              'Aksi',       2014, 5,    true,  null),
      (uid_b, 'Kucumbu Tubuh Indahku',     'Drama',      2018, null, false, null),
      (uid_b, 'Coco',                      'Animasi',    2017, 4,    true,  null)
    on conflict (user_id, judul) do nothing;
  else
    raise notice 'Akun % belum terdaftar, data akun B dilewati.', email_b;
  end if;
end $$;
