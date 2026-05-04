# MindAnchor Project

This project focuses on analyzing and managing mental health data.

## Structure
- `data/`: Contains raw and processed data files.
- `src/`: Python scripts for data processing and import.
- `sql/`: SQL scripts for database optimization, validation, and seeding.

## Setup
1. Ensure you have Python installed.
2. Install dependencies: `pip install pandas pyodbc`.
3. Configure your SQL Server connection in `src/import_data.py`.

## Usage
- Run `python src/import_data.py` from the project root to import CSV data into SQL Server.
- Execute SQL scripts in the `sql/` directory for database management.
