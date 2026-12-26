#!/usr/bin/env python3
"""Writes src/roots.blood and src/phone_roots.blood from Mozilla's certificate list.

The first takes 35 common certificates from Debian's ca-certificates package. The second takes the whole list
from the certifi package: pip install --upgrade certifi
"""
import base64, pathlib, re

NAMES = """GTS_Root_R1 GTS_Root_R3 GTS_Root_R4 GlobalSign_Root_CA_-_R3 GlobalSign_Root_CA_-_R6 GlobalSign_Root_R46
GlobalSign_Root_E46 GlobalSign_ECC_Root_CA_-_R4 GlobalSign_ECC_Root_CA_-_R5 ISRG_Root_X1 ISRG_Root_X2
DigiCert_Global_Root_G2 DigiCert_Global_Root_G3 DigiCert_Assured_ID_Root_G2 DigiCert_Trusted_Root_G4
DigiCert_TLS_ECC_P384_Root_G5 DigiCert_TLS_RSA4096_Root_G5 Amazon_Root_CA_1 Amazon_Root_CA_2 Amazon_Root_CA_3
Amazon_Root_CA_4 USERTrust_RSA_Certification_Authority USERTrust_ECC_Certification_Authority
Sectigo_Public_Server_Authentication_Root_R46 Sectigo_Public_Server_Authentication_Root_E46
COMODO_RSA_Certification_Authority COMODO_ECC_Certification_Authority SSL.com_TLS_RSA_Root_CA_2022
SSL.com_TLS_ECC_Root_CA_2022 SSL.com_Root_Certification_Authority_RSA SSL.com_Root_Certification_Authority_ECC
Starfield_Services_Root_Certificate_Authority_-_G2 Starfield_Root_Certificate_Authority_-_G2
Go_Daddy_Root_Certificate_Authority_-_G2 IdenTrust_Commercial_Root_CA_1""".split()

der = b""
for n in NAMES:
    pem = pathlib.Path(f"/usr/share/ca-certificates/mozilla/{n}.crt").read_text()
    der += base64.b64decode(re.search(r"-----BEGIN CERTIFICATE-----(.*?)-----END", pem, re.S)[1])
out = '''/// Certificate roots that web servers commonly use, from Mozilla's list. Windows fetches roots only
/// when its own programs first need them, so a new computer can lack one that a search engine uses.
/// Roots that Windows distrusts stay distrusted. Made by tools/make_roots.py.
namespace autopsy.roots

/// The certificates, one after another, in base64.
priv const COMMON: str = "%s"

/// Each certificate on its own.
pub fn common() -> Vec<Vec<u8>> { apart(COMMON) }

/// Takes a row of certificates apart.
pub fn apart(joined: str) -> Vec<Vec<u8>> {
    let all = std.enc.base64_decode_vec(std.bytes.of_str(joined), std.enc.Base64.Standard) ?? []
    let out: Vec<Vec<u8>> = []
    let at: u64 = 0
    // Every certificate starts with 0x30 0x82 and its length in two bytes.
    while at + 4 <= all.len() {
        let end = at + 4 + all[at + 2].to_u64() * 256 + all[at + 3].to_u64()
        if end > all.len() { break }
        out.push(all.slice(at, end))
        at = end
    }
    out
}
''' % base64.b64encode(der).decode()
pathlib.Path(__file__).parent.parent.joinpath("src/roots.blood").write_text(out)
print(len(NAMES), "roots,", len(der), "bytes")

import certifi

pems = re.findall(r"-----BEGIN CERTIFICATE-----(.*?)-----END", pathlib.Path(certifi.where()).read_text(), re.S)
der = b"".join(base64.b64decode(p) for p in pems)
pathlib.Path(__file__).parent.parent.joinpath("src/phone_roots.blood").write_text('''/// Mozilla's whole list of certificate roots, as of certifi %s. iOS does not let a program read its
/// own list, so the phone library brings this one, the way Firefox does. Made by tools/make_roots.py.
namespace autopsy.phone

/// The certificates, one after another, in base64.
priv const ALL_ROOTS: str = "%s"

/// Each certificate on its own.
pub fn all_roots() -> Vec<Vec<u8>> { autopsy.roots.apart(ALL_ROOTS) }
''' % (certifi.__version__, base64.b64encode(der).decode()))
print(len(pems), "roots for the phone,", len(der), "bytes")
