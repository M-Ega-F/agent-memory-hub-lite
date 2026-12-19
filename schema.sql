-- Run in a NEW dedicated Supabase project SQL Editor.
create schema if not exists extensions;
create extension if not exists vector with schema extensions;
create schema if not exists memory_hub;
revoke all on schema memory_hub from public, anon, authenticated;
create table if not exists memory_hub.memories (
 id uuid primary key default gen_random_uuid(),
 project text not null,
 kind text not null check (kind in ('global','project','decision','error','progress','task','session')),
 key text not null,
 content text not null,
 agent text not null,
 embedding extensions.vector(1536),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 unique(project,kind,key)
);
create table if not exists memory_hub.history (
 id bigint generated always as identity primary key,
 memory_id uuid not null, snapshot jsonb not null,
 recorded_at timestamptz not null default now()
);
create or replace function memory_hub.archive_memory() returns trigger
language plpgsql set search_path = '' as $$
begin
 insert into memory_hub.history(memory_id,snapshot) values (old.id,to_jsonb(old) - 'embedding');
 if TG_OP = 'DELETE' then return old; end if;
 return new;
end $$;
drop trigger if exists archive_memory on memory_hub.memories;
create trigger archive_memory before update or delete on memory_hub.memories
for each row execute function memory_hub.archive_memory();
alter table memory_hub.memories enable row level security;
alter table memory_hub.history enable row level security;
revoke all on all tables in schema memory_hub from public, anon, authenticated;
revoke all on all sequences in schema memory_hub from public, anon, authenticated;
revoke all on all functions in schema memory_hub from public, anon, authenticated;
-- Connect using the project's database owner connection string, not an API key.
