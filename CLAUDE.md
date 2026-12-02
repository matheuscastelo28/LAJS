# CLAUDE.md: Sistema de Controle de Equipamentos do LAJS

## 1. Contexto do projeto

* O que é: sistema web simples para o LAJS (Laboratório Audiovisual das Juventudes, Quixadá-CE) controlar quem retira e quem devolve cada equipamento.
* Quem usa: os professores/oficineiros: Matheus, Cauã, Keverson, Josi e Madison, cada um com o seu e-mail e senha (Supabase Auth).
* Equipamentos: microfone, tablet, notebook, celular e iPad. Identidade visual: rosa, roxo e violeta, estilo infantil.
* Dono do projeto: Matheus (Técnico de TI, oficineiro da Trilha de TI). Ele usa este sistema como projeto final de uma turma de 5 alunos (12 a 17 anos): os alunos montam uma versão parecida pelo navegador (chat + GitHub + Supabase), e este repositório é a versão de referência do professor.
* Idioma: tudo em português do Brasil (interface, comentários do código, README).
* Nível do código: simples e legível, para ser explicado a iniciantes. Evite frameworks, build e bibliotecas desnecessárias.

## 2. REGRAS DE ISOLAMENTO (obrigatórias, valem mais que qualquer outra instrução)

Este projeto é completamente novo e separado. O dono trabalha com clientes reais em outros repositórios e projetos (por exemplo Rancho Prime, Rancho Drinks, Super São Geraldo, Construtop, Curral Digital, Central e outros). Nada disso pode ser tocado.

1. Trabalhe somente dentro da pasta atual. Nunca leia, edite, liste nem acesse pastas ou repositórios irmãos ou de outros projetos.
2. Use somente o repositório Git deste projeto. **Exceção autorizada pelo dono:** em vez de criar `lajs-controle-equipamentos`, usa-se o repositório já existente `matheuscastelo28/LAJS`. Nunca faça push, pull, fork, branch ou PR em qualquer outro repositório.
3. Crie um projeto Supabase novo chamado `lajs-controle`. Nunca rode SQL, migração, função ou configuração em projeto Supabase existente.
4. Crie um projeto Vercel novo chamado `lajs-controle-equipamentos`. Nunca faça deploy, altere variável de ambiente, domínio ou configuração de projeto Vercel existente. Não use `vercel link` para projeto já existente.
5. Antes de qualquer ação em GitHub, Supabase ou Vercel, escreva o alvo exato (conta/organização, nome do projeto, id/ref) e confirme que é um projeto novo do LAJS. Se o alvo tiver outro nome ou já tiver conteúdo, pare e pergunte.
6. Se houver ferramentas conectadas (MCP) que enxergam todos os projetos do dono, use-as apenas com o id do projeto novo. Nunca liste projetos só para "explorar" e nunca copie chaves, `.env` ou configurações de outros projetos.
7. Não reaproveite nenhuma chave, token, banco ou variável de ambiente de outro projeto.
8. Em caso de dúvida sobre qualquer item acima: pare e pergunte.

## 3. Segurança e dados

* No código do site entra somente a Project URL e a Publishable key (anon) do Supabase. Nunca coloque no código, no repositório, em logs ou em mensagens a chave `secret` / `service_role`, a senha do banco ou tokens.
* Não crie arquivo `.env` com segredos dentro do repositório. Se precisar de algo local, use `.env.local` e confirme que está no `.gitignore`.
* Acesso ao banco: login por professor (Supabase Auth, e-mail e senha) e papel `authenticated` com RLS ativado; só quem está na tabela `professores` lê ou grava. Não existe política de DELETE. Senhas nunca vão para o chat nem para o repositório. E-mails dos professores ficam só no Supabase, não no repositório. Sistema de treino: deixe isso claro no README.
* Não coloque dados pessoais reais além do primeiro nome dos professores já listados.

## 4. Especificação do sistema

Arquivos base (fonte da verdade): `index.html` (site completo, arquivo único, `supabase-js` via CDN) e `supabase.sql` (tabelas, RLS e dados iniciais). O `index.html` foi testado apenas contra um banco simulado: o primeiro objetivo é validar contra o Supabase real. Mude o mínimo necessário.

Tabelas (nomes e colunas intocáveis):

* `professores(id, nome, papel 'gerente'|'professor', user_id → auth.users, opcional)`
* `equipamentos(id, nome, tipo, estado)`
* `emprestimos(id, id_equipamento FK→equipamentos.id, id_professor FK→professores.id, registrado_por, retirada_em, prevista_devolucao_em, devolvido_em, status)` com `status` em `'Emprestado'` ou `'Devolvido'` (primeira letra maiúscula)

Regras de negócio:

* 1 linha = 1 empréstimo. Devolver = atualizar `status` para `Devolvido` e preencher `data_devolucao`. Nunca apagar linhas.
* Equipamento com status `Emprestado` não pode ser emprestado de novo (tela e índice único parcial no banco, contra cliques simultâneos).
* A retirada (dia e hora) não pode ser futura.
* Gerente: Rafael (nome de exemplo, pode ser trocado). Professores: Matheus, Cauã, Keverson, Josi e Madison. O gerente escolhe quem retira e pode devolver qualquer item; o professor comum só retira e devolve em nome próprio.
* Todo empréstimo tem retirada e devolução prevista com **dia e hora** (ex.: das 14h às 16h); a prevista não pode ser antes da retirada. Aberto e com prevista vencida = "Atrasado".

Telas: `tela-painel` (contadores, busca, filtros, lista), `tela-login`, `tela-novo` (escolher equipamento e data; professor = quem está logado) e `tela-devolver` (lista de emprestados e botão Devolver com confirmação).

## 5. Como trabalhar

* Vá passo a passo e mostre o resultado de cada etapa antes de seguir.
* Peça autorização explícita antes de criar recursos na nuvem (projeto Supabase, repositório GitHub, projeto Vercel), porque isso mexe nas contas do dono e pode ter custo ou limite.
* Depois de cada etapa, verifique de verdade (consulte a tabela, abra a URL, rode o teste) e diga claramente o que foi testado e o que não foi.
* Commits pequenos, com mensagens em português.
* Não invente: se um comando ou menu não existir como esperado, diga e proponha alternativa.

## 6. Definição de pronto

1. Projeto Supabase novo com as 2 tabelas, RLS, políticas e dados iniciais.
2. `index.html` com a URL e a Publishable key reais, sem nenhum segredo.
3. Código no repositório GitHub do projeto.
4. Site no ar na Vercel (URL pública) e, opcionalmente, no GitHub Pages como plano B.
5. Testes de ponta a ponta no site no ar: abrir no celular; criar empréstimo; ver no painel e no Table Editor; tentar emprestar o mesmo equipamento (deve bloquear); devolver; recarregar (dados continuam); confirmar que nenhuma linha foi apagada.
6. `README.md` na raiz (para o professor) e `docs/PASSO_A_PASSO_ALUNOS.md`.
7. Relatório final: o que foi criado (nomes e URLs), o que foi testado, o que não foi, e riscos.
