# Conformance

Runs the cases shared by every AppDimens library against this one. The cases, their rules and the runner live in the
[hub](https://github.com/bodenberg/appdimens/tree/main/conformance), in `conformance/`; here there is only the adapter.

```bash
git clone https://github.com/bodenberg/appdimens hub
git -C hub fetch origin 03f77c8c90c13ecf60a750c9280b9bada4fd927b && git -C hub checkout FETCH_HEAD   # the commit CI uses
swift build -c release --package-path Conformance
python3 hub/conformance/run.py -- Conformance/.build/release/AppDimensConformance
```

- `main.swift` answers each request by calling the public API. It never computes a result.
- `Names.swift` calls the 528 short names of the cases, with an explicit window and with the ambient one. It is generated:
  `python3 Conformance/generate_names.py hub/conformance`.
- To follow a new version of the cases, change the commit in `.github/workflows/ci.yml` and above, and regenerate `Names.swift`.

This is a separate package, so apps that use the library never see it.
