# Classic build

Personal build of [AltStore Classic](https://github.com/altstoreio/AltStore/tree/bc46c15220672b0ea437326ce7f6b63b9fbe162c) at bc46c152 for Intel macOS and iOS. Unofficial, locally signed, no developer account or device required at build time.

Source and build instructions are in .github/classic.sh. The script fetches the exact upstream commit and pinned submodules, removes two redundant package references and repacks the iOS libcurl archive. See [the upstream issue](https://github.com/altstoreio/AltStore/issues/1922). The resulting IPA must be signed on the user's own Mac.

Upstream copyright belongs to the AltStore contributors. Distributed under [AGPL-3.0](https://github.com/altstoreio/AltStore/blob/bc46c15220672b0ea437326ce7f6b63b9fbe162c/LICENSE) with dependencies under their respective licenses.
