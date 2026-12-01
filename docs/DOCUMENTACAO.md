# Projeto Integrador de Banco de Dados — Clínica Veterinária

**SENAI São Paulo · Técnico em Desenvolvimento de Sistemas · UC Banco de Dados (BCD)**
**Equipe:** Resiliência
**Integrantes:** Davi, Paulo e Ruan
**SGBD / ferramenta:** MySQL 8.x / MySQL Workbench
**Data de entrega:** 08/12/2026

> Todos os dados deste projeto são **fictícios**. Nenhum script contém senhas, tokens ou dados de conexão.

---

## 1. Organização da equipe (Etapa 1)

| Frente | Líder | Apoio |
|---|---|---|
| Requisitos e regras de negócio | Davi | Paulo |
| Modelagem (EER no Workbench) e normalização | Paulo | Ruan |
| Scripts SQL (DDL, DML, consultas) | Ruan | Davi |
| Testes e evidências | Davi | Ruan |
| Documentação e apresentação | Paulo | Davi, Ruan |

> A divisão acima é uma sugestão inicial. A equipe pode trocar os nomes entre as frentes, desde que todos consigam explicar o projeto inteiro.

### Cronograma e checkpoints

| Checkpoint | Prazo interno | Responsável |
|---|---|---|
| Requisitos e regras de negócio fechados | 02/12/2026 | Davi |
| Diagrama EER no Workbench (.mwb) | 03/12/2026 | Paulo |
| Revisão de normalização e dicionário | 04/12/2026 | Paulo / Ruan |
| Geração do banco (Forward Engineer) | 05/12/2026 | Ruan |
| Dados fictícios e consultas executados | 06/12/2026 | Ruan / Davi |
| Evidências, repositório e ensaio da apresentação | 07/12/2026 | Todos |
| **Entrega** | **08/12/2026** | Todos |

---

## 2. Escopo e requisitos (Etapa 2)

### 2.1 Escopo

O sistema cobre: cadastro de **tutores**, **animais** e **veterinários**; **agendamento** e **registro de consultas**; **procedimentos** realizados e **histórico** de atendimentos. Fora do escopo: site, aplicativo, financeiro completo, estoque e prontuário detalhado de exames.

### 2.2 Requisitos funcionais

| Código | Requisito |
|---|---|
| RF01 | O sistema deve cadastrar tutores (nome, telefone e e-mail). |
| RF02 | O sistema deve cadastrar animais (nome, espécie, raça e data de nascimento) vinculados a um tutor. |
| RF03 | O sistema deve cadastrar veterinários com nome e CRMV. |
| RF04 | O sistema deve agendar consultas informando animal, veterinário e data/hora. |
| RF05 | O sistema deve registrar queixa, diagnóstico e status de cada consulta. |
| RF06 | O sistema deve manter um catálogo de procedimentos com valor base. |
| RF07 | O sistema deve registrar os procedimentos realizados em cada consulta, com quantidade e valor cobrado. |
| RF08 | O sistema deve permitir consultar o histórico de atendimentos de um animal ou tutor. |
| RF09 | O sistema deve calcular o total cobrado por consulta. |

### 2.3 Regras de negócio

| Código | Regra |
|---|---|
| RN01 | Cada animal pertence a um único tutor; um tutor pode ter vários animais. |
| RN02 | Cada consulta se refere a um único animal e a um único veterinário. |
| RN03 | Um veterinário pode atender várias consultas, mas **não pode ter duas no mesmo horário** (`UNIQUE (id_veterinario, data_hora)`). |
| RN04 | Consultas e procedimentos formam uma relação N:M, resolvida pela tabela associativa `consulta_procedimento`; o mesmo procedimento não se repete na mesma consulta (PK composta). |
| RN05 | O status da consulta só pode ser `AGENDADA`, `REALIZADA` ou `CANCELADA`. |
| RN06 | Quantidade deve ser maior que zero; valores monetários não podem ser negativos. |
| RN07 | Não é permitido excluir tutor, animal ou veterinário que já possua registros dependentes (`ON DELETE RESTRICT`). |
| RN08 | CRMV do veterinário e e-mail do tutor (quando informado) não podem se repetir. |

---

## 3. Diagrama EER/DER (Etapa 3)

![DER](der_diagrama.png)

Cardinalidades:

- `tutor` 1:N `animal`
- `animal` 1:N `consulta`
- `veterinario` 1:N `consulta`
- `consulta` N:M `procedimento`, resolvida por `consulta_procedimento` (cada lado 1:N com a associativa)

### Como gerar o arquivo `.mwb` no Workbench

O arquivo `.mwb` é gerado pelo próprio Workbench. Para criá-lo a partir do script desta pasta:

1. `File > New Model`.
2. `File > Import > Reverse Engineer MySQL Create Script...` e selecione `sql/01_ddl.sql`.
3. Marque *Place imported objects on a diagram*. O diagrama EER será montado automaticamente.
4. No painel **Physical Schemas**, confirme que o esquema se chama `clinica_veterinaria`.
5. Reorganize as tabelas para ficarem legíveis e confira as cardinalidades.
6. `File > Save Model As...` e salve como `clinica_veterinaria.mwb` na pasta `modelo/`.

---

## 4. Normalização (Etapa 4)

| Forma normal | Verificação |
|---|---|
| **1FN** | Todos os campos são atômicos. Telefone e e-mail ficam em colunas únicas de `tutor`; não há listas nem grupos repetidos. Vários animais de um tutor ou vários procedimentos de uma consulta viram linhas em outras tabelas. |
| **2FN** | Todas as tabelas com PK simples já atendem. Na `consulta_procedimento` (PK composta), `quantidade` e `valor_cobrado` dependem da **chave inteira** (consulta + procedimento), não de só uma parte. |
| **3FN** | Não há dependências transitivas: dados do tutor não aparecem em `animal` nem em `consulta`; o nome do veterinário não aparece em `consulta`; o nome do procedimento não aparece em `consulta_procedimento`. |

Ajustes e decisões registrados:

- `valor_cobrado` na associativa **não é redundância**: guarda o valor praticado naquele atendimento (histórico), que pode diferir de `valor_base` (ex.: desconto) e não muda quando o catálogo é reajustado.
- `especie` e `raca` foram mantidas como texto em `animal` por simplicidade. Uma evolução seria criar tabelas `especie` e `raca` para padronizar a grafia.
- `status` usa `CHECK` para padronizar os valores; uma evolução seria uma tabela de domínio.
- Padronização: nomes de tabelas e colunas em minúsculas, sem acentos, com `_`; PKs no padrão `id_<tabela>`.

---

## 5. Modelo relacional

```
tutor(id_tutor PK, nome, telefone, email UQ)
animal(id_animal PK, id_tutor FK→tutor, nome, especie, raca, data_nascimento)
veterinario(id_veterinario PK, nome, crmv UQ)
consulta(id_consulta PK, id_animal FK→animal, id_veterinario FK→veterinario,
         data_hora, queixa, diagnostico, status, UQ(id_veterinario, data_hora))
procedimento(id_procedimento PK, nome UQ, valor_base)
consulta_procedimento(id_consulta PK/FK→consulta, id_procedimento PK/FK→procedimento,
                      quantidade, valor_cobrado)
```

## 6. Dicionário de dados (Etapa 5)

**PK** = chave primária · **FK** = chave estrangeira · **UQ** = único · **AI** = auto incremento

### tutor
| Campo | Tipo | Descrição | Obrig. | Chave |
|---|---|---|---|---|
| id_tutor | INT AI | Identificador do tutor | Sim | PK |
| nome | VARCHAR(100) | Nome completo | Sim | |
| telefone | VARCHAR(20) | Telefone de contato | Sim | |
| email | VARCHAR(120) | E-mail de contato | Não | UQ |

### animal
| Campo | Tipo | Descrição | Obrig. | Chave |
|---|---|---|---|---|
| id_animal | INT AI | Identificador do animal | Sim | PK |
| id_tutor | INT | Tutor responsável | Sim | FK → tutor |
| nome | VARCHAR(60) | Nome do animal | Sim | |
| especie | VARCHAR(40) | Espécie (cão, gato...) | Sim | |
| raca | VARCHAR(60) | Raça | Não | |
| data_nascimento | DATE | Data de nascimento | Não | |

### veterinario
| Campo | Tipo | Descrição | Obrig. | Chave |
|---|---|---|---|---|
| id_veterinario | INT AI | Identificador do veterinário | Sim | PK |
| nome | VARCHAR(100) | Nome completo | Sim | |
| crmv | VARCHAR(20) | Registro profissional (fictício) | Sim | UQ |

### consulta
| Campo | Tipo | Descrição | Obrig. | Chave |
|---|---|---|---|---|
| id_consulta | INT AI | Identificador da consulta | Sim | PK |
| id_animal | INT | Animal atendido | Sim | FK → animal |
| id_veterinario | INT | Veterinário responsável | Sim | FK → veterinario |
| data_hora | DATETIME | Data e hora do atendimento | Sim | UQ com id_veterinario |
| queixa | VARCHAR(255) | Motivo relatado pelo tutor | Não | |
| diagnostico | VARCHAR(255) | Diagnóstico do veterinário | Não | |
| status | VARCHAR(15) | AGENDADA, REALIZADA ou CANCELADA (padrão AGENDADA) | Sim | |

### procedimento
| Campo | Tipo | Descrição | Obrig. | Chave |
|---|---|---|---|---|
| id_procedimento | INT AI | Identificador do procedimento | Sim | PK |
| nome | VARCHAR(100) | Nome do procedimento | Sim | UQ |
| valor_base | DECIMAL(10,2) | Valor de tabela (≥ 0) | Sim | |

