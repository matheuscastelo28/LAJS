# Passo a passo: monte o seu Controle de Equipamentos

Você vai criar uma versão do sistema do LAJS **só pelo navegador**. Sem terminal, sem instalar nada.

**Legenda:** 🟢 = de verdade (você vai fazer igual) · 🟡 = só exemplo (troque pelo seu)

**O caminho:** Figma → GitHub → Supabase → ligar → testar

---

## Passo 1: Desenhe a tela no Figma 🎨

**O que fazer:** desenhe 3 telas: **Painel** (lista de empréstimos), **Novo** (escolher equipamento e professor) e **Devolver**.
**Onde clicar:** figma.com → *New design file* → ferramenta **Frame** (tecla F).
**Deu certo quando:** você tem 3 frames com nomes `Painel`, `Novo` e `Devolver`.
**Erro mais comum:** querer fazer tudo bonito de primeira. Faça simples e melhore depois.

🟡 Cores de exemplo: rosa, roxo e violeta (as do LAJS). Escolha as suas.

---

## Passo 2: Guarde o código no GitHub 📦

**O que fazer:** crie um repositório para o seu projeto.
**Onde clicar:** github.com → botão verde **New** → nome `controle-equipamentos` → **Public** → **Create repository**.
**Deu certo quando:** aparece a página do repositório, vazia.
**Erro mais comum:** esquecer de marcar *Add a README file*, e depois não achar onde enviar arquivo. Se acontecer, clique em **uploading an existing file**.

Depois, peça ao chat (Claude) para gerar o `index.html` a partir do seu desenho, e envie o arquivo com **Add file → Upload files → Commit changes**.

---

## Passo 3: Crie o banco no Supabase 🗄️

**O que fazer:** crie o projeto e as tabelas.
**Onde clicar:**
1. supabase.com → **New project** → nome do projeto + senha do banco (**anote**, mas não cole em nenhum chat) → região **São Paulo**.
2. No menu da esquerda: **SQL Editor** → **New query**.
3. Cole o SQL abaixo e clique em **Run**.

```sql
-- 🟡 EXEMPLO DE TREINO (versão simples, sem login)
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

alter table equipamentos enable row level security;
alter table emprestimos enable row level security;
create policy "ler equipamentos" on equipamentos for select to anon using (true);
create policy "ler emprestimos" on emprestimos for select to anon using (true);
create policy "criar emprestimos" on emprestimos for insert to anon with check (true);
create policy "atualizar emprestimos" on emprestimos for update to anon using (true) with check (true);

insert into equipamentos (nome, tipo) values
  ('Microfone','Microfone'),('Tablet','Tablet'),('Notebook','Notebook'),
  ('Celular','Celular'),('iPad','iPad');
```

**Deu certo quando:** aparece *Success* e, em **Table Editor**, você vê as 2 tabelas e 5 equipamentos.
**Erro mais comum:** rodar o SQL duas vezes. Dá erro de "já existe". É só ler a mensagem: a tabela já foi criada.

⚠️ Este SQL é **só para treino**: qualquer pessoa com o link consegue ler e criar. Não coloque dados reais.

---

## Passo 4: Ligue o site ao banco 🔌

**O que fazer:** copiar a "chave de entrada" do banco para o `index.html`.
**Onde clicar:** Supabase → **Project Settings → API Keys**. Copie:
- **Project URL** (começa com `https://`)
- **Publishable key** (começa com `sb_publishable_`)

No `index.html`, troque os dois `COLE_AQUI` do começo do `<script>` por esses dois valores.

**Deu certo quando:** ao abrir o site, o aviso amarelo "Falta configurar" sumiu.
**Erro mais comum:** copiar a chave errada. **Nunca** use a `secret` ou `service_role`. Ela dá poder total sobre o banco. Se a copiou sem querer, **não cole em lugar nenhum** e avise o professor.

---

## Passo 5: Teste tudo ✅

1. Abra o site (no celular também!).
2. Crie um empréstimo.
3. Confira se apareceu no **Painel** e no **Table Editor** do Supabase.
4. Tente emprestar o **mesmo** equipamento de novo. O sistema deve **bloquear**.
5. Devolva o equipamento.
6. Recarregue a página. Os dados devem continuar lá.
7. Confira no Table Editor que **nenhuma linha foi apagada**.

**Deu certo quando:** os 7 itens funcionaram.
**Erro mais comum:** "não aparece nada". Aperte **F12 → Console** e leia a mensagem em vermelho. Ela diz qual é o problema.

---

## Glossário

| Termo | O que é |
|---|---|
| **Repositório** | A "pasta na internet" onde fica o código do projeto (no GitHub). |
| **Commit** | Um "salvamento" do código, com uma mensagem dizendo o que mudou. |
| **Banco (de dados)** | Onde as informações ficam guardadas para sempre (no Supabase). |
| **Tabela** | Uma "planilha" dentro do banco. Cada linha é um registro. |
| **Chave primária** | A coluna que identifica cada linha de forma única (o `id`). |
| **Chave estrangeira** | Uma coluna que aponta para o `id` de outra tabela (ex.: `id_equipamento`). |
| **RLS** | "Porteiro" do banco: regras que dizem quem pode ler, criar e alterar. |
| **Deploy** | Colocar o site no ar para qualquer pessoa abrir. |
| **Front-end** | A parte que a pessoa vê e clica (o `index.html`). |
| **Back-end** | A parte que guarda e protege os dados (o Supabase). |
