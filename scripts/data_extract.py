"""
E + L ของ ELT: อ่านไฟล์ CSV ของ Northwind จาก 2 ระบบ แล้วโหลดเข้า DuckDB โดยไม่แก้ไขเนื้อหา

python scripts/load_raw.py

ผลลัพธ์: ไฟล์ northwind.duckdb ที่มี schema ชื่อ raw และตาราง 9 ตาราง (จากระบบขายปัจจุบัน 7 และระบบขายเดิม 2)
รันซ้ำได้กี่ครั้งก็ได้ (CREATE OR REPLACE) ผลลัพธ์เหมือนเดิมทุกครั้ง
"""
import sys
from pathlib import Path

import duckdb

# ให้พิมพ์ภาษาไทยได้บน Windows ทุกรุ่น
sys.stdout.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "raw_data"
DB_PATH = ROOT / "northwind.duckdb"

# ตารางใน schema raw → ไฟล์ต้นทาง (มาจาก 2 ระบบ)
SOURCES = {
# แหล่ง A: ระบบขายปัจจุบัน
"customer": "raw/customer.csv",
"employees": "raw/employees.csv",
"order_details": "raw/order_details.csv",
"orders": "raw/orders.csv",
"products": "raw/products.csv",
"shippers": "raw/shippers.csv",
"suppliers": "raw/suppliers.csv",

# แหล่ง B: ระบบขายเดิม (มีเฉพาะใบสั่งซื้อและรายการสินค้า)
"legacy_orders": "legacy/orders.csv",
"legacy_order_details": "legacy/order_details.csv",
}


def main() -> None:
    con = duckdb.connect(str(DB_PATH))
    con.execute("CREATE SCHEMA IF NOT EXISTS raw")

    (f"โหลดข้อมูลเข้า {DB_PATH.name}")
    for table, relative_path in SOURCES.items():
        csv_path = DATA_DIR / relative_path
        if not csv_path.exists():
            raise FileNotFoundError(f"ไม่พบไฟล์ {csv_path}")

        # Extract: read_csv อ่านไฟล์และเดาชนิดข้อมูลให้
        # Load: CREATE OR REPLACE TABLE เขียนทับตารางเดิมทั้งตาราง (full refresh)
        con.execute(
            f"""
              CREATE OR REPLACE TABLE raw.{table} AS
             SELECT *
             FROM read_csv('{csv_path.as_posix()}', header = true)
            """
            )
        n = con.execute(f"SELECT COUNT(*) FROM raw.{table}").fetchall()[0][0]
        print(f" raw.{table:<22} {n:>6,} แถว")

    con.close()
    print("เสร็จแล้ว — ขั้นต่อไป: dbt run")


if __name__ == "__main__":
    main()
###

import pandas as pd
from pathlib import Path

folder = Path("raw_data/raw")

for file in folder.glob("*.csv"):
    df = pd.read_csv(file)
    print(file.name, ":", len(df), "แถว")
####
import pandas as pd

orders = pd.read_csv("raw_data/raw/orders.csv")
legacy = pd.read_csv("raw_data/legacy/orders.csv")

print("orders:")
print(orders["order_date"].dtype)

print("legacy_orders:")
print(legacy["order_date"].dtype)
###
import pandas as pd

orders = pd.read_csv("raw_data/raw/orders.csv")
legacy = pd.read_csv("raw_data/legacy/orders.csv")

print("orders:", orders["order_date"].dtype)
print("legacy_orders:", legacy["order_date"].dtype)
###
products = pd.read_csv("raw_data/raw/products.csv")

print(products["supplier_ids"].value_counts(dropna=False))



import duckdb

con = duckdb.connect("northwind_dw.duckdb", read_only=True)

print(con.execute("""
SELECT 'stg_products' AS table_name, COUNT(*) AS total_rows
FROM main_staging.stg_products

UNION ALL

SELECT 'stg_orders', COUNT(*)
FROM main_staging.stg_orders
""").fetchdf())