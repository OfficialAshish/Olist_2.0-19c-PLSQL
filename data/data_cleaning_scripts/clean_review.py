import csv
import re
from uuid import UUID

def is_valid_uuid(uuid_str):
    try:
        UUID(uuid_str)
        return True
    except ValueError:
        return False

def repair_csv(input_file, output_file, error_log="error_log.txt"):
    with open(input_file, 'r', encoding='utf-8') as infile, \
         open(output_file, 'w', encoding='utf-8', newline='') as outfile, \
         open(error_log, 'w', encoding='utf-8') as errfile:
        
        writer = csv.writer(outfile)
        buffer = []
        line_number = 0
        rows_repaired = 0
        errors = 0

        for line in infile:
            line_number += 1
            stripped_line = line.strip()
            
            # Skip empty lines
            if not stripped_line:
                continue
                
            buffer.append(stripped_line)
            current_chunk = ' '.join(buffer)
            
            # More robust CSV parsing with quote handling
            try:
                # Use csv reader to properly handle quoted fields
                reader = csv.reader([current_chunk])
                fields = next(reader)
                
                # If we have exactly 7 fields and valid UUIDs, write the row
                if len(fields) >= 7:
                    # Extract first 7 fields
                    row = fields[:7]
                    
                    # Validate UUIDs in first two columns
                    if (len(row[0]) == 32 and len(row[1]) == 32 and 
                        is_valid_uuid(row[0]) and is_valid_uuid(row[1])):
                        
                        # Clean fields
                        cleaned_row = []
                        for i, field in enumerate(row):
                            # Remove surrounding quotes except for message field (index 4)
                            if i != 4 and field.startswith('"') and field.endswith('"'):
                                field = field[1:-1]
                            # Clean message field
                            if i == 4:
                                field = ' '.join(field.replace('\n', ' ').replace('\r', ' ').split())
                            cleaned_row.append(field)
                        
                        writer.writerow(cleaned_row)
                        buffer = []
                        rows_repaired += 1
                        continue
                
                # If we have too many fields (>7), try to recover
                if len(fields) > 7:
                    # Try to find where the message field might have extra commas
                    possible_messages = []
                    for i in range(4, len(fields)-2):
                        possible_message = ','.join(fields[4:i+1])
                        remaining_fields = fields[i+1:]
                        if len(remaining_fields) >= 2:  # Need at least timestamp fields
                            possible_row = fields[:4] + [possible_message] + remaining_fields[:2]
                            if (len(possible_row) == 7 and 
                                len(possible_row[0]) == 32 and 
                                len(possible_row[1]) == 32):
                                writer.writerow(possible_row)
                                buffer = []
                                rows_repaired += 1
                                break
                    else:
                        # If we couldn't recover, log error and skip
                        errfile.write(f"Line {line_number}: Could not parse - too many fields\n")
                        errfile.write(f"Raw data: {current_chunk}\n\n")
                        buffer = []
                        errors += 1
                    continue
                    
            except csv.Error:
                # If current chunk can't be parsed as CSV, keep accumulating lines
                if len(buffer) > 10:  # Safety check to prevent infinite accumulation
                    errfile.write(f"Line {line_number}: Could not parse after 10 lines - skipping\n")
                    errfile.write(f"Raw data: {' '.join(buffer)}\n\n")
                    buffer = []
                    errors += 1
                continue

        # Handle any remaining data in buffer
        if buffer:
            errfile.write(f"End of file: Unprocessed data in buffer\n")
            errfile.write(f"Raw data: {' '.join(buffer)}\n\n")
            errors += 1

    print(f"Repair complete! Rows processed: {rows_repaired}, Errors: {errors}")
    print(f"Errors logged to: {error_log}")


if __name__ == "__main__":
    input_filename = r"csvs\order_reviews.csv.csv"   

    output_filename = r"csvs\order_reviews1.csv"  # Change to output file name
    
    print(f"Repairing {input_filename} and saving to {output_filename}")
    repair_csv(input_filename, output_filename)
    print("Repair complete!")
 