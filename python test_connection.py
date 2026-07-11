from sqlalchemy import text
from etl.database import engine

try:
    with engine.connect() as conn:
        result = conn.execute(text("SELECT version();"))
        print(result.fetchone()[0])
        print("\nConnected Successfully!")
except Exception as e:
    print(e)