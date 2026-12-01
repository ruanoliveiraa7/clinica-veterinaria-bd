-- =====================================================================
-- SENAI SÃO PAULO • Banco de Dados • Atividade Integradora
-- Projeto-base: Clínica Veterinária
-- Equipe: Resiliência (Davi, Paulo e Ruan)
-- Arquivo: 01_ddl.sql  ->  criação do esquema e das tabelas (DDL)
-- SGBD: MySQL 8.x  |  Somente dados fictícios. Sem senhas neste arquivo.
-- =====================================================================

DROP SCHEMA IF EXISTS clinica_veterinaria;
CREATE SCHEMA clinica_veterinaria
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;
USE clinica_veterinaria;

-- ---------------------------------------------------------------------
-- TUTOR: pessoa responsável pelo animal
-- ---------------------------------------------------------------------
CREATE TABLE tutor (
  id_tutor  INT           NOT NULL AUTO_INCREMENT,
  nome      VARCHAR(100)  NOT NULL,
  telefone  VARCHAR(20)   NOT NULL,
  email     VARCHAR(120)  NULL,
  CONSTRAINT pk_tutor       PRIMARY KEY (id_tutor),
  CONSTRAINT uq_tutor_email UNIQUE (email)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- ANIMAL: cada animal pertence a exatamente um tutor (1:N)
-- ---------------------------------------------------------------------
CREATE TABLE animal (
  id_animal        INT          NOT NULL AUTO_INCREMENT,
  id_tutor         INT          NOT NULL,
  nome             VARCHAR(60)  NOT NULL,
  especie          VARCHAR(40)  NOT NULL,
  raca             VARCHAR(60)  NULL,
  data_nascimento  DATE         NULL,
  CONSTRAINT pk_animal PRIMARY KEY (id_animal),
  CONSTRAINT fk_animal_tutor FOREIGN KEY (id_tutor)
    REFERENCES tutor (id_tutor)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX idx_animal_tutor (id_tutor)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- VETERINARIO: profissional que realiza as consultas
-- ---------------------------------------------------------------------
CREATE TABLE veterinario (
  id_veterinario  INT           NOT NULL AUTO_INCREMENT,
  nome            VARCHAR(100)  NOT NULL,
  crmv            VARCHAR(20)   NOT NULL,
  CONSTRAINT pk_veterinario PRIMARY KEY (id_veterinario),
  CONSTRAINT uq_veterinario_crmv UNIQUE (crmv)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- CONSULTA: um animal, um veterinário, um horário.
-- UNIQUE (id_veterinario, data_hora) impede choque de horário.
-- ---------------------------------------------------------------------
CREATE TABLE consulta (
  id_consulta     INT           NOT NULL AUTO_INCREMENT,
  id_animal       INT           NOT NULL,
  id_veterinario  INT           NOT NULL,
  data_hora       DATETIME      NOT NULL,
  queixa          VARCHAR(255)  NULL,
  diagnostico     VARCHAR(255)  NULL,
  status          VARCHAR(15)   NOT NULL DEFAULT 'AGENDADA',
  CONSTRAINT pk_consulta PRIMARY KEY (id_consulta),
  CONSTRAINT fk_consulta_animal FOREIGN KEY (id_animal)
    REFERENCES animal (id_animal)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_consulta_veterinario FOREIGN KEY (id_veterinario)
    REFERENCES veterinario (id_veterinario)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uq_consulta_vet_horario UNIQUE (id_veterinario, data_hora),
  CONSTRAINT ck_consulta_status CHECK
    (status IN ('AGENDADA', 'REALIZADA', 'CANCELADA')),
  INDEX idx_consulta_animal (id_animal)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- PROCEDIMENTO: catálogo de procedimentos da clínica
-- ---------------------------------------------------------------------
CREATE TABLE procedimento (
  id_procedimento  INT            NOT NULL AUTO_INCREMENT,
  nome             VARCHAR(100)   NOT NULL,
  valor_base       DECIMAL(10,2)  NOT NULL,
  CONSTRAINT pk_procedimento PRIMARY KEY (id_procedimento),
  CONSTRAINT uq_procedimento_nome UNIQUE (nome),
  CONSTRAINT ck_procedimento_valor CHECK (valor_base >= 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- CONSULTA_PROCEDIMENTO: tabela associativa da relação N:M
-- PK composta (id_consulta, id_procedimento), ambas também FKs.
-- ---------------------------------------------------------------------
CREATE TABLE consulta_procedimento (
  id_consulta      INT            NOT NULL,
  id_procedimento  INT            NOT NULL,
  quantidade       INT            NOT NULL DEFAULT 1,
  valor_cobrado    DECIMAL(10,2)  NOT NULL,
  CONSTRAINT pk_consulta_procedimento
    PRIMARY KEY (id_consulta, id_procedimento),
  CONSTRAINT fk_cp_consulta FOREIGN KEY (id_consulta)
    REFERENCES consulta (id_consulta)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_cp_procedimento FOREIGN KEY (id_procedimento)
    REFERENCES procedimento (id_procedimento)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT ck_cp_quantidade CHECK (quantidade > 0),
  CONSTRAINT ck_cp_valor CHECK (valor_cobrado >= 0),
  INDEX idx_cp_procedimento (id_procedimento)
) ENGINE = InnoDB;

-- ===== DML: dados ficticios =====

-- 1) Tutores
INSERT INTO tutor (nome, telefone, email) VALUES
  ('Mariana Souza Teste',  '(11) 90000-0001', 'mariana.teste@exemplo.com'),
  ('Carlos Lima Teste',    '(11) 90000-0002', 'carlos.teste@exemplo.com'),
  ('Fernanda Rocha Teste', '(11) 90000-0003', 'fernanda.teste@exemplo.com'),
  ('Joaquim Alves Teste',  '(11) 90000-0004', NULL);

-- 2) Animais
INSERT INTO animal (id_tutor, nome, especie, raca, data_nascimento) VALUES
  (1, 'Thor',   'Cão',    'Golden Retriever', '2019-03-15'),
  (1, 'Mel',    'Gato',   'Siamês',           '2021-07-02'),
  (2, 'Bidu',   'Cão',    'Vira-lata',        '2018-11-20'),
  (3, 'Luna',   'Gato',   'Persa',            '2022-01-10'),
  (4, 'Pipoca', 'Coelho', NULL,               '2023-05-05');

-- 3) Veterinários
INSERT INTO veterinario (nome, crmv) VALUES
  ('Dra. Helena Prado Teste',  'CRMV-SP 00001'),
  ('Dr. Rafael Moura Teste',   'CRMV-SP 00002'),
  ('Dra. Beatriz Neves Teste', 'CRMV-SP 00003');

-- 4) Procedimentos
INSERT INTO procedimento (nome, valor_base) VALUES
  ('Consulta clínica geral',       120.00),
  ('Vacina antirrábica',            80.00),
  ('Exame de sangue (hemograma)',   95.50),
  ('Limpeza de tártaro',           250.00),
  ('Aplicação de vermífugo',        45.00);

-- 5) Consultas
INSERT INTO consulta (id_animal, id_veterinario, data_hora, queixa, diagnostico, status) VALUES
  (1, 1, '2026-11-10 09:00:00', 'Coceira frequente',            'Dermatite alérgica leve', 'REALIZADA'),
  (2, 2, '2026-11-10 10:00:00', 'Falta de apetite',             'Gastrite leve',           'REALIZADA'),
  (3, 1, '2026-11-12 14:30:00', 'Vacinação anual',              'Animal saudável',         'REALIZADA'),
  (4, 3, '2026-12-03 11:00:00', 'Espirros e olho lacrimejando', NULL,                      'AGENDADA'),
  (5, 2, '2026-12-04 16:00:00', 'Check-up de rotina',           NULL,                      'AGENDADA'),
  (1, 1, '2026-12-05 09:00:00', 'Retorno da dermatite',         NULL,                      'AGENDADA');

-- 6) Procedimentos de cada consulta (relação N:M)
INSERT INTO consulta_procedimento (id_consulta, id_procedimento, quantidade, valor_cobrado) VALUES
  (1, 1, 1, 120.00),
  (1, 3, 1,  95.50),
  (2, 1, 1, 120.00),
  (2, 5, 1,  45.00),
  (3, 2, 1,  80.00),
  (3, 1, 1, 110.00),   -- desconto fictício: valor cobrado difere do valor_base
  (4, 1, 1, 120.00),
  (5, 1, 1, 120.00);

