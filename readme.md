# Olist Dataset Case Study

([DATA](https://www.kaggle.com/datasets/terencicp/e-commerce-dataset-by-olist-as-an-sqlite-database/data))

## Creating tables and loading Dataset

1. Open CMD with path :- ASHISH_OLIST_DB >...
2. Open an IDE (e.g. Vs-Code) and connect to your pdb-database.
3. Run create_tables.sql script, which creates all necessary tables with constraints.
4. Then in CMD , run the ctls files like:

    ` SQLLDR system/Welcome12345 CONTROL=ctls\geolocation.ctl parfile=ctls\parameters.par `

5. Run the ctls in the same order that create_tables.sql have.
6. All Date should be loaded now.

The Dataset is now set up!

