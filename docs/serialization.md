# Serialization

Prism ships with the ability to serialize a syntax tree to a single string.
The string can then be deserialized back into a syntax tree using a language other than C.
This is useful for using the parsing logic in other tools without having to write a parser in that language.
The syntax tree still requires a copy of the original source, as for the most part it just contains byte offsets into the source string.

## Types

Let us define some simple types for readability.

### varuint

A variable-length unsigned integer with the value fitting in `uint32_t` using between 1 and 5 bytes, using the [LEB128](https://en.wikipedia.org/wiki/LEB128) encoding.
This drastically cuts down on the size of the serialized string, especially when the source file is large.

### varsint

A variable-length signed integer with the value fitting in `int32_t` using between 1 and 5 bytes, using [ZigZag encoding](https://protobuf.dev/programming-guides/encoding/#signed-ints) into [LEB128].

### string

| # bytes | field |
| --- | --- |
| varuint | the length of the string in bytes |
| ... | the string bytes |

### location

| # bytes | field |
| --- | --- |
| varuint | byte offset into the source string where this location begins |
| varuint | length of the location in bytes in the source string |

### comment

The comment type is one of:

* 0=`INLINE` (`# comment`)
* 1=`EMBEDDED_DOCUMENT` (`=begin`/`=end`)

| # bytes | field |
| --- | --- |
| `1` | comment type |
| location | the location in the source of this comment |

### comment attachment

A comment attachment lists the comments owned by a single node.
Only nodes that own comments have an attachment, and there are none unless the `attach_comments` option was set.

| # bytes | field |
| --- | --- |
| varuint | the node identifier of the node that owns the comments |
| varuint | number of comments owned by the node |
| varuint* | the index of each owned comment in the list of comments, ordered by start offset |

### magic comment

| # bytes | field |
| --- | --- |
| location | the location of the key of the magic comment |
| location | the location of the value of the magic comment |

### error

| # bytes | field |
| --- | --- |
| varuint | type |
| string | error message (ASCII-only characters) |
| location | the location in the source this error applies to |
| `1` | the level of the error: `0` for `syntax`, `1` for `argument`, `2` for `load`, `3` for `stack` |

### warning

| # bytes | field |
| --- | --- |
| varuint | type |
| string | warning message (ASCII-only characters) |
| location | the location in the source this warning applies to |
| `1` | the level of the warning: `0` for `default` and `1` for `verbose` |

### integer

| # bytes | field |
| --- | --- |
| `1` | `1` if the integer is negative, `0` if the integer is positive |
| varuint | the number of words in this integer, `0` if the integer is zero |
| varuint* | the words of the integer, least-significant to most-significant |

## Structure

The serialized string representing the syntax tree is composed of three parts: the header, the body, and the constant pool.
The header contains information like the version of prism that serialized the tree.
The body contains the actual nodes in the tree.
The constant pool contains constants that were interned while parsing.

The header is structured like the following table:

| # bytes | field |
| --- | --- |
| `5` | "PRISM" |
| `1` | major version number |
| `1` | minor version number |
| `1` | patch version number |
| `1` | `1` if only semantic fields were serialized, `0` if all fields were serialized |
| `1` | `1` if a separate filepath encoding follows, `0` if the filepath uses the source encoding |
| string | the filepath encoding name, present only when the preceding byte is `1` |
| string | the source encoding name |
| varsint | the start line |
| `8` | the checksum of the source up to the end of the `__END__` line in native endian order, see `pm_parser_checksum` |
| varuint | number of newline offsets |
| varuint* | newline offsets |
| varuint | number of comments |
| comment* | comments |
| varuint | number of nodes with attached comments |
| comment attachment* | comment attachments |
| varuint | number of magic comments |
| magic comment* | magic comments |
| location? | the optional location of the `__END__` keyword and its contents |
| varuint | number of errors |
| error* | errors |
| varuint | number of warnings |
| warning* | warnings |
| `1` | `1` if the source is continuable (incomplete but could become valid with more input), `0` otherwise |
| `4` | content pool offset |
| varuint | content pool size |

After the header comes the body of the serialized string.
The body consists of a sequence of nodes that is built using a postfix traversal order of the syntax tree: the children of each node come before the node itself, so the root node comes last.
The body ends at the content pool offset specified in the header.

The children of a node are the values of its `node`, `node?`, and `node[]` fields, which are serialized in the order in which the fields are listed in `config.yml`.
A `node` field is serialized as its node, a `node?` field is serialized as its node or as a single `0` byte if the node is not present, and a `node[]` field is serialized as each of its nodes in order.
A loader can therefore keep a stack of loaded nodes: a `0` byte pushes an absent node, and each node pops its children off the top of the stack (they are in field order) and then pushes itself.

After its children, each node is structured like the following table:

| # bytes | field |
| --- | --- |
| `1` | node type |
| varuint | node identifier |
| location | node location |
| varuint | node flags |

Every other field on the node is then appended to the serialized string. The fields can be determined by referencing `config.yml`. Depending on the type of field, it could take a couple of different forms, described below:

* `double` - A field that is a `double`. This is structured as a sequence of 8 bytes in native endian order.
* `node`, `node?` - Nothing is appended here, since the node has already been serialized as a child.
* `node[]` - A field that is an array of nodes. This is structured as a variable-length integer length, which is the number of children that belong to this field.
* `string` - A field that is a string. For example, this is used as the name of the method in a call node, since it cannot directly reference the source string (as in `@-` or `foo=`). This is structured as a variable-length integer byte length, followed by the string bytes (_without_ a trailing null byte).
* `filepath` - Serialized like a `string` field. Decode it with the filepath encoding from the header if present, or the source encoding otherwise.
* `constant` - A variable-length integer that represents an index in the constant pool.
* `constant?` - An optional variable-length integer that represents an index in the constant pool. If it's not present, then a single `0` byte will be written in its place.
* `integer` - A field that represents an arbitrary-sized integer. The structure is listed above.
* `location` - A field that is a location. This is structured as a variable-length integer start followed by a variable-length integer length.
* `location?` - A field that is a location that is optionally present. If the location is not present, then a single `0` byte will be written in its place. If it is present, then it will be structured just like the `location` child node.
* `uint8` - A field that is an 8-bit unsigned integer. This is structured as a single byte.
* `uint32` - A field that is a 32-bit unsigned integer. This is structured as a variable-length integer.

The `body` field of a `DefNode` is lazy, which means that loaders can skip it and load it later. The children of a `DefNode` are preceded by the following, which loaders that do not skip lazy fields can ignore:

| # bytes | field |
| --- | --- |
| `1` | `255` |
| `4` | the byte length of the children that come before the `body` child |
| `4` | the byte length of the `body` child |

After the syntax tree, the content pool is serialized. This is a list of constants that were referenced from within the tree. The content pool begins at the offset specified in the header. Every constant is embedded in the serialization. Each constant is structured as follows:

| # bytes | field |
| --- | --- |
| `4` | the byte offset in the serialization for the contents of the constant |
| `4` | the byte length in the serialization |

After the constant pool, the contents of the constants are serialized. This is just a sequence of bytes that represent the contents of the constants. At the end of the serialization, the buffer is null terminated.

## APIs

The relevant APIs and struct definitions are listed below:

```c
// A pm_buffer_t is a simple memory buffer that stores data in a contiguous
// block of memory. It is used to store the serialized representation of a
// prism tree.

// Parse and serialize the AST represented by the given source to the given
// buffer.
void pm_serialize_parse(pm_buffer_t *buffer, const uint8_t *source, size_t length, const char *data);
```

Typically you would allocate a `pm_buffer_t` and call `pm_serialize_parse`, as in:

```c
void
serialize(const uint8_t *source, size_t length) {
  pm_buffer_t *buffer = pm_buffer_new();
  pm_serialize_parse(buffer, source, length, NULL);

  // Do something with the serialized string.

  pm_buffer_free(buffer);
}
```

The final argument to `pm_serialize_parse` is an optional string that controls the options to the parse function. This includes all of the normal options that could be passed to `pm_parser_init` through a `pm_options_t` struct, but serialized as a string to make it easier for callers through FFI. Note that no `varuint` are used here to make it easier to produce the data for the caller, and also serialized size is less important here. The format of the data is structured as follows:

| # bytes | field                      |
| ------- | -------------------------- |
| `4`     | the length of the filepath |
| ...     | the filepath bytes         |
| `1`     | `1` if a filepath encoding is present, `0` if the filepath uses the source encoding |
| `4`     | byte length of the encoding name, present only when a filepath encoding is supplied |
| ...     | encoding name bytes, present only when a filepath encoding is supplied |
| `1`     | whether that encoding is ASCII-compatible, present only when a filepath encoding is supplied |
| `4`     | the line number            |
| `4`     | the length of the source encoding name |
| ...     | the encoding bytes         |
| `1`     | frozen string literal      |
| `1`     | command line flags         |
| `1`     | syntax version, see [pm_options_version_t](https://github.com/ruby/prism/blob/main/include/prism/options.h) for valid values |
| `1`     | whether or not the encoding is locked (should almost always be false) |
| `1`     | main script                |
| `1`     | partial script             |
| `1`     | freeze                     |
| `1`     | attach comments            |
| `4`     | the number of scopes       |
| ...     | the scopes                 |

Command line flags are a bitset. By default every flag is `0`. It includes the following values:

* `0x1` - the `-a` option
* `0x2` - the `-e` option
* `0x4` - the `-l` option
* `0x8` - the `-n` option
* `0x10` - the `-p` option
* `0x20` - the `-x` option

Scopes are ordered from the outermost scope to the innermost one.

Each scope is laid out as follows:

| # bytes | field                      |
| ------- | -------------------------- |
| `4`     | the number of locals       |
| ...     | the locals                 |

Each local is laid out as follows:

| # bytes | field                      |
| ------- | -------------------------- |
| `4`     | the length of the local    |
| ...     | the local bytes            |

The data can be `NULL` (as seen in the example above).
