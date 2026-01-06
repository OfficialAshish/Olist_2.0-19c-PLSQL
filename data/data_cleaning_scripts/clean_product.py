import pandas as pd

def remove_cols(input_csv, output_csv, cols):
    df = pd.read_csv(input_csv)
    
    df = df.drop(columns=cols)

    # Save enriched data
    df.to_csv(output_csv, index=False)
    print(f"\nNewCSV saved to {output_csv}")
    
    return df

# Example usage
if __name__ == "__main__":
    input_file = r"csvs\products.csv"  # Your original CSV file
    output_file = r"csvs\products1.csv"  # Output file

    cols = ['product_name_lenght', 'product_description_lenght']  # Columns to remove

    remove_cols(input_file, output_file, cols)
    