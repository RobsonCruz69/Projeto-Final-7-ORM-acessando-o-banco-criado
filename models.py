from sqlalchemy import Column, Integer, String, Numeric, Date, ForeignKey
from sqlalchemy.orm import declarative_base, relationship

Base = declarative_base()

class Usuario(Base):
    __tablename__ = 'usuario'
    id_usuario = Column(Integer, primary_key=True)
    nome = Column(String(100), nullable=False)
    email = Column(String(100), unique=True, nullable=False)
    senha = Column(String(50), nullable=False) # <--- A coluna que faltava!
    
    publicacoes = relationship("Publicacao", back_populates="usuario")

class Autor(Base):
    __tablename__ = 'autor'
    id_autor = Column(Integer, primary_key=True)
    nome_autor = Column(String(100), nullable=False)
    
    publicacoes = relationship("Publicacao", back_populates="autor")

class Genero(Base):
    __tablename__ = 'genero'
    id_genero = Column(Integer, primary_key=True)
    descricao = Column(String(50), unique=True, nullable=False)
    
    publicacoes = relationship("Publicacao", back_populates="genero")

class Publicacao(Base):
    __tablename__ = 'publicacao'
    id_publicacao = Column(Integer, primary_key=True)
    titulo = Column(String(150), nullable=False)
    tipo = Column(String(20), nullable=False) 
    status = Column(String(20), default='Nao Lido')
    nota_avaliacao = Column(Numeric(3,1))
    
    id_usuario = Column(Integer, ForeignKey('usuario.id_usuario'))
    id_autor = Column(Integer, ForeignKey('autor.id_autor'))
    id_genero = Column(Integer, ForeignKey('genero.id_genero'))

    usuario = relationship("Usuario", back_populates="publicacoes")
    autor = relationship("Autor", back_populates="publicacoes")
    genero = relationship("Genero", back_populates="publicacoes")