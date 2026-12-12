-- Restrição 1: exatamente 2 jogadores por jogo

-- bloqueia inserção de um 3º jogador
CREATE OR REPLACE FUNCTION fn_bloquear_terceiro_jogador()
RETURNS TRIGGER AS $$
DECLARE
    v_qtd_jogadores INT;
BEGIN
    SELECT COUNT(*) INTO v_qtd_jogadores
    FROM JOGA
    WHERE CodJogo = NEW.CodJogo;

    IF v_qtd_jogadores >= 2 THEN
        RAISE EXCEPTION 'Erro (Restrição 1): O jogo % já possui 2 jogadores cadastrados.', NEW.CodJogo;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_bloquear_terceiro_jogador ON JOGA;
CREATE TRIGGER trg_bloquear_terceiro_jogador
BEFORE INSERT ON JOGA
FOR EACH ROW
EXECUTE FUNCTION fn_bloquear_terceiro_jogador();

-- bloqueia exclusão se deixar o jogo com menos de 2 jogadores
CREATE OR REPLACE FUNCTION fn_impedir_jogo_sem_dois_jogadores()
RETURNS TRIGGER AS $$
DECLARE
    v_jogo_existe BOOLEAN;
BEGIN
    SELECT EXISTS(SELECT 1 FROM JOGO WHERE CodJogo = OLD.CodJogo) INTO v_jogo_existe;

    IF v_jogo_existe THEN
        RAISE EXCEPTION 'Erro (Restrição 1): Não é possível remover o jogador % pois o jogo % ficaria com menos de 2 jogadores.',
            OLD.NumAssoc, OLD.CodJogo;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_impedir_jogo_sem_dois_jogadores ON JOGA;
CREATE TRIGGER trg_impedir_jogo_sem_dois_jogadores
AFTER DELETE ON JOGA
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_jogo_sem_dois_jogadores();


-- Restrição 2: árbitro de país diferente dos jogadores

-- valida ao inserir ou alterar jogador em JOGA
CREATE OR REPLACE FUNCTION fn_validar_pais_arbitro_em_joga()
RETURNS TRIGGER AS $$
DECLARE
    v_pais_jogador INT;
    v_pais_arbitro INT;
BEGIN
    SELECT NumPais INTO v_pais_jogador
    FROM PARTICIPANTE
    WHERE NumAssoc = NEW.NumAssoc;

    SELECT p.NumPais INTO v_pais_arbitro
    FROM JOGO j
    JOIN PARTICIPANTE p ON j.NumAssoc = p.NumAssoc
    WHERE j.CodJogo = NEW.CodJogo;

    IF v_pais_jogador = v_pais_arbitro THEN
        RAISE EXCEPTION 'Erro (Restrição 2): O jogador % pertence ao mesmo país (%) do árbitro do jogo %.',
            NEW.NumAssoc, v_pais_jogador, NEW.CodJogo;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_pais_arbitro_em_joga ON JOGA;
CREATE TRIGGER trg_validar_pais_arbitro_em_joga
BEFORE INSERT OR UPDATE OF NumAssoc, CodJogo ON JOGA
FOR EACH ROW
EXECUTE FUNCTION fn_validar_pais_arbitro_em_joga();

-- valida ao alterar árbitro em JOGO
CREATE OR REPLACE FUNCTION fn_validar_pais_arbitro_em_jogo()
RETURNS TRIGGER AS $$
DECLARE
    v_pais_arbitro INT;
BEGIN
    SELECT NumPais INTO v_pais_arbitro
    FROM PARTICIPANTE
    WHERE NumAssoc = NEW.NumAssoc;

    IF EXISTS (
        SELECT 1
        FROM JOGA jg
        JOIN PARTICIPANTE p ON jg.NumAssoc = p.NumAssoc
        WHERE jg.CodJogo = NEW.CodJogo
          AND p.NumPais = v_pais_arbitro
    ) THEN
        RAISE EXCEPTION 'Erro (Restrição 2): O árbitro % pertence ao mesmo país (%) de um dos jogadores do jogo %.',
            NEW.NumAssoc, v_pais_arbitro, NEW.CodJogo;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_pais_arbitro_em_jogo ON JOGO;
CREATE TRIGGER trg_validar_pais_arbitro_em_jogo
BEFORE UPDATE OF NumAssoc ON JOGO
FOR EACH ROW
EXECUTE FUNCTION fn_validar_pais_arbitro_em_jogo();


