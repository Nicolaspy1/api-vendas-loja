from fastapi import FastAPI, Depends
from sqlalchemy.orm import Session
from app.database import get_db
from app.models import RelatorioDiario, RelatorioMensal

app = FastAPI(title="API de Relatórios de Vendas Limpos")

@app.get("/relatorio/diario")
def buscar_relatorio_diario(db: Session = Depends(get_db)):
    dados = db.query(RelatorioDiario).all()
    return dados

@app.get("/relatorio/mensal")
def buscar_relatorio_mensal(db: Session = Depends(get_db)):
    dados = db.query(RelatorioMensal).all()
    return dados