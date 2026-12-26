# Releasing

[Documentation hub](README.md) · [Changelog](../CHANGELOG.md)

Swift Package Manager has no registry to upload to: a version is a git tag. Until the first tag exists, apps can only depend on a branch or a commit.

The next version proposed is **3.3.0**. It adds API and fixes behavior without removing any function, so it is a minor version after 3.2.0, which was never tagged.

1. Merge everything the version should contain, with CI green on `main`.
2. In a pull request, replace the old number in `Sources/AppDimens/Scaled.swift` (`AppDimens.version`) and in the version badge of `README.md`. In `CHANGELOG.md`, replace "proposed, not tagged yet" with the date.
3. In the same pull request, go back from `branch: "main"` to `from: "3.3.0"` in `README.md`, `GUIDE-FOR-BEGINNERS.md`, `LLMS.txt` and `strategies/custom/quick-start.md`.
4. Tag the merge commit: `git tag v3.3.0 && git push origin v3.3.0`. The [release workflow](../.github/workflows/release.yml) tests the tag. SwiftPM accepts the `v` prefix.
5. Create the GitHub release from the tag, with the changelog section as its text.
6. In an empty package, check that `from: "3.3.0"` resolves and builds.

Never move or delete a published tag: SwiftPM records the commit of each version, and apps would stop resolving. Publish a new patch version instead.
