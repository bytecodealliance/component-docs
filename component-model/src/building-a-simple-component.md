# Building a simple component

This section contains guides on how to build a simple WebAssembly component that implements an adder,
with the following [WIT][docs-wit] interface:

```wit
{{#include ../examples/tutorial/wit/adder/world.wit}}
```

## Languages

This guide is implemented for various languages:

| Language                                                                               |
|----------------------------------------------------------------------------------------|
| [C/C++](./language-support/building-a-simple-component/c.md)                           |
| [C#](./language-support/building-a-simple-component/csharp.md)                         |
| [Dart](./language-support/building-a-simple-component/dart.md)                         |
| [Go](./language-support/building-a-simple-component/go.md)                             |
| [JavaScript](./language-support/building-a-simple-component/javascript.md)             |
| [Python](./language-support/building-a-simple-component/python.md)                     |
| [Rust](./language-support/building-a-simple-component/rust.md)                         |
| [TinyGo](./language-support/building-a-simple-component/tinygo.md).                    |
| [MoonBit](./language-support/building-a-simple-component/moonbit.md)                   |
| [WebAssembly Text Format (WAT)](./language-support/building-a-simple-component/wat.md) |
| [Other Languages](./language-support/building-a-simple-component/other-languages.md)   |

> [!TIP]
> To try a prebuilt `adder` component without installing a language toolchain,
> see [Pre-existing Components](./language-support/building-a-simple-component/pre-existing-components.md).

[docs-wit]: ./design/wit.md
