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
  email_a text := 'amlmhrnndssy17@gmail.com';   -- ganti dengan email akun A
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
    (uid_a, 'Spirited Away',               'Animasi',    2001, 5,    true,  'https://m.media-amazon.com/images/M/MV5BNTEyNmEwOWUtYzkyOC00ZTQ4LTllZmUtMjk0Y2YwOGUzYjRiXkEyXkFqcGc@._V1_SX500.jpg'),
    (uid_a, 'Laskar Pelangi',              'Drama',      2008, 5,    true,  'https://m.media-amazon.com/images/M/MV5BODkxZDY2ZjMtYTVmMy00ZmZkLWIzZjEtMjk1NDU5OTQ2NDZiXkEyXkFqcGc@._V1_SX500.jpg'),
    (uid_a, 'Pengabdi Setan',              'Horor',      2017, 4,    true,  'https://m.media-amazon.com/images/M/MV5BZWQ5ZTcwNDEtYTQ1MS00MTlmLTlhYTUtNWU1YWFkMDMwMjAzXkEyXkFqcGc@._V1_SX500.jpg'),
    (uid_a, 'Inception',                   'Aksi',       2010, 5,    true,  'https://m.media-amazon.com/images/M/MV5BMjAxMzY3NjcxNF5BMl5BanBnXkFtZTcwNTI5OTM0Mw@@._V1_SX500.jpg'),
    (uid_a, 'Cek Toko Sebelah',            'Komedi',     2016, 4,    true,  'https://m.media-amazon.com/images/M/MV5BMGQ0ZmVlNDctYmVkYy00N2ViLWIyODgtNzAwNzI3ZGY0YjcyXkEyXkFqcGc@._V1_SX500.jpg'),
    (uid_a, 'My Octopus Teacher',          'Dokumenter', 2020, 3,    true,  'https://m.media-amazon.com/images/M/MV5BYWU5OGMxYjktMWY5Ny00NDJhLTgwMDktNjVmMTExZGIyODljXkEyXkFqcGc@._V1_SX500.jpg'),
    (uid_a, 'The Raid',                    'Aksi',       2011, null, false, 'https://m.media-amazon.com/images/M/MV5BOGUxM2Q0MzItZDRmYy00ZWY1LWFiNzctNmY3Njg2ODJjZWNmXkEyXkFqcGc@._V1_SX500.jpg'),
    (uid_a, 'Your Name',                   'Animasi',    2016, null, false, 'https://m.media-amazon.com/images/M/MV5BMjI1ODZkYTgtYTY3Yy00ZTJkLWFkOTgtZDUyYWM4MzQwNjk0XkEyXkFqcGc@._V1_SX500.jpg'),
    (uid_a, 'Agak Laen',                   'Komedi',     2024, null, false, 'https://m.media-amazon.com/images/M/MV5BODg5YzA5MmEtN2NkOC00M2JhLTgzZjktZjg1M2U3ZmEyN2IyXkEyXkFqcGc@._V1_SX500.jpg'),
    (uid_a, 'Parasite',                    'Drama',      2019, null, false, 'https://m.media-amazon.com/images/M/MV5BYjk1Y2U4MjQtY2ZiNS00OWQyLWI3MmYtZWUwNmRjYWRiNWNhXkEyXkFqcGc@._V1_SX500.jpg'),
    (uid_a, 'Siksa Kubur',                 'Horor',      2024, null, false, 'https://m.media-amazon.com/images/M/MV5BNzdkZmQ2MjUtOTdiMC00ODQ4LThlYmMtZDU3YjY1NDRlNTM3XkEyXkFqcGc@._V1_SX500.jpg'),
    (uid_a, 'Our Planet',                  'Dokumenter', 2019, null, false, 'https://m.media-amazon.com/images/M/MV5BZDE1NzlkNWMtNzFiMC00ZTgxLTgyMmItOTU5OGI2NWQ4MDMxXkEyXkFqcGc@._V1_SX500.jpg')
  on conflict (user_id, judul) do update
    set poster_url = excluded.poster_url
    where public.film.poster_url is null;

  -- 3 film untuk akun B (hanya bila akun B sudah terdaftar).
  if uid_b is not null then
    insert into public.film (user_id, judul, genre, tahun, rating, sudah_ditonton, poster_url)
    values
      (uid_b, 'Interstellar',          'Aksi',    2014, 5,    true,  'https://m.media-amazon.com/images/M/MV5BYzdjMDAxZGItMjI2My00ODA1LTlkNzItOWFjMDU5ZDJlYWY3XkEyXkFqcGc@._V1_SX500.jpg'),
      (uid_b, 'Kucumbu Tubuh Indahku', 'Drama',   2018, null, false, 'https://m.media-amazon.com/images/M/MV5BYzUyZmY5N2MtYjY3Zi00ZTcxLTllZGYtNDQ5Nzk5MTNhM2I2XkEyXkFqcGc@._V1_SX500.jpg'),
      (uid_b, 'Coco',                  'Animasi', 2017, 4,    true,  'https://m.media-amazon.com/images/M/MV5BMDIyM2E2NTAtMzlhNy00ZGUxLWI1NjgtZDY5MzhiMDc5NGU3XkEyXkFqcGc@._V1_SX500.jpg')
    on conflict (user_id, judul) do update
      set poster_url = excluded.poster_url
      where public.film.poster_url is null;
  else
    raise notice 'Akun % belum terdaftar, data akun B dilewati.', email_b;
  end if;
end $$;
