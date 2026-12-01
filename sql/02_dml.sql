-- =====================================================================
-- Arquivo: 02_dml.sql  ->  dados FICTÍCIOS (ordem respeitando as FKs)
-- Equipe: Resiliência (Davi, Paulo e Ruan)
-- Telefones, e-mails e CRMVs são inventados.
-- =====================================================================
USE clinica_veterinaria;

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