-- Restrição 3: participação mínima de 1 jogo por jogador e árbitro

-- valida jogador com pelo menos 1 jogo
CREATE OR REPLACE FUNCTION fn_validar_jogador_tem_jogo()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM JOGA WHERE NumAssoc = NEW.NumAssoc) THEN
        RAISE EXCEPTION 'Erro (Restrição 3): O jogador % deve participar de pelo menos 1 jogo.', NEW.NumAssoc;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_jogador_tem_jogo ON JOGADOR;
CREATE CONSTRAINT TRIGGER trg_validar_jogador_tem_jogo
AFTER INSERT ON JOGADOR
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_validar_jogador_tem_jogo();

-- valida árbitro com pelo menos 1 jogo
CREATE OR REPLACE FUNCTION fn_validar_arbitro_tem_jogo()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM JOGO WHERE NumAssoc = NEW.NumAssoc) THEN
        RAISE EXCEPTION 'Erro (Restrição 3): O árbitro % deve arbitrar pelo menos 1 jogo.', NEW.NumAssoc;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_arbitro_tem_jogo ON ARBITRO;
CREATE CONSTRAINT TRIGGER trg_validar_arbitro_tem_jogo
AFTER INSERT ON ARBITRO
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_validar_arbitro_tem_jogo();

-- impede deixar árbitro sem jogos ao apagar ou alterar JOGO
CREATE OR REPLACE FUNCTION fn_impedir_arbitro_sem_jogo()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM ARBITRO WHERE NumAssoc = OLD.NumAssoc)
       AND NOT EXISTS (SELECT 1 FROM JOGO WHERE NumAssoc = OLD.NumAssoc) THEN
        RAISE EXCEPTION 'Erro (Restrição 3): O árbitro % não pode ficar sem nenhum jogo arbitrado.', OLD.NumAssoc;
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_impedir_arbitro_sem_jogo ON JOGO;
CREATE CONSTRAINT TRIGGER trg_impedir_arbitro_sem_jogo
AFTER DELETE OR UPDATE OF NumAssoc ON JOGO
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_arbitro_sem_jogo();


-- Restrição 4: entradas vendidas <= capacidade do salão

CREATE OR REPLACE FUNCTION fn_validar_capacidade_salao()
RETURNS TRIGGER AS $$
DECLARE
    v_capacidade INT;
BEGIN
    SELECT Capacidade INTO v_capacidade
    FROM SALAO
    WHERE IdSal = NEW.IdSal;

    IF NEW.EntradasVendidas > v_capacidade THEN
        RAISE EXCEPTION 'Erro (Restrição 4): Entradas vendidas (%) excedem a capacidade máxima do salão % (%).',
            NEW.EntradasVendidas, NEW.IdSal, v_capacidade;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_capacidade_salao ON JOGO;
CREATE TRIGGER trg_validar_capacidade_salao
BEFORE INSERT OR UPDATE OF EntradasVendidas, IdSal ON JOGO
FOR EACH ROW
EXECUTE FUNCTION fn_validar_capacidade_salao();


-- Restrição 5: pelo menos 1 movimento por jogo

-- valida jogo novo com pelo menos 1 movimento
CREATE OR REPLACE FUNCTION fn_validar_jogo_com_movimento()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM MOVIMENTO WHERE CodJogo = NEW.CodJogo) THEN
        RAISE EXCEPTION 'Erro (Restrição 5): O jogo % precisa ter pelo menos 1 movimento cadastrado.', NEW.CodJogo;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_jogo_com_movimento ON JOGO;
CREATE CONSTRAINT TRIGGER trg_validar_jogo_com_movimento
AFTER INSERT ON JOGO
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_validar_jogo_com_movimento();

-- impede excluir o último movimento de um jogo
CREATE OR REPLACE FUNCTION fn_impedir_jogo_sem_movimento()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM JOGO WHERE CodJogo = OLD.CodJogo)
       AND NOT EXISTS (SELECT 1 FROM MOVIMENTO WHERE CodJogo = OLD.CodJogo) THEN
        RAISE EXCEPTION 'Erro (Restrição 5): Não é possível excluir o último movimento do jogo %.', OLD.CodJogo;
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_impedir_jogo_sem_movimento ON MOVIMENTO;
CREATE CONSTRAINT TRIGGER trg_impedir_jogo_sem_movimento
AFTER DELETE ON MOVIMENTO
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_jogo_sem_movimento();
