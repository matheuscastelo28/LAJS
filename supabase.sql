-- Controle de Equipamentos do LAJS: rode no SQL Editor do Supabase
create table equipamentos (
  id bigint generated always as identity primary key,
  nome text not null,
  tipo text,
  estado text default 'Bom'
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

-- Equipamentos do LAJS (ajuste nomes e quantidades no Table Editor)
insert into equipamentos (nome, tipo) values
  ('Computador 01','Computador'),('Computador 02','Computador'),('Computador 03','Computador'),
  ('Computador 04','Computador'),('Computador 05','Computador'),
  ('Microfone 01','Microfone'),('Microfone 02','Microfone'),
  ('Celular 01','Celular'),('Tablet 01','Tablet'),('Câmera 01','Câmera');
