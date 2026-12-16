# Changelog

## 0.1.0 - Initial release

- Typed SQL over any `std::database::sql` driver: rows decode into structs, and queries are built as values.
- Built-in dialects for terndb and PostgreSQL.
- Migrations, transactions, and connection pools.
- Migration columns can be `.required()` and can `.references(table)` with `OnDelete::Cascade`, `SetNull` or `Restrict`. Without one, deleting a referenced row sets an optional reference to null and is refused for a required one.
- `migrate::run` runs a migration only after the one that creates the tables it references.
- Requires Gossamer 0.93.0.
