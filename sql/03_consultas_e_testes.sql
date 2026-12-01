-- =====================================================================
-- Arquivo: 03_consultas_e_testes.sql
-- Consultas SELECT, testes de integridade e boas práticas de acesso.
-- Equipe: Resiliência (Davi, Paulo e Ruan)
-- =====================================================================
USE clinica_veterinaria;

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
