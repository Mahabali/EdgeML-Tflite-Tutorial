import pandas as pd

# Load the CSV
df = pd.read_csv("synthetic_transactions1.csv")

# Convert a specific column (e.g., 'Name') to lowercase
df['text'] = df['text'].str.lower()

# Save it back to CSV (optional)
df.to_csv("synthetic_transactions1.csv", index=False)