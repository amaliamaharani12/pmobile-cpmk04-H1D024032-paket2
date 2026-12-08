-- =====================================================================
-- Ujian CPMK 04 Pemrograman Mobile - Paket 2: Koleksi & Watchlist Film
-- File  : supabase/schema.sql
-- Cara  : Supabase Dashboard > SQL Editor > New query > tempel > Run
-- Isi   : tabel film + constraint, RLS + policy, bucket Storage "posters"
--         + storage policy (folder per user_id).
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Tabel film
-- ---------------------------------------------------------------------
create table if not exists public.film (
  id              bigint generated always as identity primary key,
  user_id         uuid        not null default auth.uid()
                              references auth.users on delete cascade,

  -- wajib; maksimal 100 karakter; unik per user (lihat constraint di bawah)
  judul           text        not null
                              check (char_length(btrim(judul)) between 1 and 100),

  -- dropdown: Aksi / Drama / Komedi / Horor / Animasi / Dokumenter
  genre           text        not null
                              check (genre in ('Aksi', 'Drama', 'Komedi',
                                               'Horor', 'Animasi', 'Dokumenter')),

  -- 1900 s.d. tahun sekarang + 1
  tahun           int2        not null
                              check (tahun >= 1900
                                     and tahun <= extract(year from current_date)::int + 1),

  -- 1-5 bintang, boleh null bila belum ditonton
  rating          int2        check (rating between 1 and 5),

  -- default false, Switch di form
  sudah_ditonton  boolean     not null default false,

  -- opsional, URL publik dari Supabase Storage (bucket posters)
  poster_url      text        check (poster_url is null or poster_url ~* '^https?://'),

  created_at      timestamptz not null default now(),

  -- Judul unik per user. Duplikat -> error 23505 -> "Film sudah ada di koleksi".
  constraint film_user_judul_unique unique (user_id, judul),

  -- F2: rating hanya boleh diisi bila sudah ditonton, dan wajib diisi bila
  -- sudah ditonton. Belum ditonton -> rating harus null.
  constraint film_rating_sesuai_status check (
    (sudah_ditonton and rating is not null)
    or (not sudah_ditonton and rating is null)
  )
);

comment on table public.film is 'Koleksi & watchlist film milik tiap user (Paket 2).';

-- Index untuk query daftar per user + tab + urutan terbaru.
create index if not exists film_user_status_created_idx
  on public.film (user_id, sudah_ditonton, created_at desc);

-- ---------------------------------------------------------------------
-- 2. Row Level Security tabel film
--    Aturan: user hanya bisa melihat dan mengubah datanya sendiri.
-- ---------------------------------------------------------------------
grant select, insert, update, delete on table public.film to authenticated;
grant usage, select on all sequences in schema public to authenticated;

alter table public.film enable row level security;

drop policy if exists "lihat film milik sendiri"  on public.film;
drop policy if exists "tambah film milik sendiri" on public.film;
drop policy if exists "ubah film milik sendiri"   on public.film;
drop policy if exists "hapus film milik sendiri"  on public.film;

create policy "lihat film milik sendiri" on public.film
  for select to authenticated
  using (auth.uid() = user_id);

create policy "tambah film milik sendiri" on public.film
  for insert to authenticated
  with check (auth.uid() = user_id);

create policy "ubah film milik sendiri" on public.film
  for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "hapus film milik sendiri" on public.film
  for delete to authenticated
  using (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- 3. Storage bucket "posters" (F1)
--    Bucket PUBLIC: file bisa ditampilkan lewat URL publik tanpa token,
--    tetapi upload/ubah/hapus tetap dibatasi storage policy di bawah.
--    Batas ukuran 2 MB, hanya gambar.
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('posters', 'posters', true, 2097152,
        array['image/jpeg', 'image/png', 'image/webp', 'image/gif'])
on conflict (id) do update
  set public             = excluded.public,
      file_size_limit    = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- ---------------------------------------------------------------------
-- 4. Storage policy: user hanya boleh mengelola file di foldernya sendiri.
--    Path file: posters/<user_id>/<nama_file>
--    storage.foldername(name) memecah path menjadi array folder,
--    elemen [1] adalah folder pertama = user_id pemilik.
-- ---------------------------------------------------------------------
drop policy if exists "poster lihat folder sendiri"  on storage.objects;
drop policy if exists "poster unggah folder sendiri" on storage.objects;
drop policy if exists "poster ubah folder sendiri"   on storage.objects;
drop policy if exists "poster hapus folder sendiri"  on storage.objects;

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
