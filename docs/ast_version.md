# AST version

`Prism::AST_VERSION` is an integer. Parsers with the same AST version produce the same node structure and assign the same node ids for the same set of source and options set. `Node#node_id` is therefore valid across equivalent parses if the AST version does not change.

## Updating the AST version

Update the AST version when:

* A node is added or removed
* A node type or position among siblings is changed
* A node id is assigned in a different order

Do not update the AST version when:

* Adding additional fields (like internal locations)
* Changing the value of a field

## Release history

AST versions are numbered incrementally from the first Prism version that supported `node_id` (1.0.0):

| AST version | First released | Prism releases or CRuby backports |
| ---: | --- | --- |
| 1 | 2024-08-28 | 1.0.0 |
| 2 | 2024-10-02 | 1.1.0 |
| 3 | 2024-10-10 | 1.2.0 |
| 4 | 2024-12-21 | 1.3.0 |
| 5 | 2025-01-10 | v1.3.1 (Shopify fork), v1.3.2 (upstream and fork) |
| 6 | 2025-02-14 | CRuby 3.4.2 |
| 7 | 2025-03-18 | 1.4.0 |
| 8 | 2025-04-14 | CRuby 3.4.3, 3.4.4 |
| 9 | 2025-07-15 | CRuby 3.4.5 |
| 10 | 2025-09-12 | 1.5.0, 1.5.1 |
| 11 | 2025-10-09 | 1.5.2, 1.6.0 |
| 12 | 2025-12-18 | 1.7.0, 1.8.0, 1.9.0 |
| 13 | 2026-03-16 | 1.8.1, 1.8.2 |
| 14 | 2026-06-30 | CRuby 3.4.10 through 3.4.13 |
| 15 | 2026-10-15 | 2.0.0.rc1 |
| 16 | 2026-10-20 | 2.0.0.rc2, 2.0.0, 2.1.0 |
| 17 | 2026-12-08 | 2.2.0 |
| 18 | 2026-12-11 | 2.3.0 |

## Using VM node ids on existing CRuby releases

A consumer can maintain the lookup entirely in Ruby. Use the stock CRuby release revision (`RUBY_REVISION`) to look up the producer. For a separately installed gem, read `Prism::AST_VERSION` when available, otherwise look up the exact upstream `Prism::VERSION` in the release history. When the active parser is the original default gem shipped with that interpreter, use the vendored entry for both sides.

| Stock CRuby release | Vendored Prism | AST version |
| --- | --- | --- |
| 3.4.0, 3.4.1 | Reports 1.2.0 | 4 |
| 3.4.2 | Reports 1.2.0 | 6 |
| 3.4.3, 3.4.4 | Reports 1.2.0 | 8 |
| 3.4.5 | Reports 1.2.0 | 9 |
| 3.4.6, 3.4.7 | 1.5.1 | 10 |
| 3.4.8, 3.4.9 | 1.5.2 | 11 |
| 4.0.0 | 1.7.0 | 12 |
| 4.0.1 | 1.8.0 | 12 |
| 4.0.2 through 4.0.7 | 1.8.1 | 13 |
| 3.4.10 through 3.4.13 | 1.5.3 on the Ruby 3.4 maintenance branch | 14 |
| 4.0.8 through 4.0.10 | 1.8.2 | 13 |

An unknown revision or an unclassified vendored tree provides no evidence for reusing a VM id with a separately installed gem. For those pairs, skip the id lookup.
