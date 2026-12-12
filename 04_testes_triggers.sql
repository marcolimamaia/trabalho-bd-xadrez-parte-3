-- Restrição 1: inserir 3º jogador no jogo 1
INSERT INTO JOGA (NumAssoc, CodJogo, Cor) VALUES (104, 1, 'Branco');

-- Restrição 1: remover jogador deixando jogo com menos de 2
DELETE FROM JOGA WHERE NumAssoc = 101 AND CodJogo = 1;

-- Restrição 2: árbitro 202 (Índia) no jogo 2 com jogador 103 (Índia)
UPDATE JOGO SET NumAssoc = 202 WHERE CodJogo = 2;

-- Restrição 3: adicionar jogador sem jogo
BEGIN;
INSERT INTO PARTICIPANTE (NumAssoc, NomeAssoc, Endereco, TelContato, NumPais) VALUES (105, 'Jogador Teste', 'Rua B, 20', '11-9999-9999', 1);
INSERT INTO JOGADOR (NumAssoc, Nivel) VALUES (105, 7);
COMMIT;

-- Restrição 3: apagar único jogo do árbitro 202
DELETE FROM JOGO WHERE CodJogo = 3;

-- Restrição 4: vender 100 entradas no salão 20 (capacidade 80)
UPDATE JOGO SET EntradasVendidas = 100 WHERE CodJogo = 2;

-- Restrição 5: apagar único movimento do jogo 2
DELETE FROM MOVIMENTO WHERE CodJogo = 2 AND IdMov = 1;

-- Restrição 5: criar jogo sem movimento
INSERT INTO JOGO (CodJogo, NumAssoc, IdSal, EntradasVendidas, Ano, Mes, Dia)
VALUES (99, 201, 10, 50, 2026, 10, 20);
