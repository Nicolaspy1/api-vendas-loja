from sqlalchemy import Column, Integer, String, Numeric
from app.database import Base

class RelatorioDiario(Base):
    __tablename__ = "vw_relatorio_diario"
    
    loja_id = Column(Integer, primary_key=True)
    loja_nome = Column(String)
    total_vendas_hoje = Column(Integer)
    faturamento_total_hoje = Column(Numeric)

class RelatorioMensal(Base):
    __tablename__ = "vw_relatorio_mensal"
    
    loja_id = Column(Integer, primary_key=True)
    ano_mes = Column(String, primary_key=True)
    loja_nome = Column(String)
    total_vendas_mes = Column(Integer)
    faturamento_total_mes = Column(Numeric)