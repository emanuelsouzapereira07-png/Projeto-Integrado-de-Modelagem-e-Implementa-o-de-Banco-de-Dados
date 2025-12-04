CREATE TABLE TipoUsuario (
    tipousuario_id SERIAL PRIMARY KEY,
    tipousuario_descricao VARCHAR(20) NOT NULL
);

CREATE TABLE Usuario (
    usuario_id SERIAL PRIMARY KEY,
    usuario_nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(11) UNIQUE NOT NULL,
    email VARCHAR(50) UNIQUE NOT NULL,
    senha VARCHAR(20) NOT NULL,
    fk_tipousuario_id INT NOT NULL REFERENCES TipoUsuario(tipousuario_id)
);

CREATE TABLE StatusRequisicao (
    statusrequisicao_id SERIAL PRIMARY KEY,
    statusrequisicao_descricao VARCHAR(30) NOT NULL
);

CREATE TABLE SensibilidadeTemperatura (
    sensibilidadetemperatura_id SERIAL PRIMARY KEY,
    categoria VARCHAR(30) NOT NULL,
    transporte_especial BOOLEAN NOT NULL,
    temperatura_max DECIMAL(5, 2) NOT NULL,
    temperatura_min DECIMAL(5, 2) NOT NULL
);

CREATE TABLE Medicamento (
    medicamento_id SERIAL PRIMARY KEY,
    medicamento_nome VARCHAR(60) NOT NULL,
    tarja VARCHAR(20),
    quantidade_caixa INT NOT NULL,
    lote VARCHAR(40) NOT NULL,
    marca VARCHAR(60),
    validade DATE NOT NULL,
    fk_sensibilidadetemperatura_id INT REFERENCES SensibilidadeTemperatura(sensibilidadetemperatura_id)
);

CREATE TABLE Requisicao (
    requisicao_id SERIAL PRIMARY KEY,
    data_entrega TIMESTAMP,
    data_pedido TIMESTAMP NOT NULL,
    fk_usuarioprefeitura_id INT NOT NULL REFERENCES Usuario(usuario_id),
    fk_statusrequisicao_id INT NOT NULL REFERENCES StatusRequisicao(statusrequisicao_id)
);

CREATE TABLE Controle_Despacho (
    controle_despacho_id SERIAL PRIMARY KEY,
    fk_usuariocoordenaria_id INT NOT NULL REFERENCES Usuario(usuario_id),
    fk_requisicao_id INT NOT NULL REFERENCES Requisicao(requisicao_id),
    controle_despacho_data TIMESTAMP NOT NULL
);

CREATE TABLE Observacao (
    observacao_id SERIAL PRIMARY KEY,
    data_observacao TIMESTAMP NOT NULL,
    observacao_mensagem TEXT NOT NULL,
    fk_requisicao_id INT NOT NULL REFERENCES Requisicao(requisicao_id),
    fk_usuario_id INT NOT NULL REFERENCES Usuario(usuario_id)
);

CREATE TABLE RequisicaoMedicamento (
    fk_medicamento_id INT NOT NULL REFERENCES Medicamento(medicamento_id),
    fk_requisicao_id INT NOT NULL REFERENCES Requisicao(requisicao_id),
    quantidade INT NOT NULL,
    PRIMARY KEY (fk_medicamento_id, fk_requisicao_id)
);

CREATE TABLE StatusSolicitacao (
    statussolicitacao_id SERIAL PRIMARY KEY,
    descricao VARCHAR(20) NOT NULL
);

CREATE TABLE Solicitacao (
    solicitacao_id SERIAL PRIMARY KEY,
    mensagem TEXT NOT NULL,
    data_envio TIMESTAMP NOT NULL,
    data_despacho TIMESTAMP,
    fk_usuarioprefeitura_id INT NOT NULL REFERENCES Usuario(usuario_id),
    fk_usuarioadm_id INT NOT NULL REFERENCES Usuario(usuario_id),
    fk_statussolicitacao_id INT NOT NULL REFERENCES StatusSolicitacao(statussolicitacao_id)
);

CREATE TABLE StatusNotificacao (
    statusnotificacao_id SERIAL PRIMARY KEY,
    descricao VARCHAR(50) NOT NULL
);

CREATE TABLE Notificacao (
    notificacao_id SERIAL PRIMARY KEY,
    data TIMESTAMP NOT NULL,
    fk_statusnotificacao_id INT NOT NULL REFERENCES StatusNotificacao(statusnotificacao_id),
	fk_usuario_id INT REFERENCES Usuario(usuario_id)
);

-- Populando as tabelas
INSERT INTO TipoUsuario(tipousuario_descricao) VALUES ('Prefeitura'), ('Coordenadoria'), ('Administrador');
--SELECT * FROM TIPOUSUARIO

INSERT INTO Usuario(usuario_nome, cpf, email, senha, fk_tipousuario_id) VALUES
	('Aragorn filho de Arathorn neto de Arador', '01102203344', 'passolargo@gmail.com', 'gondor', 1),
	('Arathorn filho de Arador', '02203304455', 'estel@hotmail.com', 'rohan', 2),
	('Arador', '03304405566', 'elessar@yahoo.com.br', 'valfenda',3);
--SELECT * FROM USUARIO

