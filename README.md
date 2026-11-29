# Library Data Warehouse Implementation

**ST1501 Data Engineering | Singapore Polytechnic**  
**Tools:** MySQL 8, SQL

## About the project

This was a group assignment based on a library database. My responsibility was Task C: creating the data warehouse tables and writing the SQL to populate them from the operational database.

The warehouse was designed to organise completed library loans for reporting and analysis.

## My work

- Created four dimension tables: `DimMember`, `DimStaff`, `DimBookCopy` and `DimDate`.
- Created the `FactLoan` table, with foreign keys linking each loan to the relevant dimensions.
- Wrote SQL to extract and transform data from the operational database into the warehouse.
- Calculated loan duration, overdue days, late-return flags and lost-book flags.
- Checked row counts, dimension references and calculated values.

The completed warehouse contained **12,343 loan records** in `FactLoan`, based on my saved validation results.

## Files

- [`DW_create.sql`](Part_C_Kyler/DW_create.sql): Creates the warehouse tables and their relationships.
- [`DW_insert.sql`](Part_C_Kyler/DW_insert.sql): Populates the dimension and fact tables.
- [`DW_diagram.png`](Part_C_Kyler/DW_diagram.png): Diagram of the warehouse schema.
- The three PNG files in the main folder show the validation results.

## Notes

The scripts depend on the original operational database (`CA22A0405`), which is not included in this repository. They are shared as examples of my Task C work, not as a standalone runnable project.
