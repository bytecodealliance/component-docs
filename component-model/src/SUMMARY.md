<!-- markdownlint-disable MD025 -->
# Summary

- [Introduction](./introduction.md)

# Understanding WebAssembly Components

- [Why the Component Model?](./design/why-component-model.md)
- [Component Model Concepts](./design/component-model-concepts.md)
  - [Components](./design/components.md)
  - [Interfaces](./design/interfaces.md)
  - [Worlds](./design/worlds.md)
  - [Packages](./design/packages.md)
  - [Async, Streams, and Futures](./design/async.md)
- [WIT By Example](./design/wit-example.md)
- [WIT Reference](./design/wit.md)
- [Migrating from WASI 0.2 to WASI 0.3](./design/migrating-to-p3.md)

# Using WebAssembly Components

- [Creating Components](./language-support.md)
  - [Building a simple component](./building-a-simple-component.md)
    - [C/C++](./language-support/building-a-simple-component/c.md)
    - [C#](./language-support/building-a-simple-component/csharp.md)
    - [Dart](./language-support/building-a-simple-component/dart.md)
    - [Go](./language-support/building-a-simple-component/go.md)
    - [JavaScript](./language-support/building-a-simple-component/javascript.md)
    - [Python](./language-support/building-a-simple-component/python.md)
    - [Rust](./language-support/building-a-simple-component/rust.md)
    - [TinyGo](./language-support/building-a-simple-component/tinygo.md)
    - [MoonBit](./language-support/building-a-simple-component/moonbit.md)
    - [WebAssembly Text Format (WAT)](./language-support/building-a-simple-component/wat.md)
    - [Other Languages](./language-support/building-a-simple-component/other-languages.md)
    - [Pre-existing Components](./language-support/building-a-simple-component/pre-existing-components.md)
  - [Importing and reusing components](./importing-and-reusing-components.md)
    - [Dart](./language-support/importing-and-reusing-components/dart.md)
    - [Rust](./language-support/importing-and-reusing-components/rust.md)
    - [Javascript](./language-support/importing-and-reusing-components/javascript.md)
    - [Other Languages](./language-support/importing-and-reusing-components/other-languages.md)
  - [Creating runnable components](./creating-runnable-components.md)
    - [Dart](./language-support/creating-runnable-components/dart.md)
    - [Rust](./language-support/creating-runnable-components/rust.md)
    - [Javascript](./language-support/creating-runnable-components/javascript.md)
    - [Other languages](./language-support/creating-runnable-components/other-languages.md)
  - [Using WIT resources](./using-wit-resources.md)
    - [Rust](./language-support/using-wit-resources/rust.md)
  - [Using HTTP in components](./using-http-in-components.md)
    - [Dart](./language-support/using-http-in-components/dart.md)
    - [Rust](./language-support/using-http-in-components/rust.md)
- [Running Components](./running-components.md)
  - [Wasmtime](./running-components/wasmtime.md)
  - [jco](./running-components/jco.md)
- [Consuming and Distributing Components](./composing-and-distributing.md)
  - [Composing Components](./composing-and-distributing/composing.md)
  - [Distributing and Fetching Components and WIT](./composing-and-distributing/distributing.md)
- [Tutorial](./tutorial.md)

# Advanced Topics

- [Canonical ABI](./advanced/canonical-abi.md)

# Reference

- [Frequently Asked Questions (FAQ)](./reference/faq.md)
- [Useful Links](./reference/useful-links.md)
