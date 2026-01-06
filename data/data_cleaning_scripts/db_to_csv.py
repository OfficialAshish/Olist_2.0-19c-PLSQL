import sqlite3
import csv

# Connect to the SQLite database
conn = sqlite3.connect(r'C:\Users\ashish.prajapati\Downloads\archive\olist.sqlite')
cursor = conn.cursor()

print("Connected to the database.", conn)
# Get table names
cursor.execute("SELECT name FROM sqlite_master WHERE type='table';")
tables = cursor.fetchall()

for table_name in tables: 
    table = table_name[0]
    cursor.execute(f"SELECT * FROM {table}")
    rows = cursor.fetchall()

    # Get column names
    col_names = [description[0] for description in cursor.description]
    print(f"Table: {table}, Rows: {len(rows)}, Columns: {len(col_names)}")
    print(f"Column names: {col_names}")
    # Write to CSV
    # with open(f'{table}.csv', 'w', newline='', encoding='utf-8') as f:
    #     writer = csv.writer(f)
    #     writer.writerow(col_names)  # header
    #     writer.writerows(rows)      # data

print("Export completed.")
conn.close()