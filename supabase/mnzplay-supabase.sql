-- =====================================================================
-- MnzPlay: tabelas de conta, amigos e chat no Supabase
-- Como usar: Supabase > SQL Editor > New query > cole tudo > Run.
-- Pode rodar mais de uma vez sem problema.
-- =====================================================================

-- 1) PERFIS: privado, cada um só lê e grava o próprio
create table if not exists public.perfis (
  user_id uuid primary key references auth.users(id) on delete cascade,
  favoritos jsonb not null default '[]'::jsonb,
  recentes jsonb not null default '[]'::jsonb,
  atualizado_em timestamptz not null default now()
);
alter table public.perfis add column if not exists amigos jsonb not null default '[]'::jsonb;
alter table public.perfis enable row level security;

drop policy if exists "perfil_proprio" on public.perfis;
create policy "perfil_proprio" on public.perfis
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 2) PRESENCA: o que os amigos veem (tag, nome, foto, jogo atual, status)
create table if not exists public.presenca (
  user_id uuid primary key references auth.users(id) on delete cascade,
  tag text not null unique check (tag ~ '^[a-z0-9_.-]{2,24}$'),
  nome text not null default '' check (char_length(nome) <= 40),
  avatar_url text check (avatar_url is null or char_length(avatar_url) <= 200000),
  jogo_atual text check (jogo_atual is null or char_length(jogo_atual) <= 120),
  status text not null default 'online' check (status in ('online', 'away', 'offline')),
  visto_em timestamptz not null default now()
);
alter table public.presenca enable row level security;

drop policy if exists "presenca_ler" on public.presenca;
create policy "presenca_ler" on public.presenca
  for select to authenticated using (true);

drop policy if exists "presenca_criar" on public.presenca;
create policy "presenca_criar" on public.presenca
  for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "presenca_editar" on public.presenca;
create policy "presenca_editar" on public.presenca
  for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 3) CHAT_MENSAGENS: só quem mandou e quem recebeu conseguem ler
create table if not exists public.chat_mensagens (
  id bigint generated always as identity primary key,
  remetente_id uuid not null references auth.users(id) on delete cascade,
  destinatario_id uuid not null references auth.users(id) on delete cascade,
  texto text not null check (char_length(texto) between 1 and 500),
  criado_em timestamptz not null default now(),
  check (remetente_id <> destinatario_id)
);
create index if not exists chat_mensagens_dest_idx on public.chat_mensagens (destinatario_id, criado_em);
create index if not exists chat_mensagens_rem_idx on public.chat_mensagens (remetente_id, criado_em);
alter table public.chat_mensagens enable row level security;

drop policy if exists "chat_ler" on public.chat_mensagens;
create policy "chat_ler" on public.chat_mensagens
  for select to authenticated
  using (auth.uid() = remetente_id or auth.uid() = destinatario_id);

drop policy if exists "chat_enviar" on public.chat_mensagens;
create policy "chat_enviar" on public.chat_mensagens
  for insert to authenticated with check (auth.uid() = remetente_id);

drop policy if exists "chat_apagar_proprias" on public.chat_mensagens;
create policy "chat_apagar_proprias" on public.chat_mensagens
  for delete to authenticated using (auth.uid() = remetente_id);

-- 4) TEMPO REAL: mensagens e status chegam na hora
--    (sem isso o site ainda funciona, mas atualiza a cada ~20 segundos)
do $$
begin
  begin
    alter publication supabase_realtime add table public.chat_mensagens;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.presenca;
  exception when duplicate_object then null;
  end;
end $$;
