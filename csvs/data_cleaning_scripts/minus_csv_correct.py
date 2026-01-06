import csv
import argparse

def filter_valid_rows(original_csv, bad_file, output_csv, key_columns=None):
    """
    Filter out rows that exist in the bad file from the original CSV,
    creating a new CSV with only valid rows.
    
    Args:
        original_csv (str): Path to the original CSV file
        bad_file (str): Path to the .bad file containing rejected rows
        output_csv (str): Path to the output CSV file with valid rows
        key_columns (list, optional): List of column names to use as comparison keys.
                                     If None, all columns are used for comparison.
    """
    try:
        # Read the original CSV file
        with open(original_csv, mode='r', newline='', encoding='utf-8') as orig_file:
            reader = csv.DictReader(orig_file)
            fieldnames = reader.fieldnames
            original_rows = list(reader)
        
        # Read the bad file (might have different format, so we need to handle carefully)
        bad_rows = []
        with open(bad_file, mode='r', newline='', encoding='utf-8') as bad_file:
            # Try to read as CSV first
            try:
                reader = csv.DictReader(bad_file)
                if reader.fieldnames:
                    bad_rows = list(reader)
            except:
                # If CSV reading fails, try to parse as raw data
                bad_file.seek(0)
                for line in bad_file:
                    # Simple splitting - adjust based on your .bad file format
                    parts = line.strip().split(',')
                    if parts:
                        bad_rows.append(parts)
        
        # Create a set of unique identifiers for bad rows
        bad_keys = set()
        for row in bad_rows:
            if key_columns:
                # Handle case where bad file might not have headers
                if isinstance(row, dict):
                    key = tuple(row.get(col, '') for col in key_columns)
                else:
                    # If row is a list, we need to know the positions of key columns
                    # This assumes the original CSV and bad file have same column order
                    key = tuple(row[i] for i in range(len(key_columns)))
            else:
                if isinstance(row, dict):
                    key = tuple(row.values())
                else:
                    key = tuple(row)
            bad_keys.add(key)
        
        # Filter original rows - keep only those not in bad_keys
        valid_rows = []
        for row in original_rows:
            if key_columns:
                current_key = tuple(row[col] for col in key_columns)
            else:
                current_key = tuple(row.values())
            
            if current_key not in bad_keys:
                valid_rows.append(row)
        
        # Write the valid rows to the output file
        with open(output_csv, mode='w', newline='', encoding='utf-8') as out_file:
            writer = csv.DictWriter(out_file, fieldnames=fieldnames)
            writer.writeheader()
            writer.writerows(valid_rows)
        
        print(f"Successfully filtered rows. Original: {len(original_rows)} rows, "
              f"Rejected: {len(bad_rows)} rows, Valid: {len(valid_rows)} rows.")
        print(f"Valid rows written to: {output_csv}")
    
    except Exception as e:
        print(f"Error processing files: {str(e)}")

def main():
    parser = argparse.ArgumentParser(
        description='Filter out rejected rows (.bad file) from original CSV file.')
    parser.add_argument('original_csv', help='Path to the original CSV file')
    parser.add_argument('bad_file', help='Path to the .bad file with rejected rows')
    parser.add_argument('output_csv', help='Path to the output CSV file with valid rows')
    parser.add_argument('--keys', nargs='+', 
                       help='Optional column names to use as comparison keys (space separated)')
    
    args = parser.parse_args()
    
    filter_valid_rows(args.original_csv, args.bad_file, args.output_csv, args.keys)

if __name__ == '__main__':
    # Example usage (you can also run from command line)
    csv1 = r'D:\Code\orc\load_data\ecom\csvs\products.csv'
    csv2 = r'D:\Code\orc\load_data\ecom\ctls\products.bad'
    output = r'D:\Code\orc\load_data\ecom\csvs\correct_csvs\products.csv'
    
    filter_valid_rows(csv1, csv2, output)
    # Or specify key columns if needed: filter_valid_rows(csv1, csv2, output, ['column1', 'column2'])
# def main():
#     # Set up command line argument parsing
#     # parser = argparse.ArgumentParser(description='Compare two CSV files and find rows in the first file not present in the second file.')
#     # parser.add_argument('csv1', help='Path to the first CSV file (main file)')
#     # parser.add_argument('csv2', help='Path to the second CSV file (comparison file)')
#     # parser.add_argument('output', help='Path to the output CSV file')
#     # parser.add_argument('--keys', nargs='+', help='Optional column names to use as comparison keys (space separated)')
    
#     # args = parser.parse_args()
#     csv1 = r'D:\Code\orc\load_data\ecom\csvs\geolocation.csv'
#     csv2 = r'D:\Code\orc\load_data\ecom\ctls\geolocation.bad'
#     output = r'D:\Code\orc\load_data\ecom\csvs\correct_csvs\geolocation.csv'
    
#     # Call the comparison function
#     # compare_csv_files(args.csv1, args.csv2, args.output, args.keys)
#     compare_csv_files(csv1, csv2, output)

# if __name__ == '__main__':
#     main()