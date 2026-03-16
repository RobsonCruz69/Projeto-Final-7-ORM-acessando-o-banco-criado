# Projeto Final 7 - Biblioteca Pessoal Digital (ORM)

Este projeto utiliza Python e SQLAlchemy para mapear e interagir com o banco de dados PostgreSQL do sistema de Biblioteca Pessoal.

## Requisitos
- Python 3.x
- PostgreSQL instalado e rodando
- Banco de dados previamente populado com o script DDL/DML das etapas anteriores.

## Como Configurar e Executar
1. Instale as dependências executando o comando no terminal:
   `pip install sqlalchemy psycopg2-binary`

2. O arquivo `main.py` está configurado para conectar ao banco local `postgres`. Se necessário, altere a string na linha 7:
   `engine = create_engine('postgresql://postgres:1585@localhost:5432/postgres')`

3. Execute o script principal:
   `python main.py`

## Estrutura do Projeto
- `models.py`: Contém o mapeamento das classes (Usuario, Autor, Genero, Publicacao) e seus relacionamentos (One-to-Many).
- `main.py`: Executa operações de CRUD via Session do ORM e consultas complexas utilizando JOINs implícitos.