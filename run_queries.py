"""Load the Telco CSV into SQLite, run telco_churn_queries.sql and save each result as CSV in output/."""
import sqlite3, re, os
import pandas as pd

HERE = os.path.dirname(os.path.abspath(__file__))
df = pd.read_csv(os.path.join(HERE, "WA_Fn-UseC_-Telco-Customer-Churn.csv"))
df["TotalCharges"] = pd.to_numeric(df["TotalCharges"], errors="coerce")
conn = sqlite3.connect(":memory:")
df.to_sql("telco", conn, index=False)

sql = open(os.path.join(HERE, "telco_churn_queries.sql"), encoding="utf-8").read()
blocks = re.split(r"(?m)^-- Query (\d+):", sql)[1:]
os.makedirs(os.path.join(HERE, "output"), exist_ok=True)
for num, body in zip(blocks[0::2], blocks[1::2]):
    statement = "\n".join(l for l in body.splitlines()[1:])
    result = pd.read_sql_query(statement.strip().rstrip(";"), conn)
    result.to_csv(os.path.join(HERE, "output", f"query_{num}.csv"), index=False)
    print(f"Query {num}:\n{result.to_string(index=False)}\n")
