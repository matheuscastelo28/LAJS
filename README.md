# Controle de Equipamentos do LAJS

Sistema web simples para o **LAJS (Laboratório Audiovisual das Juventudes, Quixadá-CE)** saber **quem está com qual equipamento**, até quando, e evitar conflito (dois professores querendo o mesmo item).

> **Sistema de treino.** Serve para ensinar e apresentar em sala. Use só dados de teste (primeiro nome dos professores). Veja "Cuidados" no final.

## O que o sistema faz

- **Login** de cada professor (e-mail e senha, pelo Supabase Auth).
- **Gerente** (Matheus): escolhe quem está retirando e pode devolver qualquer item.
- **Professor** (Cauã, Keverson, Josi, Madison): retira e devolve só em nome próprio.
- 5 equipamentos: Microfone, Tablet, Notebook, Celular e iPad.
- Cada empréstimo tem **data de retirada** (não pode ser futura) e **previsão de devolução**. Passou da previsão e não devolveu: aparece **Atrasado**.
- Equipamento emprestado não pode ser emprestado de novo (bloqueio na tela **e** no banco).
- **Nunca se apaga nada**: devolver é só atualizar o status para `Devolvido`.

## Como funciona (arquitetura)

```
 Professor (celular / computador)
          │  abre o site
          ▼
   Vercel  (hospeda o index.html)
          │  o site fala com o banco
          ▼
   Supabase (login + banco de dados + regras RLS)

 GitHub = guarda o código (index.html, supabase.sql, docs)
```

| Peça | Para que serve | Nome neste projeto |
|---|---|---|
| Front-end | A tela que o professor vê | `index.html` (arquivo único) |
| Banco + login | Guarda os dados e quem pode entrar | Supabase, projeto `LAJS` |
| Hospedagem | Deixa o site na internet | Vercel, projeto `lajs-controle-equipamentos` |
| Código | Histórico e backup | GitHub, `matheuscastelo28/LAJS` |

## Endereços

| O quê | Onde |
|---|---|
| Site no ar | https://lajs-controle-equipamentos-matheus-castelo-s-projects.vercel.app |
| Código | https://github.com/matheuscastelo28/LAJS (branch `claude/sweet-bardeen-rqrgky`) |
| Supabase | projeto `LAJS`, ref `eszmrhzynwmcnbowhlut` |

## Tabelas

| Tabela | Colunas principais |
|---|---|
| `professores` | `id`, `nome`, `papel` (gerente ou professor), `user_id` (liga ao login) |
| `equipamentos` | `id`, `nome`, `tipo`, `estado` |
| `emprestimos` | `id`, `id_equipamento`, `id_professor`, `registrado_por`, `data_retirada`, `data_prevista_devolucao`, `data_devolucao`, `status` |

## Refazer do zero

1. Crie um projeto novo no **Supabase** (de preferência numa organização só do LAJS, plano Free).
2. No **SQL Editor**, rode o arquivo `supabase.sql` inteiro.
3. Em **Authentication → Users → Add user**, crie o usuário de cada professor (marque *Auto Confirm User*) e desligue **Allow new users to sign up**.
4. Ligue cada usuário ao professor (veja o final do `supabase.sql`).
5. Em **Project Settings → API Keys**, copie a **Project URL** e a **Publishable key** e coloque no topo do `index.html`.
6. Publique o `index.html` na **Vercel** (projeto estático, sem framework, sem build, sem variáveis de ambiente).
7. Teste: entrar, criar empréstimo, tentar pegar o mesmo item (deve bloquear), devolver, recarregar.

## Cuidados

- No código do site só entram a **Project URL** e a **Publishable key**. **Nunca** coloque a chave `secret` / `service_role`, a senha do banco ou senhas de professores no código, no GitHub ou no chat.
- O RLS está ativo: só quem tem login **e** está na tabela `professores` lê ou grava. Não existe política de DELETE.
- Qualquer professor logado **vê todos** os empréstimos. Isso é intencional (ninguém pegar o que já está emprestado).
- O deploy foi feito por upload direto. **Mudar o código no GitHub não atualiza o site sozinho.** Para atualizar, refaça o deploy (ou conecte o repositório à Vercel).
- Para uso real, os próximos passos seriam: recuperação de senha, registro de quem fez cada devolução e revisão das regras por papel.

## Riscos conhecidos

| Risco | Impacto | Como reduzir |
|---|---|---|
| Professor comum editar dados fora do app | Baixo (o RLS limita criar e devolver ao próprio nome) | Revisar as políticas antes de uso real |
| Esquecer de desligar o cadastro aberto | Estranho cria conta, mas não lê nem grava nada | Desligar *Allow new users to sign up* |
| `supabase-js` via CDN | Depende da internet e do CDN | Versão fixada em `2.45.4` |

Guia para os alunos: `docs/PASSO_A_PASSO_ALUNOS.md`.
