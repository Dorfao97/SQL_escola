CREATE DATABASE Rodolfo_escola;

create table Disciplina
(	Sigla char(3) not null,
	Nome varchar(80) not null,
	Ementa varchar(200) not null,
	Carga_horaria int not null,

	constraint pk_sigla primary key(Sigla)
);

create table Matricula
(	Codigo int not null,
	Ano varchar(20) not null,
	Semestre varchar(25) not null,
	Status_matricula varchar(20) not null,

	constraint pk_codigo primary key(Codigo)
);

create table Aluno
(	Ra int not null,
	Nome varchar(100) not null,
	Cpf char(14) not null,
	
	constraint pk_ra primary key(Ra),
	constraint uq_cpf unique(Cpf)
);

create table Aluno_fone
(	Numero int not null,
	Tipo varchar(35),

	constraint pk_numero primary key(Numero)
);

create table Disciplina_matricula
(	Id int identity(1,1) not null,
	Falta int null,
	Nota1 float not null,
	Nota2 float not null,
	Sub float null,
	Media_final float null,
	Situacao varchar(20) null,

	constraint pk_id primary key(Id)
);

--Ligar Aluno_fone com Aluno (Um aluno tem vários telefones)
ALTER TABLE Aluno_fone
ADD Ra_Aluno INT NOT NULL;

ALTER TABLE Aluno_fone
ADD CONSTRAINT fk_alunofone_aluno
FOREIGN KEY (Ra_Aluno) REFERENCES Aluno (Ra);

--Ligar Matricula com Aluno (Um aluno faz várias matrículas)
ALTER TABLE Matricula
ADD Ra_Aluno INT NOT NULL;

ALTER TABLE Matricula
ADD CONSTRAINT fk_matricula_aluno
FOREIGN KEY (Ra_Aluno) REFERENCES Aluno (Ra);

--Ligar Disciplina_matricula com Matricula e Disciplina
ALTER TABLE Disciplina_matricula
ADD Codigo_Matricula INT NOT NULL,
    Sigla_Disciplina CHAR(3) NOT NULL;

ALTER TABLE Disciplina_matricula
ADD CONSTRAINT fk_discmat_matricula
FOREIGN KEY (Codigo_Matricula) REFERENCES Matricula (Codigo);

ALTER TABLE Disciplina_matricula
ADD CONSTRAINT fk_discmat_disciplina
FOREIGN KEY (Sigla_Disciplina) REFERENCES Disciplina (Sigla);

--Remove a chave primária antiga (que era só o Numero)
ALTER TABLE Aluno_fone
DROP CONSTRAINT pk_numero;

--Muda Numero de INT para VARCHAR(15)
ALTER TABLE Aluno_fone
ALTER COLUMN Numero VARCHAR(15) NOT NULL;

--Cria a nova chave primária composta (Ra_Aluno + Numero)
ALTER TABLE Aluno_fone
ADD CONSTRAINT pk_alunofone PRIMARY KEY (Ra_Aluno, Numero);

select * from Aluno_fone;
sp_help aluno_fone;

--Inserindo 3 Alunos (Tabela Pai - sem IDENTITY, então informamos o Ra)
INSERT INTO Aluno (Ra, Nome, Cpf) VALUES
(1001, 'Ana Carolina Souza', '111.222.333-44'),
(1002, 'Bruno Henrique Lima', '222.333.444-55'),
(1003, 'Carla Mendes Oliveira', '333.444.555-66');

--Inserindo Telefones dos Alunos (Depende de Aluno)
INSERT INTO Aluno_fone (Ra_Aluno, Numero, Tipo) VALUES
(1001, '(16) 99111-1111', 'Celular'),
(1001, '(16) 3333-1111', 'Residencial'),
(1002, '(16) 99222-2222', 'Celular'),
(1003, '(16) 99333-3333', 'Celular');

--Inserindo 7 Disciplinas (Tabela Pai)
INSERT INTO Disciplina (Sigla, Nome, Ementa, Carga_horaria) VALUES
('BDD', 'Banco de Dados', 'Modelagem conceitual, lógica, física e linguagem SQL.', 80),
('ALG', 'Algoritmos e Lógica', 'Estruturas condicionais, laços de repetição e vetores.', 80),
('POO', 'Programação Orientada a Objetos', 'Classes, objetos, herança, polimorfismo e encapsulamento.', 80),
('ENG', 'Engenharia de Software', 'Ciclo de vida de software, requisitos e metodologias ágeis.', 60),
('RED', 'Redes de Computadores', 'Modelo OSI, TCP/IP, roteamento e protocolos de rede.', 60),
('SOP', 'Sistemas Operacionais', 'Gerência de processos, memória, arquivos e sistemas Linux/Windows.', 60),
('WEB', 'Desenvolvimento Web', 'HTML5, CSS3, JavaScript e integração com APIs.', 80);

--Inserindo 3 Matrículas, uma para cada aluno (Depende de Aluno)
INSERT INTO Matricula (Codigo, Ano, Semestre, Status_matricula, Ra_Aluno) VALUES
(202601, '2026', '1º Semestre', 'Ativa', 1001),
(202602, '2026', '1º Semestre', 'Ativa', 1002),
(202603, '2026', '1º Semestre', 'Ativa', 1003);

INSERT INTO Disciplina_matricula (Codigo_Matricula, Sigla_Disciplina, Falta, Nota1, Nota2, Sub, Media_final, Situacao) VALUES
-- Matrícula 202601 (Ana Carolina) - 3 disciplinas
(202601, 'BDD', 2, 8.5, 9.0, NULL, 8.75, 'Aprovado'),
(202601, 'ALG', 0, 7.0, 8.0, NULL, 7.50, 'Aprovado'),
(202601, 'ENG', 4, 6.0, 6.5, NULL, 6.25, 'Aprovado'),

-- Matrícula 202602 (Bruno Henrique) - 3 disciplinas
(202602, 'BDD', 6, 4.0, 5.0, 7.0, 6.00, 'Aprovado'),
(202602, 'POO', 2, 9.0, 9.5, NULL, 9.25, 'Aprovado'),
(202602, 'RED', 10, 3.5, 4.0, 4.5, 4.25, 'Reprovado'),

-- Matrícula 202603 (Carla Mendes) - 3 disciplinas
(202603, 'SOP', 0, 8.0, 8.0, NULL, 8.00, 'Aprovado'),
(202603, 'WEB', 2, 9.5, 9.0, NULL, 9.25, 'Aprovado'),
(202603, 'POO', 4, 7.5, 6.5, NULL, 7.00, 'Aprovado');


SELECT 
    a.Ra,
    a.Nome AS Aluno,
    m.Codigo AS Matricula,
    d.Sigla,
    d.Nome AS Disciplina,
    dm.Nota1,
    dm.Nota2,
    dm.Media_final,
    dm.Situacao
FROM Disciplina_matricula dm
INNER JOIN Matricula m ON dm.Codigo_Matricula = m.Codigo
INNER JOIN Aluno a ON m.Ra_Aluno = a.Ra
INNER JOIN Disciplina d ON dm.Sigla_Disciplina = d.Sigla;
