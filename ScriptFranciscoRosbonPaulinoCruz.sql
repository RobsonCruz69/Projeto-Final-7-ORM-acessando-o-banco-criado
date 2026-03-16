/*
   PROJETO FINAL: SISTEMA DE BIBLIOTECA PESSOAL DIGITAL
   ALUNO: Francisco Robson Paulino Cruz
   DISCIPLINA: Banco de Dados
   INSTITUIÇÃO: UFCA
   
   
   OBJETIVO: Criação do esquema físico (DDL) para PostgreSQL.
*/

-- 1. Limpeza inicial (Garante que o script possa ser re-executado sem erros)
DROP TABLE IF EXISTS item_colecao CASCADE;
DROP TABLE IF EXISTS colecao CASCADE;
DROP TABLE IF EXISTS anotacao CASCADE;
DROP TABLE IF EXISTS publicacao CASCADE;
DROP TABLE IF EXISTS genero CASCADE;
DROP TABLE IF EXISTS autor CASCADE;
DROP TABLE IF EXISTS usuario CASCADE;

-- 2. Tabela USUARIO (Entidade Forte/Independente)
CREATE TABLE usuario (
    id_usuario SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(50) NOT NULL,
    meta_anual_leitura INTEGER DEFAULT 0,
    limite_paginas_simultaneas INTEGER DEFAULT 100,
    genero_favorito VARCHAR(50)
);

-- 3. Tabela AUTOR (Entidade Forte/Independente)
CREATE TABLE autor (
    id_autor SERIAL PRIMARY KEY,
    nome_autor VARCHAR(100) NOT NULL,
    nacionalidade VARCHAR(50)
);

-- 4. Tabela GENERO (Entidade Forte/Independente)
CREATE TABLE genero (
    id_genero SERIAL PRIMARY KEY,
    descricao VARCHAR(50) NOT NULL UNIQUE
);

-- 5. Tabela PUBLICACAO (Depende de Usuario, Autor e Genero)
CREATE TABLE publicacao (
    id_publicacao SERIAL PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    ano_publicacao INTEGER CHECK (ano_publicacao > 0),
    num_paginas INTEGER CHECK (num_paginas > 0),
    tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('Livro', 'Revista')),
    status VARCHAR(20) DEFAULT 'Nao Lido' CHECK (status IN ('Lido', 'Lendo', 'Nao Lido')),
    nota_avaliacao NUMERIC(3,1) CHECK (nota_avaliacao >= 0 AND nota_avaliacao <= 10),
    data_inclusao DATE DEFAULT CURRENT_DATE,
    data_inicio_leitura DATE,
    data_termino_leitura DATE,
    
    -- Chaves Estrangeiras
    id_usuario INTEGER NOT NULL,
    id_autor INTEGER NOT NULL,
    id_genero INTEGER NOT NULL,
    
    -- Definição das Constraints de FK
    CONSTRAINT fk_publicacao_usuario FOREIGN KEY (id_usuario) 
        REFERENCES usuario(id_usuario) 
        ON DELETE CASCADE, -- Se apagar o usuário, apaga suas publicações
        
    CONSTRAINT fk_publicacao_autor FOREIGN KEY (id_autor) 
        REFERENCES autor(id_autor) 
        ON DELETE RESTRICT, -- Não pode apagar autor se ele tiver livros cadastrados
        
    CONSTRAINT fk_publicacao_genero FOREIGN KEY (id_genero) 
        REFERENCES genero(id_genero) 
        ON DELETE RESTRICT
);

-- 6. Tabela ANOTACAO (Depende de Publicacao)
CREATE TABLE anotacao (
    id_anotacao SERIAL PRIMARY KEY,
    texto_conteudo TEXT NOT NULL,
    trecho_referencia VARCHAR(255),
    pagina_referencia INTEGER,
    data_criacao DATE DEFAULT CURRENT_DATE,
    
    -- Chave Estrangeira
    id_publicacao INTEGER NOT NULL,
    
    CONSTRAINT fk_anotacao_publicacao FOREIGN KEY (id_publicacao)
        REFERENCES publicacao(id_publicacao)
        ON DELETE CASCADE -- Se apagar o livro, as anotações somem
);

-- 7. Tabela COLECAO (Depende de Usuario)
CREATE TABLE colecao (
    id_colecao SERIAL PRIMARY KEY,
    nome_colecao VARCHAR(50) NOT NULL,
    descricao VARCHAR(200),
    data_criacao DATE DEFAULT CURRENT_DATE,
    
    -- Chave Estrangeira
    id_usuario INTEGER NOT NULL,
    
    CONSTRAINT fk_colecao_usuario FOREIGN KEY (id_usuario)
        REFERENCES usuario(id_usuario)
        ON DELETE CASCADE
);

-- 8. Tabela ITEM_COLECAO (Associativa: Resolve N:N entre Publicacao e Colecao)
CREATE TABLE item_colecao (
    id_item SERIAL PRIMARY KEY,
    
    -- Chaves Estrangeiras
    id_colecao INTEGER NOT NULL,
    id_publicacao INTEGER NOT NULL,
    
    CONSTRAINT fk_item_colecao FOREIGN KEY (id_colecao)
        REFERENCES colecao(id_colecao)
        ON DELETE CASCADE,
        
    CONSTRAINT fk_item_publicacao FOREIGN KEY (id_publicacao)
        REFERENCES publicacao(id_publicacao)
        ON DELETE CASCADE,
        
    -- Garante que o mesmo livro não seja adicionado duas vezes na mesma coleção
    CONSTRAINT unique_livro_na_colecao UNIQUE (id_colecao, id_publicacao)
);