import pandas as pd
import numpy as np
import random
import hashlib
import re
from faker import Faker
from tqdm import tqdm
import phonenumbers
from phonenumbers import PhoneNumberFormat
from unidecode import unidecode

# Initialize Faker for realistic fake data
fake = Faker('pt_BR')  # Portuguese (Brazil) locale

# Constants
NUM_CUSTOMERS = 100000  # 1 lakh customers
PASSWORD_SALT = "customer_salt_value"  # For password hashing

def validate_email(email):
    """Validate email format"""
    pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    return re.match(pattern, email) is not None

def validate_phone(phone):
    """Validate phone number format"""
    try:
        parsed = phonenumbers.parse(phone, "BR")
        return phonenumbers.is_valid_number(parsed)
    except:
        return False

def format_phone(phone):
    """Format phone number in E.164 format"""
    try:
        parsed = phonenumbers.parse(phone, "BR")
        return phonenumbers.format_number(parsed, PhoneNumberFormat.E164)
    except:
        return None

def generate_password_hash(customer_id, first_name):
    """Generate a consistent but secure password hash"""
    base_string = f"{customer_id}{first_name}{PASSWORD_SALT}"
    return hashlib.sha256(base_string.encode()).hexdigest()

def generate_realistic_email(first_name, last_name, city, state):
    """Generate a realistic email based on name and location"""
    # Remove accents and special characters
    clean_first = unidecode(first_name.lower().split()[0])
    clean_last = unidecode(last_name.lower().split()[0])
    clean_city = unidecode(city.lower().replace(" ", ""))
    
    # Common email patterns
    patterns = [
        f"{clean_first}.{clean_last}@gmail.com",
        f"{clean_first[0]}{clean_last}@hotmail.com",
        f"{clean_first}_{clean_last}@yahoo.com",
        f"{clean_first}{random.randint(10, 99)}@commerce.com",
        f"{clean_first}.{clean_last}@{clean_city}.com.br",
        f"{clean_first}.{clean_last}@{state.lower()}.com.br"
    ]
    
    email = random.choice(patterns)
    
    # Ensure email is unique (we'll check this later in the DF)
    return email

def generate_realistic_name(gender=None):
    """Generate realistic Brazilian names"""
    if gender is None:
        gender = random.choice(['male', 'female'])
    
    if gender == 'male':
        first_name = fake.first_name_male()
    else:
        first_name = fake.first_name_female()
    
    last_name = fake.last_name()
    
    # Sometimes add a second last name (common in Brazil)
    if random.random() > 0.7:
        last_name += " " + fake.last_name()
    
    return first_name, last_name

def enrich_customer_data(input_csv, output_csv):
    """Enrich customer data with additional fields"""
    # Load existing data
    df = pd.read_csv(input_csv)
    
    # Prepare new columns
    df['customer_first_name'] = ""
    df['customer_last_name'] = ""
    df['customer_email'] = ""
    df['customer_phone_number'] = ""
    df['customer_password_hash'] = ""
    
    # Track used emails to ensure uniqueness
    used_emails = set()
    
    # Process each customer
    for idx, row in tqdm(df.iterrows(), total=len(df), desc="Enriching data"):
        # Generate realistic name
        first_name, last_name = generate_realistic_name()
        
        # Generate unique email
        max_attempts = 10
        for _ in range(max_attempts):
            email = generate_realistic_email(first_name, last_name, row['customer_city'], row['customer_state'])
            if email not in used_emails and validate_email(email):
                used_emails.add(email)
                break
        else:
            # Fallback if couldn't generate unique email after attempts
            email = f"{row['customer_id'][:8]}@example.com"
            used_emails.add(email)
        
        # Generate realistic phone number
        phone = fake.phone_number()
        formatted_phone = format_phone(phone)
        
        # Generate password hash
        password_hash = generate_password_hash(row['customer_id'], first_name)
        
        # Update the row
        df.at[idx, 'customer_first_name'] = first_name
        df.at[idx, 'customer_last_name'] = last_name
        df.at[idx, 'customer_email'] = email
        df.at[idx, 'customer_phone_number'] = formatted_phone
        df.at[idx, 'customer_password_hash'] = password_hash
    
    # Data validation
    print("\nValidating data...")
    
    # Check for nulls in required fields
    required_fields = ['customer_first_name', 'customer_last_name', 'customer_email', 'customer_password_hash']
    for field in required_fields:
        if df[field].isnull().any():
            print(f"Warning: Null values found in {field}")
    
    # Check email uniqueness
    if df['customer_email'].duplicated().any():
        duplicates = df[df['customer_email'].duplicated(keep=False)]
        print(f"Warning: {len(duplicates)} duplicate emails found")
    
    # Check email format validity
    invalid_emails = df[~df['customer_email'].apply(validate_email)]
    if not invalid_emails.empty:
        print(f"Warning: {len(invalid_emails)} invalid email formats found")
    
    # Check if customer_unique_id exists in columns
    if 'customer_unique_id' in df.columns:
        # Drop the customer_unique_id column
        df = df.drop(columns=['customer_unique_id'])

    # Save enriched data
    df.to_csv(output_csv, index=False)
    print(f"\nEnriched data saved to {output_csv}")
    
    return df

# Example usage
if __name__ == "__main__":
    input_file = r"D:\Code\orc\load_data\ecom\csvs\customers.csv"  # Your original CSV file
    output_file = r"D:\Code\orc\load_data\ecom\csvs\customers_enriched.csv"  # Output file
    
    enriched_data = enrich_customer_data(input_file, output_file)
    
    # Print sample of the enriched data
    print("\nSample of enriched data:")
    print(enriched_data.head())