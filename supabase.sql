-- Controle de Equipamentos do LAJS (com login por professor)
-- Rode no SQL Editor do Supabase (ou via migração) num projeto NOVO.

-- 1) Professores: cada um está ligado a um usuário do Supabase Auth (e-mail + senha)
create table professores (
  id uuid primary key references auth.users(id) on delete cascade,
  nome text not null unique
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
  id_professor uuid not null default auth.uid() references professores(id),
  responsavel text not null,
  data_retirada date not null default current_date,
  data_devolucao date,
  status text not null default 'Emprestado'
    check (status in ('Emprestado','Devolvido'))
);

-- Anti-conflito: um equipamento só pode ter UM empréstimo aberto por vez,
-- mesmo que dois professores cliquem no mesmo segundo.
create unique index um_emprestimo_aberto_por_equipamento
  on emprestimos (id_equipamento) where status = 'Emprestado';

-- 4) RLS: só professor cadastrado e logado (papel "authenticated") entra
alter table professores enable row level security;
alter table equipamentos enable row level security;
alter table emprestimos enable row level security;

create policy "ver o proprio perfil" on professores
  for select to authenticated using (id = (select auth.uid()));

create policy "ler equipamentos" on equipamentos
  for select to authenticated
  using (exists (select 1 from professores p where p.id = (select auth.uid())));

create policy "ler emprestimos" on emprestimos
  for select to authenticated
  using (exists (select 1 from professores p where p.id = (select auth.uid())));

create policy "criar emprestimo proprio" on emprestimos
  for insert to authenticated
  with check (id_professor = (select auth.uid()) and status = 'Emprestado');

create policy "registrar devolucao" on emprestimos
  for update to authenticated
  using (exists (select 1 from professores p where p.id = (select auth.uid())))
  with check (exists (select 1 from professores p where p.id = (select auth.uid())));
-- Nao existe politica de DELETE: ninguem apaga linhas.

-- 5) Os 5 equipamentos do LAJS
insert into equipamentos (nome, tipo) values
  ('Microfone','Microfone'),
  ('Tablet','Tablet'),
  ('Notebook','Notebook'),
  ('Celular','Celular'),
  ('iPad','iPad');

-- 6) Depois de criar os 5 usuários em Authentication > Users, ligue cada um ao nome:
--   insert into professores (id, nome)
--   select id, 'Matheus' from auth.users where email = 'EMAIL_DO_MATHEUS';
--   (repita para Cauã, Keverson, Josi e Madison)
