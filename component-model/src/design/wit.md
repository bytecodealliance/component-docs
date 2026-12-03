# An Overview of WIT

The WIT (Wasm Interface Type) language is used to define Component Model [interfaces](#interfaces) and [worlds](#worlds).
WIT isn't a general-purpose programming language and doesn't define behaviour;
it defines only _contracts_ between components.

To define a new component, you will need to define worlds and interfaces
by writing code in the Wasm Interface Type (WIT) language.
WIT also serves as documentation for existing components
that you may wish to use.

This topic provides an overview of key elements of the WIT language.
The official WIT specification and history can be found in the [`WebAssembly/component-model` repository](https://github.com/WebAssembly/component-model/blob/main/design/mvp/WIT.md).

- [An Overview of WIT](#an-overview-of-wit)
  - [Structure of a WIT file](#structure-of-a-wit-file)
  - [Comments](#comments)
  - [Documentation](#documentation)
  - [Identifiers](#identifiers)
  - [Built-in types](#built-in-types)
    - [Primitive types](#primitive-types)
    - [Lists](#lists)
    - [Options](#options)
    - [Results](#results)
    - [Tuples](#tuples)
    - [Maps](#maps)
    - [Streams](#streams)
    - [Futures](#futures)
  - [User-defined types](#user-defined-types)
    - [Records](#records)
    - [Variants](#variants)
    - [Enums](#enums)
    - [Resources](#resources)
    - [Flags](#flags)
    - [Type aliases](#type-aliases)
  - [Functions](#functions)
    - [Asynchronous functions](#asynchronous-functions)
  - [Interfaces](#interfaces)
    - [Using definitions from elsewhere](#using-definitions-from-elsewhere)
  - [Worlds](#worlds)
    - [Interfaces from other packages](#interfaces-from-other-packages)
    - [Inline interfaces](#inline-interfaces)
    - [Named imports and exports of interfaces](#named-imports-and-exports-of-interfaces)
    - [External IDs](#external-ids)
    - [Including other worlds](#including-other-worlds)
  - [Packages](#packages)
    - [Top-level `use`](#top-level-use)
    - [Nested package definitions](#nested-package-definitions)
  - [Feature gates](#feature-gates)
  - [Unstable language features](#unstable-language-features)

## Structure of a WIT file

A WIT file contains one or more **interfaces** or **worlds**. An interface or world can define **types** and/or **functions**.

> Types and functions can't be defined outside of interfaces or worlds.

A file may optionally start with a **package** declaration,
and may contain top-level [`use` statements](#top-level-use)
and [nested package definitions](#nested-package-definitions).

## Comments

WIT comment syntax is similar to the one used by the C++ family of languages:

* Everything from `//` to end of line is a comment.
* Any text enclosed in `/*` ... `*/` is a comment.
  * Unlike the C++ family, block comments _can_ be nested, e.g. `/* blah /* rabbit */ rhubarb */`.

## Documentation

WIT defines special comment formats for documentation:

* Everything from `///` to end of line is documentation for the following item.
* Any text enclosed in `/**` ... `*/` is documentation for the following item.

For example:

```wit
/// Prints "hello".
print-hello: func();

/**
Prints "hello".
*/
print-hello: func();
```

## Identifiers

_Identifiers_ are names for variables, functions, types, interfaces, and worlds.
WIT identifiers have a slightly different set of rules
from what you might be familiar with in languages like C, Rust, and Java.
These rules apply to all names, except for packages.
Package identifiers are a little more complex and will be covered in the [Packages section](#packages).

* Identifiers are restricted to ASCII `kebab-case`: sequences of words, separated by single hyphens.
  * Double hyphens (`--`) are not allowed.
  * Hyphens aren't allowed at the beginning or end of the sequence, only between words.
* An identifier may be preceded by a single `%` sign.
  * This is _required_ if the identifier would otherwise be a WIT keyword.
    For example, `interface` is **not** a legal identifier, but `%interface` is legal.
* Each word may contain only ASCII letters and digits.
  * The first word cannot begin with a digit. The remaining words can begin with either a digit or a ASCII letter.
  * A word cannot contain a non-ASCII Unicode character.
  * A word cannot contain punctuation, underscores, etc.
* Each word must be either all `lowercase` or all `UPPERCASE`.
  * Different words in the identifier may have different cases. For example, `WIT-demo` is allowed.
* An identifier cannot be a WIT keyword such as `interface` (unless preceded by a `%` sign).

## Built-in types

The types in this section are defined by the WIT language itself.

### Primitive types

WIT defines the following primitive types:

| Identifier                 | Description |
|----------------------------|-------------|
| `bool`                     | Boolean value `true` or `false`. |
| `s8`, `s16`, `s32`, `s64`  | Signed integers of the appropriate width. For example, `s32` is a signed 32-bit integer. |
| `u8`, `u16`, `u32`, `u64`  | Unsigned integers of the appropriate width. For example, `u32` is an unsigned 32-bit integer. |
| `f32`, `f64`               | Floating-point numbers of the appropriate width. For example, `f64` is a 64-bit (double precision) floating-point number. See the note on `NaN`s below. |
| `char`                     | Unicode character. (Specifically, a [Unicode scalar value](https://unicode.org/glossary/#unicode_scalar_value).) |
| `string`                   | A Unicode string: that is, a finite sequence of characters. |

> The `f32` and `f64` types support the usual set of IEEE 754 single and double-precision values,
> except that they logically only have a single `nan` value.
> The exact bit-level representation of an IEEE 754 `NaN`
> is not guaranteed to be preserved when values pass through WIT interfaces
> as the singular WIT `nan` value.

### Lists

`list<T>` for any type `T` denotes an ordered sequence of values of type `T`.
`T` can be any type, built-in or user-defined:

```wit
list<u8>       // byte buffer
list<customer> // a list of customers
```

This is similar to Rust `Vec`, or Java `List`.

### Options

`option<T>` for any type `T` may contain a value of type `T`, or may contain no value.
`T` can be any type, built-in or user-defined.
For example, a lookup function might return an option in order to allow
for the possibility that the lookup key wasn't found:

```wit
option<customer>
```

This is similar to Rust `Option`, C++ `std::optional`, or Haskell `Maybe`.

> This is a special case of a [variant](#variants) type.
> WIT defines it so that there is a common way of expressing it,
> so that you don't need to create a variant type for every value type,
> and to enable it to be mapped idiomatically into languages with option types.

### Results

`result<T, E>` for any types `T` and `E`
may contain a value of type `T` _or_ a value of type `E`
(but not both).
For example, a HTTP request function might return a result,
with the success case (the `T` type) representing a HTTP response,
and the error case (the `E` type) representing the various kinds of error that might occur:

```wit
result<http-response, http-error>
```

This is similar to Rust `Result`, or Haskell `Either`.

> This is a special case of a [variant](#variants) type.
> WIT defines the `result` type so that there is a common way of expressing this behavior,
> so that developers don't need to create variant types for every combination of value and error types,
> and to enable it to be mapped idiomatically into languages with result or "either" types.

Sometimes there is no data associated with one or both of the cases.
For example, a `print` function could return an error code if it fails,
but has nothing to return if it succeeds.
In this case, you can omit the corresponding type as follows:

```wit
result<u32>     // no data associated with the error case
result<_, u32>  // no data associated with the success case
result          // no data associated with either case
```

The underscore `_` stands in "no data" and is generally represented as
the unit type in a target language (e.g. `()` in Rust, `null` in JavaScript).

### Tuples

A `tuple` type is an ordered _fixed-length_ sequence of values of specified types.
It is similar to a [_record_](#records), except that the fields are identified by indices
instead of by names.

```wit
tuple<u64, string>      // An integer and a string
tuple<u64, string, u64> // An integer, then a string, then an integer
```

This is similar to tuples in Rust or OCaml.

### Maps

`map<K, V>` is a collection of key-value pairs,
where `K` is the key type and `V` is the value type.

```wit
map<string, u32>          // e.g. word counts
map<u64, list<customer>>  // customers grouped by account ID
```

The key type `K` must be a primitive integer type, `char`, `bool`, or `string`.
The value type `V` may not contain a resource handle, `stream`, `future`, or `error-context`,
either directly or nested inside another type.

A map is semantically equivalent to a list of key-value tuples,
but bindings generators represent it with the target language's native associative type
(for example, `HashMap` in Rust or `Map` in JavaScript).
If a key appears more than once, the last value wins.
See the [WIT specification][wit-spec-map] for the precise semantics.

[wit-spec-map]: https://github.com/WebAssembly/component-model/blob/main/design/mvp/WIT.md#:~:text=The%20map%20type%20is%20semantically%20equivalent

Maps were added after WASI 0.2;
check that your toolchain supports them before using them.

### Streams

`stream<T>` for any type `T` denotes an asynchronous, ordered sequence of values of type `T`.
Unlike a `list<T>`, which contains all of its values at once,
a `stream<T>` delivers values incrementally:
the producer pushes elements as they become available,
and the consumer receives them as they arrive.

```wit
stream<u8>        // a stream of bytes
stream<log-entry> // a stream of records
```

A `stream<T>` is a Canonical ABI value, not a resource:
it can be returned from a function, accepted as a parameter,
and passed across component boundaries the same way a primitive type is.
A middle component can also hand a stream along without consuming it.

The element type can be omitted (`stream`) for a stream that carries no data
and only signals progress or completion.

Streams were added for WASI 0.3 and are most often paired with a [`future`](#futures)
that signals when the stream has terminated;
the stream-plus-future tuple shape appears throughout
[`wasi:filesystem`](https://github.com/WebAssembly/WASI/tree/main/proposals/filesystem),
[`wasi:cli`](https://github.com/WebAssembly/WASI/tree/main/proposals/cli),
and [`wasi:sockets`](https://github.com/WebAssembly/WASI/tree/main/proposals/sockets).

For the underlying motivation, see [Async, Streams, and Futures](./async.md).

### Futures

`future<T>` for any type `T` is a typed handle for a single value of type `T`
that will become available later.
A function returning a `future<T>` does not block on the value being produced;
the caller awaits the future when it needs the value.

```wit
future<u32>                          // a future that will resolve to a u32
future<result<response, error-code>> // a future that will resolve to either a response or an error
```

Like `stream<T>`, `future<T>` is a Canonical ABI value rather than a resource,
so it travels across component boundaries the same way primitives do.
The value type can be omitted (`future`) for a future that only signals completion.

Futures were added for WASI 0.3.
They are similar to a [`Promise`](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Promise) in JavaScript
or a [`std::future::Future`](https://doc.rust-lang.org/std/future/trait.Future.html) in Rust.

For the underlying motivation, see [Async, Streams, and Futures](./async.md).

## User-defined types

New domain-specific types can be defined within an `interface` or `world`.

### Records

A `record` type declares a set of named fields, each of the form `name: type`,
separated by commas.
A record instance contains a value for every field.
Field types can be built-in or user-defined.
The syntax is as follows:

```wit
record customer {
    id: u64,
    name: string,
    picture: option<list<u8>>,
    account-manager: employee,
}
```

Records are similar to C or Rust `struct`s.

> User-defined records can't be generic (that is, parameterised by type).
> Only built-in types can be generic.

### Variants

A `variant` type represents data whose structure varies.
The declaration defines a list of cases;
each case has a name and, optionally,
a type of data associated with that case.
An instance of a variant type matches exactly one case.
Cases are separated by commas.
The syntax is as follows:

```wit
variant allowed-destinations {
    none,
    any,
    restricted(list<address>),
}
```

This can be read as "an allowed destination is either none, any,
or restricted to a particular list of addresses".

Variants are similar to Rust `enum`s or OCaml discriminated unions.
The closest C equivalent is a tagged union, but variants in WIT
both take care of the "tag" (the case)
and enforce the correct data shape for each tag.

> User-defined variants can't be generic (that is, parameterised by type).
> Only built-in types can be generic.

### Enums

An `enum` type is a variant type where none of the cases have associated data:

```wit
enum color {
    hot-pink,
    lime-green,
    navy-blue,
}
```

This can provide a simpler representation in languages without discriminated unions.
For example, a WIT `enum` can translate directly to a C/C++ `enum`.

### Resources

A resource is a handle to some entity that exists outside of the component.
Resources describe entities that can't or shouldn't be copied:
entities that should be passed by reference rather than by value.
Components can pass resources to each other via a handle.
They can pass ownership of resources, or pass non-owned references to resources.

> If you're not familiar with the concepts of borrowing and ownership
> for references, see [the Rust documentation](https://doc.rust-lang.org/book/ch04-01-what-is-ownership.html).

Unlike other WIT types, which are simply plain data,
resources only expose behavior through methods.
Resources can be thought of as _objects that implement_ an interface.
("Interface" here is used in the object-oriented programming sense,
not in the sense of a WIT interface.)

For example, we could model a blob (binary large object) as a resource.
The following WIT defines the `blob` resource type,
which contains a constructor, two methods, and a static function:

```wit
resource blob {
    constructor(init: list<u8>);
    write: func(bytes: list<u8>);
    read: func(n: u32) -> list<u8>;
    merge: static func(lhs: blob, rhs: blob) -> blob;
}
```

As shown in the `blob` example, a resource can contain:

- _methods_: functions that implicitly take a `self` (AKA `this`) parameter that is a handle.
  (Some programming languages use the `this` keyword instead of `self`.)
  `read` and `write` are methods.
- _static functions_: functions which do not have an implicit `self` parameter
  but are meant to be nested in the scope of the resource type,
  similarly to static functions in C++ or Java.
  `merge` is a static function.
- at most one _constructor_: a function that is syntactic sugar for
  a function returning a handle of the containing resource type.
  The constructor is declared with `constructor`.

A constructor normally has no written return type and implicitly returns the resource.
A constructor that can fail may instead declare a return type of the form `result<R, E>`,
where `R` is the containing resource type:

```wit
resource connection {
    constructor(address: string) -> result<connection, connect-error>;
}
```

A method can be rewritten to be a function with a borrowed `self` parameter,
and a constructor can be rewritten to a function that returns a value
owned by the caller.
For example, the `blob` resource [above](#resources) could be approximated as:

```wit
resource blob;
blob-constructor: func(bytes: list<u8>) -> blob;
blob-write: func(self: borrow<blob>, bytes: list<u8>);
blob-read: func(self: borrow<blob>, n: u32) -> list<u8>;
blob-merge: static func(lhs: blob, rhs: blob) -> blob;
```

When a `resource` type name is wrapped with `borrow<...>`,
it stands for a "borrowed" resource.
A borrowed resource represents a temporary loan of a resource
from the caller to the callee for the duration of the call.
In contrast, when the owner of an owned resource drops that resource,
the resource is destroyed.
(Dropping the resource means either explicitly dropping it
if the underlying programming language supports that,
or returning without transferring ownership to another function.)

> More precisely, these are borrowed or owned `handles` of the resource.
> Learn more about `handles` in the [upstream component model specification](https://github.com/WebAssembly/component-model/blob/main/design/mvp/WIT.md#handles).

### Flags

A `flags` type is a set of named booleans.

```wit
flags allowed-methods {
    get,
    post,
    put,
    delete,
}
```

> A `flags` type is logically equivalent to a record type where each field is of type `bool`,
> but it is represented more efficiently (as a bitfield) at the binary level.

### Type aliases

You can define a new type alias using `type ... = ...`.
Type aliases are useful for giving shorter or more meaningful names to types:

```wit
type buffer = list<u8>;
type http-result = result<http-response, http-error>;
```

## Functions

A function is defined by a name and a function type.
As with record fields, the name is separated from the type by a colon:

```wit
do-nothing: func();
```

The function type is the keyword `func`,
followed by a parenthesised, comma-separated list of parameters (names and types).
If the function returns a value, this is expressed as an arrow symbol (`->`) followed by the return type:

```wit
// This function does not return a value
print: func(message: string);

// These functions return values
add: func(a: u64, b: u64) -> u64;
lookup: func(store: kv-store, key: string) -> option<string>;
```

To express a function that returns multiple values,
you can use any compound type (such as [tuples](#tuples) or [records](#records)).

```wit
get-customers-paged: func(cont: continuation-token) -> tuple<list<customer>, continuation-token>;
```

A function can be declared inside an [interface](#interfaces),
or can be declared as an import or export in a [world](#worlds).

### Asynchronous functions

A function can be declared `async`, indicating that the call may suspend before producing its result:

```wit
// An async function returning a result
handle: async func(request: request) -> result<response, error-code>;
```

The runtime owns the scheduling; from the WIT perspective, the call looks like an ordinary function.
Bindings generators emit each side in the host language's natural async idiom:
an `async fn` in Rust, a `Promise`-returning function in JavaScript, and so on.

Asynchronous functions were added for WASI 0.3, alongside [`stream<T>`](#streams) and [`future<T>`](#futures).
For the underlying motivation, see [Async, Streams, and Futures](./async.md).

## Interfaces

An interface is a named set of types and functions,
enclosed in braces and introduced with the `interface` keyword:

```wit
interface canvas {
    type canvas-id = u64;

    record point {
        x: u32,
        y: u32,
    }

    draw-line: func(canvas: canvas-id, from: point, to: point);
}
```

Notice that types and functions in an interface are _not_ comma-separated.

### Using definitions from elsewhere

An interface can reuse types declared in another interface via a `use` directive.
The `use` directive must give the interface where the types are declared,
then a dot, then a braced list of the types to be reused.
The interface can then refer to the types named in the `use`.

```wit
interface types {
    type dimension = u32;
    record point {
        x: dimension,
        y: dimension,
    }
}

interface canvas {
    use types.{dimension, point};
    type canvas-id = u64;
    draw-line: func(canvas: canvas-id, from: point, to: point, thickness: dimension);
}
```

The `canvas` interface uses the types `dimension` and `point` declared in the `types` interface.

> Even if you are only using one type, it must still be enclosed in braces.
> For example, `use types.{dimension}` is legal but `use types.dimension` is not.

This works across files as long as the files are in the same package (effectively, in the same directory).
The interface being used may appear before or after the interface that uses it,
but `use` relationships between interfaces must not form a cycle.

Types can be renamed as they are imported, using `as`:

```wit
interface canvas {
    use types.{dimension as size, point};
    // ...
}
```

To use types from an interface in another [package](#packages),
give the fully qualified interface name,
optionally including the package version:

```wit
interface handler {
    use wasi:http/types.{request, response};
    use wasi:clocks/wall-clock@0.2.0.{datetime};
    // ...
}
```

To avoid repeating long qualified names,
you can also use a [top-level `use`](#top-level-use).

## Worlds

Roughly, a world describes the contract of a component.
A world describes a set of imports and exports,
enclosed in braces and introduced with the `world` keyword.
Imports and exports may be interfaces or specific functions.
Exports describe the interfaces or functions provided by a component.
Imports describe the interfaces or functions that a component depends on.

```wit
interface printer {
    print: func(text: string);
}

interface error-reporter {
    report-error: func(error-message: string);
}

world multi-function-device {
    // The component implements the `printer` interface
    export printer;

    // The component implements the `scan` function
    export scan: func() -> list<u8>;

    // The component needs to be supplied with an `error-reporter`
    import error-reporter;
}
```

This code defines a world called `multi-function device`,
with two exports, a `printer` interface and a `scan` function.
The exported `printer` interface is defined in the same file.
The imported `error-reporter` interface is also defined in the same file.
From looking at the `error-reporter` interface,
you can see that when a world imports an interface,
the full interface with types and function declarations
needs to be provided,
not just the name of the interface.

Within a world, every import name must be unique, and every export name must be unique.
Imports and exports are separate scopes,
so the same name can be both imported and exported.

### Interfaces from other packages

To import and export interfaces defined in other packages,
you can use `package/name` syntax:

```wit
world http-proxy {
    export wasi:http/incoming-handler;
    import wasi:http/outgoing-handler;
}
```

> As this example shows, import and export apply at the interface level, not the package level.
> You can import one interface defined in a package,
> while exporting another interface defined in the same package.
> A package groups definitions together; it doesn't describe a coherent set of behaviours.

WIT does not define how packages are resolved; different tools may resolve them in different ways.

### Inline interfaces

Interfaces can be declared inline in a world:

```wit
world toy {
    export example: interface {
        do-nothing: func();
    }
}
```

### Named imports and exports of interfaces

`import wasi:keyvalue/store;` imports an interface under its own name, `wasi:keyvalue/store`,
so a world can import a given interface only once that way.
To import or export an interface under a name of your choosing,
write the name, a colon, and then the interface:

```wit
world my-world {
    import users: wasi:keyvalue/store;
    import catalog: wasi:keyvalue/store;
    export my-handler: wasi:http/handler;
}
```

Here `users` and `catalog` are two distinct imports,
each with the functions and types of `wasi:keyvalue/store`.
The import or export is named by the identifier before the colon,
and the component records which interface it implements.
This lets a component import or export the same interface more than once,
or give it a more descriptive name.

> Write a space after the colon, as in `import a: b;`.
> The specification reserves `a:b` without a space for package names,
> so the unspaced form may be rejected by tools.

### External IDs

Identifiers in WIT are restricted to `kebab-case`,
so that bindings generators can turn them into idiomatic names in each language.
When the host needs a name that isn't valid kebab-case to resolve an import,
annotate the import or export with `@external-id`:

```wit
world my-component {
    @external-id("https://esm.unpkg.com/slugify@1.6.6")
    import slugify: func(text: string) -> string;

    @external-id("user-db-prod:region-a")
    import users: wasi:keyvalue/store;
}
```

Bindings still use the kebab-case name (`slugify`, `users`),
while the external ID tells the host what to supply.
External IDs can be any string,
and can also be placed on functions, types, and resource methods inside an interface.

### Including other worlds

You can `include` another world.
This causes your world to export all that world's exports,
and import all that world's imports.

```wit
world glow-in-the-dark-multi-function-device {
    // The component provides all the same exports, and depends on
    // all the same imports, as a `multi-function-device`...
    include multi-function-device;

    // ...but also exports a function to make it glow in the dark
    export glow: func(brightness: u8);
}
```

As with `use` directives, you can `include` worlds from other packages.

If two included worlds import or export the same interface,
the result contains just one copy of it.
However, if they both have an import or export with the same _plain name_
(a function, inline interface, or [named interface](#named-imports-and-exports-of-interfaces)),
the names conflict, and you must rename one of them with `with`:

```wit
world world-one { import log: func(msg: string); }
world world-two { import log: func(msg: string); }

world combined {
    include world-one;
    include world-two with { log as log2 }
}
```

`combined` imports both `log` and `log2`.
`with` can only rename plain names;
an import or export that uses an interface's own name, such as `import wasi:http/handler;`, can't be renamed.

## Packages

A package is a set of interfaces and worlds,
potentially defined across multiple files in the same directory.
Each WIT file is associated with one package, 
which is declared either directly in that file or in a peer file in the same directory.

To declare a package, use the `package` directive to specify the package ID.
A package ID must include a namespace and name, separated by a colon,
and may optionally include a [semver](https://semver.org/)-compliant version number:

```wit
package documentation:example;
package documentation:example@1.0.1;
```

All files must have the `.wit` extension and must be in the same directory.
If a package spans multiple files,
only one file needs to contain a package declaration,
but if multiple files contain package declarations,
the package IDs must all match each other.
 For example, the following `documentation:http` package is spread across four files:

```wit
// types.wit
interface types {
    record request { /* ... */ }
    record response { /* ... */ }
}

// incoming.wit
interface incoming-handler {
    use types.{request, response};
    // ...
}

// outgoing.wit
interface outgoing-handler {
    use types.{request, response};
    // ...
}

// http.wit
package documentation:http@1.0.0;

world proxy {
    export incoming-handler;
    import outgoing-handler;
}
```

This package defines request and response types in `types.wit`,
an incoming handler interface in `incoming.wit`,
an outgoing handler interface in `outgoing.wit`,
and declares the package and defines a world that uses these interfaces
in `http.wit`.

### Top-level `use`

Fully qualified interface names, especially versioned ones, can get repetitive.
A `use` statement at the top level of a file gives an interface from another package a short name
that can be used anywhere in that file:

```wit
package documentation:example;

use wasi:http/types@0.2.0;
use wasi:http/incoming-handler@0.2.0 as handler;

interface my-interface {
    use types.{request, response};
}

world my-world {
    export handler;
}
```

Without `as`, the short name is the last part of the interface name (here, `types`).
With `as`, you choose the name, which also lets you refer to
two versions of the same interface in one file:

```wit
use wasi:http/types@0.2.0 as http-types-v1;
use wasi:http/types@0.3.0 as http-types-v2;
```

A top-level `use` only introduces a name;
the file means exactly the same thing as if the fully qualified names were written out.

### Nested package definitions

A WIT file can contain the definitions of other packages,
by giving a package declaration followed by a braced block:

```wit
package documentation:app;

world app {
    import documentation:logging/logger;
}

package documentation:logging {
    interface logger {
        log: func(msg: string);
    }
}
```

The nested definitions supply the contents of other packages inline,
so that tools don't have to find them on the filesystem or in a registry.
A file can contain any number of nested package definitions,
and they don't replace the file's own `package` declaration.

> Tools often use this form when they bundle a package together with its dependencies,
> for example when printing the WIT embedded in a component with `wasm-tools component wit`.

## Feature gates

Items in a WIT package can be annotated with _feature gates_,
which record when each item was added, whether it is still unstable,
and whether it is deprecated.
Gates can be placed on interfaces, worlds, types, functions,
imports and exports, and resource methods.

```wit
package documentation:calc@0.2.2;

@since(version = 0.2.0)
interface calc {
    @since(version = 0.2.0)
    add: func(a: s32, b: s32) -> s32;

    @since(version = 0.2.1)
    sub: func(a: s32, b: s32) -> s32;

    @unstable(feature = calc-mul)
    mul: func(a: s32, b: s32) -> s32;

    @since(version = 0.2.0)
    @deprecated(version = 0.2.2)
    add-one: func(a: s32) -> s32;
}
```

* `@since(version = X)` means the item was added in version `X` of the package.
  A component targeting an earlier version can't use it.
  Once an item is marked `@since`, it should not change incompatibly
  (following [semantic versioning](https://semver.org/)).
* `@unstable(feature = F)` means the item is part of the unstable feature `F`,
  which may change or be removed at any time.
  Toolchains hide unstable items unless the feature is explicitly enabled.
  For example, `wasm-tools` accepts `--features F` (or `--all-features`).
* `@deprecated(version = X)` means the item should no longer be used as of version `X`.
  Tools may warn when a deprecated item is used.
  Pair it with the `@since` gate that records when the item was added.

An item should be gated with either `@since` or `@unstable`, not both.
A package that uses versioned gates must declare its own version
(for example, `package documentation:calc@0.2.2;`).
An item that refers to a gated item should itself be gated compatibly:
for example, a type alias to a `@since(version = 0.2.1)` type shouldn't be marked as available in `0.2.0`.

A typical lifecycle is that a new item is first added under `@unstable` while its design settles.
When it stabilizes, the `@unstable` gate is replaced with `@since`, naming the release that includes it.
If the item is later deprecated, a `@deprecated` gate is added,
and the item can be removed in the next major version.
WASI packages use these gates extensively.

## Unstable language features

The Component Model is still evolving,
and some WIT syntax is specified but not yet enabled by default in tools.
These features may change before they are stabilized:

* Fixed-length lists, written `list<T, N>` (for example, `list<u8, 4>`).
* Getters and setters, declared with `get` and `set` in place of `func`.
* Nested namespaces and packages in package names, such as `foo:bar:baz/quux`.
* The `error-context` type.

The [Gated Features section of the specification](https://github.com/WebAssembly/component-model/blob/main/design/mvp/Text.md#gated-features)
lists each feature and its current status.

> For a more formal definition of the WIT language, take a look at the [WIT specification](https://github.com/WebAssembly/component-model/blob/main/design/mvp/WIT.md).
