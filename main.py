from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from models import Base, Usuario, Autor, Genero, Publicacao

engine = create_engine('postgresql://postgres:171200@localhost:5432/postgres?client_encoding=utf8')
Session = sessionmaker(bind=engine)
session = Session()

print("--- INICIANDO OPERAÇÕES ORM ---")

# 0. PREPARANDO DADOS BASE (Para não dar erro em banco vazio)
usuario_teste = session.query(Usuario).filter_by(email="fran@email.com").first()
if not usuario_teste:
    usuario_teste = Usuario(nome="Francisco", email="fran@email.com", senha="123")
    autor_teste = Autor(nome_autor="J.R.R. Tolkien")
    genero_teste = Genero(descricao="Ficção Científica")
    session.add_all([usuario_teste, autor_teste, genero_teste])
    session.commit()

# 1. CREATE (Inserção) - Agora com o campo tipo="Livro"
novo_livro1 = Publicacao(titulo="O Hobbit", tipo="Livro", status="Lido", nota_avaliacao=9.5, id_usuario=usuario_teste.id_usuario, id_autor=autor_teste.id_autor, id_genero=genero_teste.id_genero)
novo_livro2 = Publicacao(titulo="Neuromancer", tipo="Livro", status="Lendo", id_usuario=usuario_teste.id_usuario, id_autor=autor_teste.id_autor, id_genero=genero_teste.id_genero)
novo_livro3 = Publicacao(titulo="Livro Errado", tipo="Livro", status="Nao Lido", id_usuario=usuario_teste.id_usuario, id_autor=autor_teste.id_autor, id_genero=genero_teste.id_genero)

session.add_all([novo_livro1, novo_livro2, novo_livro3])
session.commit()
print("CREATE: 3 publicações inseridas com sucesso.")

# 2. READ (Listagem com ordenação)
print("\nREAD: Listando livros ordenados por título:")
livros = session.query(Publicacao).order_by(Publicacao.titulo).all()
for livro in livros:
    print(f"- {livro.titulo} ({livro.status})")

# 3. UPDATE (Atualização)
livro_atualizar = session.query(Publicacao).filter_by(titulo="Neuromancer").first()
if livro_atualizar:
    livro_atualizar.status = "Lido"
    livro_atualizar.nota_avaliacao = 10.0
    session.commit()
    print("\nUPDATE: Status do livro 'Neuromancer' atualizado para 'Lido'.")

# 4. DELETE (Remoção)
livro_remover = session.query(Publicacao).filter_by(titulo="Livro Errado").first()
if livro_remover:
    session.delete(livro_remover)
    session.commit()
    print("\nDELETE: 'Livro Errado' removido com sucesso.")

# =======================================================
# PARTE 4: CONSULTAS AVANÇADAS COM RELACIONAMENTO
# =======================================================

print("\nCONSULTA 1 (JOIN): Livros e seus respectivos autores:")
consulta_join = session.query(Publicacao).join(Autor).all()
for pub in consulta_join:
    print(f"Livro: {pub.titulo} | Autor: {pub.autor.nome_autor}")

print("\nCONSULTA 2 (Filtro em tabela relacionada): Livros do gênero 'Ficção Científica':")
consulta_filtro_relacional = session.query(Publicacao).join(Genero).filter(Genero.descricao == 'Ficção Científica').all()
for pub in consulta_filtro_relacional:
    print(f"Encontrado: {pub.titulo}")

print("\nCONSULTA 3 (Filtro + Ordenação): Top Livros Lidos ordenados por nota:")
top_livros = session.query(Publicacao).filter(Publicacao.status == 'Lido').order_by(Publicacao.nota_avaliacao.desc()).all()
for pub in top_livros:
    print(f"- {pub.titulo} | Nota: {pub.nota_avaliacao}")

session.close()