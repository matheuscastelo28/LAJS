-- Controle de Equipamentos do LAJS (gerente + professores + login)
-- Rode no SQL Editor do Supabase, num projeto NOVO.

-- 1) Professores: as pessoas que retiram equipamentos.
--    user_id liga a pessoa ao login (e-mail + senha) do Supabase Auth. Pode ficar vazio.
--    papel: 'gerente' escolhe quem retira e devolve qualquer item; 'professor' só em nome próprio.
create table professores (
  id bigint generated always as identity primary key,
  nome text not null unique,
  papel text not null default 'professor' check (papel in ('gerente','professor')),
  user_id uuid unique references auth.users(id) on delete set null
);

-- 2) Equipamentos
create table equipamentos (
  id bigint generated always as identity primary key,
  nome text not null,
  tipo text,
  estado text default 'Bom'
);

-- 3) Empréstimos: 1 linha = 1 empréstimo
create table emprestimos (
  id bigint generated always as identity primary key,
  id_equipamento bigint not null references equipamentos(id),
  id_professor bigint not null references professores(id),
  registrado_por uuid default auth.uid(),
  retirada_em timestamptz not null default now(),
  prevista_devolucao_em timestamptz not null,
  devolvido_em timestamptz,
  status text not null default 'Emprestado'
    check (status in ('Emprestado','Devolvido')),
  check (prevista_devolucao_em >= retirada_em)
);

-- Anti-conflito: só 1 empréstimo aberto por equipamento, mesmo com cliques simultâneos
create unique index um_emprestimo_aberto_por_equipamento
  on emprestimos (id_equipamento) where status = 'Emprestado';

-- 4) Funções de apoio para o RLS (ficam num schema "private", fora da API)
create schema if not exists private;

create function private.meu_professor_id() returns bigint
  language sql stable security definer set search_path = ''
  as $$ select id from public.professores where user_id = (select auth.uid()) $$;

create function private.sou_professor() returns boolean
  language sql stable security definer set search_path = ''
  as $$ select exists (select 1 from public.professores where user_id = (select auth.uid())) $$;

create function private.sou_gerente() returns boolean
  language sql stable security definer set search_path = ''
  as $$ select exists (select 1 from public.professores where user_id = (select auth.uid()) and papel = 'gerente') $$;

grant usage on schema private to authenticated;
revoke execute on all functions in schema private from public, anon;
grant execute on all functions in schema private to authenticated;

-- 5) RLS: só quem tem login E está na tabela professores entra
alter table professores enable row level security;
alter table equipamentos enable row level security;
alter table emprestimos enable row level security;

create policy "ver professores" on professores
  for select to authenticated using (private.sou_professor());

create policy "ler equipamentos" on equipamentos
  for select to authenticated using (private.sou_professor());

create policy "ler emprestimos" on emprestimos
  for select to authenticated using (private.sou_professor());

-- Criar: o gerente registra para qualquer professor; o professor só para si.
create policy "criar emprestimo" on emprestimos
  for insert to authenticated
  with check (
    status = 'Emprestado'
    and registrado_por = (select auth.uid())
    and (private.sou_gerente() or id_professor = private.meu_professor_id())
  );

-- Devolver: só empréstimo aberto; o gerente devolve qualquer um, o professor só o seu.
create policy "registrar devolucao" on emprestimos
  for update to authenticated
  using (status = 'Emprestado' and (private.sou_gerente() or id_professor = private.meu_professor_id()))
  with check (status = 'Devolvido' and (private.sou_gerente() or id_professor = private.meu_professor_id()));
-- Não existe política de DELETE: ninguém apaga linhas.

-- 6) Dados iniciais
insert into equipamentos (nome, tipo) values
  ('Microfone','Microfone'),
  ('Tablet','Tablet'),
  ('Notebook','Notebook'),
  ('Celular','Celular'),
  ('iPad','iPad');

insert into professores (nome, papel) values
  ('Rafael','gerente'),
  ('Matheus','professor'),
  ('Cauã','professor'),
  ('Keverson','professor'),
  ('Josi','professor'),
  ('Madison','professor');

-- 7) Depois de criar cada usuário em Authentication > Users, ligue-o ao professor:
--   update professores
--   set user_id = (select id from auth.users where email = 'EMAIL_DO_PROFESSOR')
--   where nome = 'Rafael';