-- ===== Consultas e testes =====

-- ---------------------------------------------------------------------
-- A) CONSULTAS SELECT
-- ---------------------------------------------------------------------

-- A1) Histórico de atendimentos: data/hora, animal, tutor e veterinário
SELECT c.data_hora, a.nome AS animal, t.nome AS tutor,
       v.nome AS veterinario, c.status
FROM consulta AS c
JOIN animal      AS a ON a.id_animal      = c.id_animal
JOIN tutor       AS t ON t.id_tutor       = a.id_tutor
JOIN veterinario AS v ON v.id_veterinario = c.id_veterinario
ORDER BY c.data_hora;

-- A2) Procedimentos associados a cada atendimento
SELECT c.id_consulta, c.data_hora, a.nome AS animal,
       p.nome AS procedimento, cp.quantidade, cp.valor_cobrado
FROM consulta_procedimento AS cp
JOIN consulta     AS c ON c.id_consulta     = cp.id_consulta
JOIN animal       AS a ON a.id_animal       = c.id_animal
JOIN procedimento AS p ON p.id_procedimento = cp.id_procedimento
ORDER BY c.id_consulta, p.nome;

-- A3) Total cobrado por consulta
SELECT c.id_consulta, a.nome AS animal,
       SUM(cp.quantidade * cp.valor_cobrado) AS total_cobrado
