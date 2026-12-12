#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_9649
    import Testing

    extension Allocations {
        static let webp: [Byte] = [
            0x52, 0x49, 0x46, 0x46, 22, 0, 0, 0, 0x57, 0x45, 0x42, 0x50,
            0x56, 0x50, 0x38, 0x20, 10, 0, 0, 0,
            0x10, 0x02, 0x00, 0x9D, 0x01, 0x2A, 0x2C, 0x41, 0xC8, 0x00,
        ].map(Byte.init(bitPattern:))

        @Test
        func `File.init(_:) reads a file from its bytes and from its RIFF form`() throws {
            let form = try Microsoft.RIFF.parse(Self.webp)
            Self.record("IETF.RFC.`9649`.File.init(_:)", expected: 3) {
                do {
                    Benchmark.consume(try IETF.RFC.`9649`.File(Self.webp))
                    Benchmark.consume(try IETF.RFC.`9649`.File(form))
                } catch {}
            }
        }

        @Test
        func `File.width, height and chunk(_:) read the file`() throws {
            let file = try IETF.RFC.`9649`.File(Self.webp)
            Self.record("IETF.RFC.`9649`.File.width", expected: 0) { Benchmark.consume(file.width) }
            Self.record("IETF.RFC.`9649`.File.height", expected: 0) { Benchmark.consume(file.height) }
            Self.record("IETF.RFC.`9649`.File.chunk(_:)", expected: 0) { Benchmark.consume(file.chunk(.lossy)) }
        }

        @Test
        func `Chunk.init(_:) finds the kind of an identifier`() {
            let identifier = IETF.RFC.`9649`.Chunk.lossless.identifier
            Self.record("IETF.RFC.`9649`.Chunk.init(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`9649`.Chunk(identifier))
            }
        }
    }
#endif