### consulta_procedimento
| Campo | Tipo | Descrição | Obrig. | Chave |
|---|---|---|---|---|
| id_consulta | INT | Consulta em que foi realizado | Sim | PK, FK → consulta |
| id_procedimento | INT | Procedimento realizado | Sim | PK, FK → procedimento |
| quantidade | INT | Quantidade (> 0, padrão 1) | Sim | |
| valor_cobrado | DECIMAL(10,2) | Valor unitário cobrado (≥ 0) | Sim | |

---

## 7. Geração do banco no Workbench (Etapa 6)

1. Tela inicial → **+** ao lado de *MySQL Connections*. Nome da conexão livre, Hostname `127.0.0.1`, Port `3306`, usuário de teste fornecido pelo docente → **Test Connection**. Não salvar nem compartilhar senhas.
2. Abrir o `.mwb` → `Database > Forward Engineer`. Selecionar a conexão de teste, conferir o esquema `clinica_veterinaria`, revisar o SQL gerado e executar.
3. Painel **SCHEMAS** → *Refresh* → `clinica_veterinaria > Tables` e conferir as **seis tabelas**.

Alternativa: abrir `sql/clinica_veterinaria_completo.sql` no SQL Editor e executar tudo (raio).

> Sem conexão ou permissão, peça ao docente um esquema de teste. **Nunca altere produção.** O `01_ddl.sql` começa com `DROP SCHEMA IF EXISTS clinica_veterinaria`, então use apenas em servidor de teste.

## 8. Dados e consultas (Etapas 7 e 8)

Ordem de execução dos scripts na pasta `sql/`:

| Arquivo | Conteúdo |
|---|---|
| `01_ddl.sql` | Cria o esquema e as 6 tabelas |
| `02_dml.sql` | Insere dados fictícios (4 tutores, 5 animais, 3 veterinários, 5 procedimentos, 6 consultas, 8 itens) |
| `03_consultas_e_testes.sql` | 6 consultas SELECT, 6 testes de integridade, exemplo de UPDATE seguro e orientação de acesso somente leitura |
| `clinica_veterinaria_completo.sql` | Os três arquivos acima juntos |

### Testes de integridade (cada um deve falhar)

| Teste | O que verifica | Erro esperado no MySQL |
|---|---|---|
| B1 | FK impede consulta com animal inexistente | 1452 |
| B2 | UNIQUE impede dois atendimentos do veterinário no mesmo horário | 1062 |
| B3 | RESTRICT impede excluir tutor com animais | 1451 |
| B4 | CHECK rejeita status inválido | 3819 |
| B5 | CHECK rejeita quantidade zero | 3819 |
| B6 | PK composta impede procedimento repetido na mesma consulta | 1062 |

### Proteção de dados e acesso

- Somente dados inventados; sem senhas, tokens ou dados de conexão em scripts, prints ou repositório.
- Testes de alteração/exclusão apenas em registros fictícios, com `WHERE` conferido por um `SELECT` antes.
- Usuário somente leitura: criar pelo Workbench (`Server > Users and Privileges`), com a senha digitada na tela e apenas `SELECT` em `clinica_veterinaria`, com orientação do docente. Não mexer em contas administrativas.

---

## 9. Validação e evidências (Etapa 9)

Roteiro de validação: em um esquema de teste vazio, executar geração do banco → criação das tabelas → inserção → consultas → testes de integridade. Registrar os prints na pasta `evidencias/` **sem exibir credenciais**.

| Evidência | Arquivo sugerido | Feito |
|---|---|---|
| Diagrama EER no Workbench | `evidencias/01_diagrama_eer.png` | [ ] |
| Conexão de teste (sem senha visível) | `evidencias/02_conexao.png` | [ ] |
| Seis tabelas no painel SCHEMAS | `evidencias/03_tabelas.png` | [ ] |
| Resultado da consulta A1 (histórico) | `evidencias/04_consulta_historico.png` | [ ] |
| Resultado da consulta A2 (procedimentos) | `evidencias/05_consulta_procedimentos.png` | [ ] |
| Erros dos testes B1–B6 | `evidencias/06_testes_integridade.png` | [ ] |

### Checklist de entrega

- [ ] Modelo `.mwb` salvo e diagrama EER revisado
- [ ] Esquema `clinica_veterinaria` e as seis tabelas aparecem no painel SCHEMAS
- [ ] Chaves primárias/estrangeiras e tipos de dados conferidos
- [ ] Dados fictícios inseridos e consultas SELECT executadas no Workbench
- [ ] Arquivos `.mwb` e `.sql` abrem e não expõem dados reais nem credenciais
- [ ] Repositório publicado e link enviado pelo Google Classroom/AVA

---

## 10. Roteiro da apresentação (todos participam)

| Parte | Quem apresenta | Conteúdo |
|---|---|---|
| 1. Escopo, requisitos e regras de negócio | Davi | Seções 2.1 a 2.3 |
| 2. Diagrama EER, normalização e dicionário | Paulo | Seções 3 a 6 |
| 3. Banco no MySQL, dados, consultas e testes de integridade | Ruan | Seções 7 e 8, com demonstração no Workbench |
