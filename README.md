# mysql

A MySQL client for Lerta, which speaks MySQL's protocol itself, over std:net, so it needs no client library on the system.

A package takes it as a dependency by `lerta add github.com/lerta-lang/mysql`, which writes its newest version to the package's `package.llit`.

```lerta
import MySQL from 'mysql'

db := await MySQL.connect('127.0.0.1', user: 'app', password: 'secret', database: 'app')
await db.execute('INSERT INTO people (name) VALUES (?)', ['ann'])
for row in await db.query('SELECT id, name FROM people WHERE id >= ?', [1])
  print "#{row.int('id')}: #{row.text('name')}"
db.close()
```

| Name | |
|---|---|
| `MySQL.connect(host: String, { port = 3306, user: String, password = '', database: String?, tls = false, trusted: String?, server_public_key: String?, allow_public_key_retrieval = false, statement_cache = 16 }): Promise<MySQL>` | Connects as the user, to the database if one is given. Up to `statement_cache` statements are kept prepared by their SQL, the least recently used closed first, so that one of the same SQL runs in one exchange with the server rather than two; 0 keeps none. A statement keeps the session's settings, as `sql_mode`, that it was prepared under, so a statement that begins with `SET`, after blanks and comments, executable ones as `/*!40101 SET` too, closes all of them; a setting changed otherwise, as by a procedure, is not seen by those kept. They count towards the server's `max_prepared_stmt_count`, for all connections together. With `tls`, the connection goes over TLS, verified for the host as `connect_tls` of std:net verifies it, against the certificates in PEM of `trusted` in place of the system's; `trusted` without `tls` throws. `server_public_key` and `allow_public_key_retrieval` are for a password without TLS (below). |
| `db.execute(sql, parameters = []): Promise<Int>` | Runs one statement and gives the rows that it changed. |
| `db.query(sql, parameters = []): Promise<Row[]>` | Runs one statement and gives its rows. Columns of one name throw: name them apart with `AS`. |
| `db.execute_for_id(sql, parameters = []): Promise<Int>` | Runs one statement and gives the id that the server tells of it, as `mysql_insert_id()` of its C API does: the first that an AUTO_INCREMENT column made for its rows, or else the last that the statement stored in such a column itself, or that of the row that `ON DUPLICATE KEY UPDATE` changed, or what `LAST_INSERT_ID(expr)` set, or 0. An id that is negative or beyond the greatest `Int`, which the server tells alike, throws a `CastError` after the statement has run. |
| `db.transaction(body: (Transaction) -> Promise): Promise` | Runs the body in a transaction, given its handle, which runs its statements: commits it once the body ends, or rolls it back if the body or the commit throws, and throws again. One inside another is a savepoint, which rolls back alone. While one is open, the database's own statements throw. A statement that begins with `COMMIT` or `ROLLBACK`, after blanks and comments, throws a `ValueError`; the server prepares no other that begins or ends one, as `BEGIN` or `SAVEPOINT`. One that ends it implicitly, as `SET autocommit = 1` or a `CREATE TABLE`, the body is not to run. |
| `db.from_transaction<T>(body: (Transaction) -> Promise<T>): Promise<T>` | As `transaction`, giving what the body gives. |
| `db.close(): void` | Closes the connection; the methods throw after it. |
| `Value` | `(Int \| Float \| String \| Binary)?`, as below. |
| `Row` | A row, whose columns `int`, `float`, `text`, `blob` and `value` read by name, and `names` lists. |
| `MySQLError` | What the server fails a command with: `message`, `code`, its error number, as 1062 of a duplicate key, and `state`, its SQLSTATE. |

- **Statements** are prepared, so parameters are sent apart from the SQL, `?` taking each by place; a count of parameters that differs throws a `ValueError`. A statement that the server does not prepare, as `LOCK TABLES`, cannot be run.
- **Values.** Integers and YEAR are `Int`s; a BIGINT UNSIGNED beyond the greatest `Int` throws a `CastError`. FLOAT and DOUBLE are `Float`s. DECIMAL, the dates and times, as `2024-02-29 13:04:05.123456` and `-838:59:59`, with as many digits of a second as the column has, and JSON are `String`s, as MySQL writes them. Text is a `String`, or a `Binary` where it is not UTF-8; BLOB, BINARY and BIT are `Binary`s. NULL is nil.
- **Parameters** are sent as BIGINT, DOUBLE, text or BLOB, by the type of the value.
- **Authentication** is by `caching_sha2_password` or `mysql_native_password`. `caching_sha2_password` asks for the password itself where the server has not cached the user's scramble, as at the first connection after it starts. The password then goes:
  - over TLS, in the clear;
  - without TLS, encrypted with `server_public_key`, the server's RSA public key in PEM, as its `Caching_sha2_password_rsa_public_key` status shows it;
  - without TLS, with `allow_public_key_retrieval`, encrypted with the key that the server sends for it. An attacker on the way could send its own and read the password, so it is for a network that none can come between, as a private network of a cloud;
  - otherwise nowhere: the connection throws an `IOError`, as libmysqlclient and Connector/J refuse it too.
- **One at a time.** A connection runs one statement at a time: those called meanwhile wait their turn. Cancelling a statement that waits its turn takes it out of the line; cancelling one under way closes the connection, which cannot tell where the server's answer ends.
- The connection talks utf8mb4.

## Tests

`compose.yaml` runs MySQL 8.4 with the users of `tests/data/init.sql`, for the tests that need a server:

```sh
docker compose up -d --wait
MYSQL_TEST_PORT=3307 lerta test tests
```

Without `MYSQL_TEST_PORT`, those tests do not run.

## License

MIT or Apache-2.0, at your option: [LICENSE-MIT](LICENSE-MIT), [LICENSE-APACHE](LICENSE-APACHE).
