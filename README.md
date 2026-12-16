# sqlx for Gossamer

[![CI](https://github.com/gossamer-lang/sqlx-gos/actions/workflows/ci.yml/badge.svg)](https://github.com/gossamer-lang/sqlx-gos/actions/workflows/ci.yml)

Documentation: <https://gossamer-lang.org/docs/ecosystem/sqlx/>

Typed queries over any `std::database::sql` driver, like Go's sqlx over `database/sql`. Rows
decode into plain structs, queries are built as values and rendered for each database, and one
set of migrations works with every driver.

A `Db` is generic over its driver, so queries call the driver directly with no dynamic dispatch.
The driver is picked at compile time, in one place.

```gossamer
use {std::errors, sqlx, sqlx::query, terndb::driver}

type Db = sqlx::Db<driver::Driver>

#[derive(Default)]
struct User {
    id: i64
    name: String
    email: Option<String>
}

fn main() -> Result<(), errors::Error> {
    let mut db: Db = sqlx::open(driver::Driver {}, driver::NAME, "data")?
    let id = sqlx::insert(&mut db, query::insert("users").set("name", "ann"))?
    let user = sqlx::one::<User>(&mut db, query::select("users").where_eq("id", id))?
    println(f"{user.id} {user.name}")
    Ok(())
}
```

A struct that rows decode into derives `Default`, so a field with no matching column keeps its
default. Each field reads the column with its name, as the field's type: integers, floats,
`bool`, `String`, `Vec<u8>`, or an `Option` of one of these. A field of any other type, such as
a time or an enum, is parsed from the column's text.

`sqlx::pool(driver, name, url, size)` shares up to `size` connections between goroutines.
`sqlx::worker_pool(driver, name, url)` keeps idle connections per worker thread with no limit,
for connections that are cheap to keep open. A pooled `Db` returns to its pool when its last copy
is dropped, and a `Db` from `sqlx::open` closes then.

Fixed SQL runs as written: `sqlx::fetch_one::<T>(&mut db, text, args)` (and `fetch_all`,
`fetch_optional`) sends `text` unchanged, with the driver's placeholders. The builder can render
that text at compile time, so a query with a fixed shape costs nothing to build at run time:

```gossamer
const BY_ID: String = comptime { query::select("users").where_eq("id", 0).sql(sqlx::dialect::terndb()) }

let user = sqlx::fetch_one::<User>(&mut db, BY_ID, #[sql::Value::Int(id)])?
```

Migrations are steps written in Gossamer, so the same migration runs on every driver. A column
can be required, and can reference another table:

```gossamer
Step::CreateTable("posts", #[
    column("id", Type::Id)
    column("author", Type::Int).required().references("users", on_delete: OnDelete::Cascade)
    column("editor", Type::Int).references("users")
])
```

Without `on_delete`, deleting a referenced row sets an optional reference to null and is
refused for a required one. `migrate::run` runs each pending migration in a transaction, and
runs a migration only after the one that creates the tables it references.
`db.is_unique_violation(e)`, `is_foreign_key_violation(e)` and `is_not_null_violation(e)`
identify those errors on every dialect.

Built-in dialects: `terndb` and `postgres` (pgsql-gos). A third-party driver registers its
dialect with `sqlx::dialect::register`, and is ready when `sqlx::conformance::run` passes.

`tests/integration` runs the conformance suite against a fresh terndb folder and against the
PostgreSQL server at `GOS_PGSQL_TEST_URL`.
