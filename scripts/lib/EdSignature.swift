// Ed25519 helper for scripts/release/build-release.sh and scripts/tests/appcast-tests.sh.
//
//   ed-signature verify <public key> <signature> <file>   exit 0 when the base64 signature is
//                                                         valid for the file's bytes under the
//                                                         base64 raw public key (32 bytes);
//                                                         exit 1 when it is not, 2 on bad input
//   ed-signature keygen                                   prints a new key pair, base64: public
//                                                         key on the first line, private seed on
//                                                         the second
//   ed-signature sign <private seed> <file>               prints the base64 signature of the
//                                                         file's bytes
//
// Sparkle's sparkle:edSignature is the base64 Ed25519 signature over the archive's bytes, and
// SUPublicEDKey the base64 raw public key. `keygen` and `sign` exist so the offline self-test
// needs no Sparkle key.

import CryptoKit
import Foundation

func fail(_ message: String, status: Int32) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(status)
}

func base64(_ text: String, what: String) -> Data {
    guard let data = Data(base64Encoded: text) else { fail("\(what) is not base64", status: 2) }
    return data
}

func contents(of path: String) -> Data {
    guard let data = FileManager.default.contents(atPath: path) else {
        fail("cannot read \(path)", status: 2)
    }
    return data
}

let args = Array(CommandLine.arguments.dropFirst())
switch (args.first, args.count) {
case ("verify", 4):
    guard
        let key = try? Curve25519.Signing.PublicKey(
            rawRepresentation: base64(args[1], what: "public key"))
    else {
        fail("public key is not a 32-byte Ed25519 key", status: 2)
    }
    let signature = base64(args[2], what: "signature")
    if key.isValidSignature(signature, for: contents(of: args[3])) { exit(0) }
    fail("signature does not match the file under this public key", status: 1)
case ("keygen", 1):
    let key = Curve25519.Signing.PrivateKey()
    print(key.publicKey.rawRepresentation.base64EncodedString())
    print(key.rawRepresentation.base64EncodedString())
case ("sign", 3):
    guard
        let key = try? Curve25519.Signing.PrivateKey(
            rawRepresentation: base64(args[1], what: "private seed"))
    else {
        fail("private seed is not a 32-byte Ed25519 seed", status: 2)
    }
    guard let signature = try? key.signature(for: contents(of: args[2])) else {
        fail("cannot sign", status: 2)
    }
    print(signature.base64EncodedString())
default:
    fail(
        "usage: ed-signature verify <public key> <signature> <file> | keygen | sign <private seed> <file>",
        status: 2)
}