INSERT INTO StatusRequisicao (statusrequisicao_descricao) VALUES ('Em Análise'), ('Em Andamento'), ('Entregue'), ('Cancelada');
--SELECT * FROM STATUSREQUISICAO

INSERT INTO Requisicao (data_entrega, data_pedido, fk_usuarioprefeitura_id, fk_statusrequisicao_id) VALUES 
	(NULL, now(), 1, 1),
	('2024-12-01 10:00:00', '2024-11-25 14:00:00', 1, 2);
--SELECT * FROM REQUISICAO

INSERT INTO StatusNotificacao (descricao) VALUES ('Enviada'), ('Lida');
--SELECT * FROM STATUSNOTIFICACAO

INSERT INTO Notificacao (data, fk_statusnotificacao_id, fk_usuario_id, mensagem) VALUES 
	('2024-11-26 15:00:00', 1, 1, 'O status de sua requisição foi alterada'),
	('2024-11-26 16:00:00', 2, 2, 'Requisição recebida'),
	('2024-11-27 09:00:00', 1, 3, 'Solicitação recebida');
--SELECT * FROM NOTIFICACAO

INSERT INTO SensibilidadeTemperatura (categoria, transporte_especial, temperatura_max, temperatura_min) VALUES
	('Termolábil', TRUE, 8.0, 2.0),
	('Termoestável', FALSE, 25.0, 15.0);
--SELECT * FROM SENSIBILIDADETEMPERATURA

INSERT INTO Medicamento (medicamento_nome, tarja, quantidade_caixa, lote, marca, validade, fk_sensibilidadetemperatura_id) VALUES 
	('Semente dos Deuses', 'Amarela', 1, 'L202311', 'MestreKarin', '2025-12-31', 2),
	('Soro Super-Soldado', 'Preta', 1, 'V202312', 'Stark', '2024-06-30', 1);
--SELECT * FROM MEDICAMENTO

INSERT INTO RequisicaoMedicamento (fk_medicamento_id, fk_requisicao_id, quantidade) VALUES 
	(1, 1, 20),
	(2, 2, 10);

--Consultas
--Descriçao: Consulta para buscar as requisições feitas por cada usuário, agrupando por status
SELECT u.usuario_nome, s.statusrequisicao_descricao AS status, count(r.requisicao_id) AS total_requisicoes FROM Usuario u
	INNER JOIN Requisicao r ON u.usuario_id = r.fk_usuarioprefeitura_id
	INNER JOIN StatusRequisicao s ON r.fk_statusrequisicao_id = s.statusrequisicao_id
	GROUP BY u.usuario_nome, s.statusrequisicao_descricao
	ORDER BY u.usuario_nome

--Descriçao: Consulta os medicamentos registrados no banco de dados e os cuidados com temperatura
SELECT m.medicamento_nome, m.tarja, m.quantidade_caixa, m.lote, m.marca, m.validade, st.categoria AS sensibilidade_categoria, 
	CASE
		WHEN st.transporte_especial = true THEN 'caixa de isopor'
		ELSE 'caixa de papelao'
	END AS transporte, 
	st.temperatura_max, st.temperatura_min FROM Medicamento AS m
	INNER JOIN SensibilidadeTemperatura AS st ON m.fk_sensibilidadetemperatura_id = st.sensibilidadetemperatura_id
	ORDER BY m.medicamento_nome;

--Descriçao: Consulta para visualizar as informaçoes basicas dos usuarios -> poderia ser uma view
SELECT u.usuario_id AS id, u.usuario_nome AS nome, u.email, tu.tipousuario_descricao AS tipo_usuario FROM Usuario AS u
	INNER JOIN TipoUsuario AS tu ON u.fk_tipousuario_id = tu.tipousuario_id;

--View:
--Justificativa: A view concentra as informações referentes as requisicoes, trazendo o nome do solicitante e as informações da tabela requisicao, medicamento e statusrequisicao e da intermediaria requisicaomedicamento
CREATE VIEW view_requisicoes_medicamentos AS (
	SELECT r.requisicao_id, r.data_pedido, coalesce(r.data_entrega::text, '-') AS data_entrega, u.usuario_nome AS solicitante, m.medicamento_nome AS medicamento, m.quantidade_caixa, rm.quantidade AS quantidade_solicitada, sr.statusrequisicao_descricao AS status_requisicao  FROM Requisicao AS r
		INNER JOIN Usuario AS u ON r.fk_usuarioprefeitura_id = u.usuario_id
		INNER JOIN RequisicaoMedicamento AS rm ON r.requisicao_id = rm.fk_requisicao_id
		INNER JOIN Medicamento AS m ON rm.fk_medicamento_id = m.medicamento_id
	    INNER JOIN StatusRequisicao AS sr ON r.fk_statusrequisicao_id = sr.statusrequisicao_id
		ORDER BY r.requisicao_id);
		
--Index:
--Justificativa: O nome do medicamento ser um indice é útil pois quando o usuario estiver escolhendo quais medicamentos necessita, poderá utilizar o nome para pesquisar. Desse modo, o nome do medicamento pode ser usado em um where para filtrar mais rapidamente. Além disso, é uma coluna que não costuma se repetir tanto, mesmo com um grande número de medicamentos
CREATE INDEX idx_med_nome ON Medicamento (medicamento_nome);
