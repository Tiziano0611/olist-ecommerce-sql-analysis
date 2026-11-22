# Analisi e-commerce con SQL: vendite, clienti e performance di consegna

![SQL](https://img.shields.io/badge/SQL-DuckDB-blue) ![Python](https://img.shields.io/badge/Python-pandas%20%7C%20matplotlib-blue) ![Dati](https://img.shields.io/badge/dati-reali%20(Olist)-green)

Analisi di **~98.000 ordini reali** di un marketplace e-commerce (Olist, Brasile, 2017-2018) scritta
interamente in **SQL**, con un notebook Python che trasforma i risultati in grafici e raccomandazioni.

Il filo conduttore unisce i due mondi in cui ho lavorato, **logistica ed e-commerce**: oltre alle classiche
metriche di vendita, l'analisi misura come la puntualità delle consegne influisce sulla soddisfazione dei clienti.

➡️ **[Apri il notebook con tutti i risultati](notebooks/analisi_ecommerce_sql.ipynb)**

---

## Domande di business

| # | Domanda | Query |
|---|---|---|
| 1 | Come vanno le vendite mese per mese? | [`01_kpi_mensili.sql`](sql/01_kpi_mensili.sql) |
| 2 | Quali categorie fanno il fatturato? Vale la regola 80/20? | [`02_categorie_pareto.sql`](sql/02_categorie_pareto.sql) |
| 3 | In quali stati consegniamo peggio? | [`03_consegne_per_stato.sql`](sql/03_consegne_per_stato.sql) |
| 4 | Quanto costa un ritardo in termini di recensioni? | [`04_ritardi_vs_recensioni.sql`](sql/04_ritardi_vs_recensioni.sql) |
| 5 | I clienti tornano a comprare? (coorti) | [`05_coorti_retention.sql`](sql/05_coorti_retention.sql), [`06_clienti_ricorrenti.sql`](sql/06_clienti_ricorrenti.sql) |
| 6 | Quali venditori creano più problemi? | [`07_venditori_critici.sql`](sql/07_venditori_critici.sql) |
| 7 | In quali giorni e ore arrivano gli ordini? | [`08_ordini_giorno_ora.sql`](sql/08_ordini_giorno_ora.sql) |

## Risultati principali

**1. Un ritardo di consegna "rovina" la recensione.** Con consegna puntuale le recensioni negative (1-2 stelle)
sono circa il 10%; con un ritardo di oltre 7 giorni salgono all'**80%** e il voto medio scende da oltre 4 stelle a 1,7.

![Ritardi vs recensioni](images/04_ritardi_vs_recensioni.png)

**2. Forte divario geografico nella logistica.** Il tasso di ritardo va dal 4% di San Paolo e Paraná
al **21,5% di Alagoas**; i tempi medi di consegna passano da 9 a oltre 20 giorni nel Nord-Est.

![Ritardi per stato](images/03_ritardi_per_stato.png)

**3. Il 97% dei clienti compra una sola volta.** La retention mensile è sotto l'1%: la crescita (+20% anno su anno)
dipende quasi solo dall'acquisizione di nuovi clienti. Chi fa due ordini vale in media quasi il doppio.

**4. La regola 80/20 funziona:** 18 categorie su 74 (24%) generano l'80% del fatturato.

![Pareto categorie](images/02_pareto_categorie.png)

**5. Il Black Friday 2017 è il mese record** (+52% di fatturato rispetto a ottobre).

![Fatturato mensile](images/01_fatturato_mensile.png)

## Raccomandazioni

- **Puntualità come KPI numero uno**, monitorato ogni giorno: è il primo motore della soddisfazione.
- **Date di consegna promesse per area geografica** e SLA dedicati con i corrieri sulle tratte verso il Nord-Est.
- **Programma di riacquisto**: email post-consegna con incentivo per il secondo ordine.
- **Lista mensile dei venditori critici** (la query 07 la produce già) per gli account manager.
- **Pianificare la capacità per novembre** (magazzino, trasporto, customer service) con mesi di anticipo.

## Tecniche SQL utilizzate

- **CTE** (`WITH`) per scomporre le query in passaggi leggibili
- **Funzioni finestra**: `LAG()` (crescita mese su mese), `SUM() OVER` (quote e somme cumulate),
  `RANK()`, `ROW_NUMBER()` (deduplicazione), `NTILE()` (decili)
- **Viste** per definire una volta sola il perimetro dell'analisi ([`00_viste_base.sql`](sql/00_viste_base.sql))
- `JOIN` / `LEFT JOIN` su 7 tabelle, `CASE WHEN` per creare fasce, `HAVING`, `QUANTILE_CONT` (percentili)
- **Analisi per coorti** costruita interamente in SQL

## Struttura del progetto

```
├── sql/                 # una query per ogni domanda di business, commentata
├── notebooks/           # notebook con esecuzione delle query, grafici e conclusioni
├── scripts/
│   ├── download_data.py # scarica il dataset pubblico
│   └── build_database.py# carica i CSV in un database DuckDB
├── src/                 # funzioni di supporto (connessione, stile grafici)
└── images/              # grafici usati in questo README
```

## Come riprodurre l'analisi

```bash
git clone https://github.com/<tuo-username>/olist-ecommerce-sql-analysis.git
cd olist-ecommerce-sql-analysis
pip install -r requirements.txt

python scripts/download_data.py    # ~140 MB di CSV in data/raw/
python scripts/build_database.py   # crea data/olist.duckdb
jupyter notebook notebooks/analisi_ecommerce_sql.ipynb
```

Le query funzionano anche da sole, ad esempio con la CLI di DuckDB:
`duckdb data/olist.duckdb < sql/00_viste_base.sql` e poi la query che interessa.

## Dati

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
(Kaggle, licenza CC BY-NC-SA 4.0): ordini reali e anonimizzati di un marketplace brasiliano, con righe d'ordine,
pagamenti, recensioni, clienti, venditori e prodotti. Perimetro dell'analisi: ordini da gennaio 2017 ad agosto 2018,
esclusi quelli cancellati (97.910 ordini, 94.707 clienti).

**Limiti:** un solo marketplace e un solo paese; le recensioni sono volontarie; le correlazioni trovate
non dimostrano da sole un rapporto di causa-effetto.

---

<details>
<summary>🇬🇧 English summary</summary>

SQL-first analysis (DuckDB) of ~98k real orders from the Olist Brazilian e-commerce marketplace.
Covers monthly KPIs, Pareto analysis of categories, delivery performance by state, the impact of late
deliveries on review scores (negative reviews jump from ~10% to 80% when an order is 7+ days late),
cohort retention (97% of customers buy only once) and a ranking of problematic sellers.
Techniques: CTEs, window functions (LAG, RANK, NTILE, running totals), views, cohort analysis in SQL.
</details>
