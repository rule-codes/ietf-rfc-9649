# ietf-rfc-9649

Use this package when you need to know what a WebP file is without decoding its pixels: which of the three formats it uses, the size of its canvas, what an extended file announces, and its chunks as bytes. Read one with `IETF.RFC.`9649`.File(_:)` from the bytes of a `.webp` file, or from a `RIFF.Form` that swift-riff has already read. `IETF.RFC.`9649`.Header` gives the format and the canvas, `IETF.RFC.`9649`.Chunk` names the nine chunk types RFC 9649 defines, and `IETF.RFC.`9649`.Features` holds the flags of a `VP8X` header. Decoding image data is out of scope.

## Laws

- Bytes are read as a RIFF file by swift-riff. When they do not start with `RIFF`, or end before a header or a chunk they announce does, the file is refused as `riff` with the `RIFF.Error`. Bytes after the announced end are ignored.
- A form whose type is not `WEBP` is refused as `form`.
- The first chunk decides the format: `VP8 ` is the simple lossy format, `VP8L` the lossless format and `VP8X` the extended format. A form with no chunks, or with any other chunk first, is refused as `header`.
- A `VP8 ` chunk must hold a key frame: the lowest bit of its frame tag is 0, the start code `9D 01 2A` follows, then the width and the height in fourteen bits each. The two scale bits above each are not part of the size. Otherwise it is refused as `lossy`.
- A `VP8L` chunk must start with the signature `2F` and a version of 0. Its width and height are each stored minus one in fourteen bits, so they run from 1 to 16384, and its alpha bit is kept as `alpha`. Otherwise it is refused as `lossless`.
- A `VP8X` chunk must hold at least ten bytes. Its canvas width and height are each stored minus one in twenty-four bits, and their product must be at most 2³² − 1, or it is refused as `extended`. Of its flags only ICC profile, alpha, Exif, XMP and animation are kept; reserved bits are dropped.
- `IETF.RFC.`9649`.File.chunks` holds every chunk of the form in order, the header chunk first, unknown chunks included. The package does not check that the other chunks agree with the header.
