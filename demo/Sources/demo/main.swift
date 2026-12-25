// Starts a real Freefall brain with BrainProcess, the class the Mac app uses,
// from an environment that holds made-up secrets, then asks macOS (ps) which
// variables the running brain has. Values are placeholders; no key is used.
import Foundation
import FreefallClient

let a = CommandLine.arguments
let python = a[1], source = a[2], port = Int(a[3])!
let secrets = ["GITHUB_TOKEN", "AWS_SECRET_ACCESS_KEY", "NPM_TOKEN", "PGPASSWORD"]
let kept = ["PATH", "HOME", "FREEFALL_MCP_TOKEN"]
let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("freefall-demo-\(port)")
try FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)

let brain = BrainProcess()
brain.install = .init(python: python, root: nil)
brain.bundlePath = tmp.path
brain.logURL = tmp.appendingPathComponent("brain.log")
var env = ["PATH": "/usr/bin:/bin", "HOME": tmp.path, "PYTHONPATH": source, "FREEFALL_MCP_TOKEN": "made-up"]
for s in secrets { env[s] = "made-up" }
brain.baseEnvironment = env

func names(of pid: Int32) -> Set<String> {
    let p = Process(), out = Pipe()
    p.executableURL = URL(fileURLWithPath: "/bin/ps")
    p.arguments = ["eww", "-o", "command=", "-p", String(pid)]
    p.standardOutput = out
    try! p.run()
    let text = String(decoding: out.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    return Set(text.split(separator: " ").compactMap { $0.contains("=") ? String($0.prefix { $0 != "=" }) : nil })
}

brain.ensure(brainURL: "ws://127.0.0.1:\(port)/v1/session", providerSpec: "ollama:none", keys: { [:] }) { outcome in
    guard outcome == .started, let p = brain.process else { print("brain: \(outcome)"); exit(2) }
    let seen = names(of: p.processIdentifier)
    print("brain started, pid \(p.processIdentifier)")
    for s in secrets { print("  \(s.padding(toLength: 24, withPad: " ", startingAt: 0)) \(seen.contains(s) ? "REACHED THE BRAIN" : "not passed on")") }
    for k in kept { print("  \(k.padding(toLength: 24, withPad: " ", startingAt: 0)) \(seen.contains(k) ? "kept" : "MISSING")") }
    p.terminate(); p.waitUntilExit()
    exit(secrets.contains { seen.contains($0) } ? 1 : 0)
}
RunLoop.main.run()
