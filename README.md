# Canadian Cancer Analytics Project

- `data/raw/13100747.csv`: untouched source file (also supplied separately in the chat).
- `data/processed/`: standardized long and wide CSVs, quality profile and analytical extracts.
- `excel/Cancer_Analytics.xlsx`: workbook with source data, analytical table, summaries and quality sheets.
- `mysql/`: MySQL 8 schema, load process and analytical queries.
- `python/run_analysis.py`: reproducible analysis pipeline.
- `powerbi/`: DAX measures and Power BI build guide.
- `reports/`: final project report in Markdown, DOCX and PDF.

## Run Python

From this project root: `pip install -r python/requirements.txt` then `python python/run_analysis.py`.

## MySQL

Run `mysql/01_schema.sql`. Export the standardized long CSV to only the first 18 columns (drop helper columns `status_group` and `is_value_missing`), update the file path in `02_load_and_dimensions.sql`, run it, then run `03_analytical_queries.sql`. MySQL LOCAL INFILE may require configuration.

## Power BI

Import `data/processed/cancer_statistics_wide.csv`;  add `Measures.dax`; save PBIX in Power BI Desktop.


