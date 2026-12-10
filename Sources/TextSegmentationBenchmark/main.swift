// TextSegmentationBenchmark — throughput per API on mixed-script text.
//
// Usage:
//   TextSegmentationBenchmark            # full (10 MB)
//   TextSegmentationBenchmark --quick    # small (256 KB) for CI / check.sh
//
// Prints one line per API: name, bytes, seconds, MB/s.

import Foundation
import TextSegmentation

// A small deterministic PRNG (SplitMix64) so the input is reproducible.
struct SplitMix64 {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
    mutating func below(_ n: UInt64) -> UInt64 {
        next() % n
    }
}

// Build ~`targetBytes` of mixed-script text: Latin words, CJK ideographs,
// fullwidth, emoji, and combining marks, separated by spaces and newlines.
func makeMixedScript(targetBytes: Int, seed: UInt64) -> String {
    var rng = SplitMix64(state: seed)

    // Pools of scalars by rough display class.
    let latin: [UInt32] = Array(0x41...0x5A) + Array(0x61...0x7A)
    let cjk: [UInt32] = Array(0x4E00...0x4E3F)      // 一…
    let fullwidth: [UInt32] = Array(0xFF21...0xFF3A)
    let emoji: [UInt32] = [0x1F600, 0x1F60A, 0x1F680, 0x1F525, 0x2764]
    let combining: [UInt32] = [0x0301, 0x0308, 0x0327]
    let punct: [UInt32] = [0x2E, 0x21, 0x3F, 0x2C, 0x3B]

    var scalars: [Unicode.Scalar] = []
    var bytes = 0
    let wordLenMin = 3, wordLenMax = 10

    while bytes < targetBytes {
        // Pick a word kind.
        let kind = rng.below(100)
        var word: [UInt32] = []
        let len = Int(rng.below(UInt64(wordLenMax - wordLenMin + 1))) + wordLenMin
        for _ in 0..<len {
            switch kind {
            case 0..<40:
                word.append(latin[Int(rng.below(UInt64(latin.count)))])
            case 40..<70:
                word.append(cjk[Int(rng.below(UInt64(cjk.count)))])
            case 70..<80:
                word.append(fullwidth[Int(rng.below(UInt64(fullwidth.count)))])
            case 80..<88:
                word.append(emoji[Int(rng.below(UInt64(emoji.count)))])
            case 88..<96:
                word.append(latin[Int(rng.below(UInt64(latin.count)))])
                word.append(combining[Int(rng.below(UInt64(combining.count)))])
            default:
                word.append(punct[Int(rng.below(UInt64(punct.count)))])
            }
        }
        for cp in word { scalars.append(Unicode.Scalar(cp)!) }
        // Separator: space, or occasionally a newline.
        let sep: UInt32 = rng.below(20) == 0 ? 0x0A : 0x20
        scalars.append(Unicode.Scalar(sep)!)
        // Approximate byte count (UTF-8): 1 for latin/space/newline, 2 for
        // combining, 3 for CJK/fullwidth, 4 for emoji.
        for cp in word {
            if cp < 0x80 { bytes += 1 }
            else if cp < 0x800 { bytes += 2 }
            else if cp < 0x10000 { bytes += 3 }
            else { bytes += 4 }
        }
        bytes += 1
    }
    return String(scalars.map { Character($0) })
}

func measure(_ work: () -> Void) -> Double {
    let start = DispatchTime.now()
    work()
    let end = DispatchTime.now()
    return Double(end.uptimeNanoseconds - start.uptimeNanoseconds) / 1_000_000_000.0
}

func pad(_ s: String, to n: Int) -> String {
    s.count >= n ? s : s + String(repeating: " ", count: n - s.count)
}

func report(_ label: String, bytes: Int, seconds: Double) {
    let mb = Double(bytes) / 1_000_000.0
    let mbps = mb / seconds
    let name = pad(label, to: 16)
    let size = String(format: "%8.3f", mb)
    let secs = String(format: "%8.4f", seconds)
    let rate = String(format: "%10.2f", mbps)
    print("\(name) \(size) MB  \(secs) s  \(rate) MB/s")
}

func main() {
    let args = CommandLine.arguments
    let quick = args.contains("--quick")
    let targetBytes = quick ? 256 * 1024 : 10 * 1024 * 1024
    let seed: UInt64 = 0x5EED

    let text = makeMixedScript(targetBytes: targetBytes, seed: seed)
    let bytes = text.utf8.count
    print("mixed-script input: \(bytes) bytes (\(bytes / 1024 / 1024) MB), seed \(seed)")

    // Warm-up (JIT / allocator) so the timed runs are steady-state.
    _ = TextSegmenter.boundaries(.grapheme, in: String(text.prefix(1024)))

    var t = measure { _ = TextSegmenter.boundaries(.grapheme, in: text) }
    report("grapheme", bytes: bytes, seconds: t)

    t = measure { _ = TextSegmenter.boundaries(.word, in: text) }
    report("word", bytes: bytes, seconds: t)

    t = measure { _ = TextSegmenter.boundaries(.sentence, in: text) }
    report("sentence", bytes: bytes, seconds: t)

    t = measure { _ = TextSegmenter.boundaries(.line, in: text) }
    report("line", bytes: bytes, seconds: t)

    t = measure { _ = LineWrapper.wrap(text, options: .init(maxWidth: 80)) }
    report("wrap", bytes: bytes, seconds: t)
}

main()
