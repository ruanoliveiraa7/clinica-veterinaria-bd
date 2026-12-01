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
