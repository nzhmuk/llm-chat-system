---
paths:
  - "web-app/app/database/migrations/2026_*.php"
---

# Database migrations of the chat app

- Never edit an existing migration file. Put every schema change in a new file named
  `YYYY_MM_DD_HHMMSS_<add|create|drop>_<what>_table.php` in `web-app/app/database/migrations/`,
  as `2026_06_22_120000_add_cleared_to_chat_sessions_table.php` does.
- `down()` undoes exactly what `up()` did: `Schema::create('<table>')` is undone by
  `Schema::dropIfExists('<table>')`, and a column added with `Schema::table()` is undone by
  `$table->dropColumn('<column>')`.
- A column added to an existing table is placed with `->after('<column>')`.
- A column that only accepts a fixed set of values ends with a `//` comment that lists them,
  separated by `|`: `$table->string('role'); // user|assistant`.
- A foreign key is `$table->foreignId('<table>_id')->constrained()->cascadeOnDelete()`.