FROM consulta AS c
JOIN animal AS a ON a.id_animal = c.id_animal
JOIN consulta_procedimento AS cp ON cp.id_consulta = c.id_consulta
GROUP BY c.id_consulta, a.nome
ORDER BY c.id_consulta;

-- A4) Quantidade de consultas por veterinário (inclui quem não tem nenhuma)
SELECT v.nome AS veterinario, COUNT(c.id_consulta) AS total_consultas
FROM veterinario AS v
LEFT JOIN consulta AS c ON c.id_veterinario = v.id_veterinario
GROUP BY v.id_veterinario, v.nome
ORDER BY total_consultas DESC;

-- A5) Animais de cada tutor
SELECT t.nome AS tutor, a.nome AS animal, a.especie, a.raca
FROM tutor AS t
JOIN animal AS a ON a.id_tutor = t.id_tutor
ORDER BY t.nome, a.nome;

-- A6) Consultas agendadas (ainda não realizadas)
SELECT c.data_hora, a.nome AS animal, v.nome AS veterinario
FROM consulta AS c
JOIN animal AS a ON a.id_animal = c.id_animal
JOIN veterinario AS v ON v.id_veterinario = c.id_veterinario
WHERE c.status = 'AGENDADA'
ORDER BY c.data_hora;

-- ---------------------------------------------------------------------
-- B) TESTES DE INTEGRIDADE (cada comando abaixo DEVE FALHAR no MySQL)
--    Execute um por vez e registre o erro como evidência.
-- ---------------------------------------------------------------------

-- B1) FK: consulta com animal inexistente -> erro 1452
INSERT INTO consulta (id_animal, id_veterinario, data_hora, status)
VALUES (999, 1, '2026-12-10 08:00:00', 'AGENDADA');

-- B2) UNIQUE: veterinário com dois atendimentos no mesmo horário -> erro 1062
INSERT INTO consulta (id_animal, id_veterinario, data_hora, status)
VALUES (2, 1, '2026-11-10 09:00:00', 'AGENDADA');

-- B3) FK RESTRICT: excluir tutor que possui animais -> erro 1451
DELETE FROM tutor WHERE id_tutor = 1;

-- B4) CHECK: status inválido -> erro 3819
INSERT INTO consulta (id_animal, id_veterinario, data_hora, status)
VALUES (2, 3, '2026-12-11 08:00:00', 'EM_ANDAMENTO');

-- B5) CHECK: quantidade zero -> erro 3819
INSERT INTO consulta_procedimento (id_consulta, id_procedimento, quantidade, valor_cobrado)
VALUES (4, 2, 0, 80.00);

-- B6) PK composta: repetir o mesmo procedimento na mesma consulta -> erro 1062
INSERT INTO consulta_procedimento (id_consulta, id_procedimento, quantidade, valor_cobrado)
VALUES (1, 1, 1, 120.00);

-- ---------------------------------------------------------------------
-- C) ALTERAÇÃO SEGURA (somente registros fictícios, WHERE revisado)
--    Confira o alvo com SELECT antes de rodar UPDATE/DELETE.
-- ---------------------------------------------------------------------
SELECT * FROM consulta WHERE id_consulta = 4;            -- confere o alvo
UPDATE consulta
   SET status = 'REALIZADA', diagnostico = 'Rinite leve'
 WHERE id_consulta = 4;                                  -- altera só 1 linha

-- ---------------------------------------------------------------------
-- D) ACESSO SOMENTE LEITURA (orientado pelo docente)
--    Pelo Workbench: Server > Users and Privileges > Add Account.
--    A senha é digitada na tela (NUNCA em script). Em Schema Privileges,
--    marque apenas SELECT para clinica_veterinaria.
--    Equivalente em SQL (sem senha, de propósito; não rodar sem criar a conta):
--
--    GRANT SELECT ON clinica_veterinaria.* TO 'leitura_teste'@'localhost';
--
--    Não altere contas administrativas.
-- ---------------------------------------------------------------------
