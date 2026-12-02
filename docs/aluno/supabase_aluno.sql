-- VERSÃO DOS ALUNOS (treino, sem login). Rode no SQL Editor do SEU projeto Supabase.
create table equipamentos (
  id bigint generated always as identity primary key,
  nome text not null,
  tipo text
);

create table emprestimos (
  id bigint generated always as identity primary key,
  id_equipamento bigint not null references equipamentos(id),
  responsavel text not null,
  data_retirada date not null default current_date,
  data_devolucao date,
  status text not null default 'Emprestado'
    check (status in ('Emprestado','Devolvido'))
);

-- RLS: o "porteiro" do banco (liberado so para TREINO)
alter table equipamentos enable row level security;
alter table emprestimos enable row level security;
create policy "ler equipamentos" on equipamentos for select to anon using (true);
create policy "ler emprestimos" on emprestimos for select to anon using (true);
create policy "criar emprestimos" on emprestimos for insert to anon with check (true);
create policy "atualizar emprestimos" on emprestimos for update to anon using (true) with check (true);
-- Nao existe politica de DELETE: ninguem apaga linhas.

insert into equipamentos (nome, tipo) values
  ('Microfone','Microfone'),('Tablet','Tablet'),('Notebook','Notebook'),
  ('Celular','Celular'),('iPad','iPad');
