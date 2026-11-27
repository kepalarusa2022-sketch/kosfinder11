-- Migrasi awal KosFinder v1
-- Menjalankan skema tabel kos beserta Row Level Security (RLS)

create table if not exists public.kos (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  nama text not null check (char_length(trim(nama)) > 0),
  area text not null check (char_length(trim(area)) > 0),
  alamat text not null default '',
  harga_per_bulan integer not null check (harga_per_bulan >= 500000),
  jenis_kos text not null check (jenis_kos in ('Putra', 'Putri', 'Campur')),
  fasilitas text[] not null default '{}',
  kamar_tersedia integer not null default 1 check (kamar_tersedia >= 0),
  kontak text not null check (char_length(trim(kontak)) > 0),
  deskripsi text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Index untuk mempercepat pencarian area, filter harga, dan daftar milik pemilik
create index if not exists idx_kos_area on public.kos (area);
create index if not exists idx_kos_harga on public.kos (harga_per_bulan);
create index if not exists idx_kos_owner on public.kos (owner_id);

-- Aktifkan Row Level Security agar semua akses wajib melewati policy
alter table public.kos enable row level security;

-- 1. Semua orang (termasuk pencari tanpa login) boleh melihat daftar & detail kos
create policy "kos_select_public"
  on public.kos
  for select
  to public
  using (true);

-- 2. Hanya pengguna login yang boleh menambah kos atas nama owner_id miliknya sendiri
create policy "kos_insert_own"
  on public.kos
  for insert
  to authenticated
  with check (auth.uid() = owner_id);

-- 3. Hanya pemilik kos yang boleh mengubah kos miliknya sendiri
create policy "kos_update_own"
  on public.kos
  for update
  to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

-- 4. Hanya pemilik kos yang boleh menghapus kos miliknya sendiri
create policy "kos_delete_own"
  on public.kos
  for delete
  to authenticated
  using (auth.uid() = owner_id);
