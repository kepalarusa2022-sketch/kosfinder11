-- Memberikan hak akses tabel tingkat PostgreSQL agar role anon & authenticated
-- dapat mengakses tabel kos sesuai batasan RLS policy pada 001_init.sql.

grant usage on schema public to anon, authenticated;
grant select on table public.kos to anon, authenticated;
grant insert, update, delete on table public.kos to authenticated;
