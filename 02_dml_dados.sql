-- 1. PAÍSES
INSERT INTO PAIS (NumPais, NomePais, NumClubes) VALUES
(1, 'Brasil', 45),
(2, 'Rússia', 120),
(3, 'Noruega', 30),
(4, 'Índia', 85);

-- 2. HOTÉIS
INSERT INTO HOTEL (NomeHotel, EndHotel, Telefone) VALUES
('Hotel Copacabana Palace', 'Av. Atlântica, 1702', '21-2548-7070'),
('Hotel Fasano SP', 'Rua Vittorio Fasano, 88', '11-3896-4000');

-- 3. SALÕES
INSERT INTO SALAO (IdSal, Capacidade, NomeHotel) VALUES
(10, 150, 'Hotel Copacabana Palace'),
(20, 80, 'Hotel Copacabana Palace'),
(30, 200, 'Hotel Fasano SP');

-- 4. MEIOS DE TRANSMISSÃO DOS SALÕES
INSERT INTO MEIOS_SALAO (IdSal, Meio) VALUES
(10, 'Televisão'),
(10, 'Internet Stream'),
(20, 'Rádio'),
(30, 'Televisão');

-- 5. PARTICIPANTES (101-104 serão Jogadores; 201-202 serão Árbitros)
INSERT INTO PARTICIPANTE (NumAssoc, NomeAssoc, Endereco, TelContato, NumPais) VALUES
(101, 'Rafael Leitão', 'Rua A, 10 - SP', '11-9999-1111', 1),       -- Brasil
(102, 'Magnus Carlsen', 'Oslo St, 5', '47-8888-2222', 3),         -- Noruega
(103, 'Viswanathan Anand', 'Chennai Rd, 9', '91-7777-3333', 4),   -- Índia
(104, 'Luis Paulo Supi', 'Av. Paulista, 500', '11-9999-4444', 1), -- Brasil
(201, 'Ian Nepomniachtchi', 'Moscow Sq, 1', '7-6666-5555', 2),    -- Rússia (Árbitro)
(202, 'Gukesh Dommaraju', 'Delhi Ave, 12', '91-5555-6666', 4);    -- Índia (Árbitro)

-- 6. JOGADORES
INSERT INTO JOGADOR (NumAssoc, Nivel) VALUES
(101, 9),
(102, 10),
(103, 9),
(104, 8);

-- 7. ÁRBITROS
INSERT INTO ARBITRO (NumAssoc) VALUES
(201),
(202);

-- 8. HISTÓRICO DE PARTICIPAÇÃO EM CAMPEONATOS (Para Consulta 4: quem foi Jogador e Árbitro)
INSERT INTO PARTICIPACAO_CAMPEONATO (NumAssoc, NomeCamp, TipoPart) VALUES
(201, 'Mundial 2022', 'Jogador'),   -- Ian já foi Jogador no passado e agora é Árbitro!
(201, 'Mundial 2026', 'Árbitro'),
(103, 'Copa do Mundo 2021', 'Árbitro'), -- Anand já foi Árbitro e agora é Jogador!
(103, 'Mundial 2026', 'Jogador'),
(101, 'Mundial 2026', 'Jogador'),
(102, 'Mundial 2026', 'Jogador'),
(104, 'Mundial 2026', 'Jogador'),
(202, 'Mundial 2026', 'Árbitro');

-- 9. ACOMODAÇÕES (Para Consulta 3: jogadores hospedados no mesmo hotel dos jogos)
INSERT INTO ACOMODACAO (NumAssoc, NomeHotel, DataEntrada, DataSaida) VALUES
(101, 'Hotel Copacabana Palace', '2026-10-01', '2026-10-15'), -- Rafael fica no Copacabana e só joga lá
(102, 'Hotel Fasano SP', '2026-10-01', '2026-10-15'),         -- Magnus fica no Fasano, mas joga no Copacabana
(103, 'Hotel Fasano SP', '2026-10-01', '2026-10-15'),
(104, 'Hotel Copacabana Palace', '2026-10-01', '2026-10-15'),
(201, 'Hotel Copacabana Palace', '2026-10-01', '2026-10-15'),
(202, 'Hotel Fasano SP', '2026-10-01', '2026-10-15');

-- 10. JOGOS (Respeitando: árbitro de país diferente dos jogadores, 1 jogo por sala/dia, entradas <= capacidade)
INSERT INTO JOGO (CodJogo, NumAssoc, IdSal, EntradasVendidas, Ano, Mes, Dia) VALUES
(1, 201, 10, 120, 2026, 10, 05), -- Salão 10 (Copacabana), Árbitro 201 (Rússia)
(2, 201, 20, 75,  2026, 10, 06), -- Salão 20 (Copacabana), Árbitro 201 (Rússia)
(3, 202, 30, 180, 2026, 10, 07); -- Salão 30 (Fasano), Árbitro 202 (Índia)

-- 11. JOGA (Exatamente 2 jogadores por jogo, 1 Branco e 1 Preto)
INSERT INTO JOGA (NumAssoc, CodJogo, Cor) VALUES
(101, 1, 'Branco'), -- Rafael (Brasil) vs Magnus (Noruega) no Copacabana
(102, 1, 'Preto'),
(101, 2, 'Preto'),  -- Rafael (Brasil) vs Anand (Índia) no Copacabana
(103, 2, 'Branco'),
(104, 3, 'Branco'), -- Supi (Brasil) vs Magnus (Noruega) no Fasano (Árbitro 202 é da Índia - OK!)
(102, 3, 'Preto');

-- 12. MOVIMENTOS (Pelo menos 1 movimento por jogo)
INSERT INTO MOVIMENTO (CodJogo, IdMov, Jogada, Comentario) VALUES
(1, 1, 'e4', 'Abertura clássica do peão do rei'),
(1, 2, 'c5', 'Defesa Siciliana'),
(2, 1, 'd4', 'Abertura do peão da dama'),
(3, 1, 'Nf3', 'Abertura Réti');