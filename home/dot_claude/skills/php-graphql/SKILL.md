---
name: php-graphql
description: Patterns for PHP GraphQL APIs built on Laravel and Lighthouse. Use when changing a schema, fixing a GraphQL bug, checking for N+1 queries, or debugging resolver, directive, or schema cache problems.
---

Working patterns for PHP GraphQL projects (Laravel + Lighthouse). Adapt commands to the project, e.g. prefix artisan with the project's Docker command.

## Breaking-change check

Any change that touches the schema (`.graphql` files, directives, scalars, or types registered in PHP) gets a schema diff.

1. Before editing, save a baseline: `bash ~/.claude/skills/php-graphql/scripts/schema-diff.sh save`
2. Make the change.
3. Compare: `bash ~/.claude/skills/php-graphql/scripts/schema-diff.sh diff`

For Docker, set `ARTISAN`, e.g. `ARTISAN="docker compose exec -T app php artisan"`. The script clears the schema cache before printing, so a stale cache can't hide a change. It only writes its baseline file and never touches git state.

Reading the diff:
- Additions (new types, new fields, new optional arguments) are usually safe.
- A non-empty diff is not automatically breaking, and an empty diff doesn't prove the change is safe. Check the list below too.

A change is breaking when any of these is true:
- A config default that affects responses changed.
- A field, type, enum value, or argument was removed or renamed.
- An input field or argument became non-nullable, an output field became nullable, or a field changed type.
- A new required argument or required input field was added.
- Error messages or error extensions that clients match on changed.
- The response shape changed for an existing query (nesting, pagination type, ordering).

Report breaking changes explicitly rather than burying them in a summary.

## Bug fixes start with a failing test

- Reproduce the bug with the smallest test that fails before the fix and passes after it. The reproduction is the first deliverable.
- Get the exact query, variables, and error JSON first. Don't guess the query from the description.
- Use Lighthouse's test helpers: the `Nuwave\Lighthouse\Testing\MakesGraphQLRequests` trait (`$this->graphQL(...)`), plus `RefreshesSchemaCache` when tests change the schema.
- Use a plain test case for schema and resolver logic, and a database-backed test (e.g. `RefreshDatabase`) when the bug involves models or relations.

```php
public function testUserPostsAreReturned(): void
{
    $user = User::factory()->hasPosts(2)->create();

    $this->graphQL(/** @lang GraphQL */ '
        query ($id: ID!) {
            user(id: $id) { posts { id } }
        }
    ', ['id' => $user->id])
        ->assertJsonCount(2, 'data.user.posts');
}
```

## N+1 checks

- Assert the number of queries in tests for any list field that loads relations.
- Seed at least 2 parent rows. With a single parent, an N+1 problem produces the same query count as a batched load and stays hidden.
- Count queries with Laravel's query log around the request, then assert a fixed number that doesn't grow with the row count.

```php
DB::enableQueryLog();
$this->graphQL(/** @lang GraphQL */ '{ users { posts { id } } }');
$this->assertCount(2, DB::getQueryLog());
```

- Prefer Lighthouse relation directives (`@hasMany`, `@belongsTo`, and so on) over custom resolvers that call relations directly, since the directives batch-load.

## Debugging playbook

Work in this order:
1. Get the exact query, variables, error JSON, and versions (PHP, Laravel, Lighthouse, webonyx/graphql-php).
2. Reproduce it in a test (see above).
3. Rule out a stale schema cache: `php artisan lighthouse:clear-schema-cache`. A stale cache is the usual cause when schema edits don't take effect.
4. Get the real error: raise `LIGHTHOUSE_DEBUG` (with `APP_DEBUG=true`) so messages and traces aren't masked.
5. Change one thing at a time and re-run:
   - Set `lighthouse.batchload_relations` to `false` to see if batch loading is involved.
   - Compare `php artisan lighthouse:print-schema` output against what you expect, e.g. to catch a directive that didn't apply.
   - Pin or compare the webonyx/graphql-php version when behavior changed after an update.

Common causes:
- "Directive not found": the directive class isn't in a registered namespace, or its name doesn't match (`FooDirective` for `@foo`).
- Masked "Internal server error": debug flags are off. See step 4.
- Passes locally, fails in CI: different dependency versions (e.g. a lowest-dependency CI run) or a cached schema in the CI image.
- Unexpected nulls in nested fields: authorization checks that run differently under batch loading. Toggle batch loading to confirm.
