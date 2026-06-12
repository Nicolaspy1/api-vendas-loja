# Pipeline de Ingestão e Relatório de Vendas (FastAPI + PostgreSQL + SQLAlchemy)

Este projeto simula um cenário real de mercado (**Ingestão de Arquivos Soltos**), onde dados brutos de vendas e estabelecimentos vindos de sistemas legados ou planilhas locais precisaram ser limpos, estruturados e expostos através de uma API de alta performance para tomada de decisão da diretoria.

A arquitetura do projeto foi desenhada para blindar o banco de dados utilizando tabelas de carga (*Staging Gates*), transformações robustas via banco com Views e CTEs, e exposição assíncrona dos dados limpos via FastAPI.

---

## 🛠️ Tecnologias Utilizadas

- **Python 3.11+** (Motor da aplicação)
- **FastAPI** (Framework web ágil para construção de APIs assíncronas)
- **PostgreSQL** (Banco de dados relacional robusto)
- **SQLAlchemy** (ORM profissional para mapeamento e consultas SQL)
- **Uvicorn** (Servidor ASGI de alta performance)
- **DBeaver** (Interface para administração e análise dos dados no banco)

---

## 📐 Arquitetura de Dados (Passo a Passo)

```text
 [Arquivos Locais Sujos] 
          │  (Script Ingestão / Carga Inicial)
          ▼
 [Tabelas de Staging / Brutas] ──► Aceita strings desformatadas, CNPJ sem padrão e espaços.
          │  (Engenharia de Dados: Limpeza, Regex, TRIM e Formatação)
          ▼
 [Views & CTEs no PostgreSQL]  ──► Cria a camada lógica de dados prontos e consolidados.
          │  (Consulta direta e mapeamento ORM)
          ▼
   [FastAPI Endpoints]        ──► Retorna relatórios limpos instantaneamente em formato JSON.